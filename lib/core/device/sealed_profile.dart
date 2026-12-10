import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:fl_clash/common/print.dart';
import 'package:fl_clash/core/device/device_binding.dart';
import 'package:fl_clash/core/device/sealed_cache_key.dart';
import 'package:fl_clash/core/interface.dart';
import 'package:fl_clash/models/models.dart';

/// A build can leave the assured line out with
/// `--dart-define=TJ_SEALED_PROFILE=false`.
const sealedProfileEnabled = bool.fromEnvironment(
  'TJ_SEALED_PROFILE',
  defaultValue: true,
);

/// How long an account without the assured line waits to learn that.
const sealedProbeTimeout = Duration(seconds: 8);

/// The sealed metadata to switch [profileSealed]'s profile to, or null to
/// update it the ordinary way. Residential exits and scenes cannot fully act on
/// a profile the app cannot read, so only an account with the assured line
/// moves to one, and for any other account a failed probe is no failure.
Future<SealedProfileMetadata?> probeSealedProfile({
  required bool profileSealed,
  required Future<SealedProfileMetadata> Function() fetch,
  Duration timeout = sealedProbeTimeout,
}) async {
  if (profileSealed) return fetch();
  try {
    final metadata = await fetch().timeout(timeout);
    return metadata.entitlement == 'assured' ? metadata : null;
  } catch (error) {
    commonPrint.log('[ASSURED] sealed probe failed, ordinary update: $error');
    return null;
  }
}

enum SealedProfileErrorKind {
  auth,
  clockSkew,
  rateLimited,
  unavailable,
  replay,
  network,
  unknown,
}

class SealedProfileException implements Exception {
  const SealedProfileException({
    required this.kind,
    required this.message,
    this.statusCode,
    this.code,
  });

  final SealedProfileErrorKind kind;
  final String message;
  final int? statusCode;
  final String? code;

  @override
  String toString() => message;
}

class SealedProfileMetadata {
  const SealedProfileMetadata({
    required this.entitlement,
    required this.subscriptionUserinfo,
    required this.refreshAfterSeconds,
    required this.issuedAt,
  });

  final String entitlement;
  final String subscriptionUserinfo;
  final int refreshAfterSeconds;
  final int issuedAt;

  factory SealedProfileMetadata.fromOpen(SealedOpenResult result) =>
      SealedProfileMetadata(
        entitlement: result.entitlement,
        subscriptionUserinfo: result.subscriptionUserinfo,
        refreshAfterSeconds: result.refreshAfterSeconds,
        issuedAt: result.issuedAt,
      );

  Duration? get refreshInterval =>
      refreshAfterSeconds > 0 ? Duration(seconds: refreshAfterSeconds) : null;
}

/// The three Core calls the sealed fetch needs, kept apart from the whole
/// handler interface so a test can stand in a tiny fake.
abstract interface class SealedCore {
  Future<void> setCacheKey(Uint8List key);

  Future<SealedBeginResult> begin();

  Future<SealedOpenResult> open(SealedOpenParams params);
}

class CoreSealedAdapter implements SealedCore {
  const CoreSealedAdapter(this._core);

  final CoreHandlerInterface _core;

  @override
  Future<void> setCacheKey(Uint8List key) => _core.setSealedCacheKey(key);

  @override
  Future<SealedBeginResult> begin() => _core.sealedBegin();

  @override
  Future<SealedOpenResult> open(SealedOpenParams params) =>
      _core.sealedOpen(params);
}

class SealedProfileService {
  SealedProfileService({
    required SealedCore core,
    required DeviceBindingTransport transport,
    required DeviceKeyProvider keyProvider,
    required SealedCacheKeyProvider cacheKeyProvider,
    DeviceBindingTransport? directTransport,
    bool Function()? proxied,
    this.hostCandidates,
    DateTime Function()? clock,
    Uint8List Function()? nonceGenerator,
    this.timeout = const Duration(seconds: 15),
  }) : _core = core,
       _transport = transport,
       _directTransport = directTransport,
       _proxied = proxied,
       _keyProvider = keyProvider,
       _cacheKeyProvider = cacheKeyProvider,
       _clock = clock ?? DateTime.now,
       _nonceGenerator = nonceGenerator ?? _randomNonce16;

  final SealedCore _core;
  final DeviceBindingTransport _transport;
  final DeviceBindingTransport? _directTransport;
  final bool Function()? _proxied;
  final DeviceKeyProvider _keyProvider;
  final SealedCacheKeyProvider _cacheKeyProvider;
  final List<String>? hostCandidates;
  final DateTime Function() _clock;
  final Uint8List Function() _nonceGenerator;
  final Duration timeout;

  static Uint8List _randomNonce16() {
    final random = Random.secure();
    return Uint8List.fromList(
      List<int>.generate(16, (_) => random.nextInt(256)),
    );
  }

  /// Every Core (re)start loses the key, so it is installed again before the
  /// first `sealed.open` or protected config load of each run.
  Future<void> ensureCacheKey() async {
    await _core.setCacheKey(await _cacheKeyProvider.obtainKey());
  }

  Future<SealedProfileMetadata> fetch({
    required String profileId,
    required String deviceId,
    List<String>? hosts,
  }) async {
    await ensureCacheKey();
    final candidates = resolveDeviceHostCandidates(hosts ?? hostCandidates);
    Object? lastError;
    // Connected without a working config, the app's own port answers nothing,
    // and this request is what would bring the config.
    final direct = _directTransport;
    final transports = [
      _transport,
      if (direct != null && (_proxied?.call() ?? false)) direct,
    ];
    for (final candidate in candidates) {
      for (final transport in transports) {
        try {
          return await _attemptWithReplayRetry(
            transport: transport,
            host: candidate.toLowerCase(),
            profileId: profileId,
            deviceId: deviceId,
          );
        } on SealedProfileException catch (error) {
          if (error.kind != SealedProfileErrorKind.network) rethrow;
          lastError = error;
        }
      }
    }
    throw SealedProfileException(
      kind: SealedProfileErrorKind.network,
      message: lastError?.toString() ?? 'sealed profile request failed',
    );
  }

  Future<SealedProfileMetadata> _attemptWithReplayRetry({
    required DeviceBindingTransport transport,
    required String host,
    required String profileId,
    required String deviceId,
  }) async {
    try {
      return await _attempt(transport, host, profileId, deviceId);
    } on _SealedReplay {
      try {
        return await _attempt(transport, host, profileId, deviceId);
      } on _SealedReplay {
        throw const SealedProfileException(
          kind: SealedProfileErrorKind.replay,
          message: 'sealed profile replay rejected twice',
          statusCode: HttpStatus.conflict,
        );
      }
    }
  }

  Future<SealedProfileMetadata> _attempt(
    DeviceBindingTransport transport,
    String host,
    String profileId,
    String deviceId,
  ) async {
    final begin = await _core.begin();
    final ts = _clock().toUtc().millisecondsSinceEpoch ~/ 1000;
    final nonce = base64UrlNoPad(_nonceGenerator());
    final signingInput = buildSealedRequestSigningInput(
      host: host,
      path: sealedProfilePath,
      deviceId: deviceId,
      tsSeconds: ts,
      nonceBase64Url: nonce,
      pubBase64Url: begin.pub,
    );
    final signature = await _keyProvider.signMessageSha256(
      Uint8List.fromList(utf8.encode(signingInput)),
    );

    final DeviceHttpResponse response;
    try {
      response = await transport.send(
        method: 'GET',
        endpoint: Uri(scheme: 'https', host: host, path: sealedProfilePath),
        headers: {
          'TJ-App-Ver': '1',
          'TJ-App-Device': deviceId,
          'TJ-App-Ts': ts.toString(),
          'TJ-App-Nonce': nonce,
          'TJ-App-Pub': begin.pub,
          'TJ-App-Sig': base64UrlNoPad(signature),
        },
        timeout: timeout,
      );
    } on SealedProfileException {
      rethrow;
    } catch (error) {
      if (!_isRetryable(error)) {
        throw SealedProfileException(
          kind: SealedProfileErrorKind.unknown,
          message: error.toString(),
        );
      }
      throw SealedProfileException(
        kind: SealedProfileErrorKind.network,
        message: error.toString(),
      );
    }

    final status = response.statusCode;
    if (status == HttpStatus.ok) {
      final bytes = response.bodyBytes;
      if (bytes == null || bytes.isEmpty) {
        throw const SealedProfileException(
          kind: SealedProfileErrorKind.unknown,
          message: 'sealed profile response is empty',
          statusCode: HttpStatus.ok,
        );
      }
      final opened = await _core.open(
        SealedOpenParams(
          session: begin.session,
          host: host,
          path: sealedProfilePath,
          deviceId: deviceId,
          ts: ts,
          nonce: nonce,
          envelope: base64UrlNoPad(bytes),
          profileId: profileId,
        ),
      );
      return SealedProfileMetadata.fromOpen(opened);
    }
    final code = _errorCode(response.body);
    if (status == HttpStatus.conflict) {
      throw const _SealedReplay();
    }
    if (status == HttpStatus.unauthorized) {
      if (code == 'clock_skew') {
        throw SealedProfileException(
          kind: SealedProfileErrorKind.clockSkew,
          message: 'sealed profile clock is out of sync',
          statusCode: status,
          code: code,
        );
      }
      throw SealedProfileException(
        kind: SealedProfileErrorKind.auth,
        message: code ?? 'sealed profile authentication failed',
        statusCode: status,
        code: code,
      );
    }
    if (status == HttpStatus.forbidden) {
      throw SealedProfileException(
        kind: SealedProfileErrorKind.auth,
        message: code ?? 'sealed profile access denied',
        statusCode: status,
        code: code,
      );
    }
    if (status == HttpStatus.tooManyRequests) {
      throw SealedProfileException(
        kind: SealedProfileErrorKind.rateLimited,
        message: code ?? 'sealed profile rate limited',
        statusCode: status,
        code: code,
      );
    }
    if (status == HttpStatus.serviceUnavailable) {
      throw SealedProfileException(
        kind: SealedProfileErrorKind.unavailable,
        message: code ?? 'sealed profile unavailable',
        statusCode: status,
        code: code,
      );
    }
    if (status >= 500) {
      throw SealedProfileException(
        kind: SealedProfileErrorKind.network,
        message: code ?? 'HTTP $status',
        statusCode: status,
        code: code,
      );
    }
    throw SealedProfileException(
      kind: SealedProfileErrorKind.unknown,
      message: code ?? 'HTTP $status',
      statusCode: status,
      code: code,
    );
  }

  String? _errorCode(String body) {
    if (body.trim().isEmpty) return null;
    try {
      final decoded = json.decode(body);
      if (decoded is Map) {
        final code = decoded['code'];
        if (code is String && code.isNotEmpty) return code;
      }
    } catch (_) {}
    return null;
  }

  bool _isRetryable(Object error) =>
      error is TimeoutException ||
      error is SocketException ||
      error is HandshakeException ||
      error is TlsException ||
      error is HttpException;
}

class _SealedReplay implements Exception {
  const _SealedReplay();
}
