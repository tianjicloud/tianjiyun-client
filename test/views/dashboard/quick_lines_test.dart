import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/common/residential.dart';
import 'package:fl_clash/core/residential.dart';
import 'package:fl_clash/views/dashboard/line_data.dart';
import 'package:fl_clash/models/models.dart';
import 'package:fl_clash/providers/providers.dart';
import 'package:fl_clash/state.dart';
import 'package:fl_clash/views/dashboard/layout.dart';
import 'package:fl_clash/views/dashboard/widgets/card.dart';
import 'package:fl_clash/views/dashboard/widgets/quick_lines.dart';
import 'package:fl_clash/widgets/marquee_text.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/host_scaffold.dart';
import '../../helpers/test_app.dart';
import '../../helpers/test_profiles.dart';

const _names = [
  '🇭🇰 香港 · 家宽 · 三网优化 · 超长线路名称',
  '🇸🇬 新加坡 · 家宽',
  '🇹🇼 台湾 · 家宽',
  '🇺🇸 美国 · 洛杉矶',
];

class _RecordingProxiesAction extends ProxiesAction {
  final List<(String, String)> changes = [];

  @override
  Future<bool> changeProxy({
    required String groupName,
    required String proxyName,
  }) async {
    changes.add((groupName, proxyName));
    return true;
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late ProviderContainer container;

  setUp(() {
    const profile = Profile(
      id: 1,
      type: ProfileType.url,
      label: 'Tianji',
      url: 'https://sub1.tianjiyun.org/s/test_subscription_001',
      autoUpdateDuration: Duration(days: 1),
    );
    container = ProviderContainer(
      overrides: [
        tianjiApiEnabledProvider.overrideWithValue(false),
        profilesProvider.overrideWith(() => TestProfiles([profile])),
      ],
    );
    globalState.container = container;
    container.read(currentProfileIdProvider.notifier).value = 1;
    container.read(groupsProvider.notifier).value = const [
      Group(
        name: '线路',
        type: GroupType.Selector,
        hidden: false,
        all: [
          Proxy(name: '🇭🇰 香港 · 家宽 · 三网优化 · 超长线路名称', type: 'anytls'),
          Proxy(name: '🇸🇬 新加坡 · 家宽', type: 'anytls'),
          Proxy(name: '🇹🇼 台湾 · 家宽', type: 'anytls'),
          Proxy(name: '🇺🇸 美国 · 洛杉矶', type: 'anytls'),
        ],
      ),
      Group(
        name: '备用 A',
        type: GroupType.Selector,
        hidden: false,
        all: [Proxy(name: 'a', type: 'ss')],
      ),
      Group(
        name: '备用 B',
        type: GroupType.Selector,
        hidden: false,
        all: [Proxy(name: 'b', type: 'ss')],
      ),
      Group(
        name: '备用 C',
        type: GroupType.Selector,
        hidden: false,
        all: [Proxy(name: 'c', type: 'ss')],
      ),
    ];
    container
        .read(groupsSourceProfileProvider.notifier)
        .set(profileId: profile.id, url: profile.url);
  });

  tearDown(() => container.dispose());

  for (final active in [false, true]) {
    testWidgets('residential shortcut uses residential state: $active', (
      tester,
    ) async {
      late List<DashboardLine> lines;
      final proxiesAction = _RecordingProxiesAction();
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            tianjiApiEnabledProvider.overrideWithValue(false),
            proxiesActionProvider.overrideWith(() => proxiesAction),
            currentGroupsStateProvider.overrideWithValue(
              const GroupsState(
                value: [
                  Group(
                    name: '线路',
                    type: GroupType.Selector,
                    all: [
                      Proxy(name: tianjiResidentialRootName, type: 'Selector'),
                      Proxy(name: 'ordinary', type: 'ss'),
                    ],
                  ),
                ],
              ),
            ),
            selectedProxyNameProvider('线路').overrideWithValue(
              active ? 'ordinary' : tianjiResidentialRootName,
            ),
            residentialPolicyProvider.overrideWithValue(
              ResidentialPolicy(
                profileId: 1,
                fingerprint: 'test',
                configuredExit: active ? 'home' : null,
                selectedExit: active ? 'home' : null,
                active: active,
                rootAvailable: true,
                choices: const ['home'],
                catalogReady: true,
              ),
            ),
            scenePolicyProvider.overrideWithValue(
              const ScenePolicy(
                available: false,
                current: null,
                suspended: false,
              ),
            ),
            delaysAtLastTestBatchProvider.overrideWithValue(const {}),
            realTestUrlProvider().overrideWithValue('https://probe.invalid'),
          ],
          child: TestApp(
            child: Consumer(
              builder: (context, ref, child) {
                lines = dashboardLines(ref);
                return const QuickLines();
              },
            ),
          ),
        ),
      );
      await tester.pump();
      expect(lines.first.residential, isTrue);
      expect(lines.first.current, active);
      expect(lines.last.current, isFalse);
      await tester.tap(
        find
            .textContaining(tianjiResidentialRootName, findRichText: true)
            .first,
      );
      await tester.pump();
      final scope = ProviderScope.containerOf(
        tester.element(find.byType(QuickLines)),
      );
      expect(scope.read(currentPageLabelProvider), PageLabel.dashboard);
      expect(proxiesAction.changes, [
        (lines.first.groupName, lines.first.name),
      ]);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(seconds: 1));
    });
  }

  for (final (width, scale, columns) in [
    (390.0, 1.0, 2),
    (320.0, 1.0, 1),
    (390.0, 1.6, 1),
  ]) {
    testWidgets('quick lines keep four real names at $width / $scale', (
      tester,
    ) async {
      tester.view.physicalSize = Size(width, 900);
      tester.view.devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = scale;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      container.read(viewSizeProvider.notifier).value = Size(width, 900);
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: TestApp(
            locale: const Locale('zh', 'CN'),
            child: HostScaffold(
              body: SizedBox(
                width: width,
                child: DashboardDensityScope(
                  density: DashboardDensity.mobile,
                  scale: scale,
                  child: const QuickLines(),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pump();

      expect(tester.takeException(), isNull);
      for (final name in _names) {
        expect(find.byTooltip(name), findsOneWidget, reason: name);
      }
      final long = tester.widget<MarqueeText>(
        find.byWidgetPredicate(
          (widget) => widget is MarqueeText && widget.text.contains('超长线路名称'),
        ),
      );
      expect(long.text, contains('超长线路名称'));

      final first = tester.getTopLeft(find.byTooltip(_names[0]));
      final second = tester.getTopLeft(find.byTooltip(_names[1]));
      if (columns == 2) {
        expect(second.dy, moreOrLessEquals(first.dy, epsilon: 1));
      } else {
        expect(second.dy, greaterThan(first.dy));
      }
    });
  }

  testWidgets('desktop quick lines keep the rate and align delay to the edge', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(900, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    const first = '🇯🇵 东京 · 1.50x';
    const second = '🇸🇬 新加坡 · 2.00x';
    container.read(groupsProvider.notifier).value = const [
      Group(
        name: '线路',
        type: GroupType.Selector,
        hidden: false,
        all: [
          Proxy(name: first, type: 'URLTest'),
          Proxy(name: second, type: 'URLTest'),
        ],
      ),
    ];
    final testUrl = container.read(realTestUrlProvider());
    container
        .read(delayDataSourceProvider.notifier)
        .setDelay(Delay(name: first, url: testUrl, value: 42));
    container
        .read(delayDataSourceProvider.notifier)
        .setDelay(Delay(name: second, url: testUrl, value: 84));
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const TestApp(
          locale: Locale('zh', 'CN'),
          child: HostScaffold(
            body: SizedBox(
              width: 900,
              child: DashboardDensityScope(
                density: DashboardDensity.standard,
                scale: 1,
                child: QuickLines(),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump();

    expect(find.text('URLTEST'), findsNothing);
    expect(find.text('倍率 1.50x'), findsOneWidget);
    expect(find.text('倍率 2.00x'), findsOneWidget);
    final delay = find.text('42');
    expect(delay, findsOneWidget);
    final card = find.ancestor(of: delay, matching: find.byType(DashboardCard));
    final unit = find.descendant(of: card, matching: find.text(' ms'));
    expect(unit, findsOneWidget);
    expect(
      tester.getRect(unit).right,
      moreOrLessEquals(tester.getRect(card).right - 16, epsilon: 1),
    );
    expect(tester.takeException(), isNull);
  });
}
