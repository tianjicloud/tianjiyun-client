import 'dart:convert';

import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/core/residential.dart';
import 'package:fl_clash/core/custom_routing/site_rules.dart';
import 'package:fl_clash/core/device/device_binding.dart';
import 'package:fl_clash/core/traffic/auth.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/models/models.dart';
import 'package:fl_clash/providers/providers.dart';
import 'package:fl_clash/plugins/app.dart';
import 'package:fl_clash/providers/device_binding.dart';
import 'package:fl_clash/state.dart';
import 'package:fl_clash/views/proxies/custom_routing/custom_routing_view.dart';
import 'package:fl_clash/ui/feedback/business_selection_badge.dart';
import 'package:fl_clash/views/proxies/business_line_search_field.dart';
import 'package:fl_clash/ui/tj/tj.dart';
import 'package:fl_clash/views/proxies/custom_routing/custom_routing_entry.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:prism_ui/prism_ui.dart' show TextField, ViewScope;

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

  testWidgets('site exit picker lists groups and nodes and targets them', (
    tester,
  ) async {
    const data = SiteRulesLoaded(
      eligible: true,
      enabled: true,
      version: 1,
      rules: [],
      presets: {},
      protected: [],
      groups: [
        SiteRoutingGroup(id: 'g1', key: 'jp', name: '🇯🇵 日本', type: 'line'),
        SiteRoutingGroup(id: 'g2', key: 'hk', name: '🇭🇰 香港', type: 'line'),
        SiteRoutingGroup(id: 'home', key: 'home', name: '🏠 家宽', type: 'home'),
      ],
      nodes: [
        SiteRoutingNode(id: 'n1', name: '🇯🇵 东京 · 10'),
        SiteRoutingNode(id: 'n2', name: '🇭🇰 香港 · 06'),
        SiteRoutingNode(id: 'n3', name: '🇺🇸 美国 · 02'),
      ],
    );
    final container = ProviderContainer();
    addTearDown(container.dispose);
    globalState.container = container;
    final testUrl = container.read(realTestUrlProvider());
    container.read(delayDataSourceProvider.notifier).value = {
      testUrl: {'🇯🇵 东京 · 10': 40},
    };
    final draft = ValueNotifier<SiteRuleTarget>(
      const SiteRuleTarget(type: 'global'),
    );
    addTearDown(draft.dispose);
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: TestApp(
          child: SizedBox(
            width: 390,
            height: 800,
            child: CustomRoutingExitPicker.site(
              data: data,
              siteDraft: draft,
              objectName: 'ChatGPT',
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final l10n = currentAppLocalizations;

    TjLineRow row(String name) => tester
        .widgetList<TjLineRow>(find.byType(TjLineRow))
        .firstWhere((line) => line.name == name);

    expect(find.text('东京 · 10'), findsOneWidget);
    expect(find.text('香港 · 06'), findsOneWidget);
    expect(find.text(l10n.customRoutingMore), findsNothing);
    expect(row('东京 · 10').delayMs, 40);
    expect(row('东京 · 10').regionCode, 'JP');
    expect(row('香港 · 06').regionCode, 'HK');

    await tester.tap(find.text('东京 · 10'));
    await tester.pump();
    expect(draft.value.type, 'node');
    expect(draft.value.value, 'n1');

    await tester.tap(find.text(l10n.customRoutingRegionAutoFastest('香港')));
    await tester.pump();
    expect(draft.value.type, 'group');
    expect(draft.value.value, 'hk');

    await tester.enterText(find.byType(BusinessLineSearchField), '香港');
    await tester.pumpAndSettle();
    expect(find.text('东京 · 10'), findsNothing);
    expect(row('香港 · 06').name, '香港 · 06');
    expect(find.text(l10n.customRoutingRegionAutoFastest('日本')), findsNothing);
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

  testWidgets('app tab searches installed apps and marks added ones', (
    tester,
  ) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    addTearDown(() => debugDefaultTargetPlatformOverride = null);
    final channel = App().methodChannel;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async => true);
    addTearDown(
      () => TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, null),
    );
    final container = await _pumpPage(
      tester,
      size: const Size(390, 844),
      network: const NetworkProps(
        appProxyEnabled: true,
        appProxyPresetIds: ['chatgpt'],
      ),
      overrides: [
        packagesProvider.overrideWithValue(const [
          Package(
            packageName: 'com.openai.chatgpt',
            label: 'ChatGPT',
            system: false,
            internet: true,
            lastUpdateTime: 0,
          ),
          Package(
            packageName: 'com.example.other',
            label: 'Other',
            system: false,
            internet: true,
            lastUpdateTime: 0,
          ),
        ]),
      ],
    );
    final l10n = currentAppLocalizations;
    await tester.tap(find.text(l10n.customRoutingAdd).first);
    await _pumpSheetFrames(tester);
    final sheet = find.byType(TjSheet);
    expect(sheet, findsOneWidget);
    final otherText = find.descendant(
      of: sheet,
      matching: find.byWidgetPredicate((w) => w is Text && w.data == 'Other'),
    );
    expect(otherText, findsOneWidget);
    expect(
      find.descendant(of: sheet, matching: find.text(l10n.appProxyAddedBadge)),
      findsOneWidget,
    );
    await tester.enterText(
      find.byKey(const ValueKey('rules-app-search')),
      'Other',
    );
    await tester.pump();
    expect(otherText, findsOneWidget);
    expect(
      find.descendant(of: sheet, matching: find.text('ChatGPT')),
      findsNothing,
    );
    expect(container.read(networkSettingProvider).appProxyPresetIds, [
      'chatgpt',
    ]);
    expect(find.text(l10n.customRoutingInstalledCount(2, 0)), findsOneWidget);
    await tester.enterText(find.byKey(const ValueKey('rules-app-search')), '');
    await tester.pump();
    await tester.tap(find.descendant(of: sheet, matching: find.text('Other')));
    await tester.pump();
    expect(
      find.descendant(of: sheet, matching: find.byType(BusinessSelectionBadge)),
      findsOneWidget,
    );
    expect(find.text(l10n.customRoutingInstalledCount(2, 1)), findsOneWidget);
    debugDefaultTargetPlatformOverride = null;
  });

  testWidgets('app tab prompts for the installed apps permission', (
    tester,
  ) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    addTearDown(() => debugDefaultTargetPlatformOverride = null);
    final channel = App().methodChannel;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
          if (call.method == 'isInstalledAppsPermissionGranted') return false;
          return null;
        });
    addTearDown(
      () => TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, null),
    );
    await _pumpPage(
      tester,
      size: const Size(390, 844),
      network: const NetworkProps(
        appProxyEnabled: true,
        appProxyPresetIds: ['chatgpt'],
      ),
      overrides: [
        systemActionProvider.overrideWith(_DeniedSystemAction.new),
        packagesProvider.overrideWithValue(const [
          Package(
            packageName: 'com.openai.chatgpt',
            label: 'ChatGPT',
            system: false,
            internet: true,
            lastUpdateTime: 0,
          ),
        ]),
      ],
    );
    final l10n = currentAppLocalizations;
    await tester.tap(find.text(l10n.customRoutingAdd).first);
    await _pumpSheetFrames(tester);
    expect(find.text(l10n.customRoutingPermissionTitle), findsOneWidget);
    expect(find.text(l10n.customRoutingPermissionDesc), findsOneWidget);
    expect(find.text(l10n.customRoutingPermissionLater), findsOneWidget);
    expect(find.text(l10n.authorize), findsOneWidget);
    debugDefaultTargetPlatformOverride = null;
  });

  testWidgets('app tab offers desktop file and manual process actions', (
    tester,
  ) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.windows;
    addTearDown(() => debugDefaultTargetPlatformOverride = null);
    await _pumpPage(
      tester,
      size: const Size(390, 844),
      network: const NetworkProps(
        appProxyEnabled: true,
        appProxyPresetIds: ['chatgpt'],
      ),
    );
    final l10n = currentAppLocalizations;
    await tester.tap(find.text(l10n.customRoutingAdd).first);
    await _pumpSheetFrames(tester);
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 300)),
    );
    await tester.pump();
    expect(find.text(l10n.appProxyAddFromFileExe), findsOneWidget);
    expect(find.text(l10n.appProxyManualInlineLabel), findsOneWidget);
    expect(find.text(l10n.appProxyManualInlineHint), findsOneWidget);
    debugDefaultTargetPlatformOverride = null;
  });

  testWidgets('website tab validates the domain field', (tester) async {
    const data = SiteRulesLoaded(
      eligible: true,
      enabled: true,
      version: 1,
      rules: [],
      presets: {'openai': 'ChatGPT'},
      protected: ['protected.com'],
      groups: [],
      nodes: [],
      appRulesSupported: true,
    );
    await _pumpPage(
      tester,
      size: const Size(390, 844),
      overrides: [
        siteRulesProvider.overrideWithBuild(
          (_, _) => const SiteRulesData(data),
        ),
      ],
    );
    final l10n = currentAppLocalizations;
    await tester.tap(find.text(l10n.customRoutingAdd));
    await _pumpSheetFrames(tester);
    await tester.tap(find.text(l10n.customRoutingWebsiteTab));
    await tester.pump();
    expect(find.text(l10n.customRoutingSitesNotice), findsOneWidget);
    expect(find.text(l10n.customRoutingDomainHelper), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'not a domain');
    await tester.pump();
    expect(find.text(l10n.siteRulesInvalidDomain), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'protected.com');
    await tester.pump();
    expect(find.text(l10n.siteRulesProtected), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'example.org');
    await tester.pump();
    expect(find.text(l10n.siteRulesInvalidDomain), findsNothing);
    expect(find.text(l10n.siteRulesProtected), findsNothing);
  });

  testWidgets('website rule switch reports the new value', (tester) async {
    const rule = SiteRoutingRule(
      id: 'site-1',
      enabled: true,
      note: '',
      match: SiteRuleMatch(type: 'suffix', value: 'openai.com'),
      target: SiteRuleTarget(type: 'direct'),
    );
    const data = SiteRulesLoaded(
      eligible: true,
      enabled: true,
      version: 1,
      rules: [rule],
      presets: {},
      protected: [],
      groups: [],
      nodes: [],
      appRulesSupported: true,
    );
    _changedRule = null;
    _changedEnabled = null;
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
          onRuleEnabled: _captureRuleChange,
          onDelete: null,
        ),
      ),
    );
    await tester.tap(find.byType(TjSwitch));
    await tester.pump();
    expect(_changedRule?.id, 'site-1');
    expect(_changedEnabled, isFalse);
  });

  for (final entry in const [
    (SiteRulesUnavailableReason.notBound, 'notBound'),
    (SiteRulesUnavailableReason.notEligible, 'notEligible'),
    (SiteRulesUnavailableReason.offline, 'offline'),
  ]) {
    testWidgets('website rules show the ${entry.$2} state and retry', (
      tester,
    ) async {
      var refreshed = false;
      await tester.pumpWidget(
        TestApp(
          wrapInProviderScope: true,
          homeBuilder: _withViewScopes,
          child: SiteRulesSection(
            state: AsyncData(SiteRulesUnavailable(entry.$1)),
            onRefresh: () async => refreshed = true,
            onSubscriptionRefresh: _refreshNothing,
            onAdd: null,
            onRuleTap: null,
            onRuleEnabled: null,
            onDelete: null,
          ),
        ),
      );
      final l10n = currentAppLocalizations;
      final message = switch (entry.$1) {
        SiteRulesUnavailableReason.notBound => l10n.siteRulesNotBound,
        SiteRulesUnavailableReason.notEligible => l10n.siteRulesNotEligible,
        SiteRulesUnavailableReason.offline => l10n.siteRulesOffline,
      };
      expect(find.text(message), findsOneWidget);
      await tester.tap(find.text(l10n.siteRulesRefresh));
      expect(refreshed, isTrue);
    });
  }

  testWidgets('sync status shows account sync and pending rules', (
    tester,
  ) async {
    final profile = _tianjiProfile();
    additionalTianjiHostMatcher = (_) => true;
    addTearDown(() => additionalTianjiHostMatcher = null);
    const synced = SiteRulesLoaded(
      eligible: true,
      enabled: true,
      version: 2,
      rules: [],
      presets: {},
      protected: [],
      groups: [],
      nodes: [],
      appRulesSupported: true,
    );
    final container = await _pumpPage(
      tester,
      size: const Size(390, 844),
      network: const NetworkProps(
        appProxyEnabled: true,
        appProxyPresetIds: ['chatgpt'],
      ),
      overrides: [
        currentProfileProvider.overrideWithValue(profile),
        siteRulesProvider.overrideWithBuild(
          (_, _) => const SiteRulesData(synced),
        ),
      ],
    );
    final l10n = currentAppLocalizations;
    expect(find.text(l10n.appRulesSynced), findsOneWidget);
    const pending = SiteRulesLoaded(
      eligible: true,
      enabled: true,
      version: 3,
      rules: [],
      presets: {},
      protected: [],
      groups: [],
      nodes: [],
      appRulesSupported: true,
      appRulesPendingCount: 2,
    );
    await tester.pumpWidget(const SizedBox.shrink());
    container.read(siteRulesProvider.notifier).state = const AsyncData(
      SiteRulesData(pending),
    );
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const TestApp(child: CustomRoutingView()),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text(l10n.zzzAppRulesPendingSync(2)), findsOneWidget);
  });

  testWidgets('empty routing shows the starting hint', (tester) async {
    const data = SiteRulesLoaded(
      eligible: true,
      enabled: true,
      version: 1,
      rules: [],
      presets: {},
      protected: [],
      groups: [],
      nodes: [],
      appRulesSupported: true,
    );
    await _pumpPage(
      tester,
      size: const Size(390, 844),
      overrides: [
        siteRulesProvider.overrideWithBuild(
          (_, _) => const SiteRulesData(data),
        ),
      ],
    );
    final l10n = currentAppLocalizations;
    expect(find.text(l10n.customRoutingEmptyDescription), findsOneWidget);
    expect(find.text(l10n.customRoutingAdd), findsOneWidget);
  });

  testWidgets('swiping an app rule deletes it on mobile', (tester) async {
    final container = await _pumpPage(
      tester,
      size: const Size(390, 844),
      network: const NetworkProps(
        appProxyEnabled: true,
        appProxyPresetIds: ['chatgpt'],
      ),
    );
    await tester.drag(find.text('ChatGPT'), const Offset(-500, 0));
    await tester.pumpAndSettle();
    expect(container.read(networkSettingProvider).appProxyPresetIds, isEmpty);
  });

  testWidgets('right clicking an app rule deletes it on desktop', (
    tester,
  ) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.windows;
    final container = await _pumpPage(
      tester,
      size: const Size(1280, 800),
      network: const NetworkProps(
        appProxyEnabled: true,
        appProxyPresetIds: ['chatgpt'],
      ),
    );
    final l10n = currentAppLocalizations;
    await tester.tapAt(
      tester.getCenter(find.text('ChatGPT')),
      buttons: kSecondaryMouseButton,
    );
    await tester.pumpAndSettle();
    expect(find.text(l10n.delete), findsOneWidget);
    await tester.tap(find.text(l10n.delete));
    await tester.pumpAndSettle();
    expect(container.read(networkSettingProvider).appProxyPresetIds, isEmpty);
    debugDefaultTargetPlatformOverride = null;
  });

  testWidgets('add sheet shows the 30 circle close button', (tester) async {
    await _pumpPage(
      tester,
      size: const Size(390, 844),
      network: const NetworkProps(
        appProxyEnabled: true,
        appProxyPresetIds: ['chatgpt'],
      ),
    );
    final l10n = currentAppLocalizations;
    await tester.tap(find.text(l10n.customRoutingAdd).first);
    await _pumpSheetFrames(tester);
    final close = find.byKey(const ValueKey('tj-sheet-close'));
    expect(close, findsOneWidget);
    expect(tester.getSize(close), const Size(30, 30));
    await tester.tap(close);
    await _pumpSheetFrames(tester);
    expect(find.byType(TjSheet), findsNothing);
  });

  testWidgets('exit sheet shows the 30 circle close button', (tester) async {
    await _pumpPage(
      tester,
      size: const Size(390, 844),
      network: const NetworkProps(
        appProxyEnabled: true,
        appProxyPresetIds: ['chatgpt'],
      ),
    );
    final l10n = currentAppLocalizations;
    await tester.tap(find.text('ChatGPT').first);
    await _pumpSheetFrames(tester);
    expect(find.text(l10n.customRoutingChooseExit('ChatGPT')), findsOneWidget);
    final close = find.byKey(const ValueKey('tj-sheet-close'));
    expect(close, findsOneWidget);
    expect(tester.getSize(close), const Size(30, 30));
    await tester.tap(close);
    await _pumpSheetFrames(tester);
    expect(find.text(l10n.customRoutingChooseExit('ChatGPT')), findsNothing);
  });

  testWidgets('exit picker lists every line and selects nodes and groups', (
    tester,
  ) async {
    const groups = <Group>[
      Group(
        name: '🇯🇵 东京 · 10',
        type: GroupType.URLTest,
        hidden: false,
        all: [
          Proxy(name: '🇯🇵 东京 · 10', type: 'ss'),
          Proxy(name: '🇯🇵 东京 · 11', type: 'ss'),
        ],
      ),
      Group(
        name: '🇭🇰 香港 · 06',
        type: GroupType.URLTest,
        hidden: false,
        all: [
          Proxy(name: '🇭🇰 香港 · 06', type: 'ss'),
          Proxy(name: '🇭🇰 香港 · 07', type: 'ss'),
        ],
      ),
      Group(
        name: '🇺🇸 美国 · 02',
        type: GroupType.URLTest,
        hidden: false,
        all: [
          Proxy(name: '🇺🇸 洛杉矶住宅', type: 'ss'),
          Proxy(name: '🇺🇸 美国 · 02', type: 'ss'),
        ],
      ),
      Group(
        name: '⚡ 自动选择',
        type: GroupType.Selector,
        hidden: false,
        all: [Proxy(name: '🇯🇵 东京 · 10', type: 'ss')],
      ),
      Group(
        name: tianjiResidentialRootName,
        type: GroupType.Selector,
        hidden: false,
        all: [
          Proxy(name: '🇯🇵 东京家宽 · 04', type: 'selector'),
          Proxy(name: '🇯🇵 大阪家宽', type: 'selector'),
        ],
      ),
    ];
    final container = ProviderContainer();
    addTearDown(container.dispose);
    globalState.container = container;
    container.read(groupsProvider.notifier).value = groups;
    final testUrl = container.read(realTestUrlProvider());
    container.read(delayDataSourceProvider.notifier).value = {
      testUrl: {'🇯🇵 东京 · 10': 38, '🇭🇰 香港 · 06': 80},
    };
    final draft = ValueNotifier<List<String>>([]);
    addTearDown(draft.dispose);
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: TestApp(
          child: SizedBox(
            width: 390,
            height: 1400,
            child: CustomRoutingExitPicker(draft: draft, objectName: 'ChatGPT'),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final l10n = currentAppLocalizations;

    TjLineRow row(String name) => tester
        .widgetList<TjLineRow>(find.byType(TjLineRow))
        .firstWhere((line) => line.name == name);

    Future<void> reveal(String text) async {
      await tester.scrollUntilVisible(
        find.text(text),
        160,
        scrollable: find.byType(Scrollable).last,
      );
    }

    expect(find.text(l10n.customRoutingMore), findsNothing);
    expect(row('东京 · 10').delayMs, 38);
    expect(row('香港 · 06').delayMs, 80);

    final hkHeader = l10n.customRoutingRegionAutoFastest('香港 · 06');
    await tester.tap(find.textContaining(hkHeader));
    await tester.pump();
    expect(draft.value, ['🇭🇰 香港 · 06']);

    await reveal('洛杉矶住宅');
    expect(row('洛杉矶住宅').delayMs, isNull);
    expect(row('洛杉矶住宅').regionCode, 'US');
    await tester.tap(find.text('洛杉矶住宅'));
    await tester.pump();
    expect(draft.value, ['🇺🇸 洛杉矶住宅']);
    expect(row('洛杉矶住宅').selected, isTrue);

    await reveal('东京家宽 · 04');
    expect(row('东京家宽 · 04').regionCode, 'JP');
    await tester.tap(find.text('东京家宽 · 04'));
    await tester.pump();
    expect(draft.value, ['🇯🇵 东京家宽 · 04']);
    await reveal('大阪家宽');
    expect(row('大阪家宽').regionCode, 'JP');

    await tester.enterText(find.byType(BusinessLineSearchField), '洛杉矶');
    await tester.pumpAndSettle();
    expect(find.text('东京 · 10'), findsNothing);
    expect(find.textContaining(hkHeader), findsNothing);
    expect(find.text('洛杉矶住宅'), findsOneWidget);
    expect(find.text('美国 · 02'), findsNothing);
    debugDefaultTargetPlatformOverride = null;
  });
}

Future<ProviderContainer> _pumpPage(
  WidgetTester tester, {
  required Size size,
  NetworkProps? network,
  List<Override> overrides = const [],
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  final container = ProviderContainer(
    overrides: [
      viewSizeProvider.overrideWithBuild((_, _) => size),
      ...overrides,
    ],
  );
  addTearDown(container.dispose);
  globalState.container = container;
  if (network != null) {
    container.read(networkSettingProvider.notifier).update((_) => network);
  }
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: const TestApp(child: CustomRoutingView()),
    ),
  );
  await tester.pumpAndSettle();
  return container;
}

Future<void> _pumpSheetFrames(WidgetTester tester) async {
  for (var index = 0; index < 24; index++) {
    await tester.pump(const Duration(milliseconds: 50));
  }
}

Profile _tianjiProfile() => const Profile(
  id: 1,
  type: ProfileType.url,
  label: '天机云',
  url: 'https://api.tianjiyun.org/s/abcdefgh',
  autoUpdateDuration: Duration(days: 1),
  autoUpdate: false,
);

class _DeniedSystemAction extends SystemAction {
  @override
  Future<bool> isInstalledAppsPermissionGranted() async => false;
}

SiteRoutingRule? _changedRule;
bool? _changedEnabled;

void _captureRuleChange(SiteRoutingRule rule, bool enabled) {
  _changedRule = rule;
  _changedEnabled = enabled;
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
