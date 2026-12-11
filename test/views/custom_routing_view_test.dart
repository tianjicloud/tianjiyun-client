import 'dart:convert';

import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/core/residential.dart';
import 'package:fl_clash/core/custom_routing/site_rules.dart';
import 'package:fl_clash/core/device/device_binding.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/models/models.dart';
import 'package:fl_clash/providers/providers.dart';
import 'package:fl_clash/providers/device_binding.dart';
import 'package:fl_clash/state.dart';
import 'package:fl_clash/views/proxies/custom_routing/custom_routing_view.dart';
import 'package:fl_clash/ui/feedback/business_selection_badge.dart';
import 'package:fl_clash/views/proxies/custom_routing/custom_routing_entry.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:prism_ui/prism_ui.dart' show ViewScope;

import '../helpers/test_app.dart';
import '../helpers/preferences.dart';

void main() {
  setUpAll(() => globalState.appEnv = 'dev');

  testWidgets('loaded website rules show their object and exit', (
    tester,
  ) async {
    const rule = SiteRoutingRule(
      id: 'site-1',
      enabled: true,
      note: '',
      match: SiteRuleMatch(type: 'preset', value: 'openai'),
      target: SiteRuleTarget(type: 'node', value: 'node-id'),
    );
    const data = SiteRulesLoaded(
      eligible: true,
      enabled: true,
      version: 4,
      rules: [rule],
      presets: {'openai': 'ChatGPT / OpenAI'},
      protected: [],
      groups: [],
      nodes: [SiteRoutingNode(id: 'node-id', name: '日本线路')],
    );
    await tester.pumpWidget(
      const TestApp(
        wrapInProviderScope: true,
        homeBuilder: _withViewScopes,
        child: SiteRulesSection(
          state: AsyncData(SiteRulesData(data)),
          onRefresh: _refreshNothing,
          onSubscriptionRefresh: _refreshNothing,
          onAdd: null,
          onRuleTap: null,
          onRuleEnabled: null,
          onDelete: null,
        ),
      ),
    );
    expect(find.text('ChatGPT / OpenAI'), findsOneWidget);
    expect(find.text('日本线路'), findsOneWidget);
  });

  testWidgets('not bound website rules show device binding guidance', (
    tester,
  ) async {
    await tester.pumpWidget(
      const TestApp(
        wrapInProviderScope: true,
        homeBuilder: _withViewScopes,
        child: SiteRulesSection(
          state: AsyncData(
            SiteRulesUnavailable(SiteRulesUnavailableReason.notBound),
          ),
          onRefresh: _refreshNothing,
          onSubscriptionRefresh: _refreshNothing,
          onAdd: null,
          onRuleTap: null,
          onRuleEnabled: null,
          onDelete: null,
        ),
      ),
    );
    expect(
      find.text(currentAppLocalizations.siteRulesNotBound),
      findsOneWidget,
    );
  });

  testWidgets('adding a website rule sends the full versioned PUT', (
    tester,
  ) async {
    const data = SiteRulesLoaded(
      eligible: true,
      enabled: false,
      version: 12,
      rules: [],
      presets: {},
      protected: [],
      groups: [],
      nodes: [],
    );
    final transport = _SiteRulesTransport();
    final client = SiteRulesClient(
      bindingClient: DeviceBindingClient(transport: transport),
      keyProvider: _SiteRulesKey(),
      deviceIdProvider: () async => 'device-id',
      hostCandidates: const ['api.example'],
    );
    const addedRule = SiteRoutingRule(
      id: 'new-rule',
      enabled: true,
      note: '',
      match: SiteRuleMatch(type: 'suffix', value: 'example.com'),
      target: SiteRuleTarget(type: 'group', value: 'ai-group'),
    );
    _putClient = client;
    _putData = data;
    _putRule = addedRule;
    await tester.pumpWidget(
      const TestApp(
        wrapInProviderScope: true,
        homeBuilder: _withViewScopes,
        child: SiteRulesSection(
          state: AsyncData(SiteRulesData(data)),
          onRefresh: _refreshNothing,
          onSubscriptionRefresh: _refreshNothing,
          onAdd: _addRuleForTest,
          onRuleTap: null,
          onRuleEnabled: null,
          onDelete: null,
        ),
      ),
    );
    await tester.tap(find.text(currentAppLocalizations.customRoutingAdd));
    await tester.pumpAndSettle();
    final request = json.decode(utf8.decode(transport.lastBody!));
    expect(request['base_version'], 12);
    expect(request['enabled'], true);
    expect(request['rules'], [addedRule.toJson()]);
    expect(transport.lastMethod, 'PUT');
  });

  testWidgets('409 reloads the rules shown in the widget', (tester) async {
    await mockPreferences({'boundDeviceId': 'device-id'});
    final client = _ConflictingSiteRulesClient();
    const addedRule = SiteRoutingRule(
      id: 'local-new',
      enabled: true,
      note: '',
      match: SiteRuleMatch(type: 'suffix', value: 'local.example'),
      target: SiteRuleTarget(type: 'direct'),
    );
    await tester.pumpWidget(
      TestApp(
        wrapInProviderScope: true,
        homeBuilder: _withViewScopes,
        overrides: [
          siteRulesClientProvider.overrideWithValue(client),
          deviceKeyProvider.overrideWithValue(_SiteRulesKey()),
        ],
        child: Consumer(
          builder: (context, ref, _) => SiteRulesSection(
            state: ref.watch(siteRulesProvider),
            onRefresh: () => ref.read(siteRulesProvider.notifier).refresh(),
            onSubscriptionRefresh: _refreshNothing,
            onAdd: () async {
              try {
                await ref.read(siteRulesProvider.notifier).save([addedRule]);
              } on SiteRulesException {
                return;
              }
            },
            onRuleTap: null,
            onRuleEnabled: null,
            onDelete: null,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text(currentAppLocalizations.customRoutingAdd));
    await tester.pumpAndSettle();

    expect(client.putCount, 1);
    expect(client.getCount, 2);
    expect(find.text('remote.example'), findsOneWidget);
    expect(find.text('local.example'), findsNothing);
  });

  testWidgets('line entry subtitle reflects configured rules', (tester) async {
    await tester.pumpWidget(
      TestApp(
        child: Builder(
          builder: (context) {
            final l10n = context.appLocalizations;
            return Column(
              children: [
                Text(customRoutingEntrySubtitle(l10n, const [])),
                Text(
                  customRoutingEntrySubtitle(l10n, const [
                    'ChatGPT',
                    'Telegram',
                    'Claude',
                  ]),
                ),
              ],
            );
          },
        ),
      ),
    );
    final l10n = currentAppLocalizations;
    expect(find.text(l10n.customRoutingEntryEmpty), findsOneWidget);
    expect(
      find.text(l10n.customRoutingEntryCount(3, 'ChatGPT、Telegram')),
      findsOneWidget,
    );
  });

  testWidgets('exit picker separates region groups and selects home root', (
    tester,
  ) async {
    const groups = <Group>[
      Group(
        name: '🇭🇰 香港 · 03',
        type: GroupType.URLTest,
        all: [
          Proxy(name: 'hk-one', type: 'ss'),
          Proxy(name: 'hk-two', type: 'ss'),
        ],
      ),
      Group(
        name: '🇰🇷 首尔 · 02',
        type: GroupType.URLTest,
        all: [
          Proxy(name: 'kr-one', type: 'ss'),
          Proxy(name: 'kr-two', type: 'ss'),
        ],
      ),
      Group(
        name: '🇯🇵 东京家宽 · 01',
        type: GroupType.URLTest,
        all: [
          Proxy(name: 'jp-home-one', type: 'ss'),
          Proxy(name: 'jp-home-two', type: 'ss'),
        ],
      ),
      Group(
        name: '⚡ 自动选择',
        type: GroupType.Selector,
        all: [
          Proxy(name: 'hk-one', type: 'ss'),
          Proxy(name: 'jp-home-one', type: 'ss'),
        ],
      ),
      Group(
        name: '🛟 备用线路',
        type: GroupType.Selector,
        all: [Proxy(name: 'backup-one', type: 'ss')],
      ),
      Group(
        name: '📍 指定节点',
        type: GroupType.Selector,
        all: [Proxy(name: 'manual-one', type: 'ss')],
      ),
      Group(
        name: tianjiResidentialRootName,
        type: GroupType.Selector,
        all: [Proxy(name: '🇯🇵 东京家宽 · 01', type: 'selector')],
      ),
      Group(
        name: '天机 TIANJI',
        type: GroupType.Selector,
        all: [Proxy(name: 'hk-one', type: 'ss')],
      ),
    ];
    final container = ProviderContainer();
    addTearDown(container.dispose);
    globalState.container = container;
    container.read(groupsProvider.notifier).value = groups;
    final testUrl = container.read(realTestUrlProvider());
    container.read(delayDataSourceProvider.notifier).value = {
      testUrl: {'hk-one': 120, 'hk-two': 45},
    };
    final draft = ValueNotifier<List<String>>([]);
    addTearDown(draft.dispose);
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: TestApp(
          child: SingleChildScrollView(
            child: CustomRoutingExitPicker(draft: draft, objectName: 'ChatGPT'),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('香港 · 03'), findsOneWidget);
    expect(find.textContaining('45 ms'), findsOneWidget);
    expect(find.textContaining('0 ms'), findsNothing);
    expect(find.text('⚡ 自动选择'), findsNothing);
    await tester.tap(find.text(currentAppLocalizations.customRoutingMore));
    await tester.pumpAndSettle();
    expect(find.text('⚡ 自动选择'), findsOneWidget);
    expect(find.text('🇯🇵 东京家宽 · 01'), findsNothing);
    await tester.tap(find.text(currentAppLocalizations.residentialTitle).last);
    expect(draft.value, [tianjiResidentialRootName]);
    debugDefaultTargetPlatformOverride = null;
  });

  testWidgets('app group shows capsule, sync status and add row', (
    tester,
  ) async {
    const size = Size(390, 844);
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    final container = ProviderContainer();
    addTearDown(container.dispose);
    globalState.container = container;
    container.read(viewSizeProvider.notifier).update((_) => size);
    container
        .read(networkSettingProvider.notifier)
        .update(
          (_) => const NetworkProps(
            appProxyEnabled: true,
            appProxyPresetIds: ['chatgpt'],
            appProxyTargets: {
              'preset:chatgpt': ['US - 1', 'US - 2'],
            },
          ),
        );
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const TestApp(child: CustomRoutingView()),
      ),
    );
    await tester.pumpAndSettle();
    final l10n = currentAppLocalizations;
    expect(find.text('ChatGPT'), findsOneWidget);
    expect(find.text(l10n.appProxyRouteMultiCount(2)), findsOneWidget);
    expect(find.text(l10n.appRulesLocalOnly), findsOneWidget);
    expect(find.text(l10n.customRoutingAppTab), findsWidgets);
    expect(find.text(l10n.customRoutingWebsiteTab), findsWidgets);
    expect(find.text(l10n.customRoutingAdd), findsWidgets);
    debugDefaultTargetPlatformOverride = null;
  });

  testWidgets('add rule panel multiselects services with shared badges', (
    tester,
  ) async {
    const size = Size(390, 844);
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    debugDefaultTargetPlatformOverride = TargetPlatform.linux;
    final container = ProviderContainer();
    addTearDown(container.dispose);
    globalState.container = container;
    container.read(viewSizeProvider.notifier).update((_) => size);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const TestApp(child: CustomRoutingView()),
      ),
    );
    await tester.pumpAndSettle();
    final l10n = currentAppLocalizations;
    await tester.tap(find.text(l10n.customRoutingAdd).first);
    for (var i = 0; i < 20; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
    expect(find.text(l10n.customRoutingNextChooseExit), findsOneWidget);
    await tester.tap(find.text(l10n.customRoutingServiceTab));
    await tester.pump();
    expect(find.text(l10n.customRoutingServicesHint), findsOneWidget);
    expect(find.text('ChatGPT'), findsWidgets);
    await tester.tap(find.text('ChatGPT').last);
    await tester.pump();
    expect(find.byType(BusinessSelectionBadge), findsWidgets);
    debugDefaultTargetPlatformOverride = null;
  });

  for (final platform in [
    TargetPlatform.android,
    TargetPlatform.windows,
    TargetPlatform.macOS,
    TargetPlatform.linux,
  ]) {
    testWidgets('line entry card fits $platform', (tester) async {
      debugDefaultTargetPlatformOverride = platform;
      await tester.pumpWidget(
        TestApp(
          child: Column(
            children: [
              CustomRoutingEntryCard(
                network: const NetworkProps(),
                onTap: () {},
              ),
              CustomRoutingEntryCard(
                network: const NetworkProps(
                  appProxyEnabled: true,
                  appProxyPresetIds: ['chatgpt', 'claude', 'cursor'],
                ),
                onTap: () {},
              ),
            ],
          ),
        ),
      );
      final l10n = currentAppLocalizations;
      expect(find.text(l10n.customRoutingEntryEmpty), findsOneWidget);
      expect(find.textContaining('ChatGPT'), findsOneWidget);
      expect(find.textContaining('Claude'), findsOneWidget);
      debugDefaultTargetPlatformOverride = null;
    });
  }

  for (final platform in [
    TargetPlatform.android,
    TargetPlatform.windows,
    TargetPlatform.macOS,
    TargetPlatform.linux,
  ]) {
    testWidgets('custom routing empty and TUN state on $platform', (
      tester,
    ) async {
      debugDefaultTargetPlatformOverride = platform;
      const size = Size(900, 900);
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final container = ProviderContainer();
      addTearDown(container.dispose);
      globalState.container = container;
      container.read(viewSizeProvider.notifier).update((_) => size);
      container
          .read(networkSettingProvider.notifier)
          .update((_) => const NetworkProps());
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const TestApp(child: CustomRoutingView()),
        ),
      );
      await tester.pumpAndSettle();
      final l10n = currentAppLocalizations;
      expect(find.textContaining(l10n.customRoutingTitle), findsOneWidget);
      expect(find.text(l10n.customRoutingAppTab), findsWidgets);
      expect(find.text(l10n.customRoutingWebsiteTab), findsWidgets);
      expect(find.text(l10n.customRoutingAdd), findsWidgets);
      await tester.pumpWidget(const SizedBox.shrink());
      container
          .read(networkSettingProvider.notifier)
          .update(
            (_) => const NetworkProps(
              appProxyEnabled: true,
              appProxyPresetIds: ['chatgpt'],
              appProxyTargets: {
                'preset:chatgpt': ['US - 1', 'US - 2'],
              },
            ),
          );
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const TestApp(child: CustomRoutingView()),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('ChatGPT'), findsOneWidget);
      expect(find.text(l10n.appProxyRouteMultiCount(2)), findsOneWidget);
      final desktop = platform != TargetPlatform.android;
      if (desktop) {
        expect(find.text(l10n.customRoutingTunNotice), findsOneWidget);
      } else {
        expect(find.text(l10n.customRoutingTunNotice), findsNothing);
      }
      debugDefaultTargetPlatformOverride = null;
    });
  }
}

Future<void> _refreshNothing() async {}

SiteRulesClient? _putClient;
SiteRulesLoaded? _putData;
SiteRoutingRule? _putRule;

Future<void> _addRuleForTest() async {
  await _putClient!.put(_putData!, [_putRule!]);
}

Widget _withViewScopes(Widget child) =>
    ViewScope(size: const Size(390, 800), isMobile: true, child: child);

class _SiteRulesKey implements DeviceKeyProvider {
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
      Uint8List.fromList([1]);
}

class _ConflictingSiteRulesClient extends SiteRulesClient {
  _ConflictingSiteRulesClient()
    : super(
        bindingClient: DeviceBindingClient(),
        keyProvider: _SiteRulesKey(),
        deviceIdProvider: () async => 'device-id',
      );

  var getCount = 0;
  var putCount = 0;

  @override
  Future<SiteRulesLoaded> get(String deviceId) async {
    getCount++;
    return getCount == 1 ? _emptyRules() : _refreshedRules();
  }

  @override
  Future<SiteRulesLoaded> put(
    SiteRulesLoaded current,
    List<SiteRoutingRule> rules, {
    List<AppRoutingRule>? appRules,
  }) async {
    putCount++;
    throw const SiteRulesException(409, 'conflict');
  }
}

SiteRulesLoaded _emptyRules() => const SiteRulesLoaded(
  eligible: true,
  enabled: true,
  version: 1,
  rules: [],
  presets: {},
  protected: [],
  groups: [],
  nodes: [],
);

SiteRulesLoaded _refreshedRules() => const SiteRulesLoaded(
  eligible: true,
  enabled: true,
  version: 2,
  rules: [
    SiteRoutingRule(
      id: 'remote',
      enabled: true,
      note: '',
      match: SiteRuleMatch(type: 'suffix', value: 'remote.example'),
      target: SiteRuleTarget(type: 'direct'),
    ),
  ],
  presets: {},
  protected: [],
  groups: [],
  nodes: [],
);

class _SiteRulesTransport implements DeviceBindingTransport {
  String? lastMethod;
  List<int>? lastBody;

  @override
  Future<DeviceHttpResponse> send({
    required String method,
    required Uri endpoint,
    required Map<String, String> headers,
    List<int>? body,
    required Duration timeout,
  }) async {
    lastMethod = method;
    lastBody = body;
    return const DeviceHttpResponse(
      statusCode: 200,
      body: '{"data":{"version":13,"enabled":true}}',
    );
  }
}
