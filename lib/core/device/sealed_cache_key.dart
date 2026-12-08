import 'dart:io';
import 'dart:math';

import 'package:flutter/services.dart';

const sealedCacheKeyLength = 32;
const sealedCacheKeyAlias = 'tianji_profile_cache_wrap';

/// Supplies the 32-byte key the Core wraps a protected profile's cache with.
abstract interface class SealedCacheKeyProvider {
  Future<Uint8List> obtainKey();
}

/// Desktop has no system keystore integration yet, so the key lives only in
/// this process. A restart makes every earlier `.tjs` undecryptable, which the
/// app treats as "no cache" and fetches again; nothing is written to disk.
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

SealedCacheKeyProvider createSealedCacheKeyProvider() {
  if (Platform.isAndroid) {
    return AndroidSealedCacheKeyProvider();
  }
  return MemorySealedCacheKeyProvider();
}
