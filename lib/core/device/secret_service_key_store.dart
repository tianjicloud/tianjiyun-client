import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:fl_clash/core/device/device_binding.dart';
import 'package:fl_clash/core/device/software_key_store.dart';

const _secretToolLabel = 'Tianji device key';

class SecretServiceKeyStore implements SoftwareKeyStore {
  const SecretServiceKeyStore({
    String executable = 'secret-tool',
    String component = 'device-key',
  }) : _executable = executable,
       _component = component;

  final String _executable;
  final String _component;

  List<String> _attributes(String component) => [
    'application',
    'tjclient',
    'tj-component',
    component,
  ];

  Future<bool> isAvailable() async {
    final probe = _attributes('$_component-probe');
    const token = 'tj-secret-service-probe';
    try {
      if (!await _store(probe, token)) return false;
      final value = await _lookup(probe);
      await _clear(probe);
      return value == token;
    } catch (_) {
      return false;
    }
  }

  @override
  Future<Map<String, String>?> read() async {
    final raw = await _lookup(_attributes(_component));
    if (raw == null || raw.isEmpty) return null;
    return _decode(raw);
  }

  @override
  Future<void> write(Map<String, String> keyJson) async {
    final ok = await _store(
      _attributes(_component),
      json.encode({'v': 1, ...keyJson}),
    );
    if (!ok) {
      throw const SecretServiceException('failed to store the device key');
    }
  }

  @override
  Future<void> clear() => _clear(_attributes(_component));

  // A keyring that never answers (KDE ksecretd with an empty-named wallet,
  // bugs.kde.org 504656) would hang the call for good: give up after this.
  static const _timeout = Duration(seconds: 15);

  Future<({int code, String stdout})> _run(
    List<String> args, {
    String? stdin,
  }) async {
    final process = await Process.start(_executable, args);
    final out = process.stdout.transform(utf8.decoder).join();
    unawaited(process.stderr.drain<void>());
    if (stdin != null) process.stdin.add(utf8.encode(stdin));
    await process.stdin.close();
    try {
      final code = await process.exitCode.timeout(_timeout);
      return (code: code, stdout: await out);
    } on TimeoutException {
      process.kill();
      throw const SecretServiceException('secret-tool did not answer');
    }
  }

  Future<bool> _store(List<String> attributes, String secret) async {
    final result = await _run([
      'store',
      '--label',
      _secretToolLabel,
      ...attributes,
    ], stdin: secret);
    return result.code == 0;
  }

  // secret-tool exits 1 both when nothing is stored and when the keyring is
  // locked or its unlock prompt was cancelled; callers must not take null
  // for "no key" and create one.
  Future<String?> _lookup(List<String> attributes) async {
    final result = await _run(['lookup', ...attributes]);
    if (result.code != 0) return null;
    return result.stdout;
  }

  Future<void> _clear(List<String> attributes) async {
    try {
      await _run(['clear', ...attributes]);
    } on ProcessException {
      // Best-effort cleanup: no secret-tool binary here (e.g. CI).
    } on SecretServiceException {
      // Best-effort cleanup.
    }
  }

  Map<String, String> _decode(String raw) {
    final Object? decoded;
    try {
      decoded = json.decode(raw);
    } on FormatException {
      throw const SecretServiceException('device key secret is not valid JSON');
    }
    if (decoded is! Map) {
      throw const SecretServiceException('device key secret is not an object');
    }
    final d = decoded['d'];
    final x = decoded['x'];
    final y = decoded['y'];
    if (d is! String || x is! String || y is! String) {
      throw const SecretServiceException('device key secret is incomplete');
    }
    return {'d': d, 'x': x, 'y': y};
  }
}

class LinuxDeviceKeyProvider
    implements DeviceKeyProvider, ExportableDeviceKey, BoundKeyReader {
  LinuxDeviceKeyProvider({
    SecretServiceKeyStore? secretStore,
    SoftwareKeyStore? fallbackStore,
  }) : _secretStore = secretStore ?? const SecretServiceKeyStore(),
       _fallbackStore = fallbackStore ?? FileSoftwareKeyStore();

  final SecretServiceKeyStore _secretStore;
  final SoftwareKeyStore _fallbackStore;

  SoftwareDeviceKeyProvider? _resolved;

  Future<SoftwareDeviceKeyProvider> _provider() async {
    final cached = _resolved;
    if (cached != null) return cached;
    final keyring = await _secretStore.isAvailable();
    return _resolved = keyring
        ? SoftwareDeviceKeyProvider(
            store: _secretStore,
            protectionLevel: DeviceKeyProtectionLevel.osKeystore,
          )
        : SoftwareDeviceKeyProvider(store: _fallbackStore);
  }

  @override
  Future<bool> hasKey() async => (await _provider()).hasKey();

  @override
  Future<DeviceKeyMaterial> ensureKey({
    required Uint8List attestationChallenge,
  }) async =>
      (await _provider()).ensureKey(attestationChallenge: attestationChallenge);

  @override
  Future<Uint8List> signMessageSha256(Uint8List message) async =>
      (await _provider()).signMessageSha256(message);

  @override
  Future<void> deleteKey() async => (await _provider()).deleteKey();

  @override
  Future<Uint8List?> exportPrivateScalar() async =>
      (await _provider()).exportPrivateScalar();

  @override
  Future<Uint8List> publicKeySpki() async =>
      (await _provider()).publicKeySpki();
}

class SecretServiceException implements Exception {
  const SecretServiceException(this.message);

  final String message;

  @override
  String toString() => 'SecretServiceException: $message';
}
