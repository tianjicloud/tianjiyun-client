import 'dart:convert';
import 'dart:typed_data';

import 'package:fl_clash/core/device/device_binding.dart';
import 'package:fl_clash/core/device/software_key_store.dart';
import 'package:flutter/services.dart';

/// The device key in the macOS login keychain (see DeviceKeychain.swift).
///
/// Without a Developer ID every update asks the user once before the new
/// build may read the item, so a key read once is kept for the process:
/// signing (sealed profile, certificates) must not prompt again and again.
class MacKeychainKeyStore implements SoftwareKeyStore {
  MacKeychainKeyStore({MethodChannel? channel})
    : _channel = channel ?? const MethodChannel('tianji_device_keychain');

  final MethodChannel _channel;
  Map<String, String>? _cached;

  @override
  Future<Map<String, String>?> read() async {
    final cached = _cached;
    if (cached != null) return cached;
    // Any failure but "no such item" (locked, denied, cancelled) throws.
    final raw = await _channel.invokeMethod<String>('read');
    if (raw == null || raw.isEmpty) return null;
    return _cached = _decode(raw);
  }

  @override
  Future<void> write(Map<String, String> keyJson) async {
    await _channel.invokeMethod<void>('write', {
      'value': json.encode({'v': 1, ...keyJson}),
    });
    _cached = {'d': keyJson['d']!, 'x': keyJson['x']!, 'y': keyJson['y']!};
  }

  @override
  Future<void> clear() async {
    _cached = null;
    await _channel.invokeMethod<void>('clear');
  }

  Map<String, String> _decode(String raw) {
    final decoded = json.decode(raw);
    if (decoded is! Map) {
      throw const FormatException('keychain device key is not an object');
    }
    final d = decoded['d'];
    final x = decoded['x'];
    final y = decoded['y'];
    if (d is! String || x is! String || y is! String) {
      throw const FormatException('keychain device key is incomplete');
    }
    return {'d': d, 'x': x, 'y': y};
  }
}

/// macOS: the device key lives in the login keychain (os_keystore). A key
/// bound before this build sits in the 0600 file; it moves into the keychain
/// the first time it is used, and stays in the file if the keychain refuses.
class MacDeviceKeyProvider
    implements DeviceKeyProvider, ExportableDeviceKey, BoundKeyReader {
  MacDeviceKeyProvider({SoftwareKeyStore? keychain, SoftwareKeyStore? file})
    : _keychainStore = keychain ?? MacKeychainKeyStore(),
      _fileStore = file ?? FileSoftwareKeyStore();

  final SoftwareKeyStore _keychainStore;
  final SoftwareKeyStore _fileStore;

  late final _keychain = SoftwareDeviceKeyProvider(
    store: _keychainStore,
    protectionLevel: DeviceKeyProtectionLevel.osKeystore,
  );
  late final _file = SoftwareDeviceKeyProvider(store: _fileStore);

  /// Where the bound key is. A keychain read error propagates: a locked
  /// keychain must not be taken for "no key here".
  Future<SoftwareDeviceKeyProvider> _bound() async {
    if (await _keychainStore.read() != null) return _keychain;
    final legacy = await _fileStore.read();
    if (legacy == null) return _keychain;
    try {
      await _keychainStore.write(legacy);
      final back = await _keychainStore.read();
      if (back != null &&
          back['d'] == legacy['d'] &&
          back['x'] == legacy['x'] &&
          back['y'] == legacy['y']) {
        await _fileStore.clear();
        return _keychain;
      }
    } catch (_) {
      // Keep using the file; try again next launch.
    }
    return _file;
  }

  @override
  Future<bool> hasKey() async {
    try {
      return await (await _bound()).hasKey();
    } catch (_) {
      return false;
    }
  }

  /// Binding: an existing key (keychain or file) is reused; a new one goes
  /// into the keychain, or the file when the keychain cannot store it.
  @override
  Future<DeviceKeyMaterial> ensureKey({
    required Uint8List attestationChallenge,
  }) async {
    final bound = await _bound();
    if (await bound.hasKey()) {
      return bound.ensureKey(attestationChallenge: attestationChallenge);
    }
    try {
      return await _keychain.ensureKey(
        attestationChallenge: attestationChallenge,
      );
    } on PlatformException {
      return _file.ensureKey(attestationChallenge: attestationChallenge);
    } on MissingPluginException {
      return _file.ensureKey(attestationChallenge: attestationChallenge);
    }
  }

  @override
  Future<Uint8List> signMessageSha256(Uint8List message) async =>
      (await _bound()).signMessageSha256(message);

  @override
  Future<Uint8List> publicKeySpki() async => (await _bound()).publicKeySpki();

  @override
  Future<Uint8List?> exportPrivateScalar() async =>
      (await _bound()).exportPrivateScalar();

  @override
  Future<void> deleteKey() async {
    Object? failure;
    try {
      await _keychainStore.clear();
    } catch (error) {
      failure = error;
    }
    await _fileStore.clear();
    if (failure != null) throw failure;
  }
}
