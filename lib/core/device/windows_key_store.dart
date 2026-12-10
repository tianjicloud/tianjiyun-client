import 'dart:convert';
import 'dart:ffi';
import 'dart:io';
import 'dart:typed_data';

import 'package:crypto/crypto.dart' as crypto_hash;
import 'package:ffi/ffi.dart';
import 'package:fl_clash/common/path.dart';
import 'package:fl_clash/common/print.dart';
import 'package:fl_clash/common/system.dart';
import 'package:fl_clash/core/device/device_binding.dart';
import 'package:fl_clash/core/device/software_key_store.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:path/path.dart' as p;
import 'package:win32_registry/win32_registry.dart';

const windowsDeviceKeyPrefix = 'TianjiCloud-device-';
const _deviceKeyReplaceFlagName = 'device-key-replace.flag';

/// Mint the device key in the TPM when built with TJ_WINDOWS_TPM=true.
const windowsTpmKeyEnabled = bool.fromEnvironment('TJ_WINDOWS_TPM');

/// The two CNG providers a device key may live in, TPM first when opening.
enum WindowsKsProvider { tpm, ksp }

extension WindowsKsProviderLabel on WindowsKsProvider {
  String get label => switch (this) {
    WindowsKsProvider.tpm => 'tpm',
    WindowsKsProvider.ksp => 'ksp',
  };
}

final _sidPattern = RegExp(r'^S-\d+(?:-\d+)+$');

/// The SID of the user that owns the current process. `whoami /user` is used
/// instead of the token APIs so the value stays a string the Go side and the
/// DACL both accept verbatim.
String currentWindowsUserSid() {
  // Full path: a bare name would search the app and current directories
  // first, where a planted whoami.exe could hand back any SID.
  final systemRoot = Platform.environment['SystemRoot'] ?? r'C:\Windows';
  final result = Process.runSync('$systemRoot\\System32\\whoami.exe', const [
    '/user',
    '/fo',
    'csv',
    '/nh',
  ]);
  final line = (result.stdout as String).trim().split(RegExp(r'\r?\n')).first;
  final match = RegExp(r'"(S-\d+(?:-\d+)+)"').firstMatch(line);
  final sid = match?.group(1);
  if (result.exitCode != 0 || sid == null || !_sidPattern.hasMatch(sid)) {
    throw const DeviceBindingException(
      kind: DeviceBindingErrorKind.unknown,
      message: 'could not read the Windows user SID',
    );
  }
  return sid;
}

/// The KSP operations the Windows provider needs. The real implementation is
/// `NcryptWindowsKsStore`; tests inject a fake so no ncrypt.dll is touched.
abstract interface class WindowsKsStore {
  Future<bool> contains(String alias);

  Future<WindowsKsProvider?> providerOf(String alias);

  /// The subject public key info (DER) of the persisted key.
  Future<Uint8List> publicKeySpki(String alias);

  /// Signs an already-hashed 32-byte digest and returns the raw 64-byte r||s.
  Future<Uint8List> signDigest(String alias, Uint8List digest);
}

/// Creates the machine-scoped key under elevation, once per user.
abstract interface class WindowsDeviceKeyProvisioner {
  Future<void> provision(String sid, {bool replace = false});
}

/// Remembers that the next provision must mint a fresh key. A delete or a
/// server-reported key_in_use must survive an app restart, because the KSP key
/// itself is never removed by the app.
abstract interface class DeviceKeyReplaceFlag {
  Future<bool> isSet();

  Future<void> set();

  Future<void> clear();
}

class FileDeviceKeyReplaceFlag implements DeviceKeyReplaceFlag {
  FileDeviceKeyReplaceFlag({Future<String> Function()? path})
    : _path = path ?? _defaultPath;

  final Future<String> Function() _path;

  static Future<String> _defaultPath() async => p.join(
    await appPath.homeDirPath,
    'device_key',
    _deviceKeyReplaceFlagName,
  );

  @override
  Future<bool> isSet() async => File(await _path()).exists();

  @override
  Future<void> set() async {
    final file = File(await _path());
    await file.parent.create(recursive: true);
    await file.writeAsString('1', flush: true);
  }

  @override
  Future<void> clear() async {
    final file = File(await _path());
    try {
      if (await file.exists()) await file.delete();
    } catch (_) {}
  }
}

/// Converts the CNG `ECCPUBLICBLOB` (magic, key size, X, Y) into the P-256
/// SubjectPublicKeyInfo the server expects.
Uint8List ecPublicBlobToSpki(Uint8List blob) {
  if (blob.length != 72) {
    throw const FormatException('ECCPUBLICBLOB must be 72 bytes');
  }
  if (blob[0] != 0x45 ||
      blob[1] != 0x43 ||
      blob[2] != 0x53 ||
      blob[3] != 0x31) {
    throw const FormatException('ECCPUBLICBLOB has the wrong magic');
  }
  final size = blob[4] | (blob[5] << 8) | (blob[6] << 16) | (blob[7] << 24);
  if (size != 32) {
    throw const FormatException('ECCPUBLICBLOB is not a P-256 key');
  }
  return encodeP256SpkiDer(blob.sublist(8, 40), blob.sublist(40, 72));
}

/// The Windows device key: Microsoft Software KSP, machine scope, ECDSA P-256,
/// non-exportable.
///
/// A device bound before this build has its key in the 0600 file; it keeps
/// signing with that file (the server records software_file and the gateway
/// asks for a rebind), so the upgrade never locks a user out. `deleteKey`
/// removes that file, after which the next `ensureKey` provisions the KSP key.
class WindowsDeviceKeyProvider
    implements
        DeviceKeyProvider,
        ExportableDeviceKey,
        BoundKeyReader,
        AliasSignedDeviceKey,
        ReplaceableDeviceKey {
  WindowsDeviceKeyProvider({
    SoftwareKeyStore? fileStore,
    WindowsKsStore? ksStore,
    WindowsDeviceKeyProvisioner? provisioner,
    String Function()? sidResolver,
    DeviceKeyReplaceFlag? replaceFlag,
  }) : _fileStore = fileStore ?? FileSoftwareKeyStore(),
       _ksStore = ksStore ?? NcryptWindowsKsStore(),
       _provisioner = provisioner ?? CoreDeviceKeyProvisioner(),
       _sidResolver = sidResolver ?? currentWindowsUserSid,
       _replaceFlag = replaceFlag ?? FileDeviceKeyReplaceFlag();

  final SoftwareKeyStore _fileStore;
  final WindowsKsStore _ksStore;
  final WindowsDeviceKeyProvisioner _provisioner;
  final String Function() _sidResolver;
  final DeviceKeyReplaceFlag _replaceFlag;
  late final _file = SoftwareDeviceKeyProvider(store: _fileStore);

  String? _sid;
  String _modeLabel = 'unknown';
  bool _fileFallback = false;
  WindowsKsProvider _ksProvider = WindowsKsProvider.ksp;

  /// legacy-file, file-fallback, ksp, tpm or ksp-missing, for diagnostics.
  String get modeLabel => _modeLabel;

  String get _ownerSid {
    final cached = _sid;
    if (cached != null) return cached;
    final sid = _sidResolver();
    if (!_sidPattern.hasMatch(sid)) {
      throw const DeviceBindingException(
        kind: DeviceBindingErrorKind.unknown,
        message: 'could not read the Windows user SID',
      );
    }
    return _sid = sid;
  }

  String get _kspAlias => '$windowsDeviceKeyPrefix$_ownerSid';

  Future<_WindowsKeyMode> _resolveMode() async {
    if (await _fileStore.read() != null) {
      return _record(_WindowsKeyMode.legacyFile);
    }
    final provider = await _ksStore.providerOf(_kspAlias);
    if (provider != null) {
      _ksProvider = provider;
      return _record(_WindowsKeyMode.ksp);
    }
    return _record(_WindowsKeyMode.missing);
  }

  _WindowsKeyMode _record(_WindowsKeyMode mode) {
    _modeLabel = switch (mode) {
      _WindowsKeyMode.legacyFile =>
        _fileFallback ? 'file-fallback' : 'legacy-file',
      _WindowsKeyMode.ksp => _ksProvider.label,
      _WindowsKeyMode.missing => 'ksp-missing',
    };
    return mode;
  }

  DeviceBindingException get _noBoundKey => const DeviceBindingException(
    kind: DeviceBindingErrorKind.unknown,
    message: 'no bound device key could be read',
  );

  Future<DeviceKeyMaterial> _kspMaterial() async => DeviceKeyMaterial(
    spkiDer: await _ksStore.publicKeySpki(_kspAlias),
    attestationChainDer: const [],
    protectionLevel: DeviceKeyProtectionLevel.osKeystore,
  );

  @override
  Future<bool> hasKey() async {
    try {
      return await _resolveMode() != _WindowsKeyMode.missing;
    } catch (_) {
      return false;
    }
  }

  @override
  Future<DeviceKeyMaterial> ensureKey({
    required Uint8List attestationChallenge,
  }) async {
    // ensureKey runs only for a new binding (an existing one is released
    // first; certificate requests read the bound key). A legacy file left by
    // an older build — even one whose binding never completed — must not be
    // bound again: the server would record software_file.
    _WindowsKeyMode mode;
    try {
      mode = await _resolveMode();
      if (mode == _WindowsKeyMode.legacyFile) {
        await _fileStore.clear();
        mode = await _resolveMode();
      }
    } catch (error) {
      // KSP lookups fail outright when ncrypt is unreachable; a file key still
      // lets the binding succeed, so take the same fallback as a failed
      // provision.
      return _fallbackToFileKey(error, attestationChallenge);
    }
    final replace = await _replaceFlag.isSet();
    if (mode == _WindowsKeyMode.ksp && !replace) return _kspMaterial();
    try {
      final sid = _ownerSid;
      await _provisioner.provision(sid, replace: replace);
      final provider = await _ksStore.providerOf('$windowsDeviceKeyPrefix$sid');
      if (provider == null) {
        throw const DeviceBindingException(
          kind: DeviceBindingErrorKind.adminRequired,
          message: 'the device key was not created',
        );
      }
      _ksProvider = provider;
    } catch (error) {
      // The KSP key is an upgrade, not a requirement: a portable build, a
      // declined UAC prompt, a timeout or an unreachable ncrypt must never
      // fail the binding. Fall back to the file key (software_file) so the
      // user still binds and only loses the dedicated-line capability.
      return _fallbackToFileKey(error, attestationChallenge);
    }
    await _replaceFlag.clear();
    _fileFallback = false;
    _record(_WindowsKeyMode.ksp);
    return _kspMaterial();
  }

  Future<DeviceKeyMaterial> _fallbackToFileKey(
    Object error,
    Uint8List attestationChallenge,
  ) async {
    final reason = error is DeviceBindingException ? error.message : '$error';
    commonPrint.log(
      'device key provision failed, falling back to the file key: $reason',
      logLevel: LogLevel.warning,
    );
    _fileFallback = true;
    _record(_WindowsKeyMode.legacyFile);
    return _file.ensureKey(attestationChallenge: attestationChallenge);
  }

  @override
  Future<Uint8List> signMessageSha256(Uint8List message) async {
    final mode = await _resolveMode();
    if (mode == _WindowsKeyMode.legacyFile) {
      return _file.signMessageSha256(message);
    }
    if (mode == _WindowsKeyMode.missing) throw _noBoundKey;
    final digest = crypto_hash.sha256.convert(message).bytes;
    final raw = await _ksStore.signDigest(
      _kspAlias,
      Uint8List.fromList(digest),
    );
    return encodeEcdsaDerSignature(raw);
  }

  @override
  Future<Uint8List> publicKeySpki() async {
    final mode = await _resolveMode();
    if (mode == _WindowsKeyMode.legacyFile) return _file.publicKeySpki();
    if (mode == _WindowsKeyMode.missing) throw _noBoundKey;
    return _ksStore.publicKeySpki(_kspAlias);
  }

  @override
  Future<Uint8List?> exportPrivateScalar() async {
    final mode = await _resolveMode();
    if (mode != _WindowsKeyMode.legacyFile) return null;
    return _file.exportPrivateScalar();
  }

  @override
  Future<void> deleteKey() async {
    await _replaceFlag.set();
    await _fileStore.clear();
  }

  /// The server still recognises this machine key after a reinstall; make the
  /// next ensureKey mint a fresh one instead of reusing it.
  @override
  Future<void> prepareReplacement() => _replaceFlag.set();

  /// The alias the core signs with, or null when the bound key is still the
  /// legacy file key (then the scalar is exported instead).
  @override
  Future<String?> platformKeyAlias() async =>
      await _resolveMode() == _WindowsKeyMode.ksp ? _kspAlias : null;

  @override
  String toString() => 'WindowsDeviceKeyProvider($_modeLabel)';
}

enum _WindowsKeyMode { legacyFile, ksp, missing }

class NcryptWindowsKsStore implements WindowsKsStore {
  static const _providerNames = <WindowsKsProvider, String>{
    WindowsKsProvider.tpm: 'Microsoft Platform Crypto Provider',
    WindowsKsProvider.ksp: 'Microsoft Software Key Storage Provider',
  };
  static const _machineKeyFlag = 0x20;
  static const _silentFlag = 0x40;

  late final _Ncrypt _ncrypt = _Ncrypt.open();

  @override
  Future<bool> contains(String alias) async => await providerOf(alias) != null;

  @override
  Future<WindowsKsProvider?> providerOf(String alias) async {
    final opened = _openExisting(alias);
    if (opened == null) return null;
    _ncrypt.freeObject(opened.key);
    _ncrypt.freeObject(opened.provider);
    return opened.kind;
  }

  @override
  Future<Uint8List> publicKeySpki(String alias) async {
    return _withKey(alias, 'export public key', (key) {
      final blobType = 'ECCPUBLICBLOB'.toNativeUtf16();
      final blob = calloc<Uint8>(72);
      final size = calloc<Uint32>();
      try {
        _check(
          _ncrypt.exportKey(
            key,
            0,
            blobType,
            nullptr,
            blob,
            72,
            size,
            _silentFlag,
          ),
          'export public key',
        );
        if (size.value != 72) {
          throw const DeviceBindingException(
            kind: DeviceBindingErrorKind.unknown,
            message: 'the KSP returned an unexpected public key size',
          );
        }
        return ecPublicBlobToSpki(blob.asTypedList(72));
      } finally {
        calloc.free(blobType);
        calloc.free(blob);
        calloc.free(size);
      }
    });
  }

  @override
  Future<Uint8List> signDigest(String alias, Uint8List digest) async {
    if (digest.length != 32) {
      throw ArgumentError('the KSP signs SHA-256 digests only');
    }
    return _withKey(alias, 'sign digest', (key) {
      final hash = calloc<Uint8>(32);
      final signature = calloc<Uint8>(64);
      final size = calloc<Uint32>();
      try {
        hash.asTypedList(32).setAll(0, digest);
        _check(
          _ncrypt.signHash(
            key,
            nullptr,
            hash,
            32,
            signature,
            64,
            size,
            _silentFlag,
          ),
          'sign digest',
        );
        if (size.value != 64) {
          throw const DeviceBindingException(
            kind: DeviceBindingErrorKind.unknown,
            message: 'the KSP returned an unexpected signature size',
          );
        }
        return Uint8List.fromList(signature.asTypedList(64));
      } finally {
        calloc.free(hash);
        calloc.free(signature);
        calloc.free(size);
      }
    });
  }

  /// Opens [alias] from the TPM first and then the software provider.
  ({int provider, int key, WindowsKsProvider kind})? _openExisting(
    String alias,
  ) {
    final keyName = alias.toNativeUtf16();
    try {
      for (final kind in const [WindowsKsProvider.tpm, WindowsKsProvider.ksp]) {
        final provider = calloc<IntPtr>();
        final providerName = _providerNames[kind]!.toNativeUtf16();
        var keep = false;
        try {
          final openStatus = _unsigned(
            _ncrypt.openProvider(provider, providerName, 0),
          );
          if (openStatus != 0) continue;
          final key = calloc<IntPtr>();
          try {
            final status = _unsigned(
              _ncrypt.openKey(
                provider.value,
                key,
                keyName,
                0,
                _machineKeyFlag | _silentFlag,
              ),
            );
            if (status != 0) {
              // A missing or broken TPM key falls through to the next provider.
              continue;
            }
            keep = true;
            return (provider: provider.value, key: key.value, kind: kind);
          } finally {
            if (!keep) calloc.free(key);
          }
        } finally {
          calloc.free(providerName);
          if (!keep) {
            if (provider.value != 0) _ncrypt.freeObject(provider.value);
            calloc.free(provider);
          }
        }
      }
    } finally {
      calloc.free(keyName);
    }
    return null;
  }

  T _withKey<T>(String alias, String operation, T Function(int key) body) {
    final opened = _openExisting(alias);
    if (opened == null) {
      throw DeviceBindingException(
        kind: DeviceBindingErrorKind.unknown,
        message: '$operation failed: the device key was not found',
      );
    }
    try {
      return body(opened.key);
    } finally {
      _ncrypt.freeObject(opened.key);
      _ncrypt.freeObject(opened.provider);
    }
  }

  static int _unsigned(int status) => status & 0xffffffff;

  static void _check(int status, String operation) =>
      _checkStatus(_unsigned(status), operation);

  static void _checkStatus(int status, String operation) {
    if (status == 0) return;
    throw DeviceBindingException(
      kind: DeviceBindingErrorKind.unknown,
      message:
          '$operation failed (0x${status.toRadixString(16).padLeft(8, '0')})',
      statusCode: status,
    );
  }
}

const _protectedInstallRootKeys = [
  'ProgramFiles',
  'ProgramFiles(x86)',
  'ProgramW6432',
];

/// Written by the installer (windows/packaging/exe, `app_id`) under HKLM, so
/// only an administrator can claim a folder as the installed one.
const _uninstallKey =
    r'SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall'
    r'\30364F38-3054-472B-BDD8-2522A0CF06CF_is1';

String? _readInstalledLocation() {
  if (!Platform.isWindows) return null;
  try {
    final key = LOCAL_MACHINE.open(_uninstallKey);
    try {
      return key.getString('InstallLocation');
    } finally {
      key.close();
    }
  } catch (_) {
    return null;
  }
}

String? _environmentValue(Map<String, String> environment, String key) {
  for (final entry in environment.entries) {
    if (entry.key.toLowerCase() == key.toLowerCase()) return entry.value;
  }
  return null;
}

/// Whether [executable] lives under an install root: Program Files, or the
/// folder the installer recorded when the user chose another. A portable build
/// runs from an arbitrary, user-writable folder, so elevating its own core to
/// create the device key would let the user swap the binary behind the prompt.
bool isProtectedInstallPath(String executable, Iterable<String> roots) {
  final normalized = _normalizeInstallPath(executable);
  if (normalized.isEmpty) return false;
  for (final root in roots) {
    final normalizedRoot = _normalizeInstallPath(root);
    if (normalizedRoot.isEmpty) continue;
    if (normalized == normalizedRoot ||
        normalized.startsWith('$normalizedRoot\\')) {
      return true;
    }
  }
  return false;
}

String _normalizeInstallPath(String value) {
  final trimmed = value.trim();
  if (trimmed.isEmpty) return '';
  return p.windows.normalize(trimmed).toLowerCase();
}

class CoreDeviceKeyProvisioner implements WindowsDeviceKeyProvisioner {
  CoreDeviceKeyProvisioner({
    String? executable,
    bool Function(String command, String arguments)? runAs,
    Future<String> Function()? statusPath,
    Map<String, String>? environment,
    bool? tpmEnabled,
    String? Function()? installedLocation,
    this.timeout = const Duration(seconds: 45),
  }) : _executable = executable ?? appPath.corePath,
       _environment = environment ?? Platform.environment,
       _tpmEnabled = tpmEnabled ?? windowsTpmKeyEnabled,
       _installedLocation = installedLocation ?? _readInstalledLocation,
       _runAs =
           runAs ??
           ((command, arguments) =>
               Windows().runas(command, arguments, showWindow: false)),
       _statusPath =
           statusPath ??
           (() async => '${await appPath.tempFilePath}.device-key.json');

  final String _executable;
  final Map<String, String> _environment;
  final bool Function(String command, String arguments) _runAs;
  final Future<String> Function() _statusPath;
  final bool _tpmEnabled;
  final String? Function() _installedLocation;
  final Duration timeout;

  List<String> get _protectedRoots {
    final roots = <String>[];
    for (final key in _protectedInstallRootKeys) {
      final value = _environmentValue(_environment, key)?.trim() ?? '';
      if (value.isNotEmpty) roots.add(value);
    }
    final installed = _installedLocation()?.trim() ?? '';
    if (installed.isNotEmpty) roots.add(installed);
    return roots;
  }

  @override
  Future<void> provision(String sid, {bool replace = false}) async {
    if (!isProtectedInstallPath(_executable, _protectedRoots)) {
      commonPrint.log(
        'device key provision: portable build, not elevating to create the key',
        logLevel: LogLevel.warning,
      );
      throw const DeviceBindingException(
        kind: DeviceBindingErrorKind.adminRequired,
        message: 'portable build cannot provision the device key',
      );
    }
    final statusPath = await _statusPath();
    final statusFile = File(statusPath);
    try {
      if (await statusFile.exists()) await statusFile.delete();
    } catch (_) {}
    final command = replace ? 'replace' : 'provision';
    final provider = _tpmEnabled ? ' --provider tpm' : '';
    final launched = _runAs(
      _executable,
      'device-key $command --owner-sid $sid$provider'
      ' --status-file "$statusPath"',
    );
    if (!launched) {
      commonPrint.log(
        'device key provision: administrator approval declined (0x800704C7)',
        logLevel: LogLevel.warning,
      );
      throw const DeviceBindingException(
        kind: DeviceBindingErrorKind.adminRequired,
        message: 'administrator approval was declined',
      );
    }
    final deadline = DateTime.now().add(timeout);
    while (DateTime.now().isBefore(deadline)) {
      if (await statusFile.exists()) {
        // The elevated process may have created the file but not finished
        // writing it: wait for a complete line before deciding.
        final raw = await statusFile.readAsString();
        if (!raw.endsWith('\n')) {
          await Future.delayed(const Duration(milliseconds: 100));
          continue;
        }
        try {
          await statusFile.delete();
        } catch (_) {}
        _handleStatus(raw);
        return;
      }
      await Future.delayed(const Duration(milliseconds: 250));
    }
    try {
      if (await statusFile.exists()) await statusFile.delete();
    } catch (_) {}
    commonPrint.log(
      'device key provision: no status before timeout',
      logLevel: LogLevel.warning,
    );
    throw const DeviceBindingException(
      kind: DeviceBindingErrorKind.adminRequired,
      message: 'creating the device key did not finish',
    );
  }

  void _handleStatus(String raw) {
    Object? decoded;
    try {
      decoded = json.decode(raw);
    } catch (_) {
      decoded = null;
    }
    if (decoded is Map && decoded['ok'] == true) {
      final reason = decoded['fallback_reason'];
      commonPrint.log(
        'device key provision: provider=${decoded['provider']}'
        '${reason == null ? '' : ' fallback=$reason'}',
        logLevel: reason == null ? LogLevel.info : LogLevel.warning,
      );
      return;
    }
    final code = decoded is Map ? decoded['code']?.toString() : null;
    final status = decoded is Map ? decoded['status']?.toString() : null;
    commonPrint.log(
      'device key provision failed: ${code ?? 'unknown'} '
      '${status ?? ''}',
      logLevel: LogLevel.warning,
    );
    throw DeviceBindingException(
      kind: code == 'elevation_required'
          ? DeviceBindingErrorKind.adminRequired
          : DeviceBindingErrorKind.unknown,
      message:
          'creating the device key failed'
          '${code == null ? '' : ' ($code${status == null ? '' : ' $status'})'}',
    );
  }
}

class _Ncrypt {
  _Ncrypt._(DynamicLibrary library)
    : openProvider = library.lookupFunction<_OpenProviderC, _OpenProviderD>(
        'NCryptOpenStorageProvider',
      ),
      openKey = library.lookupFunction<_OpenKeyC, _OpenKeyD>('NCryptOpenKey'),
      exportKey = library.lookupFunction<_ExportKeyC, _ExportKeyD>(
        'NCryptExportKey',
      ),
      signHash = library.lookupFunction<_SignHashC, _SignHashD>(
        'NCryptSignHash',
      ),
      freeObject = library.lookupFunction<_FreeObjectC, _FreeObjectD>(
        'NCryptFreeObject',
      );

  factory _Ncrypt.open() => _Ncrypt._(DynamicLibrary.open('ncrypt.dll'));

  final _OpenProviderD openProvider;
  final _OpenKeyD openKey;
  final _ExportKeyD exportKey;
  final _SignHashD signHash;
  final _FreeObjectD freeObject;
}

typedef _OpenProviderC =
    Int32 Function(
      Pointer<IntPtr> phProvider,
      Pointer<Utf16> pszProviderName,
      Uint32 dwFlags,
    );
typedef _OpenProviderD =
    int Function(
      Pointer<IntPtr> phProvider,
      Pointer<Utf16> pszProviderName,
      int dwFlags,
    );

typedef _OpenKeyC =
    Int32 Function(
      IntPtr hProvider,
      Pointer<IntPtr> phKey,
      Pointer<Utf16> pszKeyName,
      Uint32 dwLegacyKeySpec,
      Uint32 dwFlags,
    );
typedef _OpenKeyD =
    int Function(
      int hProvider,
      Pointer<IntPtr> phKey,
      Pointer<Utf16> pszKeyName,
      int dwLegacyKeySpec,
      int dwFlags,
    );

typedef _ExportKeyC =
    Int32 Function(
      IntPtr hKey,
      IntPtr hExportKey,
      Pointer<Utf16> pszBlobType,
      Pointer<Void> pParameterList,
      Pointer<Uint8> pbOutput,
      Uint32 cbOutput,
      Pointer<Uint32> pcbResult,
      Uint32 dwFlags,
    );
typedef _ExportKeyD =
    int Function(
      int hKey,
      int hExportKey,
      Pointer<Utf16> pszBlobType,
      Pointer<Void> pParameterList,
      Pointer<Uint8> pbOutput,
      int cbOutput,
      Pointer<Uint32> pcbResult,
      int dwFlags,
    );

typedef _SignHashC =
    Int32 Function(
      IntPtr hKey,
      Pointer<Void> pPaddingInfo,
      Pointer<Uint8> pbHashValue,
      Uint32 cbHashValue,
      Pointer<Uint8> pbSignature,
      Uint32 cbSignature,
      Pointer<Uint32> pcbResult,
      Uint32 dwFlags,
    );
typedef _SignHashD =
    int Function(
      int hKey,
      Pointer<Void> pPaddingInfo,
      Pointer<Uint8> pbHashValue,
      int cbHashValue,
      Pointer<Uint8> pbSignature,
      int cbSignature,
      Pointer<Uint32> pcbResult,
      int dwFlags,
    );

typedef _FreeObjectC = Int32 Function(IntPtr hObject);
typedef _FreeObjectD = int Function(int hObject);
