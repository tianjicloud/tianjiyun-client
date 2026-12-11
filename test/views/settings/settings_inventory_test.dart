import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/models/models.dart';
import 'package:fl_clash/providers/providers.dart';
import 'package:fl_clash/state.dart';
import 'package:fl_clash/ui/tj/tj.dart';
import 'package:fl_clash/views/activity/activity_view.dart';
import 'package:fl_clash/views/config/network.dart';
import 'package:fl_clash/views/dashboard/business_theme.dart';
import 'package:fl_clash/views/system_service.dart';
import 'package:fl_clash/views/tools.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../../helpers/test_app.dart';
import '../../helpers/test_profiles.dart';
import '../../helpers/traffic_stats_store.dart';

const _subscriptionUrl = 'https://sub1.tianjiyun.org/s/test_subscription_001';

Profile _profile() =>
    Profile.normal(label: 'Tianji Plan', url: _subscriptionUrl);

Future<ProviderContainer> _pumpCategory(
  WidgetTester tester,
  BusinessSettingsCategory category, {
  Size size = const Size(1400, 3000),
  ViewMode mode = ViewMode.desktop,
  Profile? profile,
  List<Override> overrides = const [],
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  final currentProfile = profile ?? _profile();
  final container = ProviderContainer(
    overrides: [
      idleTrafficStatsOverride(),
      viewModeProvider.overrideWithValue(mode),
      profilesProvider.overrideWith(() => TestProfiles([currentProfile])),
      currentProfileIdProvider.overrideWithBuild((_, _) => currentProfile.id),
      ...overrides,
    ],
  );
  addTearDown(container.dispose);
  globalState.container = container;
  container.read(viewSizeProvider.notifier).update((_) => size);
  container
      .read(appSettingProvider.notifier)
      .update((state) => state.copyWith(developerMode: true));

  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: TestApp(
        child: BusinessTheme(
          child: BusinessSettingsCategoryView(
            category: category,
            developerMode: true,
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return container;
}

List<String> _rowTitles(WidgetTester tester) {
  return [
    for (final row in tester.widgetList<TjRow>(find.byType(TjRow))) row.title,
  ];
}

void main() {
  setUpAll(() {
    globalState.appEnv = 'dev';
    globalState.packageInfo = PackageInfo(
      appName: 'TianjiCloud',
      packageName: 'org.tianjiyun.app',
      version: '0.9.10',
      buildNumber: '1',
    );
  });

  setUp(() {
    system.hasHelperServiceOverride = true;
  });

  tearDown(() {
    system.hasHelperServiceOverride = null;
  });

  testWidgets('通用 keeps its settings and drops about and help', (tester) async {
    await _pumpCategory(tester, BusinessSettingsCategory.general);
    final l = currentAppLocalizations;
    expect(
      _rowTitles(tester),
      containsAll(<String>[
        l.language,
        l.serviceManage,
        l.profileExpiryNotifications,
        l.antiLeakMode,
        l.healthTelemetryTitle,
        l.businessAutoLaunchTitle,
        l.silentLaunch,
        l.businessAutoRunTitle,
        l.businessCloseWindow,
        l.hotkeyManagement,
        l.businessOnDemandConnection,
      ]),
    );
    expect(find.text(l.businessHelp), findsNothing);
    expect(find.text(l.about), findsNothing);
    expect(find.text(l.feedbackTitle), findsNothing);
    expect(find.text(l.logUploadRecords), findsNothing);
  });

  testWidgets('网络 keeps its settings and drops custom routing', (tester) async {
    await _pumpCategory(tester, BusinessSettingsCategory.network);
    final l = currentAppLocalizations;
    expect(
      _rowTitles(tester),
      containsAll(<String>[
        l.systemProxy,
        l.tun,
        'IPv6',
        l.businessToolsLocalDirect,
        l.backgroundResidentialCheck,
      ]),
    );
    expect(find.text(l.customRoutingTitle), findsNothing);
    expect(find.text(l.tianjiLineTitle), findsNothing);
  });

  testWidgets('the line section appears in network on the backup line', (
    tester,
  ) async {
    final profile = _profile();
    await _pumpCategory(
      tester,
      BusinessSettingsCategory.network,
      profile: profile,
      overrides: [
        tianjiIpNodesActiveSinceProvider(
          profile.id,
        ).overrideWith((ref) async => DateTime.now()),
      ],
    );
    final l = currentAppLocalizations;
    expect(find.text(l.tianjiLineTitle), findsOneWidget);
    expect(find.text(l.tianjiSwitchToRegularLine), findsOneWidget);
  });

  testWidgets('关于与更新 keeps update, version and about in one place', (
    tester,
  ) async {
    await _pumpCategory(tester, BusinessSettingsCategory.update);
    final l = currentAppLocalizations;
    expect(find.text(l.businessSettingsAboutAndUpdate), findsWidgets);
    expect(
      _rowTitles(tester),
      containsAll(<String>[
        l.autoCheckUpdate,
        l.businessVersion,
        l.businessSubscriptionAutoUpdate,
        l.about,
      ]),
    );
    expect(find.text(l.tianjiLineTitle), findsNothing);
    expect(
      find.textContaining(globalState.packageInfo.version),
      findsOneWidget,
    );
  });

  testWidgets('mobile layout keeps the general, network and update rows', (
    tester,
  ) async {
    await _pumpCategory(
      tester,
      BusinessSettingsCategory.general,
      mode: ViewMode.mobile,
    );
    final l = currentAppLocalizations;
    expect(
      _rowTitles(tester),
      containsAll(<String>[
        l.language,
        l.serviceManage,
        l.profileExpiryNotifications,
        l.antiLeakMode,
        l.healthTelemetryTitle,
        l.businessAutoLaunchTitle,
        l.silentLaunch,
        l.businessAutoRunTitle,
        l.businessCloseWindow,
        l.hotkeyManagement,
        l.businessOnDemandConnection,
      ]),
    );
    expect(_rowTitles(tester), isNot(contains(l.businessToolsAppearance)));
    expect(find.text(l.about), findsNothing);
    expect(find.text(l.businessHelp), findsNothing);

    await _pumpCategory(
      tester,
      BusinessSettingsCategory.network,
      mode: ViewMode.mobile,
    );
    expect(
      _rowTitles(tester),
      containsAll(<String>[
        l.systemProxy,
        l.tun,
        'IPv6',
        l.businessToolsLocalDirect,
        l.backgroundResidentialCheck,
      ]),
    );
    expect(find.text(l.customRoutingTitle), findsNothing);
    expect(find.text(l.tianjiLineTitle), findsNothing);

    await _pumpCategory(
      tester,
      BusinessSettingsCategory.update,
      mode: ViewMode.mobile,
    );
    expect(find.text(l.businessSettingsAboutAndUpdate), findsOneWidget);
    expect(
      _rowTitles(tester),
      containsAll(<String>[
        l.autoCheckUpdate,
        l.businessVersion,
        l.businessSubscriptionAutoUpdate,
        l.about,
      ]),
    );
    expect(find.text(l.tianjiLineTitle), findsNothing);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
  });

  testWidgets('mobile advanced has one network activity entry, in 排查', (
    tester,
  ) async {
    await _pumpCategory(
      tester,
      BusinessSettingsCategory.advanced,
      mode: ViewMode.mobile,
    );
    final l = currentAppLocalizations;
    expect(find.text(l.businessActivity), findsOneWidget);
    expect(find.text(l.businessSettingsTroubleshoot), findsOneWidget);
    expect(find.text(l.businessSettingsTroubleshootAndSystem), findsNothing);
    expect(find.text(l.businessActivityDesc), findsOneWidget);
    expect(_rowTitles(tester), isNot(contains(l.businessToolsRuntimeLogs)));
    expect(find.byType(ActivityView), findsNothing);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
  });

  testWidgets('a narrow desktop window keeps the desktop rows', (tester) async {
    await _pumpCategory(
      tester,
      BusinessSettingsCategory.general,
      mode: ViewMode.mobile,
      size: const Size(390, 3000),
    );
    final l = currentAppLocalizations;
    expect(find.text(l.feedbackTitle), findsNothing);
    expect(find.text(l.logUploadRecords), findsNothing);
    expect(find.text(l.about), findsNothing);
    expect(find.text(l.serviceManage), findsOneWidget);

    await _pumpCategory(
      tester,
      BusinessSettingsCategory.update,
      mode: ViewMode.mobile,
      size: const Size(390, 3000),
    );
    expect(find.text(l.checkUpdate), findsOneWidget);
    expect(find.text(l.about), findsOneWidget);

    await _pumpCategory(
      tester,
      BusinessSettingsCategory.network,
      mode: ViewMode.mobile,
      size: const Size(390, 3000),
    );
    expect(find.text(l.customRoutingTitle), findsNothing);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
  });

  testWidgets('高级 is regrouped and every old setting stays reachable', (
    tester,
  ) async {
    await _pumpCategory(tester, BusinessSettingsCategory.advanced);
    final l = currentAppLocalizations;
    expect(
      _rowTitles(tester),
      containsAll(<String>[
        l.businessSettingsTun,
        l.businessSettingsInboundPorts,
        'DNS',
        l.sniffer,
        l.businessSettingsRules,
        l.businessSettingsKernelOptions,
        l.businessSettingsGeoData,
        l.delayTestTimeout,
        l.checkCertificate,
        l.findProcessMode,
        l.autoCloseConnections,
        l.onlyStatisticsProxy,
        l.businessActivity,
        l.systemService,
        l.developerMode,
      ]),
    );
    for (final title in [
      l.connection,
      l.businessSettingsRulesAndKernel,
      l.businessSettingsBehavior,
      l.businessSettingsTroubleshootAndSystem,
    ]) {
      expect(find.text(title), findsOneWidget);
    }
    // Old entries are gone: advanced config, test url row, resources and
    // (on a Tianji subscription) the icons row.
    expect(find.text(l.advancedConfig), findsNothing);
    expect(find.text(l.testUrl), findsNothing);
    expect(find.text(l.resources), findsNothing);
    expect(find.text(l.businessSettingsIcons), findsNothing);
  });

  testWidgets('system service shows its real status', (tester) async {
    final l = currentAppLocalizations;
    for (final (name, label) in [
      ('ready', l.systemServiceRunningShort),
      ('notReady', l.systemServiceNotInstalled),
      ('manifestMissing', l.systemServiceAbnormal),
    ]) {
      await _pumpCategory(
        tester,
        BusinessSettingsCategory.advanced,
        overrides: [
          systemServiceReadinessNameProvider.overrideWithValue(
            () async => name,
          ),
        ],
      );
      final row = find.ancestor(
        of: find.text(currentAppLocalizations.systemService),
        matching: find.byType(TjRow),
      );
      expect(
        find.descendant(of: row, matching: find.text(label)),
        findsOneWidget,
        reason: name,
      );
      await tester.pumpWidget(const SizedBox.shrink());
    }
  });

  testWidgets('android advanced exposes proxy connection and writes the vpn', (
    tester,
  ) async {
    system.isDesktopOverride = false;
    system.isAndroidOverride = true;
    addTearDown(() {
      system.isDesktopOverride = null;
      system.isAndroidOverride = null;
    });
    final container = await _pumpCategory(
      tester,
      BusinessSettingsCategory.advanced,
      mode: ViewMode.mobile,
      size: const Size(390, 3000),
    );
    final l = currentAppLocalizations;
    expect(find.text(l.proxyConnectionTitle), findsOneWidget);
    final before = container.read(vpnSettingProvider).enable;

    await tester.tap(find.text(l.proxyConnectionTitle));
    await tester.pump();
    expect(container.read(vpnSettingProvider).enable, !before);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
  });

  testWidgets('android advanced keeps inbound rows and the system toggles', (
    tester,
  ) async {
    system.isDesktopOverride = false;
    system.isAndroidOverride = true;
    addTearDown(() {
      system.isDesktopOverride = null;
      system.isAndroidOverride = null;
    });
    await _pumpCategory(
      tester,
      BusinessSettingsCategory.advanced,
      mode: ViewMode.mobile,
      size: const Size(390, 3000),
    );
    final l = currentAppLocalizations;
    expect(find.text(l.businessSettingsTroubleshoot), findsOneWidget);
    expect(find.text(l.exclude), findsOneWidget);
    expect(find.text(l.showNotificationStopAction), findsOneWidget);
    expect(find.text(l.businessSystemProxyHttp), findsOneWidget);
    expect(find.text(l.allowBypass), findsOneWidget);
    expect(find.text(l.advancedConfig), findsNothing);

    await tester.ensureVisible(find.text(l.businessSettingsInboundPorts));
    await tester.tap(find.text(l.businessSettingsInboundPorts));
    await tester.pumpAndSettle();
    expect(find.text(l.mixedPort), findsWidgets);
    expect(find.text(l.allowLan), findsWidgets);
    expect(find.text(l.externalController), findsWidgets);
    expect(find.text(l.authentication), findsWidgets);
    expect(find.text(l.bypassDomain), findsNothing);
    expect(find.text(l.userAgent), findsNothing);
    expect(find.text(l.delayTestTimeout), findsNothing);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
  });

  testWidgets('android TUN page drops the duplicate bypass row', (
    tester,
  ) async {
    system.isDesktopOverride = false;
    system.isAndroidOverride = true;
    system.hasHelperServiceOverride = false;
    addTearDown(() {
      system.isDesktopOverride = null;
      system.isAndroidOverride = null;
    });
    await _pumpCategory(
      tester,
      BusinessSettingsCategory.advanced,
      mode: ViewMode.mobile,
      size: const Size(390, 3000),
    );
    final l = currentAppLocalizations;

    await tester.tap(find.text(l.businessSettingsTun));
    await tester.pumpAndSettle();
    expect(find.text(l.bypassPrivateRoute), findsNothing);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
  });

  testWidgets('advanced subpages keep the old professional settings', (
    tester,
  ) async {
    await _pumpCategory(tester, BusinessSettingsCategory.advanced);
    final l = currentAppLocalizations;

    await tester.tap(find.text(l.businessSettingsInboundPorts));
    await tester.pumpAndSettle();
    expect(find.text(l.mixedPort), findsWidgets);
    expect(find.text(l.allowLan), findsWidgets);
    expect(find.byType(SystemProxyItem), findsNothing);
    expect(find.text(l.findProcessMode), findsNothing);
    expect(find.text('IPv6'), findsNothing);
    expect(find.text(l.businessToolsConnectionRequests), findsNothing);
    expect(find.text(l.externalController), findsWidgets);
    expect(find.text(l.authentication), findsWidgets);
    expect(find.text(l.bypassDomain), findsWidgets);
    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();

    await tester.tap(find.text(l.businessSettingsKernelOptions));
    await tester.pumpAndSettle();
    expect(find.text('Hosts'), findsWidgets);
    expect(find.text(l.appendSystemDns), findsWidgets);
    expect(find.text(l.checkCertificate), findsNothing);
    expect(find.text(l.port), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('TUN shows a read-only status and drops the bypass row', (
    tester,
  ) async {
    final container = await _pumpCategory(
      tester,
      BusinessSettingsCategory.advanced,
    );
    final l = currentAppLocalizations;
    container
        .read(patchClashConfigProvider.notifier)
        .update(
          (state) => state.copyWith(tun: state.tun.copyWith(enable: true)),
        );
    await tester.pumpAndSettle();

    await tester.tap(find.text(l.businessSettingsTun));
    await tester.pumpAndSettle();
    final toolbar = tester.getRect(find.byType(TjPageToolbar));
    final banner = tester.getRect(find.text(l.businessTunTakeoverDescription));
    expect(banner.top, greaterThanOrEqualTo(toolbar.bottom));
    expect(find.text(l.tun), findsNothing);
    expect(find.text(l.status), findsOneWidget);
    expect(find.text(l.enabled), findsOneWidget);
    expect(find.text(l.bypassPrivateRoute), findsNothing);

    container
        .read(tunStartFailedProvider.notifier)
        .record(requested: true, running: false);
    await tester.pumpAndSettle();
    expect(find.text(l.enabled), findsNothing);
    expect(find.text(l.disabled), findsOneWidget);

    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
  });

  testWidgets('the rules row opens the rules page', (tester) async {
    await _pumpCategory(tester, BusinessSettingsCategory.advanced);
    final l = currentAppLocalizations;

    await tester.tap(find.text(l.businessSettingsRules));
    await tester.pumpAndSettle();

    expect(find.text(l.businessOverrideSettings), findsWidgets);
    expect(find.text(l.ruleProviders), findsWidgets);
    expect(find.text(l.systemService), findsNothing);
    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    expect(find.text(l.businessSettingsRules), findsOneWidget);
  });

  testWidgets('network activity opens from advanced and returns', (
    tester,
  ) async {
    await _pumpCategory(tester, BusinessSettingsCategory.advanced);
    final l = currentAppLocalizations;

    await tester.tap(find.text(l.businessActivity));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.byType(ActivityView), findsOneWidget);
    expect(
      find.descendant(
        of: find.byType(ActivityView),
        matching: find.text('${l.settings} / ${l.businessActivity}'),
      ),
      findsOneWidget,
    );

    await tester.tap(find.byTooltip('Back'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.byType(ActivityView), findsNothing);
    expect(find.text(l.businessActivity), findsOneWidget);
  });

  testWidgets('the mobile entry exposes all four categories', (tester) async {
    tester.view.physicalSize = const Size(390, 2000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final profile = _profile();
    final container = ProviderContainer(
      overrides: [
        idleTrafficStatsOverride(),
        viewModeProvider.overrideWithValue(ViewMode.mobile),
        profilesProvider.overrideWith(() => TestProfiles([profile])),
        currentProfileIdProvider.overrideWithBuild((_, _) => profile.id),
      ],
    );
    addTearDown(container.dispose);
    globalState.container = container;
    container
        .read(viewSizeProvider.notifier)
        .update((_) => const Size(390, 2000));

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const TestApp(
          child: BusinessTheme(child: BusinessMobileSettingsView()),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final l = currentAppLocalizations;
    expect(
      _rowTitles(tester),
      containsAll(<String>[
        l.businessToolsGeneral,
        l.network,
        l.businessSettingsAboutAndUpdate,
        l.businessSettingsAdvanced,
      ]),
    );
    expect(find.text(l.businessSettingsGeneralSummary), findsOneWidget);
    expect(find.text(l.businessSettingsAdvancedSummary), findsOneWidget);
    // No version footer on the entry page.
    expect(find.textContaining(globalState.packageInfo.version), findsNothing);
  });

  testWidgets('通用 has no dashboard cards row any more', (tester) async {
    await _pumpCategory(
      tester,
      BusinessSettingsCategory.general,
      mode: ViewMode.mobile,
      size: const Size(390, 3000),
    );
    final l = currentAppLocalizations;
    expect(find.text(l.dashboardCardsTitle), findsNothing);
    expect(find.text(l.language), findsWidgets);
  });
}
