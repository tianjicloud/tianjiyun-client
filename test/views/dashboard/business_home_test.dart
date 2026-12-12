import 'package:fl_clash/common/residential.dart';
import 'package:fl_clash/common/service_probe.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/models/models.dart';
import 'package:fl_clash/providers/ip_quality.dart';
import 'package:fl_clash/providers/outbound_ip.dart';
import 'package:fl_clash/providers/providers.dart';
import 'package:fl_clash/providers/routed_probe.dart';
import 'package:fl_clash/ui/icons/app_glyphs.dart';
import 'package:fl_clash/views/dashboard/business.dart';
import 'package:fl_clash/views/dashboard/widgets/tun_fallback_notice.dart';
import 'package:fl_clash/widgets/business_navigation.dart';
import 'package:fl_clash/widgets/widgets.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart' show Override;
import 'package:prism_ui/prism_ui.dart';

import '../../helpers/preferences.dart' as preferences;
import '../../helpers/test_app.dart';

const _probeUrl = 'https://home.invalid/ping';
const _lineGroup = '线路';
const _groups = [
  Group(
    name: _lineGroup,
    type: GroupType.Selector,
    testUrl: _probeUrl,
    all: [
      Proxy(name: 'JP · 东京家宽 · 04 · 0.50x', type: 'anytls'),
      Proxy(name: 'HK · 香港家宽 · 1.50x', type: 'anytls'),
      Proxy(name: 'SG · 新加坡 01 · 1.00x', type: 'anytls'),
      Proxy(name: 'US · 洛杉矶住宅 · 1.50x', type: 'anytls'),
    ],
  ),
];
const _nestedGroups = [
  Group(
    name: _lineGroup,
    type: GroupType.Selector,
    testUrl: _probeUrl,
    all: [Proxy(name: '指定节点', type: 'selector')],
  ),
  Group(
    name: '指定节点',
    type: GroupType.Selector,
    testUrl: _probeUrl,
    all: [Proxy(name: '自动选择', type: 'url-test')],
  ),
  Group(
    name: '自动选择',
    type: GroupType.URLTest,
    now: '🇯🇵 东京 · 10',
    testUrl: _probeUrl,
    all: [Proxy(name: '🇯🇵 东京 · 10', type: 'anytls')],
  ),
];

final _profile = Profile(
  id: 1,
  type: ProfileType.url,
  label: 'Tianji',
  url: 'https://sub1.tianjiyun.org/s/test',
  autoUpdateDuration: Duration.zero,
  currentGroupName: _lineGroup,
  selectedMap: const {_lineGroup: 'JP · 东京家宽 · 04 · 0.50x'},
  subscriptionInfo: SubscriptionInfo(
    upload: 20 * 1024 * 1024 * 1024,
    download: 27362 * 1024 * 1024,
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

Widget _emptyNavigationPage(BuildContext context) => const SizedBox.shrink();

const _businessDockItems = [
  NavigationItem(
    glyph: AppGlyphs.dashboard,
    label: PageLabel.dashboard,
    builder: _emptyNavigationPage,
  ),
  NavigationItem(
    glyph: AppGlyphs.proxies,
    label: PageLabel.proxies,
    builder: _emptyNavigationPage,
  ),
  NavigationItem(
    glyph: AppGlyphs.account,
    label: PageLabel.account,
    builder: _emptyNavigationPage,
  ),
];

class _VerifiedProbe extends OutboundIpProbe {
  static final watched = <String>[];
  static final rechecks = <String>[];

  @override
  RoutedProbeState<String, IpInfo> build() => const RoutedProbeState({
    routedOutbound: ProbeEntry(
      phase: ProbePhase.fresh,
      value: IpInfo(ip: '60.66.1.43', countryCode: 'JP', city: 'Tokyo'),
    ),
  });

  @override
  void watch(String target) => watched.add(target);

  @override
  void unwatch(String target) {}

  @override
  void recheck(String target) => rechecks.add(target);
}

class _TestCommonAction extends CommonAction {
  int toggles = 0;

  @override
  void build() {}

  @override
  void toggleRunning() => toggles++;
}

class _TestHotKeyActions extends HotKeyActions {
  @override
  List<HotKeyAction> build() => [
    HotKeyAction(
      action: HotAction.start,
      key: PhysicalKeyboardKey.keyT.usbHidUsage,
      modifiers: const {KeyboardModifier.control, KeyboardModifier.shift},
    ),
  ];
}

class _TestProxiesAction extends ProxiesAction {
  final changes = <(String, String)>[];

  @override
  void build() {}

  @override
  Future<bool> changeProxy({
    required String groupName,
    required String proxyName,
  }) async {
    changes.add((groupName, proxyName));
    return true;
  }
}

class _Harness {
  _Harness(this.container, this.common, this.proxies);

  final ProviderContainer container;
  final _TestCommonAction common;
  final _TestProxiesAction proxies;
}

Future<_Harness> _harness({
  required Size size,
  required bool desktop,
  Profile? profile,
  bool started = true,
  List<Group> groupCatalog = _groups,
  List<Override> overrides = const [],
}) async {
  await preferences.mockPreferences();
  final common = _TestCommonAction();
  final proxies = _TestProxiesAction();
  final container = ProviderContainer(
    overrides: [
      ...overrides,
      currentProfileProvider.overrideWithValue(profile ?? _profile),
      groupsProvider.overrideWithBuild((_, _) => groupCatalog),
      currentGroupsStateProvider.overrideWithValue(
        GroupsState(value: groupCatalog),
      ),
      for (final group in groupCatalog)
        selectedProxyNameProvider(group.name).overrideWithValue(
          (profile ?? _profile).selectedMap[group.name] ??
              (group.name == _lineGroup ? 'JP · 东京家宽 · 04 · 0.50x' : group.now),
        ),
      delayDataSourceProvider.overrideWithBuild(
        (_, _) => const {
          _probeUrl: {
            'JP · 东京家宽 · 04': 37,
            'HK · 香港家宽': 42,
            'SG · 新加坡 01': 159,
            'US · 洛杉矶住宅': 342,
          },
        },
      ),
      realTestUrlProvider().overrideWithValue(_probeUrl),
      tianjiApiEnabledProvider.overrideWithValue(false),
      residentialPolicyProvider.overrideWithValue(_residential),
      scenePolicyProvider.overrideWithValue(_inactiveScene),
      coreStatusProvider.overrideWithValue(
        started ? CoreStatus.connected : CoreStatus.disconnected,
      ),
      isStartProvider.overrideWithValue(started),
      runTimeProvider.overrideWithValue(8064000),
      suspendProvider.overrideWithValue(false),
      outboundIpProbeProvider.overrideWith(_VerifiedProbe.new),
      ipQualityProvider.overrideWith(
        (_, _) async => const IpQuality(
          ip: '60.66.1.43',
          source: IpQualitySource.identMe,
          type: IpType.residential,
        ),
      ),
      desktopTakeoverProvider.overrideWithValue(DesktopTakeover.tun),
      vpnSettingProvider.overrideWithBuild(
        (_, _) => const VpnProps(enable: true),
      ),
      commonActionProvider.overrideWith(() => common),
      proxiesActionProvider.overrideWith(() => proxies),
      hotKeyActionsProvider.overrideWith(_TestHotKeyActions.new),
    ],
  );
  container.read(viewSizeProvider.notifier).value = size;
  container
      .read(trafficsProvider.notifier)
      .addTraffic(const Traffic(down: 2516582, up: 319488));
  return _Harness(container, common, proxies);
}

Future<void> _pump(
  WidgetTester tester,
  _Harness harness, {
  required Size size,
  required bool desktop,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: harness.container,
      child: TestApp(
        locale: const Locale('zh', 'CN'),
        theme: ThemeData(platform: TargetPlatform.linux),
        child: BusinessDashboardView(
          platform: desktop ? SupportPlatform.Windows : SupportPlatform.Android,
        ),
      ),
    ),
  );
  await tester.pump();
}

void main() {
  testWidgets('desktop exit IP card watches routed outbound', (tester) async {
    _VerifiedProbe.watched.clear();
    final harness = await _harness(size: const Size(1280, 800), desktop: true);
    addTearDown(harness.container.dispose);
    await _pump(tester, harness, size: const Size(1280, 800), desktop: true);

    expect(_VerifiedProbe.watched, contains(routedOutbound));
  });

  testWidgets('phone home shows the compact cards and floating power switch', (
    tester,
  ) async {
    final harness = await _harness(size: const Size(390, 844), desktop: false);
    addTearDown(harness.container.dispose);
    await _pump(tester, harness, size: const Size(390, 844), desktop: false);

    expect(find.text('天机云'), findsOneWidget);
    expect(find.byTooltip('编辑首页卡片'), findsOneWidget);
    expect(find.text('已连接 · 出口已校验'), findsOneWidget);
    expect(find.text('东京家宽 · 04'), findsWidgets);
    expect(find.text('切换'), findsOneWidget);
    expect(find.text('延迟'), findsOneWidget);
    expect(find.text('下载'), findsOneWidget);
    expect(find.text('上传'), findsOneWidget);
    expect(find.text('出站模式'), findsOneWidget);
    expect(find.text('订阅与流量'), findsOneWidget);
    expect(find.text('常用线路'), findsOneWidget);
    expect(find.text('全部线路'), findsOneWidget);
    expect(find.text('倍率 0.50x'), findsOneWidget);
    expect(find.text('倍率 1.50x'), findsWidgets);
    expect(find.byKey(const ValueKey('home-connect-toggle')), findsOneWidget);
    expect(find.byKey(const ValueKey('home-edit-cards')), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('home-connect-toggle')));
    await tester.pump();
    expect(harness.common.toggles, 1);

    await tester.tap(find.text('全局'));
    await tester.pump();
    expect(harness.container.read(patchClashConfigProvider).mode, Mode.global);
  });

  testWidgets('phone power switch rests 16 above the floating navigation', (
    tester,
  ) async {
    const size = Size(390, 844);
    tester.view
      ..physicalSize = size
      ..devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final harness = await _harness(size: size, desktop: false);
    addTearDown(harness.container.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: harness.container,
        child: TestApp(
          child: Builder(
            builder: (context) {
              final inset = BusinessNavigationDock.insetOf(context);
              return Stack(
                children: [
                  Positioned.fill(
                    child: BottomInsetScope(
                      inset: inset,
                      child: const BusinessDashboardView(
                        platform: SupportPlatform.Android,
                      ),
                    ),
                  ),
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: 0,
                    child: BusinessNavigationDock(
                      items: _businessDockItems,
                      selectedIndex: 0,
                      onSelected: (_) {},
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
    await tester.pump();

    final navigation = tester.getRect(
      find.byKey(const ValueKey('business-navigation-dock-bar')),
    );
    final power = tester.getRect(
      find.byKey(const ValueKey('home-connect-toggle')),
    );
    expect(navigation.top - power.bottom, 16);
    expect(tester.takeException(), isNull);
  });

  testWidgets('phone quick line taps switch the selected proxy', (
    tester,
  ) async {
    final harness = await _harness(size: const Size(390, 844), desktop: false);
    addTearDown(harness.container.dispose);
    await _pump(tester, harness, size: const Size(390, 844), desktop: false);

    await tester.tap(find.text('香港家宽'));
    await tester.pump();
    expect(harness.proxies.changes, [(_lineGroup, 'HK · 香港家宽 · 1.50x')]);
  });

  testWidgets('desktop home shows four metrics and the three column cards', (
    tester,
  ) async {
    final harness = await _harness(size: const Size(1280, 800), desktop: true);
    addTearDown(harness.container.dispose);
    await _pump(tester, harness, size: const Size(1280, 800), desktop: true);

    expect(find.text('首页'), findsOneWidget);
    expect(find.byTooltip('编辑卡片'), findsOneWidget);
    expect(find.text('已连接 · 出口已校验'), findsOneWidget);
    expect(find.text('切换线路'), findsOneWidget);
    expect(find.text('本次时长'), findsOneWidget);
    expect(find.text('02:14:24'), findsOneWidget);
    expect(find.text('网络接管'), findsOneWidget);
    expect(find.text('系统代理'), findsNothing);
    expect(find.text('虚拟网卡'), findsOneWidget);
    expect(find.text('更改'), findsOneWidget);
    expect(find.text('实时流量'), findsOneWidget);
    expect(find.text('近 60 秒'), findsOneWidget);
    expect(find.text('出口 IP'), findsOneWidget);
    expect(find.text('60.66.·.43'), findsOneWidget);
    expect(find.text('日本 · 住宅宽带 · 已校验'), findsOneWidget);
    expect(find.text('已保护 · 点击断开\nCtrl+Shift+T'), findsOneWidget);
    expect(find.text('倍率 0.50x · 当前'), findsOneWidget);
  });

  testWidgets('nested selected group shows its leaf node on the main card', (
    tester,
  ) async {
    final nestedProfile = _profile.copyWith(
      selectedMap: const {_lineGroup: '指定节点', '指定节点': '自动选择'},
    );
    final harness = await _harness(
      size: const Size(1280, 800),
      desktop: true,
      profile: nestedProfile,
      groupCatalog: _nestedGroups,
    );
    addTearDown(harness.container.dispose);
    await _pump(tester, harness, size: const Size(1280, 800), desktop: true);

    final mainCard = find.byKey(const ValueKey('home-main-card'));
    expect(
      find.descendant(of: mainCard, matching: find.text('东京 · 10')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: mainCard, matching: find.text('指定节点')),
      findsOneWidget,
    );
  });

  testWidgets('failed exit IP probe shows a retry action', (tester) async {
    _VerifiedProbe.rechecks.clear();
    final harness = await _harness(size: const Size(1280, 800), desktop: true);
    addTearDown(harness.container.dispose);
    await _pump(tester, harness, size: const Size(1280, 800), desktop: true);
    harness.container
        .read(outboundIpProbeProvider.notifier)
        .state = const RoutedProbeState({
      routedOutbound: ProbeEntry(phase: ProbePhase.probing),
    });
    await tester.pump();
    expect(find.text('检测中…'), findsOneWidget);
    harness.container
        .read(outboundIpProbeProvider.notifier)
        .state = const RoutedProbeState({
      routedOutbound: ProbeEntry(phase: ProbePhase.failed),
    });
    await tester.pump();

    expect(find.text('暂时无法检测'), findsOneWidget);
    expect(find.text('重试'), findsOneWidget);
    await tester.tap(find.text('重试'));
    await tester.pump();
    expect(_VerifiedProbe.rechecks, [routedOutbound]);
  });

  testWidgets(
    'expired phone home shows the pill, notice and a disabled switch',
    (tester) async {
      final expired = _profile.copyWith(
        subscriptionInfo: _profile.subscriptionInfo!.copyWith(
          expire:
              DateTime.now()
                  .subtract(const Duration(days: 1))
                  .millisecondsSinceEpoch ~/
              1000,
        ),
      );
      final harness = await _harness(
        size: const Size(390, 844),
        desktop: false,
        profile: expired,
        started: false,
      );
      addTearDown(harness.container.dispose);
      await _pump(tester, harness, size: const Size(390, 844), desktop: false);

      expect(find.text('已过期 · 续费'), findsOneWidget);
      expect(find.text('套餐已过期，续费后即可连接'), findsOneWidget);
      expect(find.text('去续费'), findsOneWidget);
      expect(find.text('未连接 · 套餐已过期'), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('home-connect-toggle')));
      await tester.pump();
      expect(harness.common.toggles, 0);
    },
  );

  testWidgets('a plan due soon shows the remaining days pill and notice', (
    tester,
  ) async {
    final soon = _profile.copyWith(
      subscriptionInfo: _profile.subscriptionInfo!.copyWith(
        expire:
            DateTime.now()
                .add(const Duration(days: 5, hours: 1))
                .millisecondsSinceEpoch ~/
            1000,
      ),
    );
    final harness = await _harness(
      size: const Size(390, 844),
      desktop: false,
      profile: soon,
    );
    addTearDown(harness.container.dispose);
    await _pump(tester, harness, size: const Size(390, 844), desktop: false);

    expect(find.text('剩余 5 天 · 续费'), findsOneWidget);
    expect(find.text('套餐 5 天后到期，到期将无法连接'), findsOneWidget);
    expect(find.text('续费'), findsWidgets);
  });

  testWidgets('desktop home shows the virtual adapter notice', (tester) async {
    final harness = await _harness(
      size: const Size(1280, 800),
      desktop: true,
      overrides: [showTunFallbackNoticeProvider.overrideWithValue(true)],
    );
    addTearDown(harness.container.dispose);
    await _pump(tester, harness, size: const Size(1280, 800), desktop: true);

    expect(find.text('未授权虚拟网卡，暂用系统代理'), findsOneWidget);
    expect(find.text('授权虚拟网卡'), findsOneWidget);
  });
}
