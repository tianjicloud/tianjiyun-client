import 'dart:async';
import 'dart:io';

enum ConnectFailure {
  timeout('timeout'),
  dns('dns'),
  tls('tls'),
  http4xx('http_4xx'),
  http5xx('http_5xx'),
  invalidConfig('invalid_config'),
  coreStartFailed('core_start_failed'),
  vpnPermissionDenied('vpn_permission_denied'),
  other('other');

  const ConnectFailure(this.wire);

  final String wire;

  static ConnectFailure fromWire(String? value) {
    return values.firstWhere(
      (failure) => failure.wire == value,
      orElse: () => ConnectFailure.other,
    );
  }
}

enum ExitCheckResult {
  verified('verified'),
  mismatch('mismatch'),
  failed('failed');

  const ExitCheckResult(this.wire);

  final String wire;
}

abstract interface class HealthTelemetrySink {
  void connectAttempt();

  void connectSuccess();

  void connectFailure(ConnectFailure reason);

  void delaySample(String name, int delayMs);

  void delayFailure(String name, {required bool timedOut});

  void selectedSeconds(String name, int seconds);

  void autoSwitch({
    required String group,
    required String from,
    required String to,
    required int at,
  });

  void subscriptionAttempt();

  void subscriptionSuccess();

  void subscriptionNotModified();

  void subscriptionHostFallback();

  void subscriptionFailure(ConnectFailure reason);

  void exitCheck(ExitCheckResult result);

  void crashReport({required String error, String? stack});
}

class _NoopHealthTelemetry implements HealthTelemetrySink {
  const _NoopHealthTelemetry();

  @override
  void connectAttempt() {}

  @override
  void connectSuccess() {}

  @override
  void connectFailure(ConnectFailure reason) {}

  @override
  void delaySample(String name, int delayMs) {}

  @override
  void delayFailure(String name, {required bool timedOut}) {}

  @override
  void selectedSeconds(String name, int seconds) {}

  @override
  void autoSwitch({
    required String group,
    required String from,
    required String to,
    required int at,
  }) {}

  @override
  void subscriptionAttempt() {}

  @override
  void subscriptionSuccess() {}

  @override
  void subscriptionNotModified() {}

  @override
  void subscriptionHostFallback() {}

  @override
  void subscriptionFailure(ConnectFailure reason) {}

  @override
  void exitCheck(ExitCheckResult result) {}

  @override
  void crashReport({required String error, String? stack}) {}
}

HealthTelemetrySink healthTelemetry = const _NoopHealthTelemetry();

void clearHealthTelemetry() {
  healthTelemetry = const _NoopHealthTelemetry();
}

ConnectFailure classifyConnectFailure(Object? error) {
  if (error is TimeoutException) return ConnectFailure.timeout;
  final message = error.toString().toLowerCase();
  if (error is HandshakeException ||
      error is TlsException ||
      message.contains('handshake') ||
      message.contains('certificate')) {
    return ConnectFailure.tls;
  }
  if (error is SocketException || message.contains('socketexception')) {
    if (message.contains('lookup') ||
        message.contains('name') ||
        message.contains('dns')) {
      return ConnectFailure.dns;
    }
    return ConnectFailure.other;
  }
  if (message.contains('invalid config') ||
      message.contains('config_rejected') ||
      message.contains('invalid profile') ||
      message.contains('validate')) {
    return ConnectFailure.invalidConfig;
  }
  if (message.contains('permission') || message.contains('vpn_permission')) {
    return ConnectFailure.vpnPermissionDenied;
  }
  final status = RegExp(r'\b(\d{3})\b').firstMatch(message);
  if (status != null) {
    final code = int.parse(status.group(1)!);
    if (code >= 500 && code < 600) return ConnectFailure.http5xx;
    if (code >= 400 && code < 500) return ConnectFailure.http4xx;
  }
  if (message.contains('core_start') ||
      message.contains('core start') ||
      message.contains('start core') ||
      message.contains('startcore')) {
    return ConnectFailure.coreStartFailed;
  }
  return ConnectFailure.other;
}

ConnectFailure classifySubscriptionFailure(Object? error) {
  final failure = classifyConnectFailure(error);
  if (failure == ConnectFailure.coreStartFailed ||
      failure == ConnectFailure.vpnPermissionDenied) {
    return ConnectFailure.other;
  }
  return failure;
}
