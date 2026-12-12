import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/core/remote_config/notice_history.dart';
import 'package:fl_clash/core/remote_config/remote_config.dart';
import 'package:fl_clash/core/remote_config/remote_config_verifier.dart';
import 'package:fl_clash/core/traffic/auth.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:flutter/foundation.dart' show visibleForTesting;

const remoteConfigPath = '/s/tianji-client/config';
const _maxRemoteConfigResponseBytes = 64 * 1024;

Uri remoteConfigEndpoint(
  TianjiTrafficProfile profile, {
  required String platform,
  required String version,
}) {
  return profile.origin.replace(
    path: remoteConfigPath,
    queryParameters: {'platform': platform, 'version': version},
  );
}

class RemoteConfigHttpResponse {
  const RemoteConfigHttpResponse({
    required this.statusCode,
    this.etag,
    this.body,
  });

  final int statusCode;
  final String? etag;
  final String? body;
}

abstract interface class RemoteConfigTransport {
  Future<RemoteConfigHttpResponse> fetch({
    required Uri endpoint,
    required String authorization,
    String? etag,
    required Duration timeout,
  });
}

class HttpRemoteConfigTransport implements RemoteConfigTransport {
  const HttpRemoteConfigTransport();

  @override
  Future<RemoteConfigHttpResponse> fetch({
    required Uri endpoint,
    required String authorization,
    String? etag,
    required Duration timeout,
  }) async {
    final client = HttpClient()..connectionTimeout = timeout;
    try {
      final request = await client.getUrl(endpoint).timeout(timeout);
      request.followRedirects = false;
      request.headers.set(HttpHeaders.acceptHeader, 'application/json');
      request.headers.set(HttpHeaders.authorizationHeader, authorization);
      final ifNoneMatch = formatRemoteConfigIfNoneMatch(etag);
      if (ifNoneMatch != null) {
        request.headers.set(HttpHeaders.ifNoneMatchHeader, ifNoneMatch);
      }
      final response = await request.close().timeout(timeout);
      if (response.statusCode == HttpStatus.notModified) {
        await response.drain<void>().timeout(timeout);
        return RemoteConfigHttpResponse(
          statusCode: response.statusCode,
          etag: etag,
        );
      }
      final bytes = await response
          .fold<List<int>>(<int>[], (buffer, chunk) {
            buffer.addAll(chunk);
            if (buffer.length > _maxRemoteConfigResponseBytes) {
              throw const FormatException(
                'remote config response is too large',
              );
            }
            return buffer;
          })
          .timeout(timeout);
      return RemoteConfigHttpResponse(
        statusCode: response.statusCode,
        etag: response.headers.value(HttpHeaders.etagHeader),
        body: utf8.decode(bytes, allowMalformed: true),
      );
    } finally {
      client.close(force: true);
    }
  }
}

@visibleForTesting
String? formatRemoteConfigIfNoneMatch(String? etag) {
  final trimmed = etag?.trim() ?? '';
  if (trimmed.isEmpty) return null;
  if (trimmed == '*' ||
      (trimmed.startsWith('"') && trimmed.endsWith('"')) ||
      (trimmed.startsWith('W/"') && trimmed.endsWith('"'))) {
    return trimmed;
  }
  return '"$trimmed"';
}

class StoredRemoteConfigEnvelope {
  const StoredRemoteConfigEnvelope({
    required this.kid,
    required this.payload,
    required this.sig,
    this.etag,
  });

  final String kid;
  final String payload;
  final String sig;
  final String? etag;

  Map<String, Object?> toJson() => {'kid': kid, 'payload': payload, 'sig': sig};

  static StoredRemoteConfigEnvelope? fromJson(Object? json, {String? etag}) {
    if (json is! Map) return null;
    final kid = json['kid'];
    final payload = json['payload'];
    final sig = json['sig'];
    if (kid is! String || payload is! String || sig is! String) return null;
    return StoredRemoteConfigEnvelope(
      kid: kid,
      payload: payload,
      sig: sig,
      etag: etag,
    );
  }
}

abstract interface class RemoteConfigStore {
  Future<StoredRemoteConfigEnvelope?> readEnvelope();

  Future<void> saveEnvelope(StoredRemoteConfigEnvelope envelope);

  Future<Set<String>> readDismissedNoticeIds();

  Future<void> saveDismissedNoticeIds(Set<String> ids);

  Future<Set<String>> readSeenCriticalNoticeIds();

  Future<void> saveSeenCriticalNoticeIds(Set<String> ids);

  Future<List<NoticeRecord>> readNoticeHistory();

  Future<void> saveNoticeHistory(List<NoticeRecord> records);
}

class PreferencesRemoteConfigStore implements RemoteConfigStore {
  const PreferencesRemoteConfigStore();

  @override
  Future<StoredRemoteConfigEnvelope?> readEnvelope() async {
    try {
      final raw = await preferences.getRemoteConfigEnvelope();
      if (raw == null || raw.isEmpty) return null;
      return StoredRemoteConfigEnvelope.fromJson(
        json.decode(raw),
        etag: await preferences.getRemoteConfigEtag(),
      );
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> saveEnvelope(StoredRemoteConfigEnvelope envelope) async {
    await preferences.saveRemoteConfigEnvelope(json.encode(envelope.toJson()));
    await preferences.saveRemoteConfigEtag(envelope.etag);
  }

  @override
  Future<Set<String>> readDismissedNoticeIds() async =>
      (await preferences.getRemoteConfigDismissedNotices()).toSet();

  @override
  Future<void> saveDismissedNoticeIds(Set<String> ids) async {
    await preferences.saveRemoteConfigDismissedNotices(ids.toList());
  }

  @override
  Future<Set<String>> readSeenCriticalNoticeIds() async =>
      (await preferences.getRemoteConfigSeenCriticalNotices()).toSet();

  @override
  Future<void> saveSeenCriticalNoticeIds(Set<String> ids) async {
    await preferences.saveRemoteConfigSeenCriticalNotices(ids.toList());
  }

  @override
  Future<List<NoticeRecord>> readNoticeHistory() async {
    try {
      final raw = await preferences.getRemoteConfigNoticeHistory();
      if (raw == null || raw.isEmpty) return const [];
      final decoded = json.decode(raw);
      if (decoded is! List) return const [];
      return [for (final item in decoded) ?NoticeRecord.fromJson(item)];
    } catch (_) {
      return const [];
    }
  }

  @override
  Future<void> saveNoticeHistory(List<NoticeRecord> records) async {
    await preferences.saveRemoteConfigNoticeHistory(
      json.encode([for (final record in records) record.toJson()]),
    );
  }
}

/// Fetches the signed configuration, keeps the last valid raw envelope and
/// ETag, and falls back to it on every failure. A rejected envelope never
/// replaces a valid one.
class RemoteConfigClient {
  RemoteConfigClient({
    required this.transport,
    required this.verifier,
    required this.store,
    this.timeout = const Duration(seconds: 10),
  });

  final RemoteConfigTransport transport;
  final RemoteConfigVerifier verifier;
  final RemoteConfigStore store;
  final Duration timeout;

  Future<RemoteConfig?> fetch({
    required Uri endpoint,
    required String installationId,
    required Future<String?> Function(Uri endpoint) authorization,
    required void Function(Uri endpoint) invalidate,
  }) async {
    final cached = await _cached(installationId);
    final String? auth;
    try {
      auth = await authorization(endpoint);
    } catch (error) {
      _log('authorization failed: ${compactError(error)}');
      return cached;
    }
    if (auth == null || auth.isEmpty) return cached;
    final RemoteConfigHttpResponse response;
    try {
      response = await transport.fetch(
        endpoint: endpoint,
        authorization: auth,
        etag: (await store.readEnvelope())?.etag,
        timeout: timeout,
      );
    } catch (error) {
      _log('request failed: ${compactError(error)}');
      return cached;
    }
    switch (response.statusCode) {
      case HttpStatus.ok:
        return (await _accept(response, installationId)) ?? cached;
      case HttpStatus.notModified:
        return cached;
      case HttpStatus.unauthorized:
        invalidate(endpoint);
        return cached;
      default:
        return cached;
    }
  }

  Future<RemoteConfig?> _cached(String installationId) async {
    final stored = await store.readEnvelope();
    if (stored == null) return null;
    final result = await verifier.verify(
      kid: stored.kid,
      payload: stored.payload,
      sig: stored.sig,
      installationId: installationId,
    );
    return result.config;
  }

  Future<RemoteConfig?> _accept(
    RemoteConfigHttpResponse response,
    String installationId,
  ) async {
    final body = response.body;
    if (body == null || body.isEmpty) return null;
    final StoredRemoteConfigEnvelope? envelope;
    try {
      final decoded = json.decode(body);
      if (decoded is! Map) return null;
      final kid = decoded['kid'];
      final payload = decoded['payload'];
      final sig = decoded['sig'];
      if (kid is! String || payload is! String || sig is! String) {
        return null;
      }
      envelope = StoredRemoteConfigEnvelope(
        kid: kid,
        payload: payload,
        sig: sig,
        etag: response.etag,
      );
    } catch (error) {
      _log('response body is not a signed envelope: ${compactError(error)}');
      return null;
    }
    final result = await verifier.verify(
      kid: envelope.kid,
      payload: envelope.payload,
      sig: envelope.sig,
      installationId: installationId,
    );
    final config = result.config;
    if (config == null) {
      _log('remote config rejected: ${result.rejection}');
      return null;
    }
    await store.saveEnvelope(envelope);
    return config;
  }

  void _log(String message) {
    commonPrint.log('remoteConfig $message', logLevel: LogLevel.warning);
  }
}
