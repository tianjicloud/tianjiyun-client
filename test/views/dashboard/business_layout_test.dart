import 'dart:async';

import 'package:prism_ui/prism_ui.dart';
import 'package:fl_clash/views/dashboard/business_theme.dart';
import 'package:fl_clash/views/dashboard/business_exit_warning_banner.dart';
import 'package:fl_clash/common/residential.dart';
import 'package:fl_clash/common/system.dart';
import 'package:fl_clash/common/app_update.dart';
import 'package:fl_clash/core/traffic/model.dart';
import 'package:fl_clash/core/residential.dart';
import 'package:fl_clash/common/service_probe.dart' show routedOutbound;
import 'package:fl_clash/core/traffic/service.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/l10n/l10n.dart';
import 'package:fl_clash/models/models.dart';
import 'package:fl_clash/providers/ip_quality.dart';
import 'package:fl_clash/providers/outbound_ip.dart';
import 'package:fl_clash/providers/selection_check.dart';
import 'package:fl_clash/providers/selection_verification.dart';
import 'package:fl_clash/providers/providers.dart';
import 'package:fl_clash/providers/routed_probe.dart';
import 'package:fl_clash/state.dart';
import 'package:fl_clash/ui/macos_style.dart';
import 'package:fl_clash/ui/tj/tj.dart';
import 'package:fl_clash/views/dashboard/business.dart';
import 'package:fl_clash/views/dashboard/edit.dart';
import 'package:fl_clash/views/config/advanced.dart';
import 'package:fl_clash/views/dashboard/widgets/network_takeover.dart';
import 'package:fl_clash/views/dashboard/widgets/outbound_mode.dart';
import 'package:fl_clash/views/dashboard/widgets/profiles.dart';
import 'package:fl_clash/views/dashboard/widgets/traffic_savings.dart';
import 'package:fl_clash/views/dashboard/widgets/card.dart';
import 'package:fl_clash/views/dashboard/widgets/core_status_button.dart';
import 'package:fl_clash/views/dashboard/widgets/current_outbound.dart';
import 'package:fl_clash/views/dashboard/widgets/memory_info.dart';
import 'package:fl_clash/views/dashboard/widgets/traffic.dart';
import 'package:fl_clash/views/dashboard/widgets/quick_lines.dart';
import 'package:fl_clash/views/about.dart';
import 'package:fl_clash/views/dashboard/widgets/update_status.dart';
import 'package:fl_clash/views/dashboard/widgets/scene_bar.dart';
import 'package:fl_clash/views/dashboard/widgets/segmented.dart';
import 'package:fl_clash/widgets/marquee_text.dart';
import 'package:fl_clash/views/dashboard/widgets/service_status.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter/gestures.dart' show kLongPressTimeout;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../../helpers/preferences.dart';
import '../../helpers/test_app.dart';
import '../../helpers/test_profiles.dart';
import '../../helpers/traffic_stats_store.dart';

class _IdleIpProbe extends OutboundIpProbe {
  @override
  RoutedProbeState<String, IpInfo> build() => const RoutedProbeState({});

  @override
  void watch(String target) {}

  @override
  void unwatch(String target) {}
}

class _VerifiedIpProbe extends OutboundIpProbe {
  @override
  RoutedProbeState<String, IpInfo> build() => const RoutedProbeState({
    routedOutbound: ProbeEntry(
      phase: ProbePhase.fresh,
      value: IpInfo(ip: '203.0.113.42', countryCode: 'JP'),
      stamp: RouteStamp(
        coreEpoch: 1,
        routeVersion: 1,
        hostEpoch: 1,
        proxied: true,
        hits: [RouteHit(host: 'example.com', proxy: 'Tokyo', exit: 'Tokyo')],
        chains: ['Tokyo'],
      ),
    ),
  });

  @override
  void watch(String target) {}

  @override
  void unwatch(String target) {}
}

class _FailedIpProbe extends OutboundIpProbe {
  @override
  RoutedProbeState<String, IpInfo> build() => const RoutedProbeState({
    routedOutbound: ProbeEntry(phase: ProbePhase.failed),
  });

  @override
  void watch(String target) {}

  @override
  void unwatch(String target) {}
}

class _UpdateAction extends CommonAction {
  int installs = 0;

  @override
  Future<void> installUpdate() async {
    installs++;
  }
}

class _TunRetrySetupAction extends SetupAction {
  int requests = 0;
  int applications = 0;

  @override
  Future<AuthorizeCode> authorizeCore() async {
    requests++;
    return AuthorizeCode.none;
  }

  @override
  Future<bool> applyProfile({
    bool silence = false,
    bool force = false,
    Future<void> Function()? preloadInvoke,
  }) async {
    applications++;
    ref
        .read(tunStartFailedProvider.notifier)
        .record(requested: true, running: true);
    return true;
  }
}

class _FakeSetupAction extends SetupAction {
  int restarts = 0;
  Exception? error;
  Completer<void>? gate;

  @override
  Future<void> restartVpn() async {
    restarts++;
    final gate = this.gate;
    if (gate != null) await gate.future;
    final error = this.error;
    if (error != null) throw error;
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late ProviderContainer container;
  late TrafficAccountingService stats;
  late _UpdateAction updateAction;
  late SetupAction setupAction;

  setUp(() async {
    await mockPreferences();
    globalState.packageInfo = PackageInfo(
      appName: 'TianjiCloud',
      packageName: 'org.tianjiyun.app',
      version: '0.9.10',
      buildNumber: '1',
    );
    updateAction = _UpdateAction();
    setupAction = SetupAction();
    stats = TrafficAccountingService(
      store: MemoryTrafficStatsStore(),
      readSnapshot: () async => const TrafficSnapshot(
        version: 1,
        epoch: 1,
        mainlandDirect: TrafficBytes.zero,
        proxy: TrafficBytes.zero,
        otherDirect: TrafficBytes.zero,
      ),
    );
    container = ProviderContainer(
      overrides: [
        tianjiApiEnabledProvider.overrideWithValue(false),
        commonActionProvider.overrideWith(() => updateAction),
        setupActionProvider.overrideWith(() => setupAction),
        profilesProvider.overrideWith(
          () => TestProfiles([
            Profile(
              id: 1,
              type: ProfileType.url,
              label: 'Tianji',
              url: 'https://sub1.tianjiyun.org/s/test_subscription_001',
              lastUpdateDate: DateTime(2026, 11, 19),
              autoUpdateDuration: const Duration(days: 1),
            ),
          ]),
        ),
        outboundIpProbeProvider.overrideWith(_IdleIpProbe.new),
        trafficStatsProvider.overrideWithValue(stats),
      ],
    );
    globalState.container = container;
    container.read(currentProfileIdProvider.notifier).value = 1;
    final profile = container.read(currentProfileProvider)!;
    container
        .read(profilesProvider.notifier)
        .put(
          profile.copyWith(
            overrides: ProfileOverrides(
              residentialExit: '🇯🇵 东京家宽 · 01',
              residentialSubscriptionFingerprint: resolveTianjiProfile(
                profile,
              )!.fingerprint,
            ),
          ),
        );
    container.read(groupsProvider.notifier).value = const [
      Group(
        name: tianjiResidentialRootName,
        type: GroupType.Selector,
        all: [Proxy(name: '🇯🇵 东京家宽 · 01', type: 'URLTest')],
      ),
      Group(
        name: '🇯🇵 东京家宽 · 01',
        type: GroupType.URLTest,
        all: [Proxy(name: 'home-a', type: 'ss')],
      ),
    ];
    container
        .read(groupsSourceProfileProvider.notifier)
        .set(profileId: profile.id, url: profile.url);
  });

  tearDown(() {
    container.dispose();
    stats.dispose();
  });

  testWidgets('dashboard sections keep their rects as live state changes', (
    tester,
  ) async {
    for (final (viewport, platform, targetPlatform) in [
      (const Size(560, 3000), SupportPlatform.Android, TargetPlatform.android),
      (const Size(1280, 3000), SupportPlatform.Windows, TargetPlatform.windows),
      (const Size(1280, 3000), SupportPlatform.MacOS, TargetPlatform.macOS),
    ]) {
      tester.view.physicalSize = viewport;
      tester.view.devicePixelRatio = 1;
      final dashboard = ProviderContainer(
        parent: container,
        overrides: [
          outboundIpProbeProvider.overrideWith(_VerifiedIpProbe.new),
          coreStatusProvider.overrideWithBuild(
            (_, _) => CoreStatus.disconnected,
          ),
          currentProfileProvider.overrideWithValue(
            container.read(currentProfileProvider),
          ),
          networkSettingProvider.overrideWithBuild(
            (_, _) => const NetworkProps(systemProxy: true),
          ),
          selectionCheckProvider.overrideWithBuild(
            (_, _) => SelectionVerdict.untouched,
          ),
        ],
      );
      addTearDown(dashboard.dispose);
      dashboard.read(runTimeProvider.notifier).value = 1000;
      final testUrl = dashboard.read(realTestUrlProvider());
      dashboard
          .read(delayDataSourceProvider.notifier)
          .setDelay(Delay(name: 'home-a', url: testUrl, value: 1));
      dashboard
          .read(outboundIpProbeProvider.notifier)
          .state = const RoutedProbeState({
        routedOutbound: ProbeEntry(
          phase: ProbePhase.fresh,
          value: IpInfo(ip: '1.1.1.1', countryCode: 'US'),
        ),
      });
      dashboard
          .read(appSettingProvider.notifier)
          .update(
            (state) => state.copyWith(
              businessDashboardCards: BusinessDashboardCard.values,
            ),
          );
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: dashboard,
          child: TestApp(
            theme: ThemeData(platform: targetPlatform),
            child: BusinessDashboardView(platform: platform),
          ),
        ),
      );
      await tester.pump();
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));

      List<({String type, Rect rect})> dashboardRects() => [
        for (final element in find.byType(DashboardCard).evaluate())
          if (element.renderObject case final RenderBox box)
            (
              type: element.widget.runtimeType.toString(),
              rect: box.localToGlobal(Offset.zero) & box.size,
            ),
        for (final finder in [
          find.byType(CurrentOutboundCard),
          find.byType(SceneBar),
          find.byType(QuickLines),
          find.byType(BusinessLineCard),
          find.byType(CoreStatusButton),
          find.byType(MemoryInfo),
          find.byType(ServiceStatusCard),
        ])
          for (final element in finder.evaluate())
            if (element.renderObject case final RenderBox box)
              (
                type: element.widget.runtimeType.toString(),
                rect: box.localToGlobal(Offset.zero) & box.size,
              ),
        for (final element
            in find
                .byWidgetPredicate(
                  (widget) => widget.runtimeType.toString() == '_ControlBar',
                )
                .evaluate())
          if (element.renderObject case final RenderBox box)
            (
              type: element.widget.runtimeType.toString(),
              rect: box.localToGlobal(Offset.zero) & box.size,
            ),
      ];

      final initial = dashboardRects();
      expect(initial, isNotEmpty);
      dashboard.read(sceneActionProvider.notifier).state =
          const SceneApplyState(profileId: 1, applying: true);
      await tester.pump();
      expect(dashboardRects(), initial);
      dashboard.read(sceneActionProvider.notifier).state =
          const SceneApplyState(profileId: 1);
      await tester.pump();
      expect(dashboardRects(), initial);

      dashboard
          .read(trafficsProvider.notifier)
          .addTraffic(const Traffic(up: 1, down: 1));
      await tester.pump();
      expect(dashboardRects(), initial);

      dashboard
          .read(trafficsProvider.notifier)
          .addTraffic(const Traffic(up: 999900000, down: 999900000));
      await tester.pump();
      expect(dashboardRects(), initial);

      dashboard.read(runTimeProvider.notifier).value = 3599999000;
      await tester.pump();
      expect(dashboardRects(), initial);
      await tester.pump(const Duration(seconds: 1));

      dashboard
          .read(outboundIpProbeProvider.notifier)
          .state = const RoutedProbeState({
        routedOutbound: ProbeEntry(
          phase: ProbePhase.fresh,
          value: IpInfo(ip: '255.255.255.255', countryCode: 'US'),
        ),
      });
      await tester.pump();
      expect(dashboardRects(), initial);

      dashboard
          .read(delayDataSourceProvider.notifier)
          .setDelay(Delay(name: 'home-a', url: testUrl, value: 9999));
      await tester.pump();
      expect(dashboardRects(), initial);

      dashboard.read(coreStatusProvider.notifier).value = CoreStatus.connecting;
      await tester.pump();
      expect(dashboardRects(), initial);

      dashboard.read(coreStatusProvider.notifier).value = CoreStatus.connected;
      await tester.pump();
      expect(dashboardRects(), initial);

      dashboard.read(runTimeProvider.notifier).value = 1000;
      await tester.pump();
      expect(dashboardRects(), initial);

      dashboard.read(coreStatusProvider.notifier).value = CoreStatus.connecting;
      await tester.pump();
      expect(dashboardRects(), initial);

      dashboard.read(coreStatusProvider.notifier).value =
          CoreStatus.disconnected;
      await tester.pump();
      expect(dashboardRects(), initial);

      dashboard
          .read(outboundIpProbeProvider.notifier)
          .state = const RoutedProbeState({
        routedOutbound: ProbeEntry(phase: ProbePhase.failed),
      });
      await tester.pump();
      expect(dashboardRects(), initial);

      final tallRects = dashboardRects();
      final pageScroll = find
          .descendant(
            of: find.byType(SingleChildScrollView).first,
            matching: find.byType(Scrollable),
          )
          .first;
      final scrollable = tester.state<ScrollableState>(pageScroll);
      expect(scrollable.position.maxScrollExtent, 0);
      tester.view.physicalSize = Size(viewport.width, 900);
      await tester.pump();
      await tester.pump();
      expect(scrollable.position.maxScrollExtent, greaterThan(0));
      final shortRects = dashboardRects();
      expect(shortRects.length, tallRects.length);
      for (var index = 0; index < tallRects.length; index++) {
        expect(shortRects[index].type, tallRects[index].type);
        expect(shortRects[index].rect.left, tallRects[index].rect.left);
        expect(shortRects[index].rect.width, tallRects[index].rect.width);
      }
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
    }
    addTearDown(tester.view.reset);
  });

  testWidgets('macOS disconnected home keeps quick lines and settings cards', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final macContainer = ProviderContainer(
      parent: container,
      overrides: [
        isStartProvider.overrideWithValue(false),
        coreStatusProvider.overrideWithBuild((_, _) => CoreStatus.disconnected),
      ],
    );
    addTearDown(macContainer.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: macContainer,
        child: TestApp(
          locale: const Locale('zh', 'CN'),
          theme: ThemeData(platform: TargetPlatform.macOS),
          child: const BusinessDashboardView(platform: SupportPlatform.MacOS),
        ),
      ),
    );
    await tester.pump();
    expect(find.text('当前线路'), findsOneWidget);
    expect(find.byType(QuickLines), findsOneWidget);
    expect(find.text('URLTEST'), findsNothing);
    expect(find.byType(BusinessExitWarningBanner), findsNothing);
    expect(find.byType(TrafficSavingsCard), findsNothing);
    expect(find.byType(ProfilesCard), findsNothing);
    expect(find.text('下载'), findsOneWidget);
    expect(find.text('上传'), findsOneWidget);
    expect(find.text('运行时长'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('macOS business home matches the Windows proportions', (
    tester,
  ) async {
    container.read(groupsProvider.notifier).value = const [
      Group(
        name: tianjiResidentialRootName,
        type: GroupType.Selector,
        hidden: false,
        all: [
          Proxy(name: '🇯🇵 东京家宽 · 01', type: 'URLTest'),
          Proxy(name: '🇸🇬 新加坡家宽 · 02', type: 'ss'),
        ],
      ),
      Group(
        name: '🇯🇵 东京家宽 · 01',
        type: GroupType.URLTest,
        hidden: false,
        all: [Proxy(name: 'home-a', type: 'ss')],
      ),
    ];
    Future<({Size power, double segment, double quickCard})> measure(
      SupportPlatform platform,
      TargetPlatform target,
    ) async {
      tester.view.physicalSize = const Size(1280, 800);
      tester.view.devicePixelRatio = 1;
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: TestApp(
            locale: const Locale('zh', 'CN'),
            theme: ThemeData(platform: target),
            child: BusinessDashboardView(platform: platform),
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      final power = tester.getSize(
        find.byWidgetPredicate(
          (widget) => widget is CustomPaint && widget.painter is OrbitPainter,
        ),
      );
      final segment = tester.getSize(
        find.byType(BusinessSegmented<DesktopTakeover>),
      );
      final quickCard = tester.getSize(
        find
            .descendant(
              of: find.byType(QuickLines),
              matching: find.byType(DashboardCard),
            )
            .first,
      );
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(milliseconds: 1));
      return (
        power: power,
        segment: segment.height,
        quickCard: quickCard.height,
      );
    }

    addTearDown(tester.view.reset);
    final windows = await measure(
      SupportPlatform.Windows,
      TargetPlatform.windows,
    );
    final macos = await measure(SupportPlatform.MacOS, TargetPlatform.macOS);
    expect(windows.power.width, closeTo(184 * 1.3 + 4, 0.1));
    expect(macos.power, windows.power);
    expect(windows.segment, 34);
    expect(macos.segment, windows.segment);
    expect(windows.quickCard, 76);
    expect(macos.quickCard, windows.quickCard);
    expect(tester.takeException(), isNull);
  });

  for (final scenario in [
    (
      name: 'connecting',
      started: true,
      status: CoreStatus.connecting,
      probe: _IdleIpProbe.new,
      action: '连接中…',
    ),
    (
      name: 'connected',
      started: true,
      status: CoreStatus.connected,
      probe: _VerifiedIpProbe.new,
      action: '已连接 · 点击断开',
    ),
    (
      name: 'connected with failed probe',
      started: true,
      status: CoreStatus.connected,
      probe: _FailedIpProbe.new,
      action: '已连接 · 点击断开',
    ),
  ]) {
    testWidgets('macOS ${scenario.name} home shows its state and action', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(1280, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final stateContainer = ProviderContainer(
        parent: container,
        overrides: [
          isStartProvider.overrideWithValue(scenario.started),
          coreStatusProvider.overrideWithBuild((_, _) => scenario.status),
          runTimeProvider.overrideWithBuild((_, _) => 3600000),
          outboundIpProbeProvider.overrideWith(scenario.probe),
          ipQualityProvider('203.0.113.42').overrideWith(
            (_) async => const IpQuality(
              ip: '203.0.113.42',
              source: IpQualitySource.ipApiCom,
              type: IpType.residential,
              organization: 'SoftBank',
            ),
          ),
        ],
      );
      addTearDown(stateContainer.dispose);
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: stateContainer,
          child: TestApp(
            locale: const Locale('zh', 'CN'),
            theme: ThemeData(platform: TargetPlatform.macOS),
            child: const BusinessDashboardView(platform: SupportPlatform.MacOS),
          ),
        ),
      );
      await tester.pump();
      expect(find.text(scenario.action), findsWidgets);
      expect(find.byType(BusinessExitWarningBanner), findsNothing);
      expect(find.text('URLTEST'), findsNothing);
      expect(find.text('下载'), findsOneWidget);
      expect(find.text('上传'), findsOneWidget);
      expect(find.text('运行时长'), findsOneWidget);
      if (scenario.name == 'connecting') {
        expect(find.text('连接中…'), findsWidgets);
      } else {
        expect(find.text('当前线路'), findsOneWidget);
      }
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox.shrink());
    });
  }

  testWidgets('business dashboard uses saved card visibility and order', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const TestApp(
          locale: Locale('zh', 'CN'),
          child: BusinessDashboardView(platform: SupportPlatform.Windows),
        ),
      ),
    );
    await tester.pump();
    expect(
      container.read(appSettingProvider).businessDashboardCards,
      defaultBusinessDashboardCards,
    );
    expect(find.byType(CurrentOutboundCard), findsOneWidget);
    expect(find.text('网络接管'), findsOneWidget);
    expect(find.byType(BusinessLineCard), findsNothing);
    expect(find.byType(TrafficSavingsCard), findsNothing);
    expect(find.byType(ProfilesCard), findsNothing);

    container
        .read(appSettingProvider.notifier)
        .update(
          (state) => state.copyWith(
            businessDashboardCards: const [
              BusinessDashboardCard.networkSpeed,
              BusinessDashboardCard.subscription,
            ],
          ),
        );
    await tester.pump();
    expect(find.byType(BusinessLineCard), findsNothing);
    expect(find.byType(TrafficSavingsCard), findsNothing);
    expect(find.byType(NetworkSpeedCard), findsOneWidget);
    expect(find.byType(ProfilesCard), findsOneWidget);
    expect(
      tester.getTopLeft(find.byType(NetworkSpeedCard)).dx,
      lessThan(tester.getTopLeft(find.byType(ProfilesCard)).dx),
    );
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 5));
  });

  for (final (platform, targetPlatform) in [
    (SupportPlatform.Windows, TargetPlatform.windows),
    (SupportPlatform.MacOS, TargetPlatform.macOS),
  ]) {
    testWidgets('$platform default home shows the same three blocks', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(1280, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: TestApp(
            locale: const Locale('zh', 'CN'),
            theme: ThemeData(platform: targetPlatform),
            child: BusinessDashboardView(platform: platform),
          ),
        ),
      );
      await tester.pump();
      final l = AppLocalizations.of(
        tester.element(find.byType(BusinessDashboardView)),
      );
      expect(find.byType(CurrentOutboundCard), findsOneWidget);
      expect(find.text(l.outboundMode), findsOneWidget);
      expect(find.text(l.networkTakeover), findsOneWidget);
      expect(find.byType(QuickLines), findsOneWidget);
      expect(find.byType(BusinessLineCard), findsNothing);
      expect(find.byType(ProfilesCard), findsNothing);
      expect(find.byType(TrafficSavingsCard), findsNothing);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox.shrink());
    });

    testWidgets('$platform default home names the line once', (tester) async {
      tester.view.physicalSize = const Size(1280, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      container.read(runTimeProvider.notifier).value = null;
      final profile = container.read(currentProfileProvider)!;
      container
          .read(profilesProvider.notifier)
          .put(
            profile.copyWith(
              selectedMap: {tianjiResidentialRootName: '🇯🇵 东京家宽 · 01'},
              currentGroupName: tianjiResidentialRootName,
            ),
          );
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: TestApp(
            locale: const Locale('zh', 'CN'),
            theme: ThemeData(platform: targetPlatform),
            child: BusinessDashboardView(platform: platform),
          ),
        ),
      );
      await tester.pump();
      expect(
        find.byWidgetPredicate(
          (widget) => widget is MarqueeText && widget.text.contains('东京家宽'),
        ),
        findsOneWidget,
      );
      expect(find.byType(BusinessLineCard), findsNothing);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox.shrink());
    });
  }

  testWidgets(
    'the desktop home keeps one retry row through refusal and TUN start failure',
    (tester) async {
      tester.view.physicalSize = const Size(1280, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final setup = _TunRetrySetupAction();
      setupAction = setup;
      container.read(runTimeProvider.notifier).value = 1000;
      container
          .read(systemActionProvider.notifier)
          .setTakeover(DesktopTakeover.tun);
      container
          .read(networkSettingProvider.notifier)
          .update((state) => state.copyWith(tunAuthorizationDeclined: true));
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const TestApp(
            locale: Locale('en'),
            child: BusinessDashboardView(platform: SupportPlatform.Windows),
          ),
        ),
      );
      await tester.pump();
      final l = AppLocalizations.current;
      expect(find.text(l.tunAuthorizationFallback), findsOneWidget);
      expect(find.byType(BusinessExitWarningBanner), findsOneWidget);
      expect(setup.requests, 0);
      await tester.tap(find.text(l.businessAuthorizeTun));
      await tester.pump();
      expect(setup.requests, 1);
      expect(find.byType(BusinessExitWarningBanner), findsNothing);
      container
          .read(tunStartFailedProvider.notifier)
          .record(requested: true, running: false);
      await tester.pump();
      expect(find.text(l.tunStartFailedFallback), findsOneWidget);
      await tester.tap(find.text(l.retry));
      await tester.pump();
      expect(setup.requests, 2);
      expect(setup.applications, 2);
      expect(find.byType(BusinessExitWarningBanner), findsNothing);
      await tester.pumpWidget(const SizedBox.shrink());
    },
  );

  testWidgets('the control card shows and switches every takeover state', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    container
        .read(patchClashConfigProvider.notifier)
        .update((state) => state.copyWith.tun(enable: false));
    container
        .read(networkSettingProvider.notifier)
        .update((state) => state.copyWith(systemProxy: false));
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const TestApp(
          locale: Locale('zh', 'CN'),
          child: BusinessDashboardView(platform: SupportPlatform.Windows),
        ),
      ),
    );
    await tester.pump();
    final l = AppLocalizations.of(
      tester.element(find.byType(BusinessDashboardView)),
    );
    BusinessSegmented<DesktopTakeover> segments() =>
        tester.widget<BusinessSegmented<DesktopTakeover>>(
          find.byType(BusinessSegmented<DesktopTakeover>),
        );
    expect(segments().selected, DesktopTakeover.systemProxy);

    await tester.tap(find.text(l.systemProxy));
    await tester.pump();
    expect(segments().selected, DesktopTakeover.systemProxy);
    expect(
      container.read(desktopTakeoverProvider),
      DesktopTakeover.systemProxy,
    );

    await tester.tap(find.text(l.tun));
    await tester.pump();
    expect(segments().selected, DesktopTakeover.tun);
    expect(container.read(desktopTakeoverProvider), DesktopTakeover.tun);

    expect(find.text(l.turnOff), findsNothing);
    expect(segments().items, hasLength(2));
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  for (final (platform, targetPlatform) in [
    (SupportPlatform.Windows, TargetPlatform.windows),
    (SupportPlatform.MacOS, TargetPlatform.macOS),
  ]) {
    for (final brightness in Brightness.values) {
      for (final (width, scale) in [
        (760.0, 1.0),
        (760.0, 1.3),
        (960.0, 1.3),
        (1280.0, 1.3),
      ]) {
        testWidgets(
          '$platform default home fits $width at ${scale}x in $brightness',
          (tester) async {
            tester.view.physicalSize = Size(width, 900);
            tester.view.devicePixelRatio = 1;
            tester.platformDispatcher.textScaleFactorTestValue = scale;
            addTearDown(tester.view.reset);
            addTearDown(
              tester.platformDispatcher.clearTextScaleFactorTestValue,
            );
            container.read(viewSizeProvider.notifier).value = Size(width, 900);
            await tester.pumpWidget(
              UncontrolledProviderScope(
                container: container,
                child: TestApp(
                  theme: ThemeData(
                    platform: targetPlatform,
                    colorScheme: seededColorScheme(
                      seedColor: BusinessPalette.blue,
                      brightness: brightness,
                    ),
                  ),
                  locale: const Locale('zh', 'CN'),
                  child: BusinessDashboardView(platform: platform),
                ),
              ),
            );
            await tester.pump();
            expect(find.byType(CurrentOutboundCard), findsOneWidget);
            expect(tester.takeException(), isNull);
            await tester.pumpWidget(const SizedBox.shrink());
            await tester.pump(const Duration(seconds: 5));
          },
        );
      }
    }
  }

  testWidgets('business dashboard editor adds, removes, reorders, and resets', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1280, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    container
        .read(appSettingProvider.notifier)
        .update(
          (state) => state.copyWith(
            businessDashboardCards: const [
              BusinessDashboardCard.monthlyTraffic,
            ],
          ),
        );
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: TestApp(
          locale: const Locale('zh', 'CN'),
          child: Consumer(
            builder: (context, ref, _) => SingleChildScrollView(
              child: BusinessDashboardEditor(
                cards: ref.watch(
                  appSettingProvider.select(
                    (state) => state.businessDashboardCards,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    expect(find.byType(BusinessDashboardEditor), findsOneWidget);
    await tester.tap(find.byTooltip('移除').first);
    await tester.pump();
    expect(container.read(appSettingProvider).businessDashboardCards, isEmpty);
    await tester.tap(find.byTooltip('添加').first);
    await tester.pump();
    expect(container.read(appSettingProvider).businessDashboardCards, [
      BusinessDashboardCard.residentialLines,
    ]);
    await tester.tap(find.text('重置'));
    await tester.pump();
    expect(
      container.read(appSettingProvider).businessDashboardCards,
      defaultBusinessDashboardCards,
    );
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 5));
  });

  testWidgets('business dashboard editor persists drag order', (tester) async {
    tester.view.physicalSize = const Size(1280, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    const initial = [
      BusinessDashboardCard.monthlyTraffic,
      BusinessDashboardCard.subscription,
    ];
    container
        .read(appSettingProvider.notifier)
        .update((state) => state.copyWith(businessDashboardCards: initial));
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: TestApp(
          locale: const Locale('zh', 'CN'),
          child: Consumer(
            builder: (context, ref, _) => SingleChildScrollView(
              child: BusinessDashboardEditor(
                cards: ref.watch(
                  appSettingProvider.select(
                    (state) => state.businessDashboardCards,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    final handle = find
        .byWidgetPredicate((widget) => widget is ReorderableDragStartListener)
        .first;
    final gesture = await tester.startGesture(tester.getCenter(handle));
    await tester.pump(kLongPressTimeout + const Duration(milliseconds: 50));
    for (var step = 0; step < 10; step++) {
      await gesture.moveBy(const Offset(0, 13));
      await tester.pump(const Duration(milliseconds: 50));
    }
    await gesture.up();
    await tester.pumpAndSettle();
    expect(container.read(appSettingProvider).businessDashboardCards, const [
      BusinessDashboardCard.subscription,
      BusinessDashboardCard.monthlyTraffic,
    ]);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 5));
  });

  testWidgets('unsafe outbound warning restores rule mode', (tester) async {
    container
        .read(patchClashConfigProvider.notifier)
        .update((state) => state.copyWith(mode: Mode.global));
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const TestApp(
          locale: Locale('en'),
          child: BannerHost(
            stacked: false,
            topInset: 0,
            child: BusinessOutboundModeWarning(),
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));
    expect(tester.getSize(find.byType(BusinessOutboundModeWarning)).height, 0);
    expect(find.text('Global mode is active'), findsOneWidget);
    await tester.tap(find.text('Global mode is active'));
    await tester.pump();
    expect(container.read(patchClashConfigProvider).mode, Mode.rule);
    await tester.pump(const Duration(seconds: 5));
  });

  testWidgets('Android advanced settings can change outbound mode', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const TestApp(
          locale: Locale('en'),
          child: AdvancedConfigView(isAndroid: true),
        ),
      ),
    );
    await tester.pump();
    expect(find.byType(OutboundModeInline), findsOneWidget);
    await tester.tap(find.text('Global'));
    await tester.pump();
    expect(container.read(patchClashConfigProvider).mode, Mode.global);
  });

  for (final brightness in Brightness.values) {
    for (final (width, scale) in [
      (1000.0, 1.0),
      (1200.0, 1.2),
      (390.0, 1.0),
      (390.0, 1.6),
    ]) {
      testWidgets(
        'subscribed English home fits $brightness $width at scale $scale',
        (tester) async {
          tester.view.physicalSize = Size(width, 900);
          tester.view.devicePixelRatio = 1;
          tester.platformDispatcher.textScaleFactorTestValue = scale;
          addTearDown(tester.view.reset);
          addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
          container.read(viewSizeProvider.notifier).value = Size(width, 900);
          final profile = container.read(currentProfileProvider)!;
          container
              .read(profilesProvider.notifier)
              .put(
                profile.copyWith(
                  subscriptionInfo: SubscriptionInfo(
                    upload: 0,
                    download: 50 * 1024 * 1024 * 1024,
                    total: 100 * 1024 * 1024 * 1024,
                    expire:
                        DateTime.now()
                            .add(const Duration(days: 30))
                            .millisecondsSinceEpoch ~/
                        1000,
                  ),
                ),
              );
          await tester.pumpWidget(
            UncontrolledProviderScope(
              container: container,
              child: TestApp(
                theme: ThemeData(
                  colorScheme: seededColorScheme(
                    seedColor: BusinessPalette.blue,
                    brightness: brightness,
                  ),
                ),
                locale: const Locale('en'),
                child: const BusinessDashboardView(
                  platform: SupportPlatform.Windows,
                ),
              ),
            ),
          );
          await tester.pump();
          expect(find.byType(OutboundModeInline), findsOneWidget);
          expect(find.byType(OutboundModeCard), findsNothing);
          expect(find.byType(MobileUsageCard), findsNothing);
          expect(find.byType(BusinessAIStatusCard), findsNothing);
          expect(find.byType(TrafficSavingsCard), findsNothing);
          expect(tester.takeException(), isNull);
          await tester.pumpWidget(const SizedBox.shrink());
          await tester.pump(const Duration(seconds: 5));
        },
      );
    }
  }

  testWidgets(
    'desktop keeps outbound mode when scene controls are unavailable',
    (tester) async {
      tester.view.physicalSize = const Size(1200, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      container.read(viewSizeProvider.notifier).value = const Size(1200, 900);
      final sceneUnavailableContainer = ProviderContainer(
        parent: container,
        overrides: [
          scenePolicyProvider.overrideWithValue(
            const ScenePolicy(
              available: false,
              current: null,
              suspended: false,
            ),
          ),
        ],
      );
      addTearDown(sceneUnavailableContainer.dispose);
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: sceneUnavailableContainer,
          child: const TestApp(
            locale: Locale('en'),
            child: BusinessDashboardView(platform: SupportPlatform.Windows),
          ),
        ),
      );
      await tester.pump();
      expect(find.byType(SceneBar), findsNothing);
      expect(find.byType(OutboundModeInline), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
    },
  );

  for (final about in [false, true]) {
    testWidgets(
      'update stays visible on ${about ? 'about' : 'business home'}',
      (tester) async {
        tester.view.physicalSize = const Size(1200, 900);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        container.read(viewSizeProvider.notifier).value = const Size(1200, 900);
        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: TestApp(
              locale: const Locale('en'),
              child: about
                  ? const AboutView()
                  : const BusinessDashboardView(
                      platform: SupportPlatform.Windows,
                    ),
            ),
          ),
        );
        await tester.pump();
        expect(find.text('Update ready'), findsNothing);
        final download = container.read(updateDownloadStateProvider.notifier);
        download.value = const UpdateDownloading(
          'v0.9.10',
          received: 1,
          total: 4,
        );
        await tester.pump();
        await tester.pump(const Duration(seconds: 1));
        expect(find.text('25%'), findsOneWidget);
        download.value = const UpdateReady('v0.9.10', '/test/update.exe');
        await tester.pump();
        await tester.pump(const Duration(seconds: 1));
        expect(find.text('Update ready'), findsWidgets);
        if (!about) {
          await tester.tap(
            find.descendant(
              of: find.byType(UpdateStatusButton),
              matching: find.text('Update ready'),
            ),
          );
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 400));
          await tester.tap(find.text('Update now'));
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 400));
          expect(updateAction.installs, 1);
        }
        download.value = null;
        await tester.pump();
        await tester.pump(const Duration(seconds: 1));
        expect(find.text('Update ready'), findsNothing);
        expect(tester.takeException(), isNull);
        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pump();
      },
    );
  }

  for (final brightness in Brightness.values) {
    for (final (width, scale, captureOff, residential) in [
      (1200.0, 1.0, false, true),
      (1024.0, 1.25, false, true),
      (800.0, 1.0, false, true),
      (800.0, 2.0, false, true),
      (390.0, 1.6, false, true),
      (1200.0, 1.0, true, true),
      (1200.0, 1.0, false, false),
      (800.0, 2.0, false, false),
      (390.0, 1.6, false, false),
    ]) {
      testWidgets(
        'business home fits $brightness $width at scale $scale, capture off $captureOff, residential $residential',
        (tester) async {
          tester.view.physicalSize = Size(width, 700);
          tester.view.devicePixelRatio = 1;
          tester.platformDispatcher.textScaleFactorTestValue = scale;
          addTearDown(tester.view.resetPhysicalSize);
          addTearDown(tester.view.resetDevicePixelRatio);
          addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
          container.read(viewSizeProvider.notifier).value = Size(width, 700);
          if (!residential) {
            final profile = container.read(currentProfileProvider)!;
            container
                .read(profilesProvider.notifier)
                .put(profile.copyWith(overrides: const ProfileOverrides()));
            container.read(groupsProvider.notifier).value = const [
              Group(
                name: '天机云',
                type: GroupType.Selector,
                now: '⚡ 自动选择',
                all: [Proxy(name: '⚡ 自动选择', type: 'URLTest')],
              ),
            ];
          }
          if (captureOff) {
            container.read(runTimeProvider.notifier).value = 1;
            container
                .read(networkSettingProvider.notifier)
                .update((state) => state.copyWith(systemProxy: false));
            container
                .read(patchClashConfigProvider.notifier)
                .update((state) => state.copyWith.tun(enable: false));
          }

          await tester.pumpWidget(
            UncontrolledProviderScope(
              container: container,
              child: TestApp(
                theme: ThemeData(
                  colorScheme: seededColorScheme(
                    seedColor: BusinessPalette.blue,
                    brightness: brightness,
                  ),
                ),
                locale: const Locale('zh', 'CN'),
                child: const BusinessDashboardView(
                  platform: SupportPlatform.Windows,
                ),
              ),
            ),
          );
          await tester.pump();

          expect(find.byType(ResidentialExitCard), findsNothing);
          expect(find.byType(BusinessLineCard), findsNothing);
          expect(find.byType(ProfilesCard), findsNothing);
          expect(find.byType(OutboundModeInline), findsOneWidget);
          if (width / scale >= 640) {
            expect(find.text('网络接管'), findsOneWidget);
          }
          expect(find.text('尚未接管电脑流量，请开启下方的系统代理或 TUN 模式。'), findsNothing);
          expect(tester.takeException(), isNull);
          await tester.pumpWidget(const SizedBox.shrink());
          await tester.pump(const Duration(seconds: 5));
        },
      );
    }
  }

  for (final (platform, targetPlatform, size) in const [
    (SupportPlatform.Windows, TargetPlatform.windows, Size(1280, 900)),
    (SupportPlatform.MacOS, TargetPlatform.macOS, Size(1280, 900)),
    (SupportPlatform.Android, TargetPlatform.android, Size(390, 844)),
  ]) {
    testWidgets(
      '$platform home hides header edit icon and unavailable scene banner',
      (tester) async {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        container.read(viewSizeProvider.notifier).value = size;

        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: TestApp(
              theme: ThemeData(platform: targetPlatform),
              locale: const Locale('zh', 'CN'),
              child: BusinessDashboardView(platform: platform),
            ),
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 500));

        expect(find.byTooltip('编辑仪表盘'), findsNothing);
        expect(find.text('场景暂不可用'), findsNothing);

        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pump(const Duration(seconds: 5));
      },
    );
  }

  Future<void> pumpHome(
    WidgetTester tester,
    ProviderContainer scope, {
    Size size = const Size(390, 844),
    SupportPlatform platform = SupportPlatform.Android,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: scope,
        child: HostApp(
          navigatorKey: globalState.navigatorKey,
          locale: const Locale('zh', 'CN'),
          theme: ThemeData(platform: TargetPlatform.android),
          builder: (context, child) => BannerHost(
            stacked: false,
            topInset: 0,
            child: MacOSPlatformStyle(child: wrapViewScopes(context, child!)),
          ),
          home: BusinessDashboardView(platform: platform),
        ),
      ),
    );
    await tester.pump();
  }

  ProviderContainer vpnScope({required bool enabled, _FakeSetupAction? setup}) {
    final scope = ProviderContainer(
      parent: container,
      overrides: [
        vpnSettingProvider.overrideWithBuild(
          (_, _) => VpnProps(enable: enabled),
        ),
        if (setup != null) setupActionProvider.overrideWith(() => setup),
      ],
    );
    addTearDown(scope.dispose);
    return scope;
  }

  testWidgets('android home shows the proxy-off notice only while off', (
    tester,
  ) async {
    for (final enabled in [false, true]) {
      final scope = vpnScope(enabled: enabled);
      await pumpHome(tester, scope);
      final l = AppLocalizations.of(
        tester.element(find.byType(BusinessDashboardView)),
      );
      expect(
        find.text(l.mobileTrafficNotProxiedTitle),
        enabled ? findsNothing : findsOneWidget,
      );
      expect(
        find.text(l.mobileTrafficNotProxiedDesc),
        enabled ? findsNothing : findsOneWidget,
      );
      expect(find.text(l.proxyConnectionTitle), findsNothing);
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(seconds: 5));
    }
  });

  testWidgets('android home has no proxy connection switch in either layout', (
    tester,
  ) async {
    for (final size in const [Size(390, 844), Size(1280, 900)]) {
      final scope = vpnScope(enabled: false);
      await pumpHome(tester, scope, size: size);
      final l = AppLocalizations.of(
        tester.element(find.byType(BusinessDashboardView)),
      );
      expect(find.text(l.proxyConnectionTitle), findsNothing);
      expect(find.byType(VpnTile), findsNothing);
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(seconds: 5));
    }
  });

  testWidgets('android default home compares against the phone card list', (
    tester,
  ) async {
    system.isAndroidOverride = true;
    addTearDown(() => system.isAndroidOverride = null);
    expect(platformDefaultBusinessDashboardCards, const [
      BusinessDashboardCard.residentialLines,
      BusinessDashboardCard.monthlyTraffic,
    ]);
    final profile = container.read(currentProfileProvider)!;
    container
        .read(profilesProvider.notifier)
        .put(
          profile.copyWith(
            subscriptionInfo: SubscriptionInfo(
              upload: 0,
              download: 1024,
              total: 2048,
              expire: DateTime.now().millisecondsSinceEpoch ~/ 1000 + 86400,
            ),
          ),
        );
    final scope = ProviderContainer(
      parent: container,
      overrides: [
        appSettingProvider.overrideWithBuild(
          (_, _) => AppSettingProps(
            businessDashboardCards: platformDefaultBusinessDashboardCards,
          ),
        ),
        vpnSettingProvider.overrideWithBuild(
          (_, _) => const VpnProps(enable: true),
        ),
      ],
    );
    addTearDown(scope.dispose);
    await pumpHome(tester, scope);
    expect(find.byType(MobileUsageCard), findsOneWidget);
    expect(find.byType(ProfilesCard), findsNothing);
    expect(find.byType(QuickLines), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 5));
  });

  testWidgets('a saved network takeover card is skipped on Android', (
    tester,
  ) async {
    for (final size in const [Size(390, 844), Size(1280, 900)]) {
      final scope = vpnScope(enabled: false);
      scope
          .read(appSettingProvider.notifier)
          .update(
            (state) => state.copyWith(
              businessDashboardCards: const [
                BusinessDashboardCard.networkTakeover,
                BusinessDashboardCard.subscription,
              ],
            ),
          );
      await pumpHome(tester, scope, size: size);
      final l = AppLocalizations.of(
        tester.element(find.byType(BusinessDashboardView)),
      );
      expect(find.text(l.networkTakeover), findsNothing);
      expect(find.byType(ProfilesCard), findsOneWidget);
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(seconds: 5));
    }
  });

  testWidgets('started android home warns that mobile traffic is unproxied', (
    tester,
  ) async {
    final scope = ProviderContainer(
      parent: container,
      overrides: [
        vpnSettingProvider.overrideWithBuild(
          (_, _) => const VpnProps(enable: false),
        ),
        isStartProvider.overrideWithValue(true),
        coreStatusProvider.overrideWithBuild((_, _) => CoreStatus.connected),
      ],
    );
    addTearDown(scope.dispose);
    await pumpHome(tester, scope);
    final l = AppLocalizations.of(
      tester.element(find.byType(BusinessDashboardView)),
    );
    expect(
      find.descendant(
        of: find.byType(CurrentOutboundCard),
        matching: find.text(l.mobileTrafficNotProxiedTitle),
      ),
      findsOneWidget,
    );
    expect(find.text(l.businessExitVerified), findsNothing);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 5));
  });

  testWidgets('turning the notice on while stopped only saves the setting', (
    tester,
  ) async {
    final setup = _FakeSetupAction();
    final scope = vpnScope(enabled: false, setup: setup);
    await pumpHome(tester, scope);
    final l = AppLocalizations.of(
      tester.element(find.byType(BusinessDashboardView)),
    );
    await tester.tap(
      find.descendant(of: find.byType(TjNotice), matching: find.text(l.turnOn)),
    );
    await tester.pump();
    expect(scope.read(vpnSettingProvider).enable, isTrue);
    expect(setup.restarts, 0);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 5));
  });

  testWidgets('turning the notice on while running restarts the service', (
    tester,
  ) async {
    final setup = _FakeSetupAction();
    final scope = vpnScope(enabled: false, setup: setup);
    final running = ProviderContainer(
      parent: scope,
      overrides: [isStartProvider.overrideWithValue(true)],
    );
    addTearDown(running.dispose);
    await pumpHome(tester, running);
    final l = AppLocalizations.of(
      tester.element(find.byType(BusinessDashboardView)),
    );
    await tester.tap(
      find.descendant(of: find.byType(TjNotice), matching: find.text(l.turnOn)),
    );
    await tester.pump();
    await tester.pump();
    expect(scope.read(vpnSettingProvider).enable, isTrue);
    expect(setup.restarts, 1);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 5));
  });

  testWidgets('a failed one-tap enable reports through the banner', (
    tester,
  ) async {
    final setup = _FakeSetupAction()..error = Exception('restart failed');
    final scope = ProviderContainer(
      parent: vpnScope(enabled: false, setup: setup),
      overrides: [isStartProvider.overrideWithValue(true)],
    );
    addTearDown(scope.dispose);
    await pumpHome(tester, scope);
    final l = AppLocalizations.of(
      tester.element(find.byType(BusinessDashboardView)),
    );
    await tester.tap(
      find.descendant(of: find.byType(TjNotice), matching: find.text(l.turnOn)),
    );
    await tester.pump();
    await tester.pump();
    expect(setup.restarts, 1);
    expect(find.textContaining('restart failed'), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 5));
  });

  testWidgets('the phone bar shows expiry only when renewal is due', (
    tester,
  ) async {
    final scope = container;
    await pumpHome(tester, scope);
    final l = AppLocalizations.of(
      tester.element(find.byType(BusinessDashboardView)),
    );
    Future<void> setExpiry(DateTime? expiry) async {
      final profile = scope.read(profilesProvider).first;
      scope
          .read(profilesProvider.notifier)
          .put(
            profile.copyWith(
              showSubscriptionInfo: false,
              subscriptionInfo: expiry == null
                  ? null
                  : SubscriptionInfo(
                      expire: expiry.millisecondsSinceEpoch ~/ 1000,
                    ),
            ),
          );
      await tester.pump();
      await tester.pump();
    }

    await setExpiry(DateTime.now().add(const Duration(days: 30, hours: 1)));
    expect(find.textContaining(' · ${l.renew}'), findsNothing);

    await setExpiry(DateTime.now().add(const Duration(days: 7, hours: 1)));
    expect(find.text('${l.profileDaysLeft(7)} · ${l.renew}'), findsOneWidget);

    await setExpiry(DateTime.now().subtract(const Duration(days: 1)));
    expect(find.text('${l.expiredStatus} · ${l.renew}'), findsOneWidget);

    await setExpiry(null);
    expect(find.textContaining(' · ${l.renew}'), findsNothing);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 5));
  });

  testWidgets('android home switches the outbound mode', (tester) async {
    await pumpHome(tester, container);
    final l = AppLocalizations.of(
      tester.element(find.byType(BusinessDashboardView)),
    );
    expect(find.byType(OutboundModeInline), findsOneWidget);
    for (final (mode, label) in [
      (Mode.global, l.global),
      (Mode.direct, l.direct),
      (Mode.rule, l.rule),
    ]) {
      await tester.tap(find.text(label).last);
      await tester.pump();
      expect(container.read(patchClashConfigProvider).mode, mode);
    }
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 5));
  });

  testWidgets('android traffic card shows the remaining days in its tone', (
    tester,
  ) async {
    await pumpHome(tester, container);
    final context = tester.element(find.byType(BusinessDashboardView));
    final l = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    Future<Color?> show(Duration fromNow, String label) async {
      final profile = container.read(profilesProvider).first;
      container
          .read(profilesProvider.notifier)
          .put(
            profile.copyWith(
              subscriptionInfo: SubscriptionInfo(
                download: 10 * 1024 * 1024 * 1024,
                total: 200 * 1024 * 1024 * 1024,
                expire:
                    DateTime.now().add(fromNow).millisecondsSinceEpoch ~/ 1000,
              ),
            ),
          );
      await tester.pump();
      await tester.pump();
      final text = find.descendant(
        of: find.byType(MobileUsageCard),
        matching: find.text(label),
      );
      expect(text, findsOneWidget);
      return tester.widget<Text>(text).style?.color;
    }

    expect(
      await show(const Duration(days: 30, hours: 1), l.profileDaysLeft(30)),
      scheme.onSurfaceVariant,
    );
    expect(
      await show(const Duration(days: 5, hours: 1), l.profileDaysLeft(5)),
      BusinessPalette.warningText,
    );
    expect(await show(const Duration(days: -1), l.expiredStatus), scheme.error);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 5));
  });

  testWidgets('the android card editor hides but keeps network takeover', (
    tester,
  ) async {
    final scope = vpnScope(enabled: true);
    scope
        .read(appSettingProvider.notifier)
        .update(
          (state) => state.copyWith(
            businessDashboardCards: const [
              BusinessDashboardCard.networkTakeover,
              BusinessDashboardCard.subscription,
            ],
          ),
        );
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: scope,
        child: TestApp(
          locale: const Locale('zh', 'CN'),
          child: Consumer(
            builder: (context, ref, _) => SingleChildScrollView(
              child: BusinessDashboardEditor(
                android: true,
                cards: ref.watch(
                  appSettingProvider.select(
                    (state) => state.businessDashboardCards,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    final l = AppLocalizations.of(
      tester.element(find.byType(SingleChildScrollView)),
    );
    expect(find.text(l.networkTakeover), findsNothing);
    await tester.tap(find.byTooltip(l.remove).first);
    await tester.pump();
    expect(scope.read(appSettingProvider).businessDashboardCards, const [
      BusinessDashboardCard.networkTakeover,
    ]);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 5));
  });
}
