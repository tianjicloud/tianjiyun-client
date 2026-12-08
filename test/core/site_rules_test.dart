import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:fl_clash/core/custom_routing/site_rules.dart';
import 'package:fl_clash/core/device/device_binding.dart';
import 'package:flutter_test/flutter_test.dart';

class _KeyProvider implements DeviceKeyProvider {
  @override
  Future<bool> hasKey() async => true;

  @override
  Future<DeviceKeyMaterial> ensureKey({
    required Uint8List attestationChallenge,
  }) => throw UnimplementedError();

  @override
  Future<void> deleteKey() async {}

  @override
  Future<Uint8List> signMessageSha256(Uint8List message) async =>
      Uint8List.fromList([1, 2, 3]);
}

class _Transport implements DeviceBindingTransport {
  _Transport(this.responses);

  final List<DeviceHttpResponse> responses;
  final requests =
      <
        ({
          String method,
          Uri endpoint,
          Map<String, String> headers,
          List<int>? body,
        })
      >[];

  @override
  Future<DeviceHttpResponse> send({
    required String method,
    required Uri endpoint,
    required Map<String, String> headers,
    List<int>? body,
    required Duration timeout,
  }) async {
    requests.add((
      method: method,
      endpoint: endpoint,
      headers: headers,
      body: body,
    ));
    return responses.removeAt(0);
  }
}

class _OfflineTransport implements DeviceBindingTransport {
  @override
  Future<DeviceHttpResponse> send({
    required String method,
    required Uri endpoint,
    required Map<String, String> headers,
    List<int>? body,
    required Duration timeout,
  }) => throw const SocketException('offline');
}

const _rules = [
  SiteRoutingRule(
    id: '1',
    enabled: true,
    note: '',
    match: SiteRuleMatch(type: 'preset', value: 'openai'),
    target: SiteRuleTarget(type: 'direct'),
  ),
  SiteRoutingRule(
    id: '2',
    enabled: true,
    note: '',
    match: SiteRuleMatch(type: 'suffix', value: 'example.com'),
    target: SiteRuleTarget(type: 'group', value: 'ai'),
  ),
  SiteRoutingRule(
    id: '3',
    enabled: false,
    note: 'exact',
    match: SiteRuleMatch(type: 'domain', value: 'example.net'),
    target: SiteRuleTarget(type: 'node', value: 'node-1'),
  ),
  SiteRoutingRule(
    id: '4',
    enabled: true,
    note: '',
    match: SiteRuleMatch(type: 'suffix', value: 'example.org'),
    target: SiteRuleTarget(type: 'nodes', values: ['node-1', 'node-2']),
  ),
];

Map<String, dynamic> _loadedJson({int version = 8}) => {
  'eligible': true,
  'enabled': false,
  'version': version,
  'rules': [for (final rule in _rules) rule.toJson()],
  'presets': {
    'services': [
      {
        'key': 'openai',
        'name': 'ChatGPT / OpenAI',
        'suffix': ['openai.com'],
      },
    ],
    'templates': [],
  },
  'protected': ['tianjiyun.org'],
  'targets': {
    'groups': [
      {'id': 'g1', 'key': 'ai', 'name': '🤖 AI', 'type': 'select'},
    ],
    'nodes': [
      {'id': 'node-1', 'name': '线路 1'},
      {'id': 'node-2', 'name': '线路 2'},
    ],
  },
};

void main() {
  test('rule JSON round trips every match and target type', () {
    for (final rule in _rules) {
      expect(SiteRoutingRule.fromJson(rule.toJson()).toJson(), rule.toJson());
    }
  });

  test('domain normalization follows server validation basics', () {
    expect(normalizeSiteRuleDomain(' .Sub.Example.com. '), 'sub.example.com');
    expect(normalizeSiteRuleDomain('localhost'), isNull);
    expect(normalizeSiteRuleDomain('127.0.0.1'), isNull);
    expect(normalizeSiteRuleDomain('*.example.com'), isNull);
    expect(normalizeSiteRuleDomain('-bad.example'), isNull);
    expect(
      isProtectedSiteRuleDomain('api.tianjiyun.org', ['tianjiyun.org']),
      isTrue,
    );
    expect(
      isProtectedSiteRuleDomain('tianjiyun.org.example.com', ['tianjiyun.org']),
      isFalse,
    );
  });

  test('GET uses signed request and maps HTTP errors', () async {
    for (final status in [401, 403, 409, 422, 429, 503]) {
      final transport = _Transport([
        DeviceHttpResponse(
          statusCode: status,
          body: json.encode({'message': 'message-$status'}),
        ),
      ]);
      final client = DeviceBindingClient(
        transport: transport,
        nonceGenerator: () => Uint8List.fromList(List.filled(16, status)),
      );
      final siteClient = SiteRulesClient(
        bindingClient: client,
        keyProvider: _KeyProvider(),
        deviceIdProvider: () async => 'device',
        hostCandidates: const ['api.example'],
      );
      await expectLater(
        siteClient.get('device'),
        throwsA(
          isA<SiteRulesException>()
              .having((error) => error.statusCode, 'status', status)
              .having((error) => error.message, 'message', 'message-$status'),
        ),
      );
      expect(transport.requests.single.headers['TJ-App-Nonce'], isNotEmpty);
      expect(transport.requests.single.endpoint.path, deviceRoutingPath);
    }
  });

  test('network failure is reported as offline', () async {
    final client = SiteRulesClient(
      bindingClient: DeviceBindingClient(transport: _OfflineTransport()),
      keyProvider: _KeyProvider(),
      deviceIdProvider: () async => 'device',
      hostCandidates: const ['api.example'],
    );
    await expectLater(
      client.get('device'),
      throwsA(
        isA<SiteRulesException>().having(
          (error) => error.statusCode,
          'status',
          isNull,
        ),
      ),
    );
  });

  test('PUT sends the full rules and base version', () async {
    final transport = _Transport([
      const DeviceHttpResponse(
        statusCode: 200,
        body: '{"data":{"version":9,"enabled":true}}',
      ),
    ]);
    final client = SiteRulesClient(
      bindingClient: DeviceBindingClient(transport: transport),
      keyProvider: _KeyProvider(),
      deviceIdProvider: () async => 'device',
      hostCandidates: const ['api.example'],
    );
    final current = SiteRulesLoaded.fromJson(_loadedJson());
    await client.put(current, _rules);
    final payload = json.decode(utf8.decode(transport.requests.single.body!));
    expect(payload['base_version'], 8);
    expect(payload['enabled'], false);
    expect(payload['rules'], [for (final rule in _rules) rule.toJson()]);
  });
}
