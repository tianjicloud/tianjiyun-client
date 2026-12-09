import 'dart:typed_data';

import 'package:fl_clash/core/device/device_binding.dart';
import 'package:fl_clash/core/device/mac_keychain_key_store.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

class _MemoryStore implements SoftwareKeyStore {
  Map<String, String>? value;
  Object? readError;
  Object? writeError;
  int writes = 0;

  @override
  Future<Map<String, String>?> read() async {
    if (readError != null) throw readError!;
    return value;
  }

  @override
  Future<void> write(Map<String, String> keyJson) async {
    if (writeError != null) throw writeError!;
    writes++;
    value = Map.of(keyJson)..remove('v');
  }

  @override
  Future<void> clear() async => value = null;
}

void main() {
  final challenge = Uint8List(32);

  test('a new binding goes into the keychain as os_keystore', () async {
    final keychain = _MemoryStore();
    final file = _MemoryStore();
    final provider = MacDeviceKeyProvider(keychain: keychain, file: file);

    final material = await provider.ensureKey(attestationChallenge: challenge);

    expect(material.protectionLevel, DeviceKeyProtectionLevel.osKeystore);
    expect(keychain.value, isNotNull);
    expect(file.value, isNull);
    expect(await provider.publicKeySpki(), material.spkiDer);
  });

  test('a key bound before this build moves from the file', () async {
    final keychain = _MemoryStore();
    final file = _MemoryStore();
    final old = await MacDeviceKeyProvider(
      keychain: _MemoryStore()..writeError = PlatformException(code: 'x'),
      file: file,
    ).ensureKey(attestationChallenge: challenge);
    expect(old.protectionLevel, DeviceKeyProtectionLevel.software);
    final legacy = Map.of(file.value!);

    final provider = MacDeviceKeyProvider(keychain: keychain, file: file);
    expect(await provider.publicKeySpki(), old.spkiDer);
    expect(keychain.value, legacy);
    expect(file.value, isNull);
  });

  test('a locked keychain never creates or replaces a key', () async {
    final keychain = _MemoryStore()
      ..readError = PlatformException(code: 'keychain_-25308');
    final file = _MemoryStore();
    final provider = MacDeviceKeyProvider(keychain: keychain, file: file);

    await expectLater(
      provider.signMessageSha256(Uint8List(8)),
      throwsA(isA<PlatformException>()),
    );
    await expectLater(
      provider.ensureKey(attestationChallenge: challenge),
      throwsA(isA<PlatformException>()),
    );
    expect(keychain.writes, 0);
    expect(file.value, isNull);
  });

  test('signing with nothing bound fails instead of creating a key', () async {
    final keychain = _MemoryStore();
    final file = _MemoryStore();
    final provider = MacDeviceKeyProvider(keychain: keychain, file: file);

    await expectLater(
      provider.signMessageSha256(Uint8List(8)),
      throwsA(isA<DeviceBindingException>()),
    );
    expect(keychain.value, isNull);
    expect(file.value, isNull);
  });

  test('a keychain that refuses the write falls back to the file', () async {
    final keychain = _MemoryStore()..writeError = PlatformException(code: 'x');
    final file = _MemoryStore();
    final provider = MacDeviceKeyProvider(keychain: keychain, file: file);

    final material = await provider.ensureKey(attestationChallenge: challenge);

    expect(material.protectionLevel, DeviceKeyProtectionLevel.software);
    expect(file.value, isNotNull);
    expect(await provider.signMessageSha256(Uint8List(8)), isNotEmpty);
  });
}
