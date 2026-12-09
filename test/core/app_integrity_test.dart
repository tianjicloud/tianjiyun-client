import 'dart:io';
import 'dart:typed_data';

import 'package:fl_clash/core/device/app_integrity.dart';
import 'package:fl_clash/core/device/device_binding.dart';
import 'package:flutter_test/flutter_test.dart';

class _FakeDeviceTransport implements DeviceBindingTransport {
  _FakeDeviceTransport(this.handler);

  final Future<DeviceHttpResponse> Function(Map<String, String> headers)
  handler;

  @override
  Future<DeviceHttpResponse> send({
    required String method,
    required Uri endpoint,
    required Map<String, String> headers,
    List<int>? body,
    required Duration timeout,
  }) => handler(headers);
}

class _MemorySoftwareKeyStore implements SoftwareKeyStore {
  Map<String, String>? _data;

  @override
  Future<void> clear() async => _data = null;

  @override
  Future<Map<String, String>?> read() async => _data;

  @override
  Future<void> write(Map<String, String> keyJson) async {
    _data = Map<String, String>.from(keyJson);
  }
}

class _ThrowingProbe implements AppIntegrityProbe {
  @override
  Future<AppIntegrityReport?> evaluate() async => throw StateError('probe');
}

class _ReportProbe implements AppIntegrityProbe {
  _ReportProbe(this.report);

  final AppIntegrityReport? report;

  @override
  Future<AppIntegrityReport?> evaluate() async => report;
}

void main() {
  group('AppIntegrityReport.toHeaderValue', () {
    test('trusted report', () {
      expect(
        AppIntegrityReport.trusted.toHeaderValue(),
        'v1;sig=ok;root=0;frida=0;debug=0',
      );
    });

    test('compromised flags', () {
      const report = AppIntegrityReport(
        signatureValid: false,
        rooted: true,
        instrumented: true,
        debuggable: true,
      );
      expect(report.toHeaderValue(), 'v1;sig=bad;root=1;frida=1;debug=1');
    });

    test('value stays within the 128-character cap', () {
      expect(
        AppIntegrityReport.trusted.toHeaderValue().length,
        lessThanOrEqualTo(appIntegrityMaxLength),
      );
    });
  });

  group('signedRequest integrity header', () {
    Future<Map<String, String>> captureHeaders({
      AppIntegrityProbe? probe,
    }) async {
      final keyProvider = SoftwareDeviceKeyProvider(
        store: _MemorySoftwareKeyStore(),
      );
      // Signing needs a bound key; only binding creates one.
      await keyProvider.ensureKey(attestationChallenge: Uint8List(32));
      late Map<String, String> captured;
      final client = DeviceBindingClient(
        integrityProbe: probe,
        clock: () =>
            DateTime.fromMillisecondsSinceEpoch(1765152000 * 1000, isUtc: true),
        nonceGenerator: () => Uint8List.fromList(List<int>.filled(16, 7)),
        transport: _FakeDeviceTransport((headers) async {
          captured = headers;
          return const DeviceHttpResponse(
            statusCode: HttpStatus.ok,
            body: '{}',
          );
        }),
      );
      await client.signedRequest(
        method: 'GET',
        path: deviceSelfPath,
        deviceId: 'dv_123',
        keyProvider: keyProvider,
        hostCandidates: const ['bslvn.divinations.top'],
      );
      return captured;
    }

    test('adds the header when a probe reports', () async {
      final headers = await captureHeaders(
        probe: _ReportProbe(AppIntegrityReport.trusted),
      );
      expect(headers[appIntegrityHeader], 'v1;sig=ok;root=0;frida=0;debug=0');
    });

    test('omits the header when no probe is configured', () async {
      final headers = await captureHeaders();
      expect(headers.containsKey(appIntegrityHeader), isFalse);
    });

    test('omits the header when the probe returns null', () async {
      final headers = await captureHeaders(probe: _ReportProbe(null));
      expect(headers.containsKey(appIntegrityHeader), isFalse);
    });

    test('omits the header when the probe throws', () async {
      final headers = await captureHeaders(probe: _ThrowingProbe());
      expect(headers.containsKey(appIntegrityHeader), isFalse);
      expect(headers['TJ-App-Sig']?.isNotEmpty, isTrue);
    });
  });

  test('TrustedAppIntegrityProbe reports a trusted report', () async {
    expect(
      await const TrustedAppIntegrityProbe().evaluate(),
      same(AppIntegrityReport.trusted),
    );
  });
}
