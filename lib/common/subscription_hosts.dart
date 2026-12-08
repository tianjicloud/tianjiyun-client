import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:fl_clash/common/request.dart';
import 'package:fl_clash/core/traffic/auth.dart';
import 'package:fl_clash/common/print.dart';
import 'package:fl_clash/enum/enum.dart';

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
  for (final entry in tianjiSubscriptionEntries) {
    if (entry.origin.host == normalized) return true;
  }
  final remote = remoteSubscriptionHosts?.call();
  if (remote == null || remote.isEmpty) return false;
  for (final entry in remote) {
    if (_hostOf(entry) == normalized) return true;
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
      : [for (final entry in tianjiDomainEntries) entry.originString];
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

class SubscriptionAllEntriesFailed implements Exception {
  const SubscriptionAllEntriesFailed(this.failures);

  /// Each tried origin mapped to the failure type only, for example
  /// `timeout`, `tls` or `5xx`, so the caller can report without leaking
  /// response bodies.
  final Map<String, String> failures;

  @override
  String toString() =>
      'SubscriptionAllEntriesFailed(${failures.length} origins)';
}

String subscriptionFailureReason(Object error) {
  if (error is DioException) {
    return switch (error.type) {
      DioExceptionType.connectionTimeout ||
      DioExceptionType.sendTimeout ||
      DioExceptionType.receiveTimeout ||
      DioExceptionType.transformTimeout => 'timeout',
      DioExceptionType.badCertificate => 'tls',
      DioExceptionType.connectionError => 'connect',
      DioExceptionType.badResponse => switch (error.response?.statusCode) {
        final status? when status >= 500 && status < 600 => '5xx',
        _ => 'http',
      },
      DioExceptionType.cancel => 'cancelled',
      DioExceptionType.unknown => _transportReason(error.error),
    };
  }
  return _transportReason(error);
}

String _transportReason(Object? error) => switch (error) {
  TimeoutException() => 'timeout',
  HandshakeException() || TlsException() => 'tls',
  SocketException() => 'connect',
  _ => 'unknown',
};

String _originKey(Uri uri) => '${uri.scheme}://${uri.host}:${uri.port}';

/// The current URL first, then the last origin that worked, then every domain
/// entry in list order. IP-node entries are deliberately left out; they are
/// only ever used by the last-resort switch.
List<Uri> subscriptionFetchCandidates(Uri url, {String? preferredOrigin}) {
  final seen = <String>{_originKey(url)};
  final candidates = <Uri>[url];
  void add(Uri origin) {
    final target = url.replace(
      scheme: 'https',
      host: origin.host,
      port: origin.hasPort && origin.port != 443 ? origin.port : 443,
    );
    if (seen.add(_originKey(target))) {
      candidates.add(target);
    }
  }

  final preferred = preferredOrigin?.trim() ?? '';
  if (preferred.isNotEmpty) {
    final parsed = Uri.tryParse(preferred);
    if (parsed != null && parsed.host.isNotEmpty) {
      add(parsed);
    }
  }
  final remote = remoteSubscriptionHosts?.call();
  if (remote != null && remote.isNotEmpty) {
    for (final raw in remote) {
      final parsed = Uri.tryParse(raw.contains('://') ? raw : 'https://$raw');
      if (parsed != null && parsed.host.isNotEmpty) {
        add(parsed);
      }
    }
  } else {
    for (final entry in tianjiDomainEntries) {
      add(entry.origin);
    }
  }
  return candidates;
}

Future<({Response<Uint8List> response, bool switched, Uri origin})>
fetchSubscription({
  required Request request,
  required Uri url,
  String? etag,
  String? userAgent,
  String? preferredOrigin,
  bool singleOrigin = false,
}) {
  final candidates = singleOrigin
      ? <Uri>[url]
      : subscriptionFetchCandidates(url, preferredOrigin: preferredOrigin);
  final completer =
      Completer<({Response<Uint8List> response, bool switched, Uri origin})>();
  final failures = <String, String>{};
  final tokens = <CancelToken>[];
  var next = 0;
  var active = 0;
  var stopped = false;
  Timer? timer;

  void finishError(Object error) {
    if (completer.isCompleted) return;
    stopped = true;
    timer?.cancel();
    for (final token in tokens) {
      if (!token.isCancelled) token.cancel();
    }
    completer.completeError(error);
  }

  void failIfExhausted() {
    if (stopped || completer.isCompleted) return;
    if (next >= candidates.length && active == 0) {
      finishError(SubscriptionAllEntriesFailed(Map.unmodifiable(failures)));
    }
  }

  void startCandidate() {
    if (stopped || completer.isCompleted || next >= candidates.length) return;
    final index = next++;
    final uri = candidates[index];
    final token = CancelToken();
    tokens.add(token);
    active++;
    unawaited(() async {
      try {
        final response = await request.getFileResponseForUrl(
          uri.toString(),
          userAgent: userAgent,
          headers: etag == null || etag.isEmpty
              ? null
              : {HttpHeaders.ifNoneMatchHeader: etag},
          allowNotModified: true,
          cancelToken: token,
        );
        if (stopped || completer.isCompleted) return;
        stopped = true;
        timer?.cancel();
        for (final other in tokens) {
          if (!identical(other, token) && !other.isCancelled) {
            other.cancel();
          }
        }
        completer.complete((
          response: response,
          switched: index > 0,
          origin: uri,
        ));
      } catch (error) {
        active--;
        if (stopped || completer.isCompleted) return;
        if (!shouldFailoverSubscriptionHost(error)) {
          finishError(error);
          return;
        }
        failures[_originKey(uri)] = subscriptionFailureReason(error);
        commonPrint.log(
          '[SUB] entry failed ${_originKey(uri)}: '
          '${subscriptionFailureReason(error)}',
          logLevel: LogLevel.warning,
        );
        failIfExhausted();
      }
    }());
  }

  startCandidate();
  timer = Timer.periodic(const Duration(milliseconds: 1500), (_) {
    if (stopped || completer.isCompleted) {
      timer?.cancel();
      return;
    }
    if (next >= candidates.length) {
      if (active == 0) failIfExhausted();
      timer?.cancel();
      return;
    }
    if (active < 3) startCandidate();
  });

  return completer.future;
}
