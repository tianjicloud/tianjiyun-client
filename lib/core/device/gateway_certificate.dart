import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:fl_clash/common/path.dart';
import 'package:fl_clash/core/device/device_binding.dart';
import 'package:path/path.dart' as p;

const gatewayCertificatePath = '/s/tianji-client/devices/gateway-certificate';
const _gatewayCertificateFileName = 'gateway_certificate.json';

/// Certificates last 24 hours; this is the slack before expiry to renew in.
const gatewayCertificateRenewWindow = Duration(hours: 8);

enum GatewayCertificateOutcome {
  issued,

  /// The server refused to certify a key that is not hardware-backed; desktop
  /// stays here until a system keystore holds the key.
  notConfigured,
  authFailed,
  retryLater,
  network,
}

class GatewayCertificate {
  const GatewayCertificate({
    required this.pem,
    required this.notAfter,
    required this.ca,
    this.deviceId,
  });

  final String pem;
  final DateTime notAfter;
  final List<String> ca;

  /// The bound device the certificate was issued to; a rebind issues a new
  /// device ID, and the old certificate is then useless at the gateway.
  final String? deviceId;

  bool needsRenewal({DateTime? now}) {
    final moment = now ?? DateTime.now();
    return !notAfter.isAfter(moment.add(gatewayCertificateRenewWindow));
  }

  Map<String, dynamic> toJson() => {
    'pem': pem,
    'not_after': notAfter.toUtc().toIso8601String(),
    'ca': ca,
    'device_id': ?deviceId,
  };

  factory GatewayCertificate.fromJson(Map<String, dynamic> json) =>
      GatewayCertificate(
        pem: json['pem'] as String,
        notAfter: DateTime.parse(json['not_after'] as String),
        ca: [for (final entry in (json['ca'] as List? ?? [])) entry as String],
        deviceId: json['device_id'] as String?,
      );
}

class GatewayCertificateResult {
  const GatewayCertificateResult(this.outcome, [this.certificate, this.code]);

  final GatewayCertificateOutcome outcome;
  final GatewayCertificate? certificate;
  final String? code;
}

/// A public-key certificate is not a secret, so it is stored in plain text.
class GatewayCertificateStore {
  GatewayCertificateStore({Future<String> Function()? rootDirectory})
    : _rootDirectory = rootDirectory ?? (() => appPath.homeDirPath);

  final Future<String> Function() _rootDirectory;

  Future<File> _file() async {
    final root = await _rootDirectory();
    return File(p.join(root, 'device_key', _gatewayCertificateFileName));
  }

  Future<GatewayCertificate?> read() async {
    try {
      final file = await _file();
      if (!await file.exists()) return null;
      final decoded = json.decode(await file.readAsString());
      if (decoded is! Map) return null;
      return GatewayCertificate.fromJson(Map<String, dynamic>.from(decoded));
    } catch (_) {
      return null;
    }
  }

  Future<void> write(GatewayCertificate certificate) async {
    final file = await _file();
    await file.parent.create(recursive: true);
    await file.writeAsString(json.encode(certificate.toJson()), flush: true);
  }

  Future<void> clear() async {
    final file = await _file();
    if (await file.exists()) await file.delete();
  }
}

class GatewayCertificateService {
  GatewayCertificateService({
    required DeviceBindingClient bindingClient,
    required DeviceKeyProvider keyProvider,
    required GatewayCertificateStore store,
    List<String>? hostCandidates,
  }) : _bindingClient = bindingClient,
       _keyProvider = keyProvider,
       _store = store,
       _hostCandidates = hostCandidates;

  final DeviceBindingClient _bindingClient;
  final DeviceKeyProvider _keyProvider;
  final GatewayCertificateStore _store;
  final List<String>? _hostCandidates;

  Future<GatewayCertificate?> current() => _store.read();

  /// Fetches a certificate for [deviceId] and, when issued, stores it.
  Future<GatewayCertificateResult> obtain({required String deviceId}) async {
    // The key is already bound; the challenge only feeds an attestation chain
    // this request does not send, so a zero challenge is enough to read back
    // the subject public key.
    // A hardware keystore replaces its key on ensureKey, which would unbind
    // the device; read the bound key there instead.
    final keyProvider = _keyProvider;
    final Uint8List spkiDer;
    if (keyProvider is BoundKeyReader) {
      spkiDer = await (keyProvider as BoundKeyReader).publicKeySpki();
    } else {
      final material = await keyProvider.ensureKey(
        attestationChallenge: Uint8List(32),
      );
      spkiDer = material.spkiDer;
    }
    final csr = await buildCertificationRequestDer(
      spkiDer: spkiDer,
      commonName: deviceId,
      sign: _keyProvider.signMessageSha256,
    );
    final body = utf8.encode(json.encode({'csr': base64UrlNoPad(csr)}));

    final DeviceHttpResponse response;
    try {
      response = await _bindingClient.signedRequest(
        method: 'POST',
        path: gatewayCertificatePath,
        deviceId: deviceId,
        keyProvider: _keyProvider,
        hostCandidates: _hostCandidates,
        body: body,
      );
    } on DeviceBindingException {
      return const GatewayCertificateResult(GatewayCertificateOutcome.network);
    }

    final code = _codeOf(response.body);
    switch (response.statusCode) {
      case HttpStatus.ok:
        final parsed = _parse(response.body);
        if (parsed == null) {
          return const GatewayCertificateResult(
            GatewayCertificateOutcome.retryLater,
          );
        }
        final certificate = GatewayCertificate(
          pem: parsed.pem,
          notAfter: parsed.notAfter,
          ca: parsed.ca,
          deviceId: deviceId,
        );
        await _store.write(certificate);
        return GatewayCertificateResult(
          GatewayCertificateOutcome.issued,
          certificate,
        );
      case HttpStatus.forbidden:
        return GatewayCertificateResult(
          GatewayCertificateOutcome.notConfigured,
          null,
          code,
        );
      case HttpStatus.unauthorized:
        return GatewayCertificateResult(
          GatewayCertificateOutcome.authFailed,
          null,
          code,
        );
      case HttpStatus.tooManyRequests:
      case HttpStatus.serviceUnavailable:
        return GatewayCertificateResult(
          GatewayCertificateOutcome.retryLater,
          null,
          code,
        );
      default:
        if (response.statusCode >= 500) {
          return GatewayCertificateResult(
            GatewayCertificateOutcome.retryLater,
            null,
            code,
          );
        }
        return GatewayCertificateResult(
          GatewayCertificateOutcome.authFailed,
          null,
          code,
        );
    }
  }

  String? _codeOf(String body) {
    if (body.trim().isEmpty) return null;
    try {
      final decoded = json.decode(body);
      if (decoded is Map && decoded['code'] is String) {
        return decoded['code'] as String;
      }
    } catch (_) {}
    return null;
  }

  GatewayCertificate? _parse(String body) {
    try {
      final decoded = json.decode(body);
      if (decoded is! Map) return null;
      final rawCert = decoded['certificate'];
      if (rawCert is! String || rawCert.isEmpty) return null;
      // The field is PEM when it carries the armor, otherwise base64 DER that
      // is wrapped into a CERTIFICATE block.
      final pem = rawCert.contains('-----BEGIN')
          ? rawCert
          : _wrapPem(rawCert, 'CERTIFICATE');
      final notAfter = _readTime(decoded['not_after']);
      if (notAfter == null) return null;
      final ca = <String>[
        for (final entry in (decoded['ca'] as List? ?? []))
          if (entry is String && entry.isNotEmpty)
            entry.contains('-----BEGIN')
                ? entry
                : _wrapPem(entry, 'CERTIFICATE'),
      ];
      return GatewayCertificate(pem: pem, notAfter: notAfter, ca: ca);
    } catch (_) {
      return null;
    }
  }

  static DateTime? _readTime(Object? value) {
    if (value is int) {
      return DateTime.fromMillisecondsSinceEpoch(value * 1000, isUtc: true);
    }
    if (value is String && value.isNotEmpty) {
      final seconds = int.tryParse(value);
      if (seconds != null) {
        return DateTime.fromMillisecondsSinceEpoch(seconds * 1000, isUtc: true);
      }
      return DateTime.tryParse(value);
    }
    return null;
  }

  static String _wrapPem(String base64Body, String label) {
    // The gateway sends DER as base64url, but a PEM body must be standard
    // base64, or X.509 parsers reject the armored result.
    var normalized = base64Body
        .replaceAll(RegExp(r'\s'), '')
        .replaceAll('-', '+')
        .replaceAll('_', '/');
    while (normalized.length % 4 != 0) {
      normalized += '=';
    }
    final lines = <String>[];
    for (var i = 0; i < normalized.length; i += 64) {
      lines.add(
        normalized.substring(i, (i + 64).clamp(0, normalized.length).toInt()),
      );
    }
    return '-----BEGIN $label-----\n${lines.join('\n')}\n-----END $label-----\n';
  }
}

const _oidEcdsaWithSha256 = <int>[
  0x06,
  0x08,
  0x2a,
  0x86,
  0x48,
  0xce,
  0x3d,
  0x04,
  0x03,
  0x02,
];
const _oidCommonName = <int>[0x06, 0x03, 0x55, 0x04, 0x03];

/// Builds a PKCS#10 CSR for [spkiDer] with a CN of [commonName], signed over
/// the CertificationRequestInfo by [sign] (SHA-256 then DER ECDSA), so a
/// keystore-held private key is never exported.
Future<Uint8List> buildCertificationRequestDer({
  required Uint8List spkiDer,
  required String commonName,
  required Future<Uint8List> Function(Uint8List) sign,
}) async {
  final info = _derSequence([
    _derInteger(0),
    _derName(commonName),
    spkiDer,
    _derContext(0, const []),
  ]);
  final signature = await sign(info);
  final algorithm = _derSequence([_oidEcdsaWithSha256]);
  return _derSequence([info, algorithm, _derBitString(signature)]);
}

List<int> _derName(String commonName) {
  final value = utf8.encode(commonName);
  final attribute = _derSequence([
    _oidCommonName,
    [0x0c, ..._derLength(value.length), ...value],
  ]);
  final rdn = _derSet([attribute]);
  return _derSequence([rdn]);
}

Uint8List _derSequence(List<List<int>> elements) => _derTag(0x30, elements);

Uint8List _derSet(List<List<int>> elements) => _derTag(0x31, elements);

Uint8List _derContext(int tag, List<List<int>> elements) =>
    _derTag(0xa0 | tag, elements);

Uint8List _derTag(int tag, List<List<int>> elements) {
  final body = <int>[for (final element in elements) ...element];
  return Uint8List.fromList([tag, ..._derLength(body.length), ...body]);
}

List<int> _derInteger(int value) => [0x02, 0x01, value];

List<int> _derBitString(List<int> bytes) => [
  0x03,
  ..._derLength(bytes.length + 1),
  0x00,
  ...bytes,
];

List<int> _derLength(int length) {
  if (length < 0x80) return [length];
  final bytes = <int>[];
  var remaining = length;
  while (remaining > 0) {
    bytes.insert(0, remaining & 0xff);
    remaining >>= 8;
  }
  return [0x80 | bytes.length, ...bytes];
}
