import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:fl_clash/core/device/device_binding.dart';
import 'package:fl_clash/core/device/gateway_certificate.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('CSR carries the SPKI and verifies with Go x509', () async {
    final key = P256SoftwareKey.generate();
    final spki = key.spkiDer;
    final csr = await buildCertificationRequestDer(
      spkiDer: spki,
      commonName: 'device-xyz',
      sign: (message) async => key.signSha256Der(message),
    );

    final temp = await Directory.systemTemp.createTemp('csr_test');
    addTearDown(() => temp.delete(recursive: true));
    final csrFile = File('${temp.path}/csr.der');
    await csrFile.writeAsBytes(csr);
    final goFile = File('${temp.path}/verify.go');
    await goFile.writeAsString(_goVerifier);
    final result = await Process.run('go', [
      'run',
      goFile.path,
      csrFile.path,
      base64.encode(spki),
      'device-xyz',
    ], workingDirectory: '${Directory.current.path}/core');
    expect(result.exitCode, 0, reason: '${result.stdout}${result.stderr}');
    expect(result.stdout, contains('CSR_OK'));
  });

  test('a 200 stores the issued certificate', () async {
    final service = _service((method, endpoint, headers, body) async {
      expect(endpoint.path, gatewayCertificatePath);
      final sent = json.decode(utf8.decode(body!));
      expect(sent['csr'], isA<String>());
      return DeviceHttpResponse(
        statusCode: 200,
        body: json.encode({
          'certificate':
              '-----BEGIN CERTIFICATE-----\nMIIB\n-----END CERTIFICATE-----\n',
          'not_after': DateTime.now()
              .toUtc()
              .add(const Duration(hours: 24))
              .toIso8601String(),
          'ca': [],
        }),
      );
    });
    final result = await service.$1.obtain(deviceId: 'device-xyz');
    expect(result.outcome, GatewayCertificateOutcome.issued);
    final stored = await service.$2.read();
    expect(stored, isNotNull);
    // A rebind gets a new device ID; the stored cert must say whose it is.
    expect(stored!.deviceId, 'device-xyz');
  });

  test('a hardware key is read, not regenerated, for the CSR', () async {
    final keys = _BoundHardwareKeyProvider();
    final service = _service((method, endpoint, headers, body) async {
      return DeviceHttpResponse(
        statusCode: 200,
        body: json.encode({
          'certificate':
              '-----BEGIN CERTIFICATE-----\nMIIB\n-----END CERTIFICATE-----\n',
          'not_after': DateTime.now()
              .toUtc()
              .add(const Duration(hours: 24))
              .toIso8601String(),
          'ca': [],
        }),
      );
    }, keyProvider: keys);
    final result = await service.$1.obtain(deviceId: 'device-xyz');
    expect(result.outcome, GatewayCertificateOutcome.issued);
    expect(keys.ensureKeyCalls, 0);
    expect(keys.publicKeyCalls, 1);
  });

  test('a base64url certificate body becomes standard-base64 PEM', () async {
    final der = Uint8List.fromList([0x3e, 0x3f, 0xfe]);
    final urlBody = base64Url.encode(der).replaceAll('=', '');
    expect(urlBody, allOf(contains('_'), contains('-')));
    final service = _service(
      (method, endpoint, headers, body) async => DeviceHttpResponse(
        statusCode: 200,
        body: json.encode({
          'certificate': urlBody,
          'not_after': DateTime.now()
              .toUtc()
              .add(const Duration(hours: 24))
              .toIso8601String(),
          'ca': [],
        }),
      ),
    );
    final result = await service.$1.obtain(deviceId: 'device-xyz');
    expect(result.outcome, GatewayCertificateOutcome.issued);
    final pemBody = result.certificate!.pem
        .split('\n')
        .where((line) => line.isNotEmpty && !line.startsWith('-----'))
        .join();
    expect(pemBody, isNot(anyOf(contains('-'), contains('_'))));
    expect(base64.decode(pemBody), der);
  });

  test('a 403 key_protection_required does not store a certificate', () async {
    final service = _service(
      (method, endpoint, headers, body) async => DeviceHttpResponse(
        statusCode: 403,
        body: json.encode({'code': 'key_protection_required'}),
      ),
    );
    final result = await service.$1.obtain(deviceId: 'device-xyz');
    expect(result.outcome, GatewayCertificateOutcome.notConfigured);
    expect(result.code, 'key_protection_required');
    expect(await service.$2.read(), isNull);
  });

  test('a 401 is an auth failure', () async {
    final service = _service(
      (method, endpoint, headers, body) async => DeviceHttpResponse(
        statusCode: 401,
        body: json.encode({'code': 'bad'}),
      ),
    );
    final result = await service.$1.obtain(deviceId: 'device-xyz');
    expect(result.outcome, GatewayCertificateOutcome.authFailed);
  });

  test('needsRenewal turns on inside the window', () {
    final now = DateTime.utc(2026, 1, 1, 12);
    expect(
      GatewayCertificate(
        pem: 'x',
        notAfter: now.add(const Duration(hours: 7, minutes: 59)),
        ca: const [],
      ).needsRenewal(now: now),
      isTrue,
    );
    expect(
      GatewayCertificate(
        pem: 'x',
        notAfter: now.add(const Duration(hours: 8, minutes: 1)),
        ca: const [],
      ).needsRenewal(now: now),
      isFalse,
    );
  });

  test('the store round-trips and clears', () async {
    final temp = await Directory.systemTemp.createTemp('cert_store');
    addTearDown(() => temp.delete(recursive: true));
    final store = GatewayCertificateStore(rootDirectory: () async => temp.path);
    final cert = GatewayCertificate(
      pem: '-----BEGIN CERTIFICATE-----\nAA\n-----END CERTIFICATE-----\n',
      notAfter: DateTime.utc(2030),
      ca: const [
        '-----BEGIN CERTIFICATE-----\nBB\n-----END CERTIFICATE-----\n',
      ],
    );
    await store.write(cert);
    final read = await store.read();
    expect(read?.pem, cert.pem);
    expect(read?.notAfter, cert.notAfter);
    expect(read?.ca, cert.ca);
    await store.clear();
    expect(await store.read(), isNull);
  });
}

(GatewayCertificateService, GatewayCertificateStore) _service(
  Future<DeviceHttpResponse> Function(
    String,
    Uri,
    Map<String, String>,
    List<int>?,
  )
  handler, {
  DeviceKeyProvider? keyProvider,
}) {
  final dir = Directory.systemTemp.createTempSync('cert_svc');
  final tempStore = GatewayCertificateStore(
    rootDirectory: () async => dir.path,
  );
  final client = DeviceBindingClient(
    transport: _Transport(handler),
    clock: () => DateTime.utc(2026, 1, 1),
    nonceGenerator: () => Uint8List(16),
  );
  final service = GatewayCertificateService(
    bindingClient: client,
    keyProvider: keyProvider ?? _FixedKeyProvider(),
    store: tempStore,
    hostCandidates: const ['bslvn.divinations.top'],
  );
  return (service, tempStore);
}

class _Transport implements DeviceBindingTransport {
  _Transport(this.handler);
  final Future<DeviceHttpResponse> Function(
    String,
    Uri,
    Map<String, String>,
    List<int>?,
  )
  handler;
  @override
  Future<DeviceHttpResponse> send({
    required String method,
    required Uri endpoint,
    required Map<String, String> headers,
    List<int>? body,
    required Duration timeout,
  }) => handler(method, endpoint, headers, body);
}

class _FixedKeyProvider implements DeviceKeyProvider {
  @override
  Future<void> deleteKey() async {}
  @override
  Future<DeviceKeyMaterial> ensureKey({
    required Uint8List attestationChallenge,
  }) async => DeviceKeyMaterial(
    spkiDer: Uint8List.fromList(List<int>.filled(91, 7)),
    attestationChainDer: const [],
    protectionLevel: DeviceKeyProtectionLevel.software,
  );
  @override
  Future<bool> hasKey() async => true;
  @override
  Future<Uint8List> signMessageSha256(Uint8List message) async =>
      Uint8List.fromList(List<int>.filled(70, 1));
}

class _BoundHardwareKeyProvider extends _FixedKeyProvider
    implements BoundKeyReader {
  var ensureKeyCalls = 0;
  var publicKeyCalls = 0;

  @override
  Future<DeviceKeyMaterial> ensureKey({
    required Uint8List attestationChallenge,
  }) {
    ensureKeyCalls++;
    return super.ensureKey(attestationChallenge: attestationChallenge);
  }

  @override
  Future<Uint8List> publicKeySpki() async {
    publicKeyCalls++;
    return Uint8List.fromList(List<int>.filled(91, 7));
  }
}

const _goVerifier = r'''
//go:build ignore

package main

import (
	"crypto/x509"
	"encoding/base64"
	"fmt"
	"os"
)

func main() {
	der, _ := os.ReadFile(os.Args[1])
	csr, err := x509.ParseCertificateRequest(der)
	if err != nil {
		fmt.Println("parse:", err)
		os.Exit(1)
	}
	if err := csr.CheckSignature(); err != nil {
		fmt.Println("signature:", err)
		os.Exit(1)
	}
	spki, _ := base64.StdEncoding.DecodeString(os.Args[2])
	gotSPKI, _ := x509.MarshalPKIXPublicKey(csr.PublicKey)
	if string(gotSPKI) != string(spki) {
		fmt.Println("spki mismatch")
		os.Exit(1)
	}
	if csr.Subject.CommonName != os.Args[3] {
		fmt.Println("cn mismatch:", csr.Subject.CommonName)
		os.Exit(1)
	}
	fmt.Println("CSR_OK")
}
''';
