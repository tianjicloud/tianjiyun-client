import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart' as crypto_hash;
import 'package:fl_clash/core/device/device_binding.dart';
import 'package:fl_clash/core/device/software_key_store.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pointycastle/export.dart';

const _privateDHex =
    'c9afa9d845ba75166b5c215767b1d6934e50c3db36e89b127b8a622b120f6721';
const _spkiDerHex =
    '3059301306072a8648ce3d020106082a8648ce3d03010703420004'
    '60fed4ba255a9d31c961eb74c6356d68c049b8923b61fa6ce669622e60f29fb6'
    '7903fe1008b8bc99a41ae9e95628bc64f2f1b20c2d7e9f5177a3c294d4462299';
const _spkiB64Url =
    'MFkwEwYHKoZIzj0CAQYIKoZIzj0DAQcDQgAEYP7UuiVanTHJYet0xjVtaMBJuJI7'
    'Yfps5mliLmDyn7Z5A_4QCLi8maQa6elWKLxk8vGyDC1-n1F3o8KU1EYimQ';
const _signingInputSha256Hex =
    'a526e1e4544cc26ac14db254a53bbe95b4c886369be95f86ce323b3b062c4d69';
const _goSignatureDerB64Url =
    'MEUCIQCFRQH9NoxDiyVYFjWSPKrqCYFDFmeHjJ2KTserKTgArwIgA9t29wM9q3NR'
    '_ta8NEj2riWIhuNGQq4LJxYZabrJVfA';
const _attestationChallengeHex =
    '21e480527fda3a6dcd8c5ed1ec2c83637504cc2e71d46f02ba57e0ab4f21c4e5';

const _deviceKeyChannel = MethodChannel('com.follow.clash/device_key');

String _hex(List<int> bytes) =>
    bytes.map((byte) => byte.toRadixString(16).padLeft(2, '0')).join();

List<int> _decodeBase64Url(String value) =>
    base64Url.decode(base64Url.normalize(value));

ECSignature _decodeDerSignature(List<int> der) {
  var offset = 0;

  int readByte() {
    if (offset >= der.length) {
      throw const FormatException('truncated DER signature');
    }
    return der[offset++];
  }

  int readLength() {
    final first = readByte();
    if (first & 0x80 == 0) return first;
    final count = first & 0x7f;
    var length = 0;
    for (var i = 0; i < count; i++) {
      length = (length << 8) | readByte();
    }
    return length;
  }

  BigInt readInteger() {
    if (readByte() != 0x02) {
      throw const FormatException('expected DER INTEGER');
    }
    final length = readLength();
    if (offset + length > der.length) {
      throw const FormatException('truncated DER INTEGER');
    }
    final bytes = der.sublist(offset, offset + length);
    offset += length;
    var value = BigInt.zero;
    for (final byte in bytes) {
      value = (value << 8) | BigInt.from(byte);
    }
    return value;
  }

  if (readByte() != 0x30) {
    throw const FormatException('expected DER SEQUENCE');
  }
  readLength();
  final r = readInteger();
  final s = readInteger();
  if (offset != der.length) {
    throw const FormatException('trailing bytes in DER signature');
  }
  return ECSignature(r, s);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('fixed P-256 vectors match the server contract', () {
    final d = BigInt.parse(_privateDHex, radix: 16);
    final key = P256SoftwareKey.fromPrivate(d);
    final spki = key.spkiDer;
    expect(_hex(spki), _spkiDerHex);
    expect(base64UrlNoPad(spki), _spkiB64Url);

    final signingInput = buildBindSigningInput(
      normalizedCode: 'ABCDEFGH',
      platform: 'windows',
      spkiBase64Url: _spkiB64Url,
    );
    expect(signingInput, 'TJ-BIND-1\nABCDEFGH\nwindows\n$_spkiB64Url');

    final message = Uint8List.fromList(utf8.encode(signingInput));
    expect(
      _hex(crypto_hash.sha256.convert(message).bytes),
      _signingInputSha256Hex,
    );

    final domain = ECDomainParameters('secp256r1');
    final publicKey = ECPublicKey(domain.G * d, domain);
    final verifier = ECDSASigner(SHA256Digest(), HMac(SHA256Digest(), 64))
      ..init(false, PublicKeyParameter<ECPublicKey>(publicKey));

    final goSignature = _decodeDerSignature(
      _decodeBase64Url(_goSignatureDerB64Url),
    );
    expect(verifier.verifySignature(message, goSignature), isTrue);

    final ourSignature = key.signSha256Der(message);
    expect(
      verifier.verifySignature(message, _decodeDerSignature(ourSignature)),
      isTrue,
    );
    expect(key.signSha256Der(message), ourSignature);
    // ignore: avoid_print
    print('software_bind_signature_der_b64url=${base64UrlNoPad(ourSignature)}');

    expect(
      _hex(bindingAttestationChallenge('ABCDEFGH')),
      _attestationChallengeHex,
    );
  });

  test('signDigestDer signs a pre-hashed digest without hashing again', () {
    final d = BigInt.parse(_privateDHex, radix: 16);
    final key = P256SoftwareKey.fromPrivate(d);
    final message = Uint8List.fromList(utf8.encode('tls transcript'));
    final digest = Uint8List.fromList(
      crypto_hash.sha256.convert(message).bytes,
    );

    expect(key.signDigestDer(digest), key.signSha256Der(message));

    final domain = ECDomainParameters('secp256r1');
    final publicKey = ECPublicKey(domain.G * d, domain);
    final verifier = ECDSASigner(null, HMac(SHA256Digest(), 64))
      ..init(false, PublicKeyParameter<ECPublicKey>(publicKey));
    expect(
      verifier.verifySignature(
        digest,
        _decodeDerSignature(key.signDigestDer(digest)),
      ),
      isTrue,
    );

    final other = Uint8List.fromList(
      crypto_hash.sha256.convert([1, 2, 3]).bytes,
    );
    expect(key.signDigestDer(other), isNot(key.signDigestDer(digest)));
  });

  test('file store round-trips and enforces permissions', () async {
    final tempDir = await Directory.current.createTemp('oc_device_key_test_');
    addTearDown(() => tempDir.delete(recursive: true));
    final store = FileSoftwareKeyStore(rootDirectory: () async => tempDir.path);

    expect(await store.read(), isNull);
    final keyJson = {
      'd': base64Encode(List<int>.filled(32, 1)),
      'x': base64Encode(List<int>.filled(32, 2)),
      'y': base64Encode(List<int>.filled(32, 3)),
    };
    await store.write(keyJson);
    expect(await store.read(), keyJson);

    final file = File(
      '${tempDir.path}${Platform.pathSeparator}device_key'
      '${Platform.pathSeparator}device_key.json',
    );
    final content = json.decode(await file.readAsString()) as Map;
    expect(content['v'], 1);
    if (!Platform.isWindows) {
      expect((await file.stat()).mode & 0x1ff, 0x180);
      expect((await file.parent.stat()).mode & 0x1ff, 0x1c0);
    }

    await store.clear();
    expect(await store.read(), isNull);
  });

  test('corrupt key file errors instead of generating a new key', () async {
    final tempDir = await Directory.current.createTemp('oc_device_key_test_');
    addTearDown(() => tempDir.delete(recursive: true));
    final directory = Directory(
      '${tempDir.path}${Platform.pathSeparator}device_key',
    )..createSync(recursive: true);
    final file = File(
      '${directory.path}${Platform.pathSeparator}device_key.json',
    );
    await file.writeAsString('{not json');

    final store = FileSoftwareKeyStore(rootDirectory: () async => tempDir.path);
    await expectLater(store.read(), throwsA(isA<FormatException>()));
    await expectLater(
      SoftwareDeviceKeyProvider(
        store: store,
      ).ensureKey(attestationChallenge: Uint8List(32)),
      throwsA(isA<FormatException>()),
    );
    expect(await file.readAsString(), '{not json');
  });

  test('signing and reading the public key never create a key', () async {
    final tempDir = await Directory.current.createTemp('oc_no_create_');
    addTearDown(() => tempDir.delete(recursive: true));
    final store = FileSoftwareKeyStore(rootDirectory: () async => tempDir.path);
    final provider = SoftwareDeviceKeyProvider(store: store);

    await expectLater(
      provider.signMessageSha256(Uint8List(8)),
      throwsA(isA<DeviceBindingException>()),
    );
    await expectLater(
      provider.publicKeySpki(),
      throwsA(isA<DeviceBindingException>()),
    );
    expect(await store.read(), isNull);

    final material = await provider.ensureKey(
      attestationChallenge: Uint8List(32),
    );
    expect(await provider.publicKeySpki(), material.spkiDer);
    expect(await provider.signMessageSha256(Uint8List(8)), isNotEmpty);
  });

  test('exportPrivateScalar returns the stored 32-byte scalar', () async {
    final tempDir = await Directory.current.createTemp('oc_export_scalar_');
    addTearDown(() => tempDir.delete(recursive: true));
    final store = FileSoftwareKeyStore(rootDirectory: () async => tempDir.path);
    final provider = SoftwareDeviceKeyProvider(store: store);

    expect(await provider.exportPrivateScalar(), isNull);

    await provider.ensureKey(attestationChallenge: Uint8List(32));
    final scalar = await provider.exportPrivateScalar();
    expect(scalar, isNotNull);
    expect(scalar!.length, 32);
    expect(scalar, base64Decode((await store.read())!['d']!));
  });

  test('android provider maps the reported protection level', () async {
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    addTearDown(
      () => messenger.setMockMethodCallHandler(_deviceKeyChannel, null),
    );

    const levels = {
      'strongbox': DeviceKeyProtectionLevel.strongBox,
      'tee': DeviceKeyProtectionLevel.tee,
      'software': DeviceKeyProtectionLevel.software,
    };
    for (final entry in levels.entries) {
      messenger.setMockMethodCallHandler(_deviceKeyChannel, (call) async {
        expect(call.method, 'generateAttestedKey');
        return {
          'spki': Uint8List.fromList(List<int>.filled(91, 7)),
          'chain': <Uint8List>[],
          'strongBox': entry.key == 'strongbox',
          'level': entry.key,
        };
      });
      final material = await AndroidKeystoreDeviceKeyProvider().ensureKey(
        attestationChallenge: Uint8List(32),
      );
      expect(material.protectionLevel, entry.value);
    }
  });
}
