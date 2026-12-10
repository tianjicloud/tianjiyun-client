import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:fl_clash/core/device/device_binding.dart';
import 'package:fl_clash/core/device/device_info.dart';
import 'package:flutter_test/flutter_test.dart';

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

class _FakeDeviceTransport implements DeviceBindingTransport {
  _FakeDeviceTransport(this.handler);

  final Future<DeviceHttpResponse> Function(
    String method,
    Uri endpoint,
    Map<String, String> headers,
    List<int>? body,
  )
  handler;

  @override
  Future<DeviceHttpResponse> send({
    required String method,
    required Uri endpoint,
    required Map<String, String> headers,
    List<int>? body,
    required Duration timeout,
  }) => handler(method, endpoint, headers, body);
}

class _LevelKeyProvider implements DeviceKeyProvider {
  _LevelKeyProvider(this.level);

  final DeviceKeyProtectionLevel level;

  @override
  Future<void> deleteKey() async {}

  @override
  Future<DeviceKeyMaterial> ensureKey({
    required Uint8List attestationChallenge,
  }) async => DeviceKeyMaterial(
    spkiDer: Uint8List.fromList(List<int>.filled(91, 7)),
    attestationChainDer: const [],
    protectionLevel: level,
  );

  @override
  Future<bool> hasKey() async => true;

  @override
  Future<Uint8List> signMessageSha256(Uint8List message) async =>
      Uint8List.fromList(List<int>.filled(64, 1));
}

class _ReplaceableKeyProvider
    implements DeviceKeyProvider, ReplaceableDeviceKey {
  int ensureCalls = 0;
  int prepareCalls = 0;

  @override
  Future<void> prepareReplacement() async => prepareCalls++;

  @override
  Future<DeviceKeyMaterial> ensureKey({
    required Uint8List attestationChallenge,
  }) async {
    ensureCalls++;
    return DeviceKeyMaterial(
      spkiDer: Uint8List.fromList(List<int>.filled(91, ensureCalls)),
      attestationChainDer: const [],
      protectionLevel: DeviceKeyProtectionLevel.osKeystore,
    );
  }

  @override
  Future<bool> hasKey() async => true;

  @override
  Future<Uint8List> signMessageSha256(Uint8List message) async =>
      Uint8List.fromList(List<int>.filled(64, 1));

  @override
  Future<void> deleteKey() async {}
}

void main() {
  test('fixed signing input vectors match contract byte-for-byte', () {
    expect(normalizeBindingCode('abcd-efgh'), 'ABCDEFGH');
    expect(normalizeBindingCode('ABCD-EFGI'), isNull);
    expect(parseBindingCodeInput('tianji://bind?code=ab cd-efgh'), 'ABCDEFGH');

    final bindInput = buildBindSigningInput(
      normalizedCode: 'ABCDEFGH',
      platform: 'android',
      spkiBase64Url: 'SPKI_B64URL',
    );
    expect(bindInput, 'TJ-BIND-1\nABCDEFGH\nandroid\nSPKI_B64URL');

    final devInput = buildDeviceRequestSigningInput(
      method: 'DELETE',
      host: 'BSLVN.DIVINATIONS.TOP',
      path: '/s/tianji-client/devices/self',
      deviceId: 'dv_abc',
      tsSeconds: 1765152000,
      nonceBase64Url: 'NONCE16',
    );
    expect(
      devInput,
      'TJ-DEV-1\nDELETE\nbslvn.divinations.top\n/s/tianji-client/devices/self\ndv_abc\n1765152000\nNONCE16',
    );

    final challenge = bindingAttestationChallenge('ABCDEFGH');
    expect(challenge.length, 32);
  });

  test(
    'bind covers 200, 404, 409, 429, 401 and software protection level',
    () async {
      final store = _MemorySoftwareKeyStore();
      final keyProvider = SoftwareDeviceKeyProvider(store: store);
      final mat = await keyProvider.ensureKey(
        attestationChallenge: Uint8List(32),
      );
      expect(mat.protectionLevel, DeviceKeyProtectionLevel.software);
      expect(mat.spkiDer.length, 91);

      Map<String, dynamic>? sentBody;
      var status = HttpStatus.ok;
      String responseBody = json.encode({
        'device_id': 'dv_test_1',
        'subscription_url': 'https://bslvn.divinations.top/s/subToken12345',
        'limit': 6,
        'used': 2,
      });

      final client = DeviceBindingClient(
        transport: _FakeDeviceTransport((
          method,
          endpoint,
          headers,
          body,
        ) async {
          expect(method, 'POST');
          expect(endpoint.path, deviceBindPath);
          sentBody = json.decode(utf8.decode(body!)) as Map<String, dynamic>;
          return DeviceHttpResponse(statusCode: status, body: responseBody);
        }),
      );

      final ok = await client.bind(
        rawCode: 'abcd-efgh',
        platform: 'linux',
        deviceName: 'My Laptop',
        appVersion: '0.9.90',
        keyProvider: keyProvider,
        hostCandidates: const ['bslvn.divinations.top'],
      );
      expect(ok.deviceId, 'dv_test_1');
      expect(
        ok.subscriptionUrl,
        'https://bslvn.divinations.top/s/subToken12345',
      );
      expect(sentBody?['v'], 1);
      expect(sentBody?['code'], 'ABCDEFGH');
      expect(sentBody?['spki'], base64UrlNoPad(mat.spkiDer));
      expect((sentBody?['sig'] as String).isNotEmpty, isTrue);

      status = HttpStatus.notFound;
      responseBody = json.encode({'status': 'fail', 'code': 'code_invalid'});
      await expectLater(
        client.bind(
          rawCode: 'abcd-efgh',
          platform: 'linux',
          deviceName: 'My Laptop',
          appVersion: '0.9.90',
          keyProvider: keyProvider,
          hostCandidates: const ['bslvn.divinations.top'],
        ),
        throwsA(
          isA<DeviceBindingException>().having(
            (e) => e.kind,
            'kind',
            DeviceBindingErrorKind.codeInvalid,
          ),
        ),
      );

      status = HttpStatus.conflict;
      responseBody = json.encode({
        'status': 'fail',
        'code': 'device_limit',
        'used': 6,
        'limit': 6,
      });
      await expectLater(
        client.bind(
          rawCode: 'abcd-efgh',
          platform: 'linux',
          deviceName: 'My Laptop',
          appVersion: '0.9.90',
          keyProvider: keyProvider,
          hostCandidates: const ['bslvn.divinations.top'],
        ),
        throwsA(
          isA<DeviceBindingException>()
              .having((e) => e.kind, 'kind', DeviceBindingErrorKind.deviceLimit)
              .having((e) => e.used, 'used', 6)
              .having((e) => e.limit, 'limit', 6),
        ),
      );

      status = HttpStatus.tooManyRequests;
      responseBody = json.encode({'status': 'fail', 'code': 'rate_limited'});
      await expectLater(
        client.bind(
          rawCode: 'abcd-efgh',
          platform: 'linux',
          deviceName: 'My Laptop',
          appVersion: '0.9.90',
          keyProvider: keyProvider,
          hostCandidates: const ['bslvn.divinations.top'],
        ),
        throwsA(
          isA<DeviceBindingException>().having(
            (e) => e.kind,
            'kind',
            DeviceBindingErrorKind.rateLimited,
          ),
        ),
      );

      status = HttpStatus.unauthorized;
      responseBody = json.encode({
        'status': 'fail',
        'code': 'invalid_signature',
      });
      await expectLater(
        client.bind(
          rawCode: 'abcd-efgh',
          platform: 'linux',
          deviceName: 'My Laptop',
          appVersion: '0.9.90',
          keyProvider: keyProvider,
          hostCandidates: const ['bslvn.divinations.top'],
        ),
        throwsA(
          isA<DeviceBindingException>().having(
            (e) => e.kind,
            'kind',
            DeviceBindingErrorKind.invalidSignature,
          ),
        ),
      );
    },
  );

  test(
    'reportDeviceInfo PUTs the versioned body and treats 429 as failure',
    () async {
      String? method;
      Uri? endpoint;
      Map<String, dynamic>? sentBody;
      var status = HttpStatus.ok;
      final client = DeviceBindingClient(
        transport: _FakeDeviceTransport((m, e, headers, body) async {
          method = m;
          endpoint = e;
          sentBody = json.decode(utf8.decode(body!)) as Map<String, dynamic>;
          return DeviceHttpResponse(
            statusCode: status,
            body: status == HttpStatus.ok
                ? json.encode({'ok': true})
                : json.encode({'status': 'fail'}),
          );
        }),
      );
      final keyProvider = _LevelKeyProvider(DeviceKeyProtectionLevel.tee);

      final reported = await client.reportDeviceInfo(
        deviceId: 'dv_123',
        keyProvider: keyProvider,
        deviceInfo: const DeviceInfo(model: '23127PN0CC', os: 'android'),
        hostCandidates: const ['bslvn.divinations.top'],
      );
      expect(reported, isTrue);
      expect(method, 'PUT');
      expect(endpoint?.path, deviceSelfInfoPath);
      expect(sentBody?['v'], 1);
      expect(sentBody?['device_info'], {
        'model': '23127PN0CC',
        'os': 'android',
      });

      status = HttpStatus.tooManyRequests;
      final rateLimited = await client.reportDeviceInfo(
        deviceId: 'dv_123',
        keyProvider: keyProvider,
        deviceInfo: const DeviceInfo(model: '23127PN0CC', os: 'android'),
        hostCandidates: const ['bslvn.divinations.top'],
      );
      expect(rateLimited, isFalse);
    },
  );

  test(
    'bind sends device_info only when at least one field is present',
    () async {
      Map<String, dynamic>? sentBody;
      final client = DeviceBindingClient(
        transport: _FakeDeviceTransport((
          method,
          endpoint,
          headers,
          body,
        ) async {
          sentBody = json.decode(utf8.decode(body!)) as Map<String, dynamic>;
          return DeviceHttpResponse(
            statusCode: HttpStatus.ok,
            body: json.encode({
              'device_id': 'dv_test_1',
              'subscription_url':
                  'https://bslvn.divinations.top/s/subToken12345',
              'limit': 6,
              'used': 2,
            }),
          );
        }),
      );

      Future<void> bindWith(DeviceInfo? deviceInfo) async {
        await client.bind(
          rawCode: 'abcd-efgh',
          platform: 'android',
          deviceName: 'Phone',
          appVersion: '0.9.90',
          keyProvider: _LevelKeyProvider(DeviceKeyProtectionLevel.tee),
          hostCandidates: const ['bslvn.divinations.top'],
          deviceInfo: deviceInfo,
        );
      }

      await bindWith(
        const DeviceInfo(
          manufacturer: 'Xiaomi',
          model: '23127PN0CC',
          os: 'android',
          osVersion: '15 (SDK 35)',
        ),
      );
      expect(sentBody?['device_info'], {
        'manufacturer': 'Xiaomi',
        'model': '23127PN0CC',
        'os': 'android',
        'os_version': '15 (SDK 35)',
      });

      await bindWith(null);
      expect(sentBody?.containsKey('device_info'), isFalse);

      await bindWith(const DeviceInfo());
      expect(sentBody?.containsKey('device_info'), isFalse);
    },
  );

  test(
    'unbindSelf sends TJ-App headers, handles 200 and 401 device_revoked',
    () async {
      final store = _MemorySoftwareKeyStore();
      final keyProvider = SoftwareDeviceKeyProvider(store: store);
      // Signing needs a bound key; only binding creates one.
      await keyProvider.ensureKey(attestationChallenge: Uint8List(32));
      Map<String, String>? capturedHeaders;
      var status = HttpStatus.ok;
      var body = json.encode({'revoked': true});

      final client = DeviceBindingClient(
        clock: () =>
            DateTime.fromMillisecondsSinceEpoch(1765152000 * 1000, isUtc: true),
        nonceGenerator: () => Uint8List.fromList(List<int>.filled(16, 7)),
        transport: _FakeDeviceTransport((
          method,
          endpoint,
          headers,
          reqBody,
        ) async {
          expect(method, 'DELETE');
          expect(endpoint.path, deviceSelfPath);
          capturedHeaders = headers;
          return DeviceHttpResponse(statusCode: status, body: body);
        }),
      );

      final revoked = await client.unbindSelf(
        deviceId: 'dv_123',
        keyProvider: keyProvider,
        hostCandidates: const ['bslvn.divinations.top'],
      );
      expect(revoked, isTrue);
      expect(capturedHeaders?['TJ-App-Ver'], '1');
      expect(capturedHeaders?['TJ-App-Device'], 'dv_123');
      expect(capturedHeaders?['TJ-App-Ts'], '1765152000');
      expect((capturedHeaders?['TJ-App-Nonce'] ?? '').isNotEmpty, isTrue);
      expect((capturedHeaders?['TJ-App-Sig'] ?? '').isNotEmpty, isTrue);

      status = HttpStatus.unauthorized;
      body = json.encode({'status': 'fail', 'code': 'device_revoked'});
      final alreadyRevoked = await client.unbindSelf(
        deviceId: 'dv_123',
        keyProvider: keyProvider,
        hostCandidates: const ['bslvn.divinations.top'],
      );
      expect(alreadyRevoked, isTrue);

      await keyProvider.deleteKey();
      expect(await store.read(), isNull);
    },
  );

  test(
    'bind reports key_protection from the platform and key material',
    () async {
      Map<String, dynamic>? sentBody;
      final client = DeviceBindingClient(
        transport: _FakeDeviceTransport((
          method,
          endpoint,
          headers,
          body,
        ) async {
          sentBody = json.decode(utf8.decode(body!)) as Map<String, dynamic>;
          return DeviceHttpResponse(
            statusCode: HttpStatus.ok,
            body: json.encode({
              'device_id': 'dv_test_1',
              'subscription_url':
                  'https://bslvn.divinations.top/s/subToken12345',
              'limit': 6,
              'used': 2,
            }),
          );
        }),
      );

      Future<void> bindWith(
        String platform,
        DeviceKeyProtectionLevel level,
      ) async {
        await client.bind(
          rawCode: 'abcd-efgh',
          platform: platform,
          deviceName: 'Device',
          appVersion: '0.9.90',
          keyProvider: _LevelKeyProvider(level),
          hostCandidates: const ['bslvn.divinations.top'],
        );
      }

      await bindWith('android', DeviceKeyProtectionLevel.strongBox);
      expect(sentBody?['key_protection'], 'strongbox');
      await bindWith('android', DeviceKeyProtectionLevel.tee);
      expect(sentBody?['key_protection'], 'tee');
      await bindWith('android', DeviceKeyProtectionLevel.hardware);
      expect(sentBody?['key_protection'], 'tee');
      await bindWith('android', DeviceKeyProtectionLevel.software);
      expect(sentBody?['key_protection'], 'software_file');
      await bindWith('linux', DeviceKeyProtectionLevel.software);
      expect(sentBody?['key_protection'], 'software_file');
      await bindWith('linux', DeviceKeyProtectionLevel.osKeystore);
      expect(sentBody?['key_protection'], 'os_keystore');
      await bindWith('macos', DeviceKeyProtectionLevel.software);
      expect(sentBody?['key_protection'], 'software_file');
    },
  );

  test(
    'a key_in_use 409 replaces a replaceable key and retries once',
    () async {
      final provider = _ReplaceableKeyProvider();
      var calls = 0;
      final client = DeviceBindingClient(
        transport: _FakeDeviceTransport((
          method,
          endpoint,
          headers,
          body,
        ) async {
          calls++;
          if (calls == 1) {
            return DeviceHttpResponse(
              statusCode: HttpStatus.conflict,
              body: json.encode({'status': 'fail', 'code': 'key_in_use'}),
            );
          }
          return DeviceHttpResponse(
            statusCode: HttpStatus.ok,
            body: json.encode({
              'device_id': 'dv_new',
              'subscription_url': 'https://bslvn.divinations.top/s/subToken',
              'limit': 6,
              'used': 2,
            }),
          );
        }),
      );

      final result = await client.bind(
        rawCode: 'abcd-efgh',
        platform: 'windows',
        deviceName: 'PC',
        appVersion: '0.9.90',
        keyProvider: provider,
        hostCandidates: const ['bslvn.divinations.top'],
      );
      expect(result.deviceId, 'dv_new');
      expect(calls, 2);
      expect(provider.prepareCalls, 1);
      expect(provider.ensureCalls, 2);
    },
  );

  test('a key_in_use 409 is not reported as the device limit', () async {
    final client = DeviceBindingClient(
      transport: _FakeDeviceTransport(
        (method, endpoint, headers, body) async => DeviceHttpResponse(
          statusCode: HttpStatus.conflict,
          body: json.encode({'status': 'fail', 'code': 'key_in_use'}),
        ),
      ),
    );

    await expectLater(
      client.bind(
        rawCode: 'abcd-efgh',
        platform: 'linux',
        deviceName: 'Laptop',
        appVersion: '0.9.90',
        keyProvider: _LevelKeyProvider(DeviceKeyProtectionLevel.software),
        hostCandidates: const ['bslvn.divinations.top'],
      ),
      throwsA(
        isA<DeviceBindingException>()
            .having((e) => e.kind, 'kind', DeviceBindingErrorKind.keyInUse)
            .having((e) => e.statusCode, 'statusCode', HttpStatus.conflict),
      ),
    );
  });
}
