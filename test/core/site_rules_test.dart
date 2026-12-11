import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:fl_clash/core/custom_routing/site_rules.dart';
import 'package:fl_clash/core/app_proxy.dart';
import 'package:fl_clash/models/config.dart';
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
    enabled: true,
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

const _appRules = [
  AppRoutingRule(
    id: 'preset:chatgpt',
    enabled: true,
    label: 'ChatGPT',
    kind: 'preset',
    presetId: 'chatgpt',
    target: SiteRuleTarget(type: 'direct'),
  ),
  AppRoutingRule(
    id: 'custom:linux:72a9c0',
    enabled: false,
    label: 'Browser',
    kind: 'custom',
    platform: 'linux',
    matchType: 'process_path_wildcard',
    pattern: '*/Browser/*',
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
  test('app rule JSON round trips only the server fields', () {
    final expected = [
      {
        'id': 'preset:chatgpt',
        'enabled': true,
        'label': 'ChatGPT',
        'kind': 'preset',
        'preset_id': 'chatgpt',
        'target': {'type': 'direct'},
      },
      {
        'id': 'custom:linux:72a9c0',
        'enabled': false,
        'label': 'Browser',
        'kind': 'custom',
        'platform': 'linux',
        'match': {'type': 'process_path_wildcard', 'pattern': '*/Browser/*'},
        'target': {
          'type': 'nodes',
          'values': ['node-1', 'node-2'],
        },
      },
    ];
    expect([for (final rule in _appRules) rule.toJson()], expected);
    expect([
      for (final json in expected) AppRoutingRule.fromJson(json).toJson(),
    ], expected);
  });

  test('old GET response is marked as not supporting app rules', () {
    expect(SiteRulesLoaded.fromJson(_loadedJson()).appRulesSupported, isFalse);
  });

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
    expect(payload.containsKey('app_rules'), isFalse);
  });

  test('PUT carries app rules when the GET response supported them', () async {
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
    final current = SiteRulesLoaded.fromJson({
      ..._loadedJson(),
      'app_rules': [for (final rule in _appRules) rule.toJson()],
    });
    await client.put(current, _rules);
    final payload = json.decode(utf8.decode(transport.requests.single.body!));
    expect(payload['app_rules'], [for (final rule in _appRules) rule.toJson()]);
  });

  test('local app cache activates presets and this platform only', () {
    const data = SiteRulesLoaded(
      eligible: true,
      enabled: true,
      version: 1,
      rules: [],
      presets: {},
      protected: [],
      groups: [],
      nodes: [],
    );
    final network = networkFromAppRules(
      const NetworkProps(),
      _appRules,
      AppProxyPlatform.windows,
      data,
    );
    expect(network.appProxyPresetIds, ['chatgpt']);
    expect(network.appProxyCustomEntries, isEmpty);
    expect(network.appRulesUploaded, isTrue);
    expect(
      mergeCurrentPlatformAppRules(
        _appRules,
        const [],
        AppProxyPlatform.windows,
      ),
      contains(_appRules.last),
    );
  });

  test(
    'unavailable target keeps its local value and is marked unavailable',
    () {
      const data = SiteRulesLoaded(
        eligible: true,
        enabled: true,
        version: 1,
        rules: [],
        presets: {},
        protected: [],
        groups: [],
        nodes: [],
        appRules: [
          AppRoutingRule(
            id: 'preset:chatgpt',
            enabled: true,
            label: 'ChatGPT',
            kind: 'preset',
            presetId: 'chatgpt',
            target: SiteRuleTarget(type: 'group', value: 'missing-group'),
          ),
        ],
        appRulesSupported: true,
      );
      final network = networkFromAppRules(
        const NetworkProps(
          appProxyTargets: {
            'preset:chatgpt': ['Local group'],
          },
        ),
        data.appRules,
        AppProxyPlatform.windows,
        data,
      );
      expect(network.appProxyTargets['preset:chatgpt'], ['Local group']);
      expect(appRuleTargetAvailable(data.appRules.single, data), isFalse);
    },
  );
}
