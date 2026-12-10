import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:fl_clash/core/device/device_binding.dart';
import 'package:fl_clash/core/device/sealed_cache_key.dart';
import 'package:fl_clash/core/device/sealed_profile.dart';
import 'package:fl_clash/models/models.dart';
import 'package:flutter_test/flutter_test.dart';

String _hex(List<int> bytes) =>
    bytes.map((byte) => byte.toRadixString(16).padLeft(2, '0')).join();

class _FixedDeviceKey implements DeviceKeyProvider {
  _FixedDeviceKey(this.signature);

  final Uint8List signature;

  @override
  Future<void> deleteKey() async {}

  @override
  Future<DeviceKeyMaterial> ensureKey({
    required Uint8List attestationChallenge,
  }) async => throw UnimplementedError();

  @override
  Future<bool> hasKey() async => true;

  @override
  Future<Uint8List> signMessageSha256(Uint8List message) async => signature;
}

class _FakeSealedCore implements SealedCore {
  _FakeSealedCore({required this.pub, required this.opened});

  final String pub;
  final SealedOpenResult opened;
  final List<Uint8List> cacheKeys = [];
  final List<SealedOpenParams> opens = [];
  int beginCalls = 0;
  int _sessions = 0;

  @override
  Future<void> setCacheKey(Uint8List key) async => cacheKeys.add(key);

  @override
  Future<SealedBeginResult> begin() async {
    beginCalls++;
    _sessions++;
    return SealedBeginResult(session: 'session-$_sessions', pub: pub);
  }

  @override
  Future<SealedOpenResult> open(SealedOpenParams params) async {
    opens.add(params);
    return opened;
  }
}

class _FakeTransport implements DeviceBindingTransport {
  _FakeTransport(this.handler);

  final Future<DeviceHttpResponse> Function(
    String method,
    Uri endpoint,
    Map<String, String> headers,
    List<int>? body,
  )
  handler;

  final List<Uri> endpoints = [];
  final List<Map<String, String>> headers = [];

  @override
  Future<DeviceHttpResponse> send({
    required String method,
    required Uri endpoint,
    required Map<String, String> headers,
    List<int>? body,
    required Duration timeout,
  }) {
    endpoints.add(endpoint);
    this.headers.add(Map<String, String>.from(headers));
    return handler(method, endpoint, headers, body);
  }
}

Map<String, dynamic> _loadVector() =>
    json.decode(File('core/testdata/sealed_vector.json').readAsStringSync())
        as Map<String, dynamic>;

void main() {
  group('probeSealedProfile', () {
    SealedProfileMetadata metadata(String entitlement) => SealedProfileMetadata(
      entitlement: entitlement,
      subscriptionUserinfo: '',
      refreshAfterSeconds: 3600,
      issuedAt: 0,
    );

    test('only an assured account moves to a sealed profile', () async {
      final assured = await probeSealedProfile(
        profileSealed: false,
        fetch: () async => metadata('assured'),
      );
      final ordinary = await probeSealedProfile(
        profileSealed: false,
        fetch: () async => metadata('ordinary'),
      );
      expect(assured, isNotNull);
      expect(ordinary, isNull);
    });

    test('a failed or stuck probe leaves the ordinary update alone', () async {
      expect(
        await probeSealedProfile(
          profileSealed: false,
          fetch: () async => throw StateError('down'),
        ),
        isNull,
      );
      expect(
        await probeSealedProfile(
          profileSealed: false,
          fetch: () => Completer<SealedProfileMetadata>().future,
          timeout: const Duration(milliseconds: 10),
        ),
        isNull,
      );
    });

    test('a sealed profile stays sealed and reports its failures', () async {
      expect(
        await probeSealedProfile(
          profileSealed: true,
          fetch: () async => metadata('ordinary'),
        ),
        isNotNull,
      );
      await expectLater(
        probeSealedProfile(
          profileSealed: true,
          fetch: () async => throw StateError('down'),
        ),
        throwsStateError,
      );
    });
  });

  TestWidgetsFlutterBinding.ensureInitialized();

  test('sealed signing input matches the Core vector byte-for-byte', () {
    final vector = _loadVector();
    final input = buildSealedRequestSigningInput(
      host: vector['host'] as String,
      path: sealedProfilePath,
      deviceId: vector['device_id'] as String,
      tsSeconds: vector['ts'] as int,
      nonceBase64Url: vector['nonce_b64'] as String,
      pubBase64Url: vector['client_x25519_public_b64'] as String,
    );
    expect(_hex(utf8.encode(input)), vector['sign_input_hex']);
  });

  test('the request carries each signed header exactly once', () async {
    final vector = _loadVector();
    final core = _FakeSealedCore(
      pub: vector['client_x25519_public_b64'] as String,
      opened: const SealedOpenResult(
        entitlement: 'assured',
        subscriptionUserinfo: 'total=1',
        refreshAfterSeconds: 3600,
        issuedAt: 1800000000,
      ),
    );
    final transport = _FakeTransport(
      (method, endpoint, headers, body) async => DeviceHttpResponse(
        statusCode: HttpStatus.ok,
        body: '',
        bodyBytes: _envelope,
      ),
    );
    final service = SealedProfileService(
      core: core,
      transport: transport,
      keyProvider: _FixedDeviceKey(Uint8List.fromList([9, 9, 9])),
      cacheKeyProvider: MemorySealedCacheKeyProvider(),
      clock: () => DateTime.fromMillisecondsSinceEpoch(
        (vector['ts'] as int) * 1000,
        isUtc: true,
      ),
      nonceGenerator: () => Uint8List.fromList(List<int>.filled(16, 4)),
      hostCandidates: const ['sub.example.com'],
    );

    final metadata = await service.fetch(
      profileId: '42',
      deviceId: vector['device_id'] as String,
    );

    expect(metadata.refreshAfterSeconds, 3600);
    final headers = transport.headers.single;
    expect(headers.length, 6);
    expect(headers.keys.toSet(), {
      'TJ-App-Ver',
      'TJ-App-Device',
      'TJ-App-Ts',
      'TJ-App-Nonce',
      'TJ-App-Pub',
      'TJ-App-Sig',
    });
    expect(headers['TJ-App-Ver'], '1');
    expect(headers['TJ-App-Device'], vector['device_id']);
    expect(headers['TJ-App-Ts'], '${vector['ts']}');
    expect(headers['TJ-App-Pub'], vector['client_x25519_public_b64']);
    expect(headers['TJ-App-Nonce'], base64UrlNoPad(List<int>.filled(16, 4)));
    expect(headers['TJ-App-Sig'], base64UrlNoPad([9, 9, 9]));
    expect(transport.endpoints.single.path, sealedProfilePath);

    expect(core.cacheKeys.single.length, sealedCacheKeyLength);
    expect(core.opens.single.profileId, '42');
    expect(core.opens.single.host, 'sub.example.com');
    expect(core.opens.single.ts, vector['ts']);
    expect(core.opens.single.envelope, base64UrlNoPad(_envelope));
  });

  test('409 replay starts a new session and nonce and retries once', () async {
    var requests = 0;
    final nonces = <String>[];
    final core = _FakeSealedCore(
      pub: 'pub',
      opened: const SealedOpenResult(
        entitlement: 'ordinary',
        subscriptionUserinfo: '',
        refreshAfterSeconds: 0,
        issuedAt: 0,
      ),
    );
    final transport = _FakeTransport((method, endpoint, headers, body) async {
      requests++;
      nonces.add(headers['TJ-App-Nonce']!);
      if (requests == 1) {
        return const DeviceHttpResponse(
          statusCode: HttpStatus.conflict,
          body: '{"code":"replay"}',
        );
      }
      return DeviceHttpResponse(
        statusCode: HttpStatus.ok,
        body: '',
        bodyBytes: _envelope,
      );
    });
    var tick = 0;
    final service = SealedProfileService(
      core: core,
      transport: transport,
      keyProvider: _FixedDeviceKey(Uint8List(8)),
      cacheKeyProvider: MemorySealedCacheKeyProvider(),
      nonceGenerator: () => Uint8List.fromList(List<int>.filled(16, ++tick)),
      hostCandidates: const ['sub.example.com'],
    );

    await service.fetch(profileId: '7', deviceId: 'dv_1');

    expect(requests, 2);
    expect(core.beginCalls, 2);
    expect(nonces.length, 2);
    expect(nonces[0], isNot(nonces[1]));
    expect(core.opens, hasLength(1));
  });

  test(
    '403 is an authentication failure, not a public-subscription fallback',
    () async {
      final core = _FakeSealedCore(
        pub: 'pub',
        opened: const SealedOpenResult(
          entitlement: 'assured',
          subscriptionUserinfo: '',
          refreshAfterSeconds: 0,
          issuedAt: 0,
        ),
      );
      final transport = _FakeTransport(
        (method, endpoint, headers, body) async => const DeviceHttpResponse(
          statusCode: HttpStatus.forbidden,
          body: '{"code":"device_revoked"}',
        ),
      );
      final service = SealedProfileService(
        core: core,
        transport: transport,
        keyProvider: _FixedDeviceKey(Uint8List(8)),
        cacheKeyProvider: MemorySealedCacheKeyProvider(),
        hostCandidates: const ['sub.example.com'],
      );

      await expectLater(
        service.fetch(profileId: '7', deviceId: 'dv_1'),
        throwsA(
          isA<SealedProfileException>().having(
            (error) => error.kind,
            'kind',
            SealedProfileErrorKind.auth,
          ),
        ),
      );
      expect(transport.endpoints, hasLength(1));
      expect(transport.endpoints.single.path, sealedProfilePath);
      expect(core.opens, isEmpty);
    },
  );

  test(
    'clock skew is reported apart from a real authentication failure',
    () async {
      final service = SealedProfileService(
        core: _FakeSealedCore(pub: 'pub', opened: _emptyOpen),
        transport: _FakeTransport(
          (method, endpoint, headers, body) async => const DeviceHttpResponse(
            statusCode: HttpStatus.unauthorized,
            body: '{"code":"clock_skew"}',
          ),
        ),
        keyProvider: _FixedDeviceKey(Uint8List(8)),
        cacheKeyProvider: MemorySealedCacheKeyProvider(),
        hostCandidates: const ['sub.example.com'],
      );

      await expectLater(
        service.fetch(profileId: '7', deviceId: 'dv_1'),
        throwsA(
          isA<SealedProfileException>().having(
            (error) => error.kind,
            'kind',
            SealedProfileErrorKind.clockSkew,
          ),
        ),
      );
    },
  );

  test('a transport failure moves on to the next host', () async {
    final tried = <String>[];
    final service = SealedProfileService(
      core: _FakeSealedCore(pub: 'pub', opened: _emptyOpen),
      transport: _FakeTransport((method, endpoint, headers, body) async {
        tried.add(endpoint.host);
        if (endpoint.host == 'first.example.com') {
          throw const SocketException('unreachable');
        }
        return DeviceHttpResponse(
          statusCode: HttpStatus.ok,
          body: '',
          bodyBytes: _envelope,
        );
      }),
      keyProvider: _FixedDeviceKey(Uint8List(8)),
      cacheKeyProvider: MemorySealedCacheKeyProvider(),
      hostCandidates: const ['first.example.com', 'second.example.com'],
    );

    await service.fetch(profileId: '7', deviceId: 'dv_1');
    expect(tried, ['first.example.com', 'second.example.com']);
  });

  group('connected without a working config', () {
    Future<List<String>> tried({required bool proxied}) async {
      final tried = <String>[];
      final service = SealedProfileService(
        core: _FakeSealedCore(pub: 'pub', opened: _emptyOpen),
        transport: _FakeTransport((method, endpoint, headers, body) async {
          tried.add('proxy ${endpoint.host}');
          throw const SocketException('Connection refused');
        }),
        directTransport: _FakeTransport((
          method,
          endpoint,
          headers,
          body,
        ) async {
          tried.add('direct ${endpoint.host}');
          return DeviceHttpResponse(
            statusCode: HttpStatus.ok,
            body: '',
            bodyBytes: _envelope,
          );
        }),
        proxied: () => proxied,
        keyProvider: _FixedDeviceKey(Uint8List(8)),
        cacheKeyProvider: MemorySealedCacheKeyProvider(),
        hostCandidates: const ['first.example.com', 'second.example.com'],
      );
      try {
        await service.fetch(profileId: '7', deviceId: 'dv_1');
      } on SealedProfileException catch (error) {
        tried.add(error.kind.name);
      }
      return tried;
    }

    test('the fetch goes around the app own proxy port', () async {
      expect(await tried(proxied: true), [
        'proxy first.example.com',
        'direct first.example.com',
      ]);
    });

    test('a disconnected app is direct already and asks once', () async {
      expect(await tried(proxied: false), [
        'proxy first.example.com',
        'proxy second.example.com',
        'network',
      ]);
    });
  });

  group('the cache key after a restart', () {
    test('is the same while the device key is', () async {
      final key = _ExportableKey(Uint8List.fromList(List.filled(32, 7)));
      final first = await DerivedSealedCacheKeyProvider(key).obtainKey();
      expect(first.length, sealedCacheKeyLength);
      expect(first, isNot(equals(key.scalar)));
      expect(await DerivedSealedCacheKeyProvider(key).obtainKey(), first);

      final rebound = _ExportableKey(Uint8List.fromList(List.filled(32, 8)));
      expect(
        await DerivedSealedCacheKeyProvider(rebound).obtainKey(),
        isNot(equals(first)),
      );
    });

    test('a refused keychain keeps one key for the whole process', () async {
      final key = _ExportableKey(Uint8List(32))..refuse = true;
      final provider = DerivedSealedCacheKeyProvider(key);
      final first = await provider.obtainKey();
      key.refuse = false;
      expect(await provider.obtainKey(), first);
    });

    test('Windows reads it back from the protected file', () async {
      final directory = await Directory.systemTemp.createTemp('sealed_key_');
      addTearDown(() => directory.delete(recursive: true));
      SealedCacheKeyProvider provider(int user) =>
          ProtectedFileSealedCacheKeyProvider(
            protector: _XorProtector(user),
            rootDirectory: () async => directory.path,
          );

      final first = await provider(1).obtainKey();
      expect(first.length, sealedCacheKeyLength);
      final file = directory.listSync(recursive: true).whereType<File>().single;
      expect(_hex(file.readAsBytesSync()), isNot(contains(_hex(first))));
      expect(await provider(1).obtainKey(), first);

      // Another user cannot open it and gets a working key of its own.
      final other = await provider(2).obtainKey();
      expect(other, isNot(equals(first)));
      expect(await provider(2).obtainKey(), other);
    });

    test('DPAPI opens what it protected', () {
      const protector = DpapiProtector();
      final data = Uint8List.fromList(List.generate(32, (i) => i));
      final sealed = protector.protect(data);
      expect(_hex(sealed), isNot(contains(_hex(data))));
      expect(protector.unprotect(sealed), data);
      sealed[sealed.length - 1] ^= 1;
      expect(protector.unprotect(sealed), isNull);
    }, skip: Platform.isWindows ? false : 'needs Windows');
  });
}

class _ExportableKey implements ExportableDeviceKey {
  _ExportableKey(this.scalar);

  final Uint8List scalar;
  bool refuse = false;

  @override
  Future<Uint8List?> exportPrivateScalar() async =>
      refuse ? throw StateError('denied') : scalar;
}

class _XorProtector implements UserDataProtector {
  const _XorProtector(this.user);

  final int user;

  @override
  Uint8List protect(Uint8List data) =>
      Uint8List.fromList([user, ...data.map((byte) => byte ^ 0x5a)]);

  @override
  Uint8List? unprotect(Uint8List data) => data.first != user
      ? null
      : Uint8List.fromList([...data.skip(1).map((byte) => byte ^ 0x5a)]);
}

const _emptyOpen = SealedOpenResult(
  entitlement: 'assured',
  subscriptionUserinfo: '',
  refreshAfterSeconds: 0,
  issuedAt: 0,
);

final _envelope = Uint8List.fromList([1, 2, 3, 4]);
