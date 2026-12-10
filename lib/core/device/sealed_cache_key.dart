import 'dart:ffi';
import 'dart:io';
import 'dart:math';

import 'package:crypto/crypto.dart' as crypto_hash;
import 'package:ffi/ffi.dart';
import 'package:fl_clash/common/path.dart';
import 'package:fl_clash/common/print.dart';
import 'package:fl_clash/core/device/device_binding.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:flutter/services.dart';
import 'package:path/path.dart' as p;
import 'package:win32/win32.dart' as win32;

const sealedCacheKeyLength = 32;
const sealedCacheKeyAlias = 'tianji_profile_cache_wrap';

/// Supplies the 32-byte key the Core wraps a protected profile's cache with.
abstract interface class SealedCacheKeyProvider {
  Future<Uint8List> obtainKey();
}

/// A key that lives only in this process. A cache it wrapped cannot be opened
/// after a restart, so it is only what the others fall back to.
class MemorySealedCacheKeyProvider implements SealedCacheKeyProvider {
  MemorySealedCacheKeyProvider({Uint8List Function()? generator})
    : _generator = generator ?? _randomKey;

  final Uint8List Function() _generator;
  Uint8List? _key;

  static Uint8List _randomKey() {
    final random = Random.secure();
    return Uint8List.fromList(
      List<int>.generate(sealedCacheKeyLength, (_) => random.nextInt(256)),
    );
  }

  @override
  Future<Uint8List> obtainKey() async => _key ??= _generator();
}

/// Android wraps a random cache key with a non-exportable Keystore AES key and
/// keeps only the wrapped bytes in the app's private directory.
class AndroidSealedCacheKeyProvider implements SealedCacheKeyProvider {
  AndroidSealedCacheKeyProvider({
    MethodChannel? channel,
    this.alias = sealedCacheKeyAlias,
  }) : _channel = channel ?? const MethodChannel('com.follow.clash/device_key');

  final MethodChannel _channel;
  final String alias;

  @override
  Future<Uint8List> obtainKey() async {
    final key = await _channel.invokeMethod<Uint8List>('sealedCacheKey', {
      'alias': alias,
    });
    if (key == null || key.length != sealedCacheKeyLength) {
      throw StateError('Android Keystore returned an invalid cache key');
    }
    return key;
  }
}

/// Falls back to a process-only key, and then stays with it: a later switch
/// would leave the cache written meanwhile unreadable.
abstract class _PersistentSealedCacheKeyProvider
    implements SealedCacheKeyProvider {
  final _memory = MemorySealedCacheKeyProvider();
  var _useMemory = false;

  Future<Uint8List?> _persistentKey();

  @override
  Future<Uint8List> obtainKey() async {
    if (!_useMemory) {
      try {
        final key = await _persistentKey();
        if (key != null) return key;
        // No device key yet: nothing is sealed for this device either.
      } catch (error) {
        _useMemory = true;
        commonPrint.log(
          'sealed cache key is not persistent: ${error.runtimeType}',
          logLevel: LogLevel.warning,
        );
      }
    }
    return _memory.obtainKey();
  }
}

/// macOS and Linux: derived from the device key, which the keychain or keyring
/// already guards, so there is no second item to store or to be asked about.
/// Binding anew changes the key, and binding fetches the profile again.
class DerivedSealedCacheKeyProvider extends _PersistentSealedCacheKeyProvider {
  DerivedSealedCacheKeyProvider(this._deviceKey);

  final ExportableDeviceKey _deviceKey;

  static const _label = 'tianji sealed profile cache v1';

  @override
  Future<Uint8List?> _persistentKey() async {
    final scalar = await _deviceKey.exportPrivateScalar();
    if (scalar == null) return null;
    return Uint8List.fromList(
      crypto_hash.Hmac(
        crypto_hash.sha256,
        scalar,
      ).convert(_label.codeUnits).bytes,
    );
  }
}

/// Encrypts for the signed-in user. [unprotect] returns null for bytes this
/// user cannot open.
abstract interface class UserDataProtector {
  Uint8List protect(Uint8List data);

  Uint8List? unprotect(Uint8List data);
}

/// Windows: the device key cannot be exported, so a random key is kept in a
/// file only the signed-in user can decrypt.
class ProtectedFileSealedCacheKeyProvider
    extends _PersistentSealedCacheKeyProvider {
  ProtectedFileSealedCacheKeyProvider({
    UserDataProtector? protector,
    Future<String> Function()? rootDirectory,
  }) : _protector = protector ?? const DpapiProtector(),
       _rootDirectory = rootDirectory ?? (() => appPath.homeDirPath);

  final UserDataProtector _protector;
  final Future<String> Function() _rootDirectory;
  Future<Uint8List>? _key;

  @override
  Future<Uint8List?> _persistentKey() => _key ??= _load();

  Future<Uint8List> _load() async {
    final root = await _rootDirectory();
    final file = File(p.join(root, 'device_key', 'profile_cache.key'));
    if (await file.exists()) {
      final key = _protector.unprotect(await file.readAsBytes());
      if (key != null && key.length == sealedCacheKeyLength) return key;
    }
    final key = MemorySealedCacheKeyProvider._randomKey();
    await file.parent.create(recursive: true);
    final temp = File('${file.path}.tmp');
    await temp.writeAsBytes(_protector.protect(key), flush: true);
    await temp.rename(file.path);
    return key;
  }
}

class DpapiProtector implements UserDataProtector {
  const DpapiProtector();

  // CRYPTPROTECT_UI_FORBIDDEN
  static const _noUi = 0x1;

  @override
  Uint8List protect(Uint8List data) {
    final result = _call(
      data,
      (input, output) =>
          win32.CryptProtectData(input, null, null, null, _noUi, output).value,
    );
    if (result == null) throw StateError('CryptProtectData failed');
    return result;
  }

  @override
  Uint8List? unprotect(Uint8List data) => _call(
    data,
    (input, output) =>
        win32.CryptUnprotectData(input, null, null, null, _noUi, output).value,
  );

  Uint8List? _call(
    Uint8List data,
    bool Function(
      Pointer<win32.CRYPT_INTEGER_BLOB> input,
      Pointer<win32.CRYPT_INTEGER_BLOB> output,
    )
    run,
  ) => using((arena) {
    final bytes = arena<Uint8>(data.length);
    bytes.asTypedList(data.length).setAll(0, data);
    final input = arena<win32.CRYPT_INTEGER_BLOB>();
    input.ref
      ..cbData = data.length
      ..pbData = bytes;
    final output = arena<win32.CRYPT_INTEGER_BLOB>();
    if (!run(input, output)) return null;
    try {
      return Uint8List.fromList(
        output.ref.pbData.asTypedList(output.ref.cbData),
      );
    } finally {
      win32.LocalFree(win32.HLOCAL(output.ref.pbData.cast()));
    }
  });
}

SealedCacheKeyProvider createSealedCacheKeyProvider(
  DeviceKeyProvider deviceKey,
) {
  if (Platform.isAndroid) return AndroidSealedCacheKeyProvider();
  if (Platform.isWindows) return ProtectedFileSealedCacheKeyProvider();
  if (deviceKey is ExportableDeviceKey) {
    return DerivedSealedCacheKeyProvider(deviceKey as ExportableDeviceKey);
  }
  return MemorySealedCacheKeyProvider();
}
