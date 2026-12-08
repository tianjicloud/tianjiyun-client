import 'dart:io';
import 'dart:typed_data';

import 'package:fl_clash/core/device/device_binding.dart';
import 'package:fl_clash/core/device/secret_service_key_store.dart';
import 'package:fl_clash/core/device/software_key_store.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

void main() {
  test(
    'LinuxDeviceKeyProvider falls back to software when no keyring',
    () async {
      final dir = await Directory.systemTemp.createTemp('tj-ss-fallback');
      addTearDown(() => dir.delete(recursive: true));
      final provider = LinuxDeviceKeyProvider(
        secretStore: const SecretServiceKeyStore(
          executable: '/nonexistent/secret-tool-xyz',
        ),
        fallbackStore: FileSoftwareKeyStore(
          rootDirectory: () async => dir.path,
        ),
      );

      final material = await provider.ensureKey(
        attestationChallenge: Uint8List(32),
      );
      expect(material.protectionLevel, DeviceKeyProtectionLevel.software);
      expect(
        await File(p.join(dir.path, 'device_key', 'device_key.json')).exists(),
        isTrue,
      );
    },
  );

  test('clear tolerates a missing secret-tool binary', () async {
    const store = SecretServiceKeyStore(
      executable: '/nonexistent/secret-tool-xyz',
    );
    await expectLater(store.clear(), completes);
  });

  group('Secret Service backed (live keyring)', () {
    late SecretServiceKeyStore store;
    late String component;

    setUp(() {
      component = 'device-key-test-${DateTime.now().microsecondsSinceEpoch}';
      store = SecretServiceKeyStore(component: component);
      addTearDown(store.clear);
    });

    test('round-trips the key and reports os_keystore', () async {
      if (!await store.isAvailable()) {
        markTestSkipped('no Secret Service keyring in this environment');
        return;
      }

      final provider = LinuxDeviceKeyProvider(secretStore: store);
      final material = await provider.ensureKey(
        attestationChallenge: Uint8List(32),
      );
      expect(material.protectionLevel, DeviceKeyProtectionLevel.osKeystore);

      final message = Uint8List.fromList(List<int>.filled(48, 9));
      final first = await provider.signMessageSha256(message);

      // A second provider over the same keyring loads the persisted key, so
      // its public key (and thus a verifiable signature) matches the first.
      final reopened = LinuxDeviceKeyProvider(
        secretStore: SecretServiceKeyStore(component: component),
      );
      final reopenedMaterial = await reopened.ensureKey(
        attestationChallenge: Uint8List(32),
      );
      expect(reopenedMaterial.spkiDer, material.spkiDer);
      expect(await reopened.signMessageSha256(message), isNotEmpty);
      expect(first, isNotEmpty);

      await provider.deleteKey();
      expect(await store.read(), isNull);
    });
  });
}
