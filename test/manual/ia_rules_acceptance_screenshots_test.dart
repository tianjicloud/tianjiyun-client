import 'dart:io';

import 'package:flutter/services.dart';
import 'package:fl_clash/l10n/l10n.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/models/models.dart';
import 'package:fl_clash/providers/providers.dart';
import 'package:fl_clash/views/config/filters.dart';
import 'package:fl_clash/views/config/providers.dart';
import 'package:fl_clash/views/config/rules.dart';
import 'package:fl_clash/views/config/scripts.dart';
import 'package:fl_clash/views/profiles/custom/custom_proxies.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'ia_shot_harness.dart';

// flutter test test/manual/ia_rules_acceptance_screenshots_test.dart \
//   --dart-define=RUN_IA_SCREENSHOTS=true
const _run = bool.fromEnvironment('RUN_IA_SCREENSHOTS');

class _FakeRules extends GlobalRules {
  @override
  Stream<List<Rule>> build() => Stream.value(const [
    Rule(
      id: 1,
      ruleAction: RuleAction.DOMAIN_SUFFIX,
      content: 'example.com',
      ruleTarget: 'PROXY',
    ),
    Rule(
      id: 2,
      ruleAction: RuleAction.IP_CIDR,
      content: '10.0.0.0/8',
      ruleTarget: 'DIRECT',
    ),
  ]);
}

class _FakeScripts extends Scripts {
  @override
  Stream<List<Script>> build() => Stream.value([
    Script(
      id: 1,
      label: 'rewrite.js',
      lastUpdateTime: DateTime.now().subtract(const Duration(hours: 2)),
      url: 'https://example.com/rewrite.js',
    ),
    Script(
      id: 2,
      label: 'local.js',
      lastUpdateTime: DateTime.now().subtract(const Duration(days: 3)),
    ),
  ]);
}

class _EmptyScripts extends Scripts {
  @override
  Stream<List<Script>> build() => Stream.value(const []);
}

class _FakeClashProviders extends ClashProviders {
  @override
  Stream<List<ClashProvider>> build() => Stream.value(const [
    ClashProvider(
      id: 1,
      label: 'geosite-cn',
      url: 'https://example.com/cn.yaml',
    ),
    ClashProvider(id: 2, label: 'ads', url: 'https://example.com/ads.yaml'),
  ]);
}

class _FakeProxies extends CustomProxies {
  @override
  Stream<List<CustomProxy>> build() => Stream.value([
    CustomProxy.fromDefinition({
      'name': '家宽 · 洛杉矶',
      'type': 'ss',
      'server': '1.2.3.4',
      'port': 8388,
    }, id: 1),
    CustomProxy.fromDefinition({
      'name': '东京 04',
      'type': 'vmess',
      'server': 'tokyo.example.com',
      'port': 443,
    }, id: 2),
  ]);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    await AppLocalizations.load(const Locale('zh', 'CN'));
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('plugins.flutter.io/path_provider'),
          (_) async => Directory.systemTemp.path,
        );
  });

  testWidgets(
    'AdvRules',
    (tester) async => renderIaPage(
      tester,
      filename: 'AdvRules.png',
      size: const Size(390, 844),
      desktop: false,
      dark: false,
      page: (context) => const AddedRulesView(),
      overrides: [globalRulesProvider.overrideWith(_FakeRules.new)],
      verify: () => expect(find.text('添加规则'), findsWidgets),
    ),
    skip: !_run,
    timeout: const Timeout(Duration(seconds: 300)),
  );

  testWidgets(
    'Scripts',
    (tester) async => renderIaPage(
      tester,
      filename: 'Scripts.png',
      size: const Size(390, 844),
      desktop: false,
      dark: false,
      page: (context) => const ScriptsView(),
      overrides: [scriptsProvider.overrideWith(_FakeScripts.new)],
      seed: null,
    ),
    skip: !_run,
    timeout: const Timeout(Duration(seconds: 300)),
  );

  testWidgets(
    'Providers',
    (tester) async => renderIaPage(
      tester,
      filename: 'Providers.png',
      size: const Size(390, 844),
      desktop: false,
      dark: false,
      page: (context) => const ClashProvidersView(),
      overrides: [clashProvidersProvider.overrideWith(_FakeClashProviders.new)],
      seed: null,
    ),
    skip: !_run,
    timeout: const Timeout(Duration(seconds: 300)),
  );

  testWidgets(
    'Filters',
    (tester) async => renderIaPage(
      tester,
      filename: 'Filters.png',
      size: const Size(390, 844),
      desktop: false,
      dark: false,
      page: (context) => const FiltersView(),
      overrides: [],
      seed: (container) {
        container
            .read(appSettingProvider.notifier)
            .update(
              (state) => state.copyWith(
                filters: const [
                  Filter(label: '香港', regex: '港|HK'),
                  Filter(label: '日本', regex: '日本|JP'),
                ],
              ),
            );
      },
    ),
    skip: !_run,
    timeout: const Timeout(Duration(seconds: 300)),
  );

  testWidgets(
    'CustomProxies',
    (tester) async => renderIaPage(
      tester,
      filename: 'CustomProxies.png',
      size: const Size(390, 844),
      desktop: false,
      dark: false,
      page: (context) => const CustomProxiesView(),
      overrides: [
        customProxiesProvider.overrideWith(_FakeProxies.new),
        customProxyCoreErrorsProvider.overrideWith(
          (ref) async => <int, String>{},
        ),
      ],
      seed: null,
    ),
    skip: !_run,
    timeout: const Timeout(Duration(seconds: 300)),
  );

  testWidgets(
    'ScriptsEmpty',
    (tester) async => renderIaPage(
      tester,
      filename: 'ScriptsEmpty.png',
      size: const Size(390, 844),
      desktop: false,
      dark: false,
      page: (context) => const ScriptsView(),
      overrides: [scriptsProvider.overrideWith(_EmptyScripts.new)],
    ),
    skip: !_run,
    timeout: const Timeout(Duration(seconds: 300)),
  );
}
