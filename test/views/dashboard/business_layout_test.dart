import 'package:fl_clash/common/app_update.dart';
import 'package:fl_clash/common/residential.dart';
import 'package:fl_clash/common/service_probe.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/models/models.dart';
import 'package:fl_clash/providers/ip_quality.dart';
import 'package:fl_clash/providers/outbound_ip.dart';
import 'package:fl_clash/providers/providers.dart';
import 'package:fl_clash/providers/service_status.dart';
import 'package:fl_clash/providers/routed_probe.dart';
import 'package:fl_clash/views/dashboard/business.dart';
import 'package:fl_clash/views/dashboard/widgets/update_status.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fl_clash/ui/banner.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart' show Override;

import '../../helpers/preferences.dart' as preferences;
import '../../helpers/test_app.dart';

const _probeUrl = 'https://home.invalid/ping';
const _lineGroup = '线路';
const _lineName = 'JP · 东京家宽 · 04 · 0.50x';
const _groups = [
  Group(
    name: _lineGroup,
    type: GroupType.Selector,
    testUrl: _probeUrl,
    all: [
      Proxy(name: _lineName, type: 'anytls'),
      Proxy(name: 'HK · 香港家宽 · 1.50x', type: 'anytls'),
    ],
  ),
];

final _profile = Profile(
  id: 1,
  type: ProfileType.url,
  label: 'Tianji',
  url: 'https://sub1.tianjiyun.org/s/home',
  autoUpdateDuration: Duration.zero,
  currentGroupName: _lineGroup,
  selectedMap: const {_lineGroup: _lineName},
  subscriptionInfo: SubscriptionInfo(
    upload: 20 * 1024 * 1024 * 1024,
    download: (26.7 * 1024 * 1024 * 1024).round(),
    total: 200 * 1024 * 1024 * 1024,
    expire:
        DateTime.now().add(const Duration(days: 386)).millisecondsSinceEpoch ~/
        1000,
  ),
);

const _residential = ResidentialPolicy(
  profileId: 1,
  fingerprint: 'home',
  configuredExit: null,
  selectedExit: null,
  active: false,
  rootAvailable: true,
  choices: [],
  catalogReady: true,
);

const _inactiveScene = ScenePolicy(
  available: false,
  current: null,
  suspended: false,
);

class _Probe extends OutboundIpProbe {
  @override
  RoutedProbeState<String, IpInfo> build() => const RoutedProbeState({
    routedOutbound: ProbeEntry(
      phase: ProbePhase.fresh,
      value: IpInfo(ip: '60.66.1.43', countryCode: 'JP'),
    ),
  });

  @override
  void watch(String target) {}

  @override
  void unwatch(String target) {}
}

class _FakeSetupAction extends SetupAction {
  int restarts = 0;
  Exception? error;

  @override
  Future<void> restartVpn() async {
    restarts++;
    final error = this.error;
    if (error != null) throw error;
  }
}

class _UpdateAction extends CommonAction {
  int installs = 0;

  @override
  void build() {}

  @override
  Future<void> installUpdate() async {
    installs++;
  }
}

Future<ProviderContainer> _container({
  required bool connected,
  bool vpnEnabled = true,
  bool pinTakeover = true,
  SetupAction? setup,
  CommonAction? commonAction,
  List<Override> extraOverrides = const [],
}) async {
  await preferences.mockPreferences();
  final container = ProviderContainer(
    overrides: [
      currentProfileProvider.overrideWithValue(_profile),
      groupsProvider.overrideWithBuild((_, _) => _groups),
      currentGroupsStateProvider.overrideWithValue(
        const GroupsState(value: _groups),
      ),
      selectedProxyNameProvider(_lineGroup).overrideWithValue(_lineName),
      delayDataSourceProvider.overrideWithBuild(
        (_, _) => const {
          _probeUrl: {_lineName: 37, 'HK · 香港家宽 · 1.50x': 42},
        },
      ),
      realTestUrlProvider().overrideWithValue(_probeUrl),
      tianjiApiEnabledProvider.overrideWithValue(false),
      residentialPolicyProvider.overrideWithValue(_residential),
      scenePolicyProvider.overrideWithValue(_inactiveScene),
      coreStatusProvider.overrideWithBuild(
        (_, _) => connected ? CoreStatus.connected : CoreStatus.disconnected,
      ),
      isStartProvider.overrideWithValue(connected),
      runTimeProvider.overrideWithBuild((_, _) => connected ? 8064000 : null),
      suspendProvider.overrideWithValue(false),
      outboundIpProbeProvider.overrideWith(_Probe.new),
      ipQualityProvider.overrideWith(
        (_, _) async => const IpQuality(
          ip: '60.66.1.43',
          source: IpQualitySource.identMe,
          type: IpType.residential,
        ),
      ),
      if (pinTakeover)
        desktopTakeoverProvider.overrideWithValue(DesktopTakeover.tun),
      vpnSettingProvider.overrideWithBuild(
        (_, _) => VpnProps(enable: vpnEnabled),
      ),
      if (setup != null) setupActionProvider.overrideWith(() => setup),
      if (commonAction != null)
        commonActionProvider.overrideWith(() => commonAction),
      ...extraOverrides,
    ],
  );
  container.listen(appSettingProvider, (_, _) {});
  container.read(viewSizeProvider.notifier).value = const Size(1280, 3000);
  container
      .read(trafficsProvider.notifier)
      .addTraffic(const Traffic(down: 2516582, up: 319488));
  return container;
}

Future<void> _pump(
  WidgetTester tester,
  ProviderContainer container, {
  required Size size,
  required SupportPlatform platform,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: TestApp(
        locale: const Locale('zh', 'CN'),
        child: BusinessDashboardView(platform: platform),
      ),
    ),
  );
  await tester.pump();
  await tester.pump();
}

const _cardKeys = [
  ValueKey('home-main-card'),
  ValueKey('home-outbound-card'),
  ValueKey('home-subscription-card'),
  ValueKey('home-takeover-card'),
  ValueKey('home-quick-lines-card'),
  ValueKey('home-traffic-card'),
  ValueKey('home-exit-ip-card'),
];

List<Rect> _rects(WidgetTester tester) => [
  for (final key in _cardKeys)
    if (find.byKey(key).evaluate().isNotEmpty) tester.getRect(find.byKey(key)),
];

void main() {
  testWidgets('home cards keep their rects as live state changes', (
    tester,
  ) async {
    for (final (size, platform) in [
      (const Size(560, 3000), SupportPlatform.Android),
      (const Size(1280, 3000), SupportPlatform.Windows),
      (const Size(1280, 3000), SupportPlatform.MacOS),
    ]) {
      final container = await _container(connected: true);
      addTearDown(container.dispose);
      await _pump(tester, container, size: size, platform: platform);

      final initial = _rects(tester);
      expect(initial, isNotEmpty);

      container
          .read(trafficsProvider.notifier)
          .addTraffic(const Traffic(up: 999, down: 999));
      await tester.pump();
      expect(_rects(tester), initial);

      container.read(runTimeProvider.notifier).value = 3599999000;
      await tester.pump();
      expect(_rects(tester), initial);

      container
          .read(outboundIpProbeProvider.notifier)
          .state = const RoutedProbeState({
        routedOutbound: ProbeEntry(
          phase: ProbePhase.fresh,
          value: IpInfo(ip: '255.255.255.255', countryCode: 'US'),
        ),
      });
      await tester.pump();
      expect(_rects(tester), initial);

      container
          .read(delayDataSourceProvider.notifier)
          .setDelay(const Delay(name: _lineName, url: _probeUrl, value: 9999));
      await tester.pump();
      expect(_rects(tester), initial);

      container.read(coreStatusProvider.notifier).value = CoreStatus.connecting;
      await tester.pump();
      expect(_rects(tester), initial);

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
    }
  });

  testWidgets('a disconnected desktop home still shows every card', (
    tester,
  ) async {
    final container = await _container(connected: false);
    addTearDown(container.dispose);
    await _pump(
      tester,
      container,
      size: const Size(1280, 900),
      platform: SupportPlatform.MacOS,
    );

    expect(find.text('未连接'), findsOneWidget);
    expect(find.text('常用线路'), findsOneWidget);
    expect(find.text('网络接管'), findsOneWidget);
    expect(find.text('实时流量'), findsOneWidget);
    expect(find.text('出口 IP'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('saved cards decide the home order and visibility', (
    tester,
  ) async {
    final container = await _container(connected: true);
    addTearDown(container.dispose);
    container
        .read(appSettingProvider.notifier)
        .update(
          (state) => state.copyWith(
            businessDashboardCards: const [
              BusinessDashboardCard.residentialLines,
              BusinessDashboardCard.outboundMode,
            ],
          ),
        );
    await _pump(
      tester,
      container,
      size: const Size(1280, 1800),
      platform: SupportPlatform.Windows,
    );

    expect(find.byKey(const ValueKey('home-quick-lines-card')), findsOneWidget);
    expect(find.byKey(const ValueKey('home-outbound-card')), findsOneWidget);
    expect(find.text('订阅与流量'), findsNothing);
    expect(find.text('网络接管'), findsNothing);
    expect(find.text('实时流量'), findsNothing);
    expect(find.text('出口 IP'), findsNothing);

    container
        .read(appSettingProvider.notifier)
        .update(
          (state) => state.copyWith(
            businessDashboardCards: const [
              BusinessDashboardCard.subscription,
              BusinessDashboardCard.outboundMode,
            ],
          ),
        );
    await tester.pump();
    final subscription = tester.getTopLeft(find.text('订阅与流量'));
    final outbound = tester.getTopLeft(find.text('出站模式'));
    expect(subscription.dy, outbound.dy);
    expect(subscription.dx, lessThan(outbound.dx));
  });

  testWidgets('desktop-only saved cards are skipped on a phone', (
    tester,
  ) async {
    final container = await _container(connected: true);
    addTearDown(container.dispose);
    container
        .read(appSettingProvider.notifier)
        .update(
          (state) => state.copyWith(
            businessDashboardCards: const [
              BusinessDashboardCard.networkTakeover,
              BusinessDashboardCard.subscription,
            ],
          ),
        );
    await _pump(
      tester,
      container,
      size: const Size(390, 844),
      platform: SupportPlatform.Android,
    );

    expect(find.text('网络接管'), findsNothing);
    expect(find.text('订阅与流量'), findsOneWidget);
  });

  testWidgets('legacy optional cards keep rendering in the home style', (
    tester,
  ) async {
    final container = await _container(
      connected: false,
      extraOverrides: [
        enabledServiceTargetsProvider.overrideWithValue(const []),
      ],
    );
    addTearDown(container.dispose);
    container
        .read(appSettingProvider.notifier)
        .update(
          (state) => state.copyWith(
            businessDashboardCards: const [
              BusinessDashboardCard.aiAvailability,
              BusinessDashboardCard.connectionStats,
            ],
          ),
        );
    await _pump(
      tester,
      container,
      size: const Size(1280, 1200),
      platform: SupportPlatform.Windows,
    );

    expect(find.byKey(const ValueKey('home-ai-card')), findsOneWidget);
    expect(
      find.byKey(const ValueKey('home-connection-stats-card')),
      findsOneWidget,
    );
    expect(find.text('AI 可用性'), findsOneWidget);
    expect(find.text('连接统计'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'the home takeover card shows the current way and opens settings',
    (tester) async {
      final container = await _container(connected: true, pinTakeover: false);
      addTearDown(container.dispose);
      await _pump(
        tester,
        container,
        size: const Size(1280, 1200),
        platform: SupportPlatform.Windows,
      );

      final card = find.byKey(const ValueKey('home-takeover-card'));
      expect(
        find.descendant(of: card, matching: find.text('系统代理')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: card, matching: find.text('运行中')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: card, matching: find.text('虚拟网卡')),
        findsNothing,
      );

      await tester.tap(find.text('更改 ›'));
      await tester.pump();
      expect(container.read(currentPageLabelProvider), PageLabel.tools);
      expect(container.read(macOSSettingsSelectionProvider), 'network');
      // The card never switches the way itself any more.
      expect(
        container.read(desktopTakeoverProvider),
        DesktopTakeover.systemProxy,
      );
    },
  );

  testWidgets(
    'the home takeover card shows the virtual adapter and its state',
    (tester) async {
      final container = await _container(connected: true);
      addTearDown(container.dispose);
      await _pump(
        tester,
        container,
        size: const Size(1280, 1200),
        platform: SupportPlatform.Windows,
      );

      final card = find.byKey(const ValueKey('home-takeover-card'));
      expect(
        find.descendant(of: card, matching: find.text('虚拟网卡')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: card, matching: find.text('运行中')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: card, matching: find.text('所有软件都经过天机云')),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'the phone home warns while Android VPN is off and can turn it on',
    (tester) async {
      final setup = _FakeSetupAction();
      final container = await _container(
        connected: false,
        vpnEnabled: false,
        setup: setup,
      );
      addTearDown(container.dispose);
      await _pump(
        tester,
        container,
        size: const Size(390, 844),
        platform: SupportPlatform.Android,
      );

      expect(find.text('手机流量未经过天机云'), findsOneWidget);
      await tester.tap(find.text('开启'));
      await tester.pump();
      expect(container.read(vpnSettingProvider).enable, isTrue);
      expect(setup.restarts, 0);
    },
  );

  testWidgets('turning the phone notice on while running restarts the VPN', (
    tester,
  ) async {
    final setup = _FakeSetupAction();
    final container = await _container(
      connected: true,
      vpnEnabled: false,
      setup: setup,
    );
    addTearDown(container.dispose);
    await _pump(
      tester,
      container,
      size: const Size(390, 844),
      platform: SupportPlatform.Android,
    );

    await tester.tap(find.text('开启'));
    await tester.pump();
    await tester.pump();
    expect(setup.restarts, 1);
  });

  testWidgets('the new home fits its cards at large text', (tester) async {
    for (final (size, platform, scale) in [
      (const Size(390, 844), SupportPlatform.Android, 1.6),
      (const Size(1280, 900), SupportPlatform.Windows, 1.3),
    ]) {
      tester.platformDispatcher.textScaleFactorTestValue = scale;
      final container = await _container(connected: true);
      addTearDown(container.dispose);
      await _pump(tester, container, size: size, platform: platform);
      expect(tester.takeException(), isNull);
      expect(find.byKey(const ValueKey('home-main-card')), findsOneWidget);
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
    }
    tester.platformDispatcher.clearTextScaleFactorTestValue();
  });

  testWidgets('unsafe outbound warning restores rule mode', (tester) async {
    final container = await _container(connected: true);
    addTearDown(container.dispose);
    container
        .read(patchClashConfigProvider.notifier)
        .update((state) => state.copyWith(mode: Mode.global));
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const TestApp(
          locale: Locale('zh', 'CN'),
          child: BannerHost(
            stacked: false,
            topInset: 0,
            child: BusinessDashboardView(platform: SupportPlatform.Android),
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));
    expect(find.text('当前为全局模式'), findsOneWidget);
    await tester.tap(find.text('当前为全局模式'));
    await tester.pump();
    expect(container.read(patchClashConfigProvider).mode, Mode.rule);
  });

  testWidgets('a failed one-tap VPN enable reports through the banner', (
    tester,
  ) async {
    final setup = _FakeSetupAction()..error = Exception('restart failed');
    final container = await _container(
      connected: true,
      vpnEnabled: false,
      setup: setup,
    );
    addTearDown(container.dispose);
    await _pump(
      tester,
      container,
      size: const Size(390, 844),
      platform: SupportPlatform.Android,
    );
    await tester.tap(find.text('开启'));
    await tester.pump();
    await tester.pump();
    expect(setup.restarts, 1);
    expect(find.textContaining('restart failed'), findsOneWidget);
  });

  testWidgets('the home header keeps the update action visible', (
    tester,
  ) async {
    final update = _UpdateAction();
    final container = await _container(connected: true, commonAction: update);
    addTearDown(container.dispose);
    await _pump(
      tester,
      container,
      size: const Size(1200, 900),
      platform: SupportPlatform.Windows,
    );

    expect(find.byType(UpdateStatusButton), findsOneWidget);
    final download = container.read(updateDownloadStateProvider.notifier);
    download.value = const UpdateDownloading('v0.9.10', received: 1, total: 4);
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('25%'), findsOneWidget);
    download.value = const UpdateReady('v0.9.10', '/test/update.exe');
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('更新已就绪'), findsWidgets);
    download.value = null;
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('更新已就绪'), findsNothing);
  });
}
