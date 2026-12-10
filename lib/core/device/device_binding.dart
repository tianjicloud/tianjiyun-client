import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:crypto/crypto.dart' as crypto_hash;
import 'package:fl_clash/common/subscription_hosts.dart';
import 'package:fl_clash/core/device/app_integrity.dart';
import 'package:fl_clash/core/device/device_info.dart';
import 'package:fl_clash/core/traffic/auth.dart';
import 'package:flutter/services.dart';
import 'package:pointycastle/export.dart';

const deviceBindPath = '/s/tianji-client/devices/bind';
const deviceSelfPath = '/s/tianji-client/devices/self';
const deviceSelfInfoPath = '/s/tianji-client/devices/self/info';
const deviceRoutingPath = '/s/tianji-client/routing';
const sealedProfilePath = '/s/tianji-client/profile';

final _crockfordCodePattern = RegExp(r'^[0-9A-HJ-KM-NP-TV-Z]{8}$');

// ASN.1 DER prefix for SubjectPublicKeyInfo of an uncompressed ECDSA P-256 key.
const _p256SpkiPrefix = <int>[
  0x30,
  0x59,
  0x30,
  0x13,
  0x06,
  0x07,
  0x2a,
  0x86,
  0x48,
  0xce,
  0x3d,
  0x02,
  0x01,
  0x06,
  0x08,
  0x2a,
  0x86,
  0x48,
  0xce,
  0x3d,
  0x03,
  0x01,
  0x07,
  0x03,
  0x42,
  0x00,
  0x04,
];

String? normalizeBindingCode(String raw) {
  final cleaned = raw.replaceAll(RegExp(r'[\s-]+'), '').toUpperCase();
  if (!_crockfordCodePattern.hasMatch(cleaned)) return null;
  return cleaned;
}

String formatBindingCode(String normalizedCode) {
  if (normalizedCode.length != 8) return normalizedCode;
  return '${normalizedCode.substring(0, 4)}-${normalizedCode.substring(4)}';
}

String? parseBindingCodeInput(String raw) {
  final trimmed = raw.trim();
  if (trimmed.isEmpty) return null;
  final uri = Uri.tryParse(trimmed);
  if (uri != null &&
      uri.scheme.toLowerCase() == 'tianji' &&
      uri.host.toLowerCase() == 'bind') {
    final codeParam = uri.queryParameters['code'];
    if (codeParam == null) return null;
    return normalizeBindingCode(codeParam);
  }
  return normalizeBindingCode(trimmed);
}

Uint8List bindingAttestationChallenge(String normalizedCode) {
  final digest = crypto_hash.sha256.convert(
    utf8.encode('TJ-BIND-1\n$normalizedCode'),
  );
  return Uint8List.fromList(digest.bytes);
}

String base64UrlNoPad(List<int> bytes) =>
    base64Url.encode(bytes).replaceAll('=', '');

/// The host pool the device endpoints try in order. Both the device API and
/// the sealed-profile endpoint resolve it here so they stay on the same hosts.
List<String> resolveDeviceHostCandidates(List<String>? hostCandidates) {
  if (hostCandidates != null && hostCandidates.isNotEmpty) {
    return hostCandidates;
  }
  final remote = remoteSubscriptionHosts?.call();
  if (remote != null && remote.isNotEmpty) {
    return [
      for (final entry in remote)
        if (Uri.tryParse(
              entry.contains('://') ? entry : 'https://$entry',
            )?.host.isNotEmpty ==
            true)
          Uri.parse(
            entry.contains('://') ? entry : 'https://$entry',
          ).host.toLowerCase(),
    ];
  }
  return tianjiTrafficHosts.toList(growable: false);
}

String buildBindSigningInput({
  required String normalizedCode,
  required String platform,
  required String spkiBase64Url,
}) {
  return [
    'TJ-BIND-1',
    normalizedCode,
    platform.toLowerCase(),
    spkiBase64Url,
  ].join('\n');
}

String buildDeviceRequestSigningInput({
  required String method,
  required String host,
  required String path,
  required String deviceId,
  required int tsSeconds,
  required String nonceBase64Url,
}) {
  return [
    'TJ-DEV-1',
    method.toUpperCase(),
    host.toLowerCase(),
    path,
    deviceId,
    tsSeconds.toString(),
    nonceBase64Url,
  ].join('\n');
}

/// The separate request contract of the sealed-profile endpoint. It changes
/// with the server side independently of the device API above.
String buildSealedRequestSigningInput({
  required String host,
  required String path,
  required String deviceId,
  required int tsSeconds,
  required String nonceBase64Url,
  required String pubBase64Url,
}) {
  return [
    'TJ-SUB-1',
    'GET',
    host.toLowerCase(),
    path,
    deviceId,
    tsSeconds.toString(),
    nonceBase64Url,
    pubBase64Url,
  ].join('\n');
}

Uint8List encodeP256SpkiDer(List<int> x, List<int> y) {
  if (x.length != 32 || y.length != 32) {
    throw ArgumentError('P-256 coordinates must be 32 bytes each');
  }
  return Uint8List.fromList([..._p256SpkiPrefix, ...x, ...y]);
}

Uint8List encodeEcdsaDerSignature(List<int> rawRS) {
  if (rawRS.length != 64) {
    throw ArgumentError('P-256 raw signature must be 64 bytes');
  }
  final r = _derInteger(rawRS.sublist(0, 32));
  final s = _derInteger(rawRS.sublist(32, 64));
  final body = <int>[...r, ...s];
  return Uint8List.fromList([0x30, body.length, ...body]);
}

List<int> _derInteger(List<int> raw) {
  var start = 0;
  while (start < raw.length - 1 && raw[start] == 0) {
    start++;
  }
  final trimmed = raw.sublist(start);
  final needsZero = (trimmed.first & 0x80) != 0;
  final payload = needsZero ? [0x00, ...trimmed] : trimmed;
  return [0x02, payload.length, ...payload];
}

enum DeviceKeyProtectionLevel { strongBox, tee, hardware, osKeystore, software }

class DeviceKeyMaterial {
  const DeviceKeyMaterial({
    required this.spkiDer,
    required this.attestationChainDer,
    required this.protectionLevel,
  });

  final Uint8List spkiDer;
  final List<Uint8List> attestationChainDer;
  final DeviceKeyProtectionLevel protectionLevel;
}

abstract interface class DeviceKeyProvider {
  Future<bool> hasKey();

  Future<DeviceKeyMaterial> ensureKey({
    required Uint8List attestationChallenge,
  });

  Future<Uint8List> signMessageSha256(Uint8List message);

  Future<void> deleteKey();
}

/// A key provider whose private scalar can leave the process, so the Go core
/// can sign the device-auth handshake itself. A hardware keystore must not
/// implement this; it signs through a callback instead.
abstract interface class ExportableDeviceKey {
  Future<Uint8List?> exportPrivateScalar();
}

abstract interface class SoftwareKeyStore {
  Future<Map<String, String>?> read();
  Future<void> write(Map<String, String> keyJson);
  Future<void> clear();
}

final _p256Domain = ECDomainParameters('secp256r1');

Uint8List _bigIntToBytes32(BigInt value) {
  final out = Uint8List(32);
  var v = value;
  for (var i = 31; i >= 0; i--) {
    out[i] = (v & BigInt.from(0xff)).toInt();
    v >>= 8;
  }
  return out;
}

BigInt _bytesToBigInt(List<int> bytes) {
  var out = BigInt.zero;
  for (final b in bytes) {
    out = (out << 8) | BigInt.from(b);
  }
  return out;
}

class P256SoftwareKey {
  P256SoftwareKey._({required this.d, required this.x, required this.y});

  factory P256SoftwareKey.generate() {
    final random = FortunaRandom();
    final seed = Random.secure();
    random.seed(
      KeyParameter(
        Uint8List.fromList(List<int>.generate(32, (_) => seed.nextInt(256))),
      ),
    );
    final generator = ECKeyGenerator()
      ..init(
        ParametersWithRandom(ECKeyGeneratorParameters(_p256Domain), random),
      );
    final pair = generator.generateKeyPair();
    final publicKey = pair.publicKey as ECPublicKey;
    return P256SoftwareKey._(
      d: (pair.privateKey as ECPrivateKey).d!,
      x: publicKey.Q!.x!.toBigInteger()!,
      y: publicKey.Q!.y!.toBigInteger()!,
    );
  }

  factory P256SoftwareKey.fromPrivate(BigInt d) {
    final publicKey = _p256Domain.G * d;
    return P256SoftwareKey._(
      d: d,
      x: publicKey!.x!.toBigInteger()!,
      y: publicKey.y!.toBigInteger()!,
    );
  }

  factory P256SoftwareKey.fromStored({
    required BigInt d,
    required BigInt x,
    required BigInt y,
  }) {
    return P256SoftwareKey._(d: d, x: x, y: y);
  }

  final BigInt d;
  final BigInt x;
  final BigInt y;

  Uint8List get spkiDer =>
      encodeP256SpkiDer(_bigIntToBytes32(x), _bigIntToBytes32(y));

  Uint8List signSha256Der(List<int> message) =>
      _signDer(SHA256Digest(), message);

  // Signs an already-hashed 32-byte digest without hashing again, for the
  // TLS 1.3 CertificateVerify the device-auth layer delegates here.
  Uint8List signDigestDer(List<int> digest) => _signDer(null, digest);

  Uint8List _signDer(Digest? hash, List<int> input) {
    final signer = ECDSASigner(hash, HMac(SHA256Digest(), 64))
      ..init(
        true,
        PrivateKeyParameter<ECPrivateKey>(ECPrivateKey(d, _p256Domain)),
      );
    final signature =
        signer.generateSignature(Uint8List.fromList(input)) as ECSignature;
    return encodeEcdsaDerSignature([
      ..._bigIntToBytes32(signature.r),
      ..._bigIntToBytes32(signature.s),
    ]);
  }
}

// TODO(device-key): wire Windows CNG/TPM and macOS Keychain (after Developer ID
// signing). Linux uses Secret Service (SecretServiceKeyStore); where no keyring
// is reachable the key stays in a 0600 file and reports software protection.
class SoftwareDeviceKeyProvider
    implements DeviceKeyProvider, ExportableDeviceKey, BoundKeyReader {
  SoftwareDeviceKeyProvider({
    required this.store,
    this.protectionLevel = DeviceKeyProtectionLevel.software,
  });

  final SoftwareKeyStore store;
  final DeviceKeyProtectionLevel protectionLevel;

  @override
  Future<bool> hasKey() async {
    try {
      return await store.read() != null;
    } catch (_) {
      return false;
    }
  }

  @override
  Future<DeviceKeyMaterial> ensureKey({
    required Uint8List attestationChallenge,
  }) async {
    final key = await _loadOrCreateKey();
    return DeviceKeyMaterial(
      spkiDer: key.spkiDer,
      attestationChainDer: const [],
      protectionLevel: protectionLevel,
    );
  }

  // Signing never creates a key: only binding may (through ensureKey). A
  // store that fails to read (a locked keyring) must not be taken for an
  // empty one, or a new key would silently replace the bound key.
  @override
  Future<Uint8List> signMessageSha256(Uint8List message) async {
    final key = await _loadBound();
    return key.signSha256Der(message);
  }

  @override
  Future<Uint8List> publicKeySpki() async => (await _loadBound()).spkiDer;

  @override
  Future<void> deleteKey() => store.clear();

  Future<P256SoftwareKey> _loadBound() async {
    final saved = await store.read();
    if (saved == null) {
      throw const DeviceBindingException(
        kind: DeviceBindingErrorKind.unknown,
        message: 'no bound device key could be read',
      );
    }
    return _fromSaved(saved);
  }

  P256SoftwareKey _fromSaved(Map<String, String> saved) =>
      P256SoftwareKey.fromStored(
        d: _bytesToBigInt(base64Decode(saved['d']!)),
        x: _bytesToBigInt(base64Decode(saved['x']!)),
        y: _bytesToBigInt(base64Decode(saved['y']!)),
      );

  @override
  Future<Uint8List?> exportPrivateScalar() async {
    final saved = await store.read();
    final d = saved?['d'];
    return d == null ? null : base64Decode(d);
  }

  Future<P256SoftwareKey> _loadOrCreateKey() async {
    final saved = await store.read();
    if (saved != null) return _fromSaved(saved);
    final generated = P256SoftwareKey.generate();
    await store.write({
      'd': base64Encode(_bigIntToBytes32(generated.d)),
      'x': base64Encode(_bigIntToBytes32(generated.x)),
      'y': base64Encode(_bigIntToBytes32(generated.y)),
    });
    return generated;
  }
}

/// A provider whose bound public key can be read without touching the key;
/// [DeviceKeyProvider.ensureKey] on a hardware keystore replaces it.
abstract interface class BoundKeyReader {
  Future<Uint8List> publicKeySpki();
}

/// A provider whose device-auth signing goes through a platform keystore
/// alias instead of an exported scalar. Windows returns null while the bound
/// key is still the legacy file key, because the core then signs with the
/// exported scalar.
abstract interface class AliasSignedDeviceKey {
  Future<String?> platformKeyAlias();
}

/// A provider that can mint a replacement for a key the server still holds
/// (a reinstall keeps the machine KSP key but loses the local binding).
abstract interface class ReplaceableDeviceKey {
  Future<void> prepareReplacement();
}

class AndroidKeystoreDeviceKeyProvider
    implements DeviceKeyProvider, BoundKeyReader, AliasSignedDeviceKey {
  AndroidKeystoreDeviceKeyProvider({
    MethodChannel? channel,
    this.alias = 'tianji_device_auth_p256',
  }) : _channel = channel ?? const MethodChannel('com.follow.clash/device_key');

  final MethodChannel _channel;
  final String alias;

  @override
  Future<bool> hasKey() async =>
      await _channel.invokeMethod<bool>('hasKey', {'alias': alias}) ?? false;

  @override
  Future<DeviceKeyMaterial> ensureKey({
    required Uint8List attestationChallenge,
  }) async {
    final result = await _channel.invokeMapMethod<String, dynamic>(
      'generateAttestedKey',
      {'alias': alias, 'challenge': attestationChallenge},
    );
    if (result == null) {
      throw const DeviceBindingException(
        kind: DeviceBindingErrorKind.unknown,
        message: 'Android Keystore returned null key material',
      );
    }
    final spki = result['spki'] as Uint8List;
    final rawChain = (result['chain'] as List).cast<Uint8List>();
    final protectionLevel = switch (result['level']) {
      'strongbox' => DeviceKeyProtectionLevel.strongBox,
      'tee' => DeviceKeyProtectionLevel.tee,
      'software' => DeviceKeyProtectionLevel.software,
      _ =>
        result['strongBox'] == true
            ? DeviceKeyProtectionLevel.strongBox
            : DeviceKeyProtectionLevel.tee,
    };
    return DeviceKeyMaterial(
      spkiDer: spki,
      attestationChainDer: rawChain,
      protectionLevel: protectionLevel,
    );
  }

  @override
  Future<Uint8List> signMessageSha256(Uint8List message) async {
    final sig = await _channel.invokeMethod<Uint8List>('signMessageSha256', {
      'alias': alias,
      'message': message,
    });
    if (sig == null || sig.isEmpty) {
      throw const DeviceBindingException(
        kind: DeviceBindingErrorKind.unknown,
        message: 'Android Keystore returned empty signature',
      );
    }
    return sig;
  }

  @override
  Future<void> deleteKey() async {
    await _channel.invokeMethod<void>('deleteKey', {'alias': alias});
  }

  @override
  Future<Uint8List> publicKeySpki() async {
    final spki = await _channel.invokeMethod<Uint8List>('publicKey', {
      'alias': alias,
    });
    if (spki == null || spki.isEmpty) {
      throw const DeviceBindingException(
        kind: DeviceBindingErrorKind.unknown,
        message: 'Android Keystore has no bound device key',
      );
    }
    return spki;
  }

  @override
  Future<String?> platformKeyAlias() async => alias;
}

enum DeviceBindingErrorKind {
  codeInvalid,
  deviceLimit,
  keyInUse,
  rateLimited,
  invalidSignature,
  deviceRevoked,
  replay,
  network,
  adminRequired,
  unknown,
}

class DeviceBindingException implements Exception {
  const DeviceBindingException({
    required this.kind,
    required this.message,
    this.statusCode,
    this.used,
    this.limit,
  });

  final DeviceBindingErrorKind kind;
  final String message;
  final int? statusCode;
  final int? used;
  final int? limit;

  @override
  String toString() => message;
}

class DeviceBindResult {
  const DeviceBindResult({
    required this.deviceId,
    required this.subscriptionUrl,
    required this.limit,
    required this.used,
  });

  final String deviceId;
  final String subscriptionUrl;
  final int limit;
  final int used;
}

class DeviceHttpResponse {
  const DeviceHttpResponse({
    required this.statusCode,
    required this.body,
    this.bodyBytes,
  });

  final int statusCode;
  final String body;

  /// Set by [HttpDeviceBindingTransport] so a binary body can be read without
  /// round-tripping it through UTF-8.
  final Uint8List? bodyBytes;
}

abstract interface class DeviceBindingTransport {
  Future<DeviceHttpResponse> send({
    required String method,
    required Uri endpoint,
    required Map<String, String> headers,
    List<int>? body,
    required Duration timeout,
  });
}

class HttpDeviceBindingTransport implements DeviceBindingTransport {
  const HttpDeviceBindingTransport({this.direct = false});

  /// Skips the app's own proxy port even while it is connected.
  final bool direct;

  @override
  Future<DeviceHttpResponse> send({
    required String method,
    required Uri endpoint,
    required Map<String, String> headers,
    List<int>? body,
    required Duration timeout,
  }) async {
    final client = HttpClient()..connectionTimeout = timeout;
    if (direct) client.findProxy = (_) => 'DIRECT';
    try {
      final request = await client.openUrl(method, endpoint).timeout(timeout);
      request.followRedirects = false;
      request.headers.set(HttpHeaders.acceptHeader, ContentType.json.mimeType);
      request.headers.set(HttpHeaders.cacheControlHeader, 'no-store');
      for (final entry in headers.entries) {
        request.headers.set(entry.key, entry.value);
      }
      if (body != null) {
        request.headers.contentType = ContentType.json;
        request.contentLength = body.length;
        request.add(body);
      }
      final response = await request.close().timeout(timeout);
      final bytes = await response
          .fold<List<int>>(<int>[], (acc, chunk) {
            acc.addAll(chunk);
            if (acc.length > 64 * 1024) {
              throw const DeviceBindingException(
                kind: DeviceBindingErrorKind.unknown,
                message: 'device API response too large',
              );
            }
            return acc;
          })
          .timeout(timeout);
      return DeviceHttpResponse(
        statusCode: response.statusCode,
        body: utf8.decode(bytes, allowMalformed: true),
        bodyBytes: Uint8List.fromList(bytes),
      );
    } finally {
      client.close(force: true);
    }
  }
}

String _keyProtectionFor(String platform, DeviceKeyMaterial material) {
  return switch (material.protectionLevel) {
    DeviceKeyProtectionLevel.strongBox => 'strongbox',
    DeviceKeyProtectionLevel.tee || DeviceKeyProtectionLevel.hardware => 'tee',
    DeviceKeyProtectionLevel.osKeystore => 'os_keystore',
    DeviceKeyProtectionLevel.software => 'software_file',
  };
}

class DeviceBindingClient {
  DeviceBindingClient({
    DeviceBindingTransport? transport,
    DateTime Function()? clock,
    Uint8List Function()? nonceGenerator,
    AppIntegrityProbe? integrityProbe,
    this.timeout = const Duration(seconds: 15),
  }) : _transport = transport ?? const HttpDeviceBindingTransport(),
       _clock = clock ?? DateTime.now,
       _nonceGenerator = nonceGenerator ?? _randomNonce16,
       _integrityProbe = integrityProbe;

  final DeviceBindingTransport _transport;
  final DateTime Function() _clock;
  final Uint8List Function() _nonceGenerator;
  final AppIntegrityProbe? _integrityProbe;
  final Duration timeout;

  static Uint8List _randomNonce16() {
    final rng = Random.secure();
    return Uint8List.fromList(List<int>.generate(16, (_) => rng.nextInt(256)));
  }

  Future<String?> _integrityHeaderValue() async {
    final probe = _integrityProbe;
    if (probe == null) return null;
    try {
      final report = await probe.evaluate();
      return report?.toHeaderValue();
    } catch (_) {
      return null;
    }
  }

  List<String> _resolveHosts(List<String>? hostCandidates) {
    return resolveDeviceHostCandidates(hostCandidates);
  }

  Future<DeviceHttpResponse> signedRequest({
    required String method,
    required String path,
    required String deviceId,
    required DeviceKeyProvider keyProvider,
    List<String>? hostCandidates,
    List<int>? body,
  }) async {
    final hosts = _resolveHosts(hostCandidates);
    Object? lastTransportError;
    for (var i = 0; i < hosts.length; i++) {
      final host = hosts[i].toLowerCase();
      final ts = _clock().toUtc().millisecondsSinceEpoch ~/ 1000;
      final nonce = base64UrlNoPad(_nonceGenerator());
      final signingInput = buildDeviceRequestSigningInput(
        method: method,
        host: host,
        path: path,
        deviceId: deviceId,
        tsSeconds: ts,
        nonceBase64Url: nonce,
      );
      final sigDer = await keyProvider.signMessageSha256(
        Uint8List.fromList(utf8.encode(signingInput)),
      );
      final headers = <String, String>{
        'TJ-App-Ver': '1',
        'TJ-App-Device': deviceId,
        'TJ-App-Ts': ts.toString(),
        'TJ-App-Nonce': nonce,
        'TJ-App-Sig': base64UrlNoPad(sigDer),
      };
      final integrity = await _integrityHeaderValue();
      if (integrity != null) headers[appIntegrityHeader] = integrity;
      try {
        final response = await _transport.send(
          method: method,
          endpoint: Uri(scheme: 'https', host: host, path: path),
          headers: headers,
          body: body,
          timeout: timeout,
        );
        if (response.statusCode >= 500 && i < hosts.length - 1) continue;
        return response;
      } on DeviceBindingException {
        rethrow;
      } catch (error) {
        lastTransportError = error;
        if (i == hosts.length - 1 || !_isRetryable(error)) {
          throw DeviceBindingException(
            kind: DeviceBindingErrorKind.network,
            message: error.toString(),
          );
        }
      }
    }
    throw DeviceBindingException(
      kind: DeviceBindingErrorKind.network,
      message: lastTransportError?.toString() ?? 'device request failed',
    );
  }

  Future<DeviceBindResult> bind({
    required String rawCode,
    required String platform,
    required String deviceName,
    required String appVersion,
    required DeviceKeyProvider keyProvider,
    List<String>? hostCandidates,
    DeviceInfo? deviceInfo,
  }) async {
    final code = normalizeBindingCode(rawCode);
    if (code == null) {
      throw const DeviceBindingException(
        kind: DeviceBindingErrorKind.codeInvalid,
        message: 'invalid binding code format',
        statusCode: HttpStatus.notFound,
      );
    }
    Future<DeviceBindResult> attempt() async {
      final challenge = bindingAttestationChallenge(code);
      final material = await keyProvider.ensureKey(
        attestationChallenge: challenge,
      );
      final spkiB64 = base64UrlNoPad(material.spkiDer);
      final signingInput = buildBindSigningInput(
        normalizedCode: code,
        platform: platform,
        spkiBase64Url: spkiB64,
      );
      final sigDer = await keyProvider.signMessageSha256(
        Uint8List.fromList(utf8.encode(signingInput)),
      );
      final safeName = deviceName.trim().isEmpty
          ? platform
          : (deviceName.trim().length > 64
                ? deviceName.trim().substring(0, 64)
                : deviceName.trim());
      final info = deviceInfo?.toJson();
      final payload = utf8.encode(
        json.encode({
          'v': 1,
          'code': code,
          'platform': platform.toLowerCase(),
          'name': safeName,
          'app_version': appVersion,
          'spki': spkiB64,
          'sig': base64UrlNoPad(sigDer),
          'key_protection': _keyProtectionFor(platform, material),
          'attestation_chain': [
            for (final cert in material.attestationChainDer)
              base64UrlNoPad(cert),
          ],
          if (info != null && info.isNotEmpty) 'device_info': info,
        }),
      );
      return _sendBind(payload, hostCandidates);
    }

    try {
      return await attempt();
    } on DeviceBindingException catch (error) {
      // A clean reinstall loses the local binding but keeps the machine key;
      // the server still holds it and answers key_in_use. Mint a fresh key and
      // retry exactly once. Other platforms keep their original behavior.
      if (error.kind == DeviceBindingErrorKind.keyInUse &&
          keyProvider is ReplaceableDeviceKey) {
        await (keyProvider as ReplaceableDeviceKey).prepareReplacement();
        return attempt();
      }
      rethrow;
    }
  }

  Future<DeviceBindResult> _sendBind(
    List<int> payload,
    List<String>? hostCandidates,
  ) async {
    final hosts = _resolveHosts(hostCandidates);
    Object? lastTransportError;
    for (var i = 0; i < hosts.length; i++) {
      final endpoint = Uri(
        scheme: 'https',
        host: hosts[i],
        path: deviceBindPath,
      );
      try {
        final response = await _transport.send(
          method: 'POST',
          endpoint: endpoint,
          headers: const {},
          body: payload,
          timeout: timeout,
        );
        if (response.statusCode >= 500 && i < hosts.length - 1) {
          continue;
        }
        return _parseBindResponse(response);
      } on DeviceBindingException {
        rethrow;
      } catch (error) {
        lastTransportError = error;
        if (i == hosts.length - 1 || !_isRetryable(error)) {
          throw DeviceBindingException(
            kind: DeviceBindingErrorKind.network,
            message: error.toString(),
          );
        }
      }
    }
    throw DeviceBindingException(
      kind: DeviceBindingErrorKind.network,
      message: lastTransportError?.toString() ?? 'bind failed',
    );
  }

  Future<bool> reportDeviceInfo({
    required String deviceId,
    required DeviceKeyProvider keyProvider,
    required DeviceInfo deviceInfo,
    List<String>? hostCandidates,
  }) async {
    final info = deviceInfo.toJson();
    if (info.isEmpty) return false;
    final response = await signedRequest(
      method: 'PUT',
      path: deviceSelfInfoPath,
      deviceId: deviceId,
      keyProvider: keyProvider,
      hostCandidates: hostCandidates,
      body: utf8.encode(json.encode({'v': 1, 'device_info': info})),
    );
    return response.statusCode == HttpStatus.ok;
  }

  Future<bool> unbindSelf({
    required String deviceId,
    required DeviceKeyProvider keyProvider,
    List<String>? hostCandidates,
  }) async {
    final response = await signedRequest(
      method: 'DELETE',
      path: deviceSelfPath,
      deviceId: deviceId,
      keyProvider: keyProvider,
      hostCandidates: hostCandidates,
    );
    return _parseUnbindResponse(response);
  }

  DeviceBindResult _parseBindResponse(DeviceHttpResponse response) {
    final body = _tryDecodeMap(response.body);
    if (response.statusCode == HttpStatus.ok) {
      final deviceId = body?['device_id'];
      final subscriptionUrl = body?['subscription_url'];
      final limit = body?['limit'];
      final used = body?['used'];
      if (deviceId is! String ||
          deviceId.isEmpty ||
          subscriptionUrl is! String ||
          subscriptionUrl.isEmpty) {
        throw const DeviceBindingException(
          kind: DeviceBindingErrorKind.unknown,
          message: 'malformed bind response',
        );
      }
      return DeviceBindResult(
        deviceId: deviceId,
        subscriptionUrl: subscriptionUrl,
        limit: limit is int ? limit : 0,
        used: used is int ? used : 0,
      );
    }
    final code = body?['code']?.toString();
    final msg = body?['message']?.toString() ?? 'HTTP ${response.statusCode}';
    switch (response.statusCode) {
      case HttpStatus.notFound:
        throw DeviceBindingException(
          kind: DeviceBindingErrorKind.codeInvalid,
          message: msg,
          statusCode: response.statusCode,
        );
      case HttpStatus.conflict:
        // key_in_use is not the device limit: the server still recognises this
        // machine key from an earlier install. Report it separately so the
        // Windows flow can replace the key instead of telling the user the
        // device list is full.
        if (code == 'key_in_use') {
          throw DeviceBindingException(
            kind: DeviceBindingErrorKind.keyInUse,
            message: msg,
            statusCode: response.statusCode,
          );
        }
        throw DeviceBindingException(
          kind: DeviceBindingErrorKind.deviceLimit,
          message: msg,
          statusCode: response.statusCode,
          used: body?['used'] is int ? body!['used'] as int : null,
          limit: body?['limit'] is int ? body!['limit'] as int : null,
        );
      case HttpStatus.tooManyRequests:
        throw DeviceBindingException(
          kind: DeviceBindingErrorKind.rateLimited,
          message: msg,
          statusCode: response.statusCode,
        );
      case HttpStatus.unauthorized:
        throw DeviceBindingException(
          kind: code == 'device_revoked'
              ? DeviceBindingErrorKind.deviceRevoked
              : DeviceBindingErrorKind.invalidSignature,
          message: msg,
          statusCode: response.statusCode,
        );
      default:
        throw DeviceBindingException(
          kind: DeviceBindingErrorKind.unknown,
          message: msg,
          statusCode: response.statusCode,
        );
    }
  }

  bool _parseUnbindResponse(DeviceHttpResponse response) {
    final body = _tryDecodeMap(response.body);
    if (response.statusCode == HttpStatus.ok) {
      return body?['revoked'] != false;
    }
    final code = body?['code']?.toString();
    final msg = body?['message']?.toString() ?? 'HTTP ${response.statusCode}';
    if (response.statusCode == HttpStatus.unauthorized &&
        code == 'device_revoked') {
      return true;
    }
    if (response.statusCode == HttpStatus.unauthorized) {
      throw DeviceBindingException(
        kind: DeviceBindingErrorKind.invalidSignature,
        message: msg,
        statusCode: response.statusCode,
      );
    }
    if (response.statusCode == HttpStatus.conflict) {
      throw DeviceBindingException(
        kind: DeviceBindingErrorKind.replay,
        message: msg,
        statusCode: response.statusCode,
      );
    }
    throw DeviceBindingException(
      kind: DeviceBindingErrorKind.unknown,
      message: msg,
      statusCode: response.statusCode,
    );
  }

  Map<String, dynamic>? _tryDecodeMap(String raw) {
    if (raw.trim().isEmpty) return null;
    try {
      final decoded = json.decode(raw);
      return decoded is Map<String, dynamic> ? decoded : null;
    } catch (_) {
      return null;
    }
  }

  bool _isRetryable(Object error) =>
      error is TimeoutException ||
      error is SocketException ||
      error is HandshakeException ||
      error is TlsException ||
      error is HttpException;
}
