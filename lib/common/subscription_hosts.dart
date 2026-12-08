import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:fl_clash/common/request.dart';
import 'package:fl_clash/core/traffic/auth.dart';

typedef RemoteSubscriptionHosts = List<String> Function();

/// Server-provided subscription hosts. When it returns a non-empty list it
/// replaces the built-in Tianji Cloud hosts.
RemoteSubscriptionHosts? remoteSubscriptionHosts;

/// Applies the remote configuration's host list, or clears it when the server
/// sent none. The list is copied so later edits cannot change it underneath
/// an in-flight failover.
void applyRemoteSubscriptionHosts(List<String>? hosts) {
  final cleaned = [
    for (final host in hosts ?? const <String>[])
      if (host.trim().isNotEmpty) host.trim(),
  ];
  remoteSubscriptionHosts = cleaned.isEmpty
      ? null
      : () => List<String>.unmodifiable(cleaned);
  additionalTianjiHostMatcher = cleaned.isEmpty
      ? null
      : (host) => isTianjiSubscriptionHost(host);
}

final _hostSwitches = <String, bool>{};

void recordSubscriptionHostSwitch(String profileId, bool switched) {
  _hostSwitches[profileId] = switched;
}

bool subscriptionHostSwitched(String profileId) =>
    _hostSwitches[profileId] ?? false;

bool isTianjiSubscriptionHost(String host) {
  final normalized = _hostOf(host);
  if (normalized == null) return false;
  if (tianjiTrafficHosts.contains(normalized)) return true;
  if (_isIpSubscriptionHost(normalized)) return true;
  final remote = remoteSubscriptionHosts?.call();
  if (remote == null || remote.isEmpty) return false;
  for (final entry in remote) {
    if (_hostOf(entry) == normalized) return true;
  }
  return false;
}

bool _isIpSubscriptionHost(String host) {
  for (final origin in tianjiIpSubscriptionOrigins) {
    if (_hostOf(origin) == host) return true;
  }
  return false;
}

bool isTianjiSubscriptionUrl(String url) {
  final trimmed = url.trim();
  if (trimmed.isEmpty) return false;
  return TianjiTrafficProfile.resolve(profileId: 'check', url: trimmed) != null;
}

/// The primary host first, then every backup host in order without repeats.
List<String> subscriptionHostCandidates(Uri url) {
  final primary = url.host.toLowerCase();
  final remote = remoteSubscriptionHosts?.call();
  final source = remote != null && remote.isNotEmpty
      ? remote
      : tianjiTrafficHosts;
  final hosts = <String>[primary];
  for (final entry in source) {
    final host = _hostOf(entry);
    if (host != null && !hosts.contains(host)) {
      hosts.add(host);
    }
  }
  return hosts;
}

String? _hostOf(String value) {
  final trimmed = value.trim().toLowerCase();
  if (trimmed.isEmpty) return null;
  final uri = Uri.tryParse(
    trimmed.contains('://') ? trimmed : 'https://$trimmed',
  );
  final host = uri?.host;
  return host == null || host.isEmpty ? null : host;
}

/// A valid server interval is a whole number of hours in 1–48, inclusive.
int? parseProfileUpdateInterval(String? value) {
  final hours = int.tryParse(value?.trim() ?? '');
  if (hours == null || hours < 1 || hours > 48) return null;
  return hours;
}

/// Subscription response header first, then the remote configuration, then
/// the local setting.
Duration resolveSubscriptionUpdateInterval({
  required Duration local,
  int? headerHours,
  int? remoteHours,
}) {
  if (headerHours != null && headerHours >= 1 && headerHours <= 48) {
    return Duration(hours: headerHours);
  }
  if (remoteHours != null && remoteHours >= 1 && remoteHours <= 48) {
    return Duration(hours: remoteHours);
  }
  return local;
}

bool shouldFailoverSubscriptionHost(Object error) {
  if (error is! DioException) return false;
  switch (error.type) {
    case DioExceptionType.connectionTimeout:
    case DioExceptionType.sendTimeout:
    case DioExceptionType.receiveTimeout:
    case DioExceptionType.connectionError:
    case DioExceptionType.badCertificate:
      return true;
    case DioExceptionType.badResponse:
      final status = error.response?.statusCode;
      return status != null && status >= 500 && status < 600;
    case DioExceptionType.cancel:
    case DioExceptionType.transformTimeout:
      return false;
    case DioExceptionType.unknown:
      return _isTransportFailure(error.error) || _isTransportFailure(error);
  }
}

bool _isTransportFailure(Object? error) =>
    error is TimeoutException ||
    error is SocketException ||
    error is HandshakeException ||
    error is TlsException;

Future<({Response<Uint8List> response, bool switched})> fetchSubscription({
  required Request request,
  required Uri url,
  String? etag,
  String? userAgent,
}) async {
  final hosts = subscriptionHostCandidates(url);
  for (var index = 0; index < hosts.length; index++) {
    // Backup hosts all serve on 443; never carry a non-default port (such as
    // the IP entry's 2053) over to them.
    final uri = index == 0 ? url : url.replace(host: hosts[index], port: 443);
    try {
      final response = await request.getFileResponseForUrl(
        uri.toString(),
        userAgent: userAgent,
        headers: etag == null || etag.isEmpty
            ? null
            : {HttpHeaders.ifNoneMatchHeader: etag},
        allowNotModified: true,
      );
      return (response: response, switched: index > 0);
    } catch (error) {
      if (index == hosts.length - 1 || !shouldFailoverSubscriptionHost(error)) {
        rethrow;
      }
    }
  }
  throw StateError('subscription host list is empty');
}
