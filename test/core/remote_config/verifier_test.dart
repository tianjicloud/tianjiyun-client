import 'dart:convert';
import 'dart:io';

import 'package:fl_clash/core/remote_config/remote_config.dart';
import 'package:fl_clash/core/remote_config/remote_config_verifier.dart';
import 'package:flutter_test/flutter_test.dart';

const _installationId = '0123456789abcdef0123456789abcdef';
const _issuedAt = 1764547200;
const _expiresAt = 1765152000;

DateTime _inWindow() =>
    DateTime.fromMillisecondsSinceEpoch((_issuedAt + 60) * 1000, isUtc: true);

Map<String, Object?> _fixture() {
  final raw = File(
    'test/fixtures/remote_config/signed_v1.json',
  ).readAsStringSync();
  return Map<String, Object?>.from(json.decode(raw) as Map);
}

String _b64Url(List<int> bytes) => base64Url.encode(bytes).replaceAll('=', '');

void main() {
  group('RemoteConfigVerifier', () {
    test('accepts the signed sample with the built-in public key', () async {
      final fixture = _fixture();
      final verifier = RemoteConfigVerifier(clock: _inWindow);
      final result = await verifier.verify(
        kid: fixture['kid'] as String,
        payload: fixture['payload'] as String,
        sig: fixture['sig'] as String,
        installationId: _installationId,
        now: _inWindow(),
      );
      expect(result.rejection, isNull);
      final config = result.config!;
      expect(config.schema, 1);
      expect(config.profileUpdateHours, 3);
      expect(config.subscriptionHosts, contains('sub1.tianjiyun.org'));
      expect(config.minVersion, '0.9.0');
      expect(config.notices, hasLength(1));
      expect(config.features?['auto_switch_notice'], isTrue);
      expect(config.support?.email, 'business@tianjiyun.org');
      expect(config.renewUrl, 'https://app.tianjiyun.org/plans');
      expect(config.telemetry?.intervalMinutes, 30);
    });

    test('rejects a payload with one changed byte', () async {
      final fixture = _fixture();
      final bytes = base64Url.decode(
        base64.normalize(fixture['payload'] as String),
      );
      bytes[bytes.length - 1] ^= 0x01;
      final verifier = RemoteConfigVerifier(clock: _inWindow);
      final result = await verifier.verify(
        kid: 'v1',
        payload: _b64Url(bytes),
        sig: fixture['sig'] as String,
        installationId: _installationId,
        now: _inWindow(),
      );
      expect(result.rejection, RemoteConfigRejection.badSignature);
    });

    test('rejects an unknown key id', () async {
      final fixture = _fixture();
      final verifier = RemoteConfigVerifier(clock: _inWindow);
      final result = await verifier.verify(
        kid: 'v2',
        payload: fixture['payload'] as String,
        sig: fixture['sig'] as String,
        installationId: _installationId,
        now: _inWindow(),
      );
      expect(result.rejection, RemoteConfigRejection.unknownKid);
    });

    test('rejects an expired payload', () async {
      final fixture = _fixture();
      final verifier = RemoteConfigVerifier(clock: _inWindow);
      final result = await verifier.verify(
        kid: 'v1',
        payload: fixture['payload'] as String,
        sig: fixture['sig'] as String,
        installationId: _installationId,
        now: DateTime.fromMillisecondsSinceEpoch(
          _expiresAt * 1000,
          isUtc: true,
        ),
      );
      expect(result.rejection, RemoteConfigRejection.expired);
    });

    test('rejects a lifetime longer than seven days', () {
      final config = RemoteConfig(
        schema: 1,
        issuedAt: 1000,
        expiresAt: 1000 + const Duration(days: 7).inSeconds + 1,
      );
      expect(
        remoteConfigPolicyViolation(
          config,
          installationId: _installationId,
          now: DateTime.fromMillisecondsSinceEpoch(2000 * 1000, isUtc: true),
        ),
        RemoteConfigRejection.lifetimeTooLong,
      );
    });

    test('accepts exactly seven days', () {
      final config = RemoteConfig(
        schema: 1,
        issuedAt: 1000,
        expiresAt: 1000 + const Duration(days: 7).inSeconds,
      );
      expect(
        remoteConfigPolicyViolation(
          config,
          installationId: _installationId,
          now: DateTime.fromMillisecondsSinceEpoch(2000 * 1000, isUtc: true),
        ),
        isNull,
      );
    });

    test('rejects a mismatched installation id', () async {
      final fixture = _fixture();
      final verifier = RemoteConfigVerifier(clock: _inWindow);
      final result = await verifier.verify(
        kid: 'v1',
        payload: fixture['payload'] as String,
        sig: fixture['sig'] as String,
        installationId: 'ffffffffffffffffffffffffffffffff',
        now: _inWindow(),
      );
      expect(result.rejection, RemoteConfigRejection.installationMismatch);
    });

    test('rejects an unsupported schema', () {
      const config = RemoteConfig(schema: 2, issuedAt: 1000, expiresAt: 2000);
      expect(
        remoteConfigPolicyViolation(
          config,
          installationId: _installationId,
          now: DateTime.fromMillisecondsSinceEpoch(1500 * 1000, isUtc: true),
        ),
        RemoteConfigRejection.unsupportedSchema,
      );
    });
  });
}
