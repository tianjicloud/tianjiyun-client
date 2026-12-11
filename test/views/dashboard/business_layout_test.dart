import 'package:fl_clash/common/residential.dart';
import 'package:fl_clash/common/service_probe.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/models/models.dart';
import 'package:fl_clash/providers/ip_quality.dart';
import 'package:fl_clash/providers/outbound_ip.dart';
import 'package:fl_clash/providers/providers.dart';
import 'package:fl_clash/providers/routed_probe.dart';
import 'package:fl_clash/views/dashboard/business.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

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
    expire: DateTime.now().add(const Duration(days: 386)).millisecondsSinceEpoch ~/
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

Future<ProviderContainer> _container({
  required bool connected,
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
      runTimeProvider.overrideWithBuild(
        (_, _) => connected ? 8064000 : null,
      ),
      suspendProvider.overrideWithValue(false),
      outboundIpProbeProvider.overrideWith(_Probe.new),
      ipQualityProvider.overrideWith(
        (_, _) async => const IpQuality(
          ip: '60.66.1.43',
          source: IpQualitySource.identMe,
          type: IpType.residential,
        ),
      ),
      desktopTakeoverProvider.overrideWithValue(DesktopTakeover.tun),
    ],
  );
  container.read(viewSizeProvider.notifier).value = const Size(1280, 3000);
  container.read(trafficsProvider.notifier).addTraffic(
    const Traffic(down: 2516582, up: 319488),
  );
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
    if (find.byKey(key).evaluate().isNotEmpty)
      tester.getRect(find.byKey(key)),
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
}
