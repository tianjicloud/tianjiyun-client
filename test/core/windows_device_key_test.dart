import 'dart:io';
import 'dart:typed_data';

import 'package:crypto/crypto.dart' as crypto_hash;
import 'package:fl_clash/core/device/device_binding.dart';
import 'package:fl_clash/core/device/windows_key_store.dart';
import 'package:flutter_test/flutter_test.dart';

const _sid = 'S-1-5-21-1111-2222-3333-1001';
const _alias = 'TianjiCloud-device-$_sid';

class _MemoryReplaceFlag implements DeviceKeyReplaceFlag {
  bool marked = false;

  @override
  Future<bool> isSet() async => marked;

  @override
  Future<void> set() async => marked = true;

  @override
  Future<void> clear() async => marked = false;
}

class _MemorySoftwareKeyStore implements SoftwareKeyStore {
  Map<String, String>? data;
  final List<String> calls = [];

  @override
  Future<Map<String, String>?> read() async {
    calls.add('read');
    return data;
  }

  @override
  Future<void> write(Map<String, String> keyJson) async {
    calls.add('write');
    data = Map<String, String>.from(keyJson);
  }

  @override
  Future<void> clear() async {
    calls.add('clear');
    data = null;
  }
}

class _FakeKsStore implements WindowsKsStore {
  final Map<String, Uint8List> keys = {};
  final List<String> calls = [];
  Uint8List? lastDigest;
  WindowsKsProvider provider = WindowsKsProvider.ksp;
  Uint8List signResult = Uint8List.fromList([
    0x80,
    ...List<int>.filled(31, 0),
    0x01,
    ...List<int>.filled(31, 0),
  ]);

  @override
  Future<bool> contains(String alias) async {
    calls.add('contains');
    return keys.containsKey(alias);
  }

  @override
  Future<WindowsKsProvider?> providerOf(String alias) async {
    calls.add('providerOf');
    return keys.containsKey(alias) ? provider : null;
  }

  @override
  Future<Uint8List> publicKeySpki(String alias) async {
    calls.add('publicKeySpki');
    final key = keys[alias];
    if (key == null) throw StateError('missing key $alias');
    return key;
  }

  @override
  Future<Uint8List> signDigest(String alias, Uint8List digest) async {
    calls.add('signDigest');
    lastDigest = digest;
    return Uint8List.fromList(signResult);
  }
}

class _FakeProvisioner implements WindowsDeviceKeyProvisioner {
  _FakeProvisioner({required this.store, required this.spki, this.error});

  final _FakeKsStore store;
  final Uint8List spki;
  final Object? error;
  final List<({String sid, bool replace})> calls = [];

  @override
  Future<void> provision(String sid, {bool replace = false}) async {
    calls.add((sid: sid, replace: replace));
    final failure = error;
    if (failure != null) throw failure;
    store.keys['TianjiCloud-device-$sid'] = spki;
  }
}

WindowsDeviceKeyProvider _provider({
  required _MemorySoftwareKeyStore file,
  required _FakeKsStore store,
  required _FakeProvisioner provisioner,
  DeviceKeyReplaceFlag? replaceFlag,
}) => WindowsDeviceKeyProvider(
  fileStore: file,
  ksStore: store,
  provisioner: provisioner,
  sidResolver: () => _sid,
  replaceFlag: replaceFlag ?? _MemoryReplaceFlag(),
);

void main() {
  final spki = encodeP256SpkiDer(
    List<int>.filled(32, 1),
    List<int>.filled(32, 2),
  );

  test(
    'a bound legacy file key keeps signing until a new binding replaces it',
    () async {
      final file = _MemorySoftwareKeyStore();
      final fileProvider = SoftwareDeviceKeyProvider(store: file);
      final material = await fileProvider.ensureKey(
        attestationChallenge: Uint8List(32),
      );
      final store = _FakeKsStore();
      final provisioner = _FakeProvisioner(store: store, spki: spki);
      final provider = _provider(
        file: file,
        store: store,
        provisioner: provisioner,
      );

      expect(await provider.platformKeyAlias(), isNull);
      expect(await provider.publicKeySpki(), material.spkiDer);
      final message = Uint8List.fromList([1, 2, 3]);
      expect(
        await provider.signMessageSha256(message),
        await fileProvider.signMessageSha256(message),
      );
      expect(await provider.exportPrivateScalar(), isNotNull);
      expect(provider.modeLabel, 'legacy-file');
      expect(provisioner.calls, isEmpty);

      // A new binding never reuses the file key, even one an older build
      // left behind without completing its binding.
      final fresh = await provider.ensureKey(
        attestationChallenge: Uint8List(32),
      );
      expect(await file.read(), isNull);
      expect(fresh.protectionLevel, DeviceKeyProtectionLevel.osKeystore);
      expect(provisioner.calls, hasLength(1));
      expect(await provider.platformKeyAlias(), _alias);
    },
  );

  test('deleteKey never removes a KSP key', () async {
    final file = _MemorySoftwareKeyStore();
    final store = _FakeKsStore()..keys[_alias] = spki;
    final provisioner = _FakeProvisioner(store: store, spki: spki);
    final provider = _provider(
      file: file,
      store: store,
      provisioner: provisioner,
    );

    await provider.deleteKey();
    expect(file.data, isNull);
    expect(store.keys, contains(_alias));
  });

  test(
    'a deleted binding persists replace across provider instances',
    () async {
      final file = _MemorySoftwareKeyStore();
      final store = _FakeKsStore()..keys[_alias] = spki;
      final flag = _MemoryReplaceFlag();
      final provisioner = _FakeProvisioner(store: store, spki: spki);
      final first = _provider(
        file: file,
        store: store,
        provisioner: provisioner,
        replaceFlag: flag,
      );

      await first.deleteKey();
      expect(flag.marked, isTrue);

      // A new process instance reads the marker and replaces the key instead of
      // reusing the one the server may still know as the old device.
      final second = _provider(
        file: file,
        store: store,
        provisioner: provisioner,
        replaceFlag: flag,
      );
      await second.ensureKey(attestationChallenge: Uint8List(32));
      expect(provisioner.calls, hasLength(1));
      expect(provisioner.calls.single.replace, isTrue);
      expect(flag.marked, isFalse);
    },
  );

  test('a KSP key is not replaced when no marker is set', () async {
    final file = _MemorySoftwareKeyStore();
    final store = _FakeKsStore()..keys[_alias] = spki;
    final flag = _MemoryReplaceFlag();
    final provisioner = _FakeProvisioner(store: store, spki: spki);
    final provider = _provider(
      file: file,
      store: store,
      provisioner: provisioner,
      replaceFlag: flag,
    );

    await provider.ensureKey(attestationChallenge: Uint8List(32));
    expect(provisioner.calls, isEmpty);
    expect(flag.marked, isFalse);
  });

  group('portable build', () {
    const installRoots = {
      'ProgramFiles': r'C:\Program Files',
      'ProgramFiles(x86)': r'C:\Program Files (x86)',
      'ProgramW6432': r'C:\Program Files',
    };

    test('detects protected install paths case-insensitively', () {
      expect(
        isProtectedInstallPath(
          r'c:\program files\TianJi\tianji-core.exe',
          installRoots.values,
        ),
        isTrue,
      );
      expect(
        isProtectedInstallPath(
          r'C:\Program Files (x86)\TianJi\tianji-core.exe',
          installRoots.values,
        ),
        isTrue,
      );
      expect(
        isProtectedInstallPath(
          r'C:\Users\me\Downloads\TianJi\tianji-core.exe',
          installRoots.values,
        ),
        isFalse,
      );
      // A sibling directory that merely shares the prefix is not protected.
      expect(
        isProtectedInstallPath(
          r'C:\Program FilesEvil\tianji-core.exe',
          installRoots.values,
        ),
        isFalse,
      );
    });

    test('does not elevate a core outside the install roots', () async {
      var ran = false;
      final provisioner = CoreDeviceKeyProvisioner(
        executable: r'C:\Users\me\Downloads\TianJi\tianji-core.exe',
        environment: installRoots,
        runAs: (_, _) {
          ran = true;
          return true;
        },
      );

      await expectLater(
        provisioner.provision(_sid),
        throwsA(
          isA<DeviceBindingException>()
              .having(
                (error) => error.kind,
                'kind',
                DeviceBindingErrorKind.adminRequired,
              )
              .having(
                (error) => error.message,
                'message',
                'portable build cannot provision the device key',
              ),
        ),
      );
      expect(ran, isFalse);
    });

    for (final (name, location, executable, elevates) in [
      (
        'elevates a core in the folder the installer recorded',
        'E:\\TianjiCloud\\',
        r'e:\tianjicloud\TianjiCloudCore.exe',
        true,
      ),
      (
        'does not elevate a portable copy beside an installed one',
        'E:\\TianjiCloud\\',
        r'E:\TianjiCloud2\TianjiCloudCore.exe',
        false,
      ),
      (
        'does not elevate when the installer recorded nothing',
        '',
        r'E:\TianjiCloud\TianjiCloudCore.exe',
        false,
      ),
    ]) {
      test(name, () async {
        var ran = false;
        final provisioner = CoreDeviceKeyProvisioner(
          executable: executable,
          environment: installRoots,
          installedLocation: () => location,
          runAs: (_, _) {
            ran = true;
            return false;
          },
          statusPath: () async =>
              '${Directory.systemTemp.path}/tj-missing-${DateTime.now().microsecondsSinceEpoch}',
        );
        await expectLater(
          provisioner.provision(_sid),
          throwsA(isA<DeviceBindingException>()),
        );
        expect(ran, elevates);
      });
    }

    test('elevates a core under Program Files', () async {
      var ran = false;
      final provisioner = CoreDeviceKeyProvisioner(
        executable: r'C:\Program Files\TianJi\tianji-core.exe',
        environment: installRoots,
        runAs: (_, _) {
          ran = true;
          return false;
        },
        statusPath: () async =>
            '${Directory.systemTemp.path}/tj-missing-${DateTime.now().microsecondsSinceEpoch}',
      );

      await expectLater(
        provisioner.provision(_sid),
        throwsA(
          isA<DeviceBindingException>().having(
            (error) => error.message,
            'message',
            contains('declined'),
          ),
        ),
      );
      expect(ran, isTrue);
    });
  });

  test('an existing KSP key is used without provisioning', () async {
    final file = _MemorySoftwareKeyStore();
    final store = _FakeKsStore()..keys[_alias] = spki;
    final provisioner = _FakeProvisioner(store: store, spki: spki);
    final provider = _provider(
      file: file,
      store: store,
      provisioner: provisioner,
    );

    final material = await provider.ensureKey(
      attestationChallenge: Uint8List(32),
    );
    expect(material.spkiDer, spki);
    expect(material.protectionLevel, DeviceKeyProtectionLevel.osKeystore);
    expect(provisioner.calls, isEmpty);
    expect(await provider.platformKeyAlias(), _alias);
    expect(provider.modeLabel, 'ksp');

    final message = Uint8List.fromList([9, 8, 7]);
    final signature = await provider.signMessageSha256(message);
    expect(store.lastDigest, crypto_hash.sha256.convert(message).bytes);
    expect(signature, encodeEcdsaDerSignature(store.signResult));
  });

  test('a TPM-backed key reports tpm and signs', () async {
    final file = _MemorySoftwareKeyStore();
    final store = _FakeKsStore();
    store.keys[_alias] = spki;
    store.provider = WindowsKsProvider.tpm;
    final provisioner = _FakeProvisioner(store: store, spki: spki);
    final provider = _provider(
      file: file,
      store: store,
      provisioner: provisioner,
    );

    await provider.ensureKey(attestationChallenge: Uint8List(32));
    expect(provider.modeLabel, 'tpm');
    expect(provisioner.calls, isEmpty);
    expect(await provider.platformKeyAlias(), _alias);

    final message = Uint8List.fromList([7, 7, 7]);
    expect(
      await provider.signMessageSha256(message),
      encodeEcdsaDerSignature(store.signResult),
    );
  });

  test('the TPM test build has the switch on', () {
    expect(windowsTpmKeyEnabled, isTrue);
  });

  group('provision command provider flag', () {
    const installRoots = {
      'ProgramFiles': r'C:\Program Files',
      'ProgramFiles(x86)': r'C:\Program Files (x86)',
      'ProgramW6432': r'C:\Program Files',
    };

    Future<String?> captureArguments({required bool tpmEnabled}) async {
      String? captured;
      final provisioner = CoreDeviceKeyProvisioner(
        executable: r'C:\Program Files\TianJi\tianji-core.exe',
        environment: installRoots,
        tpmEnabled: tpmEnabled,
        runAs: (_, arguments) {
          captured = arguments;
          return false;
        },
        statusPath: () async =>
            '${Directory.systemTemp.path}/tj-missing-${DateTime.now().microsecondsSinceEpoch}',
      );
      await expectLater(
        provisioner.provision(_sid),
        throwsA(isA<DeviceBindingException>()),
      );
      return captured;
    }

    test('omits --provider tpm when the switch is off', () async {
      final arguments = await captureArguments(tpmEnabled: false);
      expect(arguments, isNotNull);
      expect(arguments, isNot(contains('--provider tpm')));
      expect(arguments, contains('device-key provision'));
    });

    test('passes --provider tpm when the switch is on', () async {
      final arguments = await captureArguments(tpmEnabled: true);
      expect(arguments, contains('--provider tpm'));
    });
  });

  test('a missing KSP key is provisioned on ensureKey only', () async {
    final file = _MemorySoftwareKeyStore();
    final store = _FakeKsStore();
    final provisioner = _FakeProvisioner(store: store, spki: spki);
    final provider = _provider(
      file: file,
      store: store,
      provisioner: provisioner,
    );

    await expectLater(
      provider.signMessageSha256(Uint8List(4)),
      throwsA(isA<DeviceBindingException>()),
    );
    await expectLater(
      provider.publicKeySpki(),
      throwsA(isA<DeviceBindingException>()),
    );
    expect(provisioner.calls, isEmpty);
    expect(provider.modeLabel, 'ksp-missing');

    final material = await provider.ensureKey(
      attestationChallenge: Uint8List(32),
    );
    expect(provisioner.calls.single.sid, _sid);
    expect(provisioner.calls.single.replace, isFalse);
    expect(material.spkiDer, spki);
    expect(material.protectionLevel, DeviceKeyProtectionLevel.osKeystore);
    expect(await provider.platformKeyAlias(), _alias);
    expect(provider.modeLabel, 'ksp');
  });

  test('a declined elevation falls back to a software file key', () async {
    final file = _MemorySoftwareKeyStore();
    final store = _FakeKsStore();
    final provisioner = _FakeProvisioner(
      store: store,
      spki: spki,
      error: const DeviceBindingException(
        kind: DeviceBindingErrorKind.adminRequired,
        message: 'declined',
      ),
    );
    final provider = _provider(
      file: file,
      store: store,
      provisioner: provisioner,
    );

    final material = await provider.ensureKey(
      attestationChallenge: Uint8List(32),
    );
    expect(material.protectionLevel, DeviceKeyProtectionLevel.software);
    expect(provider.modeLabel, 'file-fallback');
    expect(file.data, isNotNull);
    expect(store.keys, isEmpty);

    // The fallback key signs, so the binding itself still completes.
    final fileProvider = SoftwareDeviceKeyProvider(store: file);
    final message = Uint8List.fromList([4, 5, 6]);
    expect(
      await provider.signMessageSha256(message),
      await fileProvider.signMessageSha256(message),
    );
    expect(await provider.platformKeyAlias(), isNull);
    expect(provider.modeLabel, 'file-fallback');
  });

  test('any provisioning error falls back to a software file key', () async {
    final file = _MemorySoftwareKeyStore();
    final store = _FakeKsStore();
    final provisioner = _FakeProvisioner(
      store: store,
      spki: spki,
      error: StateError('ncrypt is unavailable'),
    );
    final provider = _provider(
      file: file,
      store: store,
      provisioner: provisioner,
    );

    final material = await provider.ensureKey(
      attestationChallenge: Uint8List(32),
    );
    expect(material.protectionLevel, DeviceKeyProtectionLevel.software);
    expect(provider.modeLabel, 'file-fallback');
    expect(file.data, isNotNull);
    expect(store.keys, isEmpty);
  });

  test('a successful provision keeps the KSP key', () async {
    final file = _MemorySoftwareKeyStore();
    final store = _FakeKsStore();
    final provisioner = _FakeProvisioner(store: store, spki: spki);
    final provider = _provider(
      file: file,
      store: store,
      provisioner: provisioner,
    );

    final material = await provider.ensureKey(
      attestationChallenge: Uint8List(32),
    );
    expect(material.spkiDer, spki);
    expect(material.protectionLevel, DeviceKeyProtectionLevel.osKeystore);
    expect(provider.modeLabel, 'ksp');
    expect(file.data, isNull);
  });

  test(
    'rebinding after a fallback clears the file key and retries KSP',
    () async {
      final file = _MemorySoftwareKeyStore();
      final store = _FakeKsStore();
      final flag = _MemoryReplaceFlag();
      final failing = _FakeProvisioner(
        store: store,
        spki: spki,
        error: const DeviceBindingException(
          kind: DeviceBindingErrorKind.adminRequired,
          message: 'declined',
        ),
      );
      final provider = _provider(
        file: file,
        store: store,
        provisioner: failing,
        replaceFlag: flag,
      );

      await provider.ensureKey(attestationChallenge: Uint8List(32));
      expect(file.data, isNotNull);
      expect(flag.marked, isFalse);

      // Unbind, then rebind with a provisioner that now succeeds: the fallback
      // file is removed and the KSP key is provisioned again.
      await provider.deleteKey();
      expect(file.data, isNull);
      expect(flag.marked, isTrue);

      final succeeding = _FakeProvisioner(store: store, spki: spki);
      final rebound = _provider(
        file: file,
        store: store,
        provisioner: succeeding,
        replaceFlag: flag,
      );
      final material = await rebound.ensureKey(
        attestationChallenge: Uint8List(32),
      );
      expect(material.protectionLevel, DeviceKeyProtectionLevel.osKeystore);
      expect(rebound.modeLabel, 'ksp');
      expect(succeeding.calls.single.replace, isTrue);
    },
  );

  test('ECCPUBLICBLOB converts to P-256 SubjectPublicKeyInfo', () {
    final x = List<int>.generate(32, (index) => index);
    final y = List<int>.generate(32, (index) => 255 - index);
    final blob = Uint8List.fromList([
      0x45,
      0x43,
      0x53,
      0x31,
      0x20,
      0x00,
      0x00,
      0x00,
      ...x,
      ...y,
    ]);

    expect(ecPublicBlobToSpki(blob), encodeP256SpkiDer(x, y));
    expect(
      () => ecPublicBlobToSpki(
        Uint8List.fromList([0x45, 0x43, 0x53, 0x32, ...blob.sublist(4)]),
      ),
      throwsFormatException,
    );
    expect(
      () => ecPublicBlobToSpki(blob.sublist(0, 40)),
      throwsFormatException,
    );
  });

  test('raw r||s pads a high-bit integer to positive DER', () {
    final raw = Uint8List(64);
    raw[0] = 0x80;
    raw[31] = 0x01;
    raw[63] = 0x7f;

    final der = encodeEcdsaDerSignature(raw);
    // SEQUENCE, INTEGER R with a 0x00 sign byte, INTEGER S as a single byte.
    expect(der[0], 0x30);
    expect(der[2], 0x02);
    expect(der[3], 0x21);
    expect(der[4], 0x00);
    expect(der[5], 0x80);
    expect(der.sublist(der.length - 3), [0x02, 0x01, 0x7f]);
  });
}
