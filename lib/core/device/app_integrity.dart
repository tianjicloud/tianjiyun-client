import 'package:flutter/services.dart';

const appIntegrityHeader = 'TJ-App-Integrity';
const appIntegrityMaxLength = 128;

class AppIntegrityReport {
  const AppIntegrityReport({
    required this.signatureValid,
    required this.rooted,
    required this.instrumented,
    required this.debuggable,
  });

  final bool signatureValid;
  final bool rooted;
  final bool instrumented;
  final bool debuggable;

  static const trusted = AppIntegrityReport(
    signatureValid: true,
    rooted: false,
    instrumented: false,
    debuggable: false,
  );

  String toHeaderValue() {
    final value =
        'v1;sig=${signatureValid ? 'ok' : 'bad'}'
        ';root=${rooted ? 1 : 0}'
        ';frida=${instrumented ? 1 : 0}'
        ';debug=${debuggable ? 1 : 0}';
    return value.length > appIntegrityMaxLength
        ? value.substring(0, appIntegrityMaxLength)
        : value;
  }
}

abstract interface class AppIntegrityProbe {
  Future<AppIntegrityReport?> evaluate();
}

class TrustedAppIntegrityProbe implements AppIntegrityProbe {
  const TrustedAppIntegrityProbe();

  @override
  Future<AppIntegrityReport?> evaluate() async => AppIntegrityReport.trusted;
}

class PlatformAppIntegrityProbe implements AppIntegrityProbe {
  const PlatformAppIntegrityProbe({MethodChannel? channel})
    : _channel = channel ?? _defaultChannel;

  static const _defaultChannel = MethodChannel('com.tianji/app_integrity');

  final MethodChannel _channel;

  @override
  Future<AppIntegrityReport?> evaluate() async {
    final Map<Object?, Object?>? result = await _channel
        .invokeMapMethod<Object?, Object?>('evaluate');
    if (result == null) return null;
    return AppIntegrityReport(
      signatureValid: result['sig'] == true,
      rooted: result['root'] == true,
      instrumented: result['frida'] == true,
      debuggable: result['debug'] == true,
    );
  }
}
