import 'dart:convert';

import 'package:cryptography/cryptography.dart';

import 'remote_config.dart';

/// Original 32-byte Ed25519 public keys, base64, by signing key id.
const defaultRemoteConfigPublicKeys = <String, String>{
  'v1': '0qMo6akEiNknfSGfbRk9kLn5kCIgTlEgUTulxV9U14Y=',
};

const remoteConfigMaxLifetime = Duration(days: 7);

enum RemoteConfigRejection {
  malformed,
  unknownKid,
  badSignature,
  invalidPayload,
  unsupportedSchema,
  expired,
  lifetimeTooLong,
  installationMismatch,
}

class RemoteConfigVerification {
  const RemoteConfigVerification.accepted(RemoteConfig this.config)
    : rejection = null;

  const RemoteConfigVerification.rejected(RemoteConfigRejection this.rejection)
    : config = null;

  final RemoteConfig? config;
  final RemoteConfigRejection? rejection;

  bool get isAccepted => config != null;
}

/// Checks the signature over the decoded payload bytes and then the policy
/// rules. Rejection reasons are explicit so callers and tests can tell a
/// tampered byte from an expired window.
class RemoteConfigVerifier {
  RemoteConfigVerifier({
    this.publicKeys = defaultRemoteConfigPublicKeys,
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now;

  final Map<String, String> publicKeys;
  final DateTime Function() _clock;

  Future<RemoteConfigVerification> verify({
    required String? kid,
    required String? payload,
    required String? sig,
    String? installationId,
    DateTime? now,
  }) async {
    if (kid == null || payload == null || sig == null) {
      return const RemoteConfigVerification.rejected(
        RemoteConfigRejection.malformed,
      );
    }
    final rawKey = publicKeys[kid];
    if (rawKey == null) {
      return const RemoteConfigVerification.rejected(
        RemoteConfigRejection.unknownKid,
      );
    }
    final payloadBytes = _decodeBase64Url(payload);
    final signatureBytes = _decodeBase64Url(sig);
    if (payloadBytes == null || signatureBytes == null) {
      return const RemoteConfigVerification.rejected(
        RemoteConfigRejection.malformed,
      );
    }
    final List<int> publicKeyBytes;
    try {
      publicKeyBytes = base64.decode(rawKey);
    } catch (_) {
      return const RemoteConfigVerification.rejected(
        RemoteConfigRejection.unknownKid,
      );
    }
    final bool valid;
    try {
      valid = await Ed25519().verify(
        payloadBytes,
        signature: Signature(
          signatureBytes,
          publicKey: SimplePublicKey(publicKeyBytes, type: KeyPairType.ed25519),
        ),
      );
    } catch (_) {
      return const RemoteConfigVerification.rejected(
        RemoteConfigRejection.badSignature,
      );
    }
    if (!valid) {
      return const RemoteConfigVerification.rejected(
        RemoteConfigRejection.badSignature,
      );
    }
    final Object? decoded;
    try {
      decoded = json.decode(utf8.decode(payloadBytes));
    } catch (_) {
      return const RemoteConfigVerification.rejected(
        RemoteConfigRejection.invalidPayload,
      );
    }
    final config = RemoteConfig.fromJson(decoded);
    final violation = remoteConfigPolicyViolation(
      config,
      installationId: installationId,
      now: now ?? _clock(),
    );
    if (violation != null) {
      return RemoteConfigVerification.rejected(violation);
    }
    return RemoteConfigVerification.accepted(config);
  }
}

RemoteConfigRejection? remoteConfigPolicyViolation(
  RemoteConfig config, {
  required String? installationId,
  required DateTime now,
}) {
  if (config.schema != 1) return RemoteConfigRejection.unsupportedSchema;
  final issuedAt = config.issuedAt;
  final expiresAt = config.expiresAt;
  if (issuedAt == null || expiresAt == null) {
    return RemoteConfigRejection.invalidPayload;
  }
  if (expiresAt <= issuedAt) return RemoteConfigRejection.invalidPayload;
  if (expiresAt - issuedAt > remoteConfigMaxLifetime.inSeconds) {
    return RemoteConfigRejection.lifetimeTooLong;
  }
  final expiry = DateTime.fromMillisecondsSinceEpoch(
    expiresAt * 1000,
    isUtc: true,
  );
  if (!now.toUtc().isBefore(expiry)) return RemoteConfigRejection.expired;
  final expected = config.installationId;
  if (installationId != null &&
      expected != null &&
      expected.isNotEmpty &&
      expected != installationId) {
    return RemoteConfigRejection.installationMismatch;
  }
  return null;
}

List<int>? _decodeBase64Url(String value) {
  if (value.isEmpty) return null;
  var normalized = value.replaceAll('-', '+').replaceAll('_', '/');
  final remainder = normalized.length % 4;
  if (remainder == 1) return null;
  if (remainder != 0) {
    normalized = normalized.padRight(normalized.length + (4 - remainder), '=');
  }
  try {
    return base64.decode(normalized);
  } catch (_) {
    return null;
  }
}
