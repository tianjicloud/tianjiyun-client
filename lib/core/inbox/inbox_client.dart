import 'dart:convert';
import 'dart:io';

import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/core/inbox/inbox_message.dart';

const inboxPath = '/s/tianji-client/inbox';
const inboxReadPath = '/s/tianji-client/inbox/read';
const _maxInboxResponseBytes = 64 * 1024;

enum InboxFetchStatus { updated, notModified, disabled, failed }

class InboxFetchResult {
  const InboxFetchResult(this.status, this.messages);

  final InboxFetchStatus status;
  final List<InboxMessage> messages;
}

class InboxHttpResponse {
  const InboxHttpResponse({required this.statusCode, this.etag, this.body});

  final int statusCode;
  final String? etag;
  final String? body;
}

abstract interface class InboxTransport {
  Future<InboxHttpResponse> fetch({
    required Uri endpoint,
    required String authorization,
    String? etag,
    required Duration timeout,
  });

  Future<int> markRead({
    required Uri endpoint,
    required String authorization,
    required Map<String, Object?> body,
    required Duration timeout,
  });
}

class HttpInboxTransport implements InboxTransport {
  const HttpInboxTransport();

  @override
  Future<InboxHttpResponse> fetch({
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
      final ifNoneMatch = _formatIfNoneMatch(etag);
      if (ifNoneMatch != null) {
        request.headers.set(HttpHeaders.ifNoneMatchHeader, ifNoneMatch);
      }
      final response = await request.close().timeout(timeout);
      if (response.statusCode == HttpStatus.notModified) {
        await response.drain<void>().timeout(timeout);
        return InboxHttpResponse(statusCode: response.statusCode, etag: etag);
      }
      final bytes = await _readBytes(response, timeout);
      return InboxHttpResponse(
        statusCode: response.statusCode,
        etag: response.headers.value(HttpHeaders.etagHeader),
        body: utf8.decode(bytes, allowMalformed: true),
      );
    } finally {
      client.close(force: true);
    }
  }

  @override
  Future<int> markRead({
    required Uri endpoint,
    required String authorization,
    required Map<String, Object?> body,
    required Duration timeout,
  }) async {
    final client = HttpClient()..connectionTimeout = timeout;
    try {
      final request = await client.postUrl(endpoint).timeout(timeout);
      request.followRedirects = false;
      request.headers.contentType = ContentType.json;
      request.headers.set(HttpHeaders.acceptHeader, 'application/json');
      request.headers.set(HttpHeaders.authorizationHeader, authorization);
      request.headers.set(HttpHeaders.cacheControlHeader, 'no-store');
      final bytes = utf8.encode(json.encode(body));
      request.contentLength = bytes.length;
      request.add(bytes);
      final response = await request.close().timeout(timeout);
      await response.drain<void>().timeout(timeout);
      return response.statusCode;
    } finally {
      client.close(force: true);
    }
  }

  Future<List<int>> _readBytes(HttpClientResponse response, Duration timeout) {
    return response
        .fold<List<int>>(<int>[], (buffer, chunk) {
          buffer.addAll(chunk);
          if (buffer.length > _maxInboxResponseBytes) {
            throw const FormatException('inbox response is too large');
          }
          return buffer;
        })
        .timeout(timeout);
  }
}

String? _formatIfNoneMatch(String? etag) {
  final trimmed = etag?.trim() ?? '';
  if (trimmed.isEmpty) return null;
  if (trimmed == '*' ||
      (trimmed.startsWith('"') && trimmed.endsWith('"')) ||
      (trimmed.startsWith('W/"') && trimmed.endsWith('"'))) {
    return trimmed;
  }
  return '"$trimmed"';
}

abstract interface class InboxStore {
  Future<String?> readCache();

  Future<void> saveCache(String? value);

  Future<String?> readEtag();

  Future<void> saveEtag(String? value);
}

class PreferencesInboxStore implements InboxStore {
  const PreferencesInboxStore();

  @override
  Future<String?> readCache() async {
    try {
      return await preferences.getInboxCache();
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> saveCache(String? value) async {
    try {
      await preferences.saveInboxCache(value);
    } catch (_) {}
  }

  @override
  Future<String?> readEtag() async {
    try {
      return await preferences.getInboxEtag();
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> saveEtag(String? value) async {
    try {
      await preferences.saveInboxEtag(value);
    } catch (_) {}
  }
}

class InboxClient {
  InboxClient({
    required this.transport,
    required this.store,
    this.timeout = const Duration(seconds: 10),
  });

  final InboxTransport transport;
  final InboxStore store;
  final Duration timeout;

  Future<InboxFetchResult> fetch({
    required Uri endpoint,
    required Future<String?> Function() authorization,
    required void Function() invalidate,
  }) async {
    final cached = await _cached();
    final String? auth;
    try {
      auth = await authorization();
    } catch (_) {
      return InboxFetchResult(InboxFetchStatus.failed, cached);
    }
    if (auth == null || auth.isEmpty) {
      return InboxFetchResult(InboxFetchStatus.failed, cached);
    }
    final InboxHttpResponse response;
    try {
      response = await transport.fetch(
        endpoint: endpoint,
        authorization: auth,
        etag: await store.readEtag(),
        timeout: timeout,
      );
    } catch (_) {
      return InboxFetchResult(InboxFetchStatus.failed, cached);
    }
    switch (response.statusCode) {
      case HttpStatus.ok:
        final List<InboxMessage>? parsed;
        try {
          parsed = parseInboxMessages(
            json.decode(response.body ?? ''),
            now: DateTime.now(),
          );
        } catch (_) {
          return InboxFetchResult(InboxFetchStatus.failed, cached);
        }
        if (parsed == null) {
          return InboxFetchResult(InboxFetchStatus.failed, cached);
        }
        await store.saveCache(
          json.encode([for (final message in parsed) message.toJson()]),
        );
        await store.saveEtag(response.etag);
        return InboxFetchResult(InboxFetchStatus.updated, parsed);
      case HttpStatus.notModified:
        return InboxFetchResult(InboxFetchStatus.notModified, cached);
      case HttpStatus.notFound:
        await store.saveCache(null);
        await store.saveEtag(null);
        return const InboxFetchResult(InboxFetchStatus.disabled, []);
      case HttpStatus.unauthorized:
        invalidate();
        return InboxFetchResult(InboxFetchStatus.failed, cached);
      default:
        return InboxFetchResult(InboxFetchStatus.failed, cached);
    }
  }

  Future<bool> markRead({
    required Uri endpoint,
    required Future<String?> Function() authorization,
    List<String>? ids,
    bool all = false,
  }) async {
    final String? auth;
    try {
      auth = await authorization();
    } catch (_) {
      return false;
    }
    if (auth == null || auth.isEmpty) return false;
    try {
      final status = await transport.markRead(
        endpoint: endpoint,
        authorization: auth,
        body: all ? const {'all': true} : {'ids': ids ?? const <String>[]},
        timeout: timeout,
      );
      return status == HttpStatus.ok;
    } catch (_) {
      return false;
    }
  }

  Future<List<InboxMessage>> _cached() async {
    return parseCachedInboxMessages(
          await store.readCache(),
          now: DateTime.now(),
        ) ??
        const [];
  }
}
