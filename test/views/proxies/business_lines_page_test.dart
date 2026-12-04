import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/common/residential.dart';
import 'package:fl_clash/core/residential.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/models/models.dart';
import 'package:fl_clash/providers/providers.dart';
import 'package:fl_clash/providers/selection_check.dart';
import 'package:fl_clash/providers/selection_verification.dart';
import 'package:fl_clash/state.dart';
import 'package:fl_clash/ui/tj/tj.dart';
import 'package:fl_clash/views/navigation.dart';
import 'package:fl_clash/views/proxies/business_lines.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:prism_ui/prism_ui.dart';
import 'package:flutter_riverpod/misc.dart' show Override;

import '../../helpers/host_scaffold.dart';
import '../../helpers/test_app.dart';
import '../../helpers/test_profiles.dart';

const _url = 'https://sub1.tianjiyun.org/s/test_subscription_001';

class _RecordingResidentialAction extends ResidentialAction {
  static int selects = 0;

  @override
  ResidentialApplyState build() => const ResidentialApplyState();

  @override
  Future<bool> select(String exit) async {
    selects++;
    return true;
  }
}

Profile _profile({String? group, Map<String, String> selectedMap = const {}}) =>
    Profile.normal(
      url: _url,
    ).copyWith(currentGroupName: group, selectedMap: selectedMap);

ProviderContainer _container(
  Profile profile,
  List<Group> groups, {
  List<Override> extra = const [],
}) {
  final container = ProviderContainer(
    overrides: [
      tianjiApiEnabledProvider.overrideWithValue(false),
      profilesProvider.overrideWith(() => TestProfiles([profile])),
      currentProfileIdProvider.overrideWithBuild((_, _) => profile.id),
      groupsProvider.overrideWithValue(groups),
      currentGroupsStateProvider.overrideWithValue(GroupsState(value: groups)),
      patchClashConfigProvider.overrideWithBuild(
        (_, _) => const PatchClashConfig(testUrl: ''),
      ),
      ...extra,
    ],
  );
  globalState.container = container;
  return container;
}

Future<void> _pumpPage(
  WidgetTester tester,
  ProviderContainer container, {
  Widget child = const BusinessLinesPage(),
}) async {
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: TestApp(
        homeBuilder: (c) => HostScaffold(body: c),
        child: child,
      ),
    ),
  );
  await tester.pump();
  await tester.pump();
}

const _japan = Group(
  name: '🇯🇵 Japan',
  type: GroupType.Selector,
  hidden: false,
  all: [
    Proxy(name: '🇯🇵 Tokyo', type: 'ss'),
    Proxy(name: '🇯🇵 Osaka', type: 'ss'),
  ],
);

const _us = Group(
  name: '🇺🇸 US',
  type: GroupType.Selector,
  hidden: false,
  all: [Proxy(name: '🇺🇸 Los Angeles', type: 'vmess')],
);

void main() {
  testWidgets('mobile lines page at 390 renders without overflow', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final profile = _profile(group: _japan.name);
    final container = _container(profile, const [_japan, _us]);
    addTearDown(container.dispose);

    await _pumpPage(tester, container);

    expect(find.byType(BusinessLinesPage), findsOneWidget);
    expect(find.byType(TjLineRow), findsNWidgets(2));
    expect(find.text('Tokyo'), findsOneWidget);
    expect(find.text('JP'), findsNWidgets(2));
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 1));
  });

  testWidgets('desktop lines page at 1280 keeps two columns', (tester) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final profile = _profile(group: _japan.name);
    final container = _container(profile, const [_japan, _us]);
    addTearDown(container.dispose);

    await _pumpPage(tester, container);

    expect(tester.takeException(), isNull);
    final rows = find.byType(TjLineRow);
    expect(rows, findsNWidgets(2));
    expect(tester.getTopLeft(rows.at(0)).dy, tester.getTopLeft(rows.at(1)).dy);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 1));
  });

  testWidgets('desktop group rows share one height with long names', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    const groups = [
      Group(
        name: '🇺🇸 大带宽 · 流媒体',
        type: GroupType.Selector,
        hidden: false,
        all: [Proxy(name: '🇺🇸 Los Angeles', type: 'ss')],
      ),
      _japan,
      Group(
        name: '🇸🇬 新加坡 · 低延迟 · 游戏专用',
        type: GroupType.Selector,
        hidden: false,
        all: [Proxy(name: '🇸🇬 Singapore', type: 'ss')],
      ),
    ];
    final profile = _profile(group: groups.first.name);
    final container = _container(profile, groups);
    addTearDown(container.dispose);

    await _pumpPage(tester, container);

    expect(tester.takeException(), isNull);
    final rows = find.byType(TjRow);
    expect(rows, findsNWidgets(groups.length));
    final heights = {
      for (var index = 0; index < groups.length; index++)
        tester.getSize(rows.at(index)).height,
    };
    expect(heights, hasLength(1));
    expect(heights.single, greaterThanOrEqualTo(52));
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 1));
  });

  testWidgets('residential group fits at 320', (tester) async {
    tester.view.physicalSize = const Size(320, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    const residential = Group(
      name: tianjiResidentialRootName,
      type: GroupType.Selector,
      hidden: false,
      all: [Proxy(name: '🇺🇸 洛杉矶 · 家宽 · 三网优化 · 超长线路名称', type: 'ss')],
    );
    final profile = _profile(group: tianjiResidentialRootName);
    final container = _container(
      profile,
      const [residential, _japan],
      extra: [
        residentialPolicyProvider.overrideWithValue(
          const ResidentialPolicy(
            profileId: 1,
            fingerprint: 'fingerprint',
            configuredExit: null,
            selectedExit: null,
            active: false,
            rootAvailable: true,
            choices: ['🇺🇸 洛杉矶 · 家宽 · 三网优化 · 超长线路名称'],
            catalogReady: true,
          ),
        ),
      ],
    );
    addTearDown(container.dispose);

    await _pumpPage(tester, container);

    expect(tester.takeException(), isNull);
    expect(find.byType(TjSection), findsWidgets);
    expect(find.text('US'), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 1));
  });

  testWidgets('notice states keep the first line in place', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final profile = _profile(group: _japan.name);
    final container = _container(profile, const [_japan]);
    addTearDown(container.dispose);
    container.read(runTimeProvider.notifier).value = 1;

    await _pumpPage(tester, container);
    final first = find.byType(TjLineRow).first;
    final initial = tester.getRect(first);

    for (final verdict in [
      SelectionVerdict.consistent,
      SelectionVerdict.egressMismatch,
      SelectionVerdict.confirming,
    ]) {
      container.read(selectionCheckProvider.notifier).state = verdict;
      await tester.pump();
      expect(tester.takeException(), isNull);
      expect(tester.getRect(find.byType(TjLineRow).first), initial);
    }
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 1));
  });

  testWidgets('tapping a normal line selects it immediately', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final profile = _profile(group: _japan.name);
    final container = _container(profile, const [_japan]);
    addTearDown(container.dispose);

    await _pumpPage(tester, container);

    await tester.tap(find.text('Osaka'));
    await tester.pump();
    expect(
      container.read(selectedProxyNameProvider(_japan.name)),
      '🇯🇵 Osaka',
    );
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 1));
  });

  testWidgets('a residential line asks before switching', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    const exit = 'Tokyo home';
    const residential = Group(
      name: tianjiResidentialRootName,
      type: GroupType.Selector,
      hidden: false,
      all: [Proxy(name: exit, type: 'ss')],
    );
    final profile = _profile(group: tianjiResidentialRootName);
    _RecordingResidentialAction.selects = 0;
    final container = _container(
      profile,
      const [residential],
      extra: [
        residentialPolicyProvider.overrideWithValue(
          const ResidentialPolicy(
            profileId: 1,
            fingerprint: 'fingerprint',
            configuredExit: null,
            selectedExit: null,
            active: false,
            rootAvailable: true,
            choices: [exit],
            catalogReady: true,
          ),
        ),
        residentialActionProvider.overrideWith(_RecordingResidentialAction.new),
      ],
    );
    addTearDown(container.dispose);

    await _pumpPage(tester, container);
    await tester.tap(find.text(exit));
    await tester.pumpAndSettle();

    final l10n = tester
        .element(find.byType(BusinessLinesPage))
        .appLocalizations;
    expect(_RecordingResidentialAction.selects, 0);
    expect(find.text(l10n.businessSwitchConfirmTitle(exit)), findsOneWidget);
    expect(find.byType(TjSheet), findsOneWidget);

    await tester.tap(find.text(l10n.switchProfileShort));
    await tester.pumpAndSettle();
    expect(_RecordingResidentialAction.selects, 1);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 1));
  });

  testWidgets(
    'follow-selected residential row picks the first line when unset',
    (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      const exit = 'Tokyo home';
      const residential = Group(
        name: tianjiResidentialRootName,
        type: GroupType.Selector,
        hidden: false,
        all: [Proxy(name: exit, type: 'ss')],
      );
      final profile = _profile(group: tianjiResidentialRootName);
      _RecordingResidentialAction.selects = 0;
      final container = _container(
        profile,
        const [residential],
        extra: [
          residentialPolicyProvider.overrideWithValue(
            const ResidentialPolicy(
              profileId: 1,
              fingerprint: 'fingerprint',
              configuredExit: null,
              selectedExit: null,
              active: false,
              rootAvailable: true,
              choices: [exit],
              catalogReady: true,
            ),
          ),
          residentialActionProvider.overrideWith(
            _RecordingResidentialAction.new,
          ),
        ],
      );
      addTearDown(container.dispose);

      await _pumpPage(tester, container);
      final l10n = tester
          .element(find.byType(BusinessLinesPage))
          .appLocalizations;
      await tester.tap(find.text(l10n.residentialFollowSelected));
      await tester.pump();
      expect(_RecordingResidentialAction.selects, 1);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(seconds: 1));
    },
  );

  testWidgets('a testing line keeps its row height', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final profile = _profile(group: _japan.name);
    final container = _container(profile, const [_japan]);
    addTearDown(container.dispose);

    await _pumpPage(tester, container);
    final row = find.byType(TjLineRow).first;
    final before = tester.getRect(row);
    final key = delayTestKey('', '🇯🇵 Tokyo');
    container
        .read(pendingDelayTestsProvider.notifier)
        .apply(acquired: [key], started: [key]);
    await tester.pump();
    expect(tester.getRect(find.byType(TjLineRow).first), before);
    expect(before.height, 64);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 1));
  });

  testWidgets('search filters lines and shows an empty state', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final profile = _profile(group: _japan.name);
    final container = _container(profile, const [_japan]);
    addTearDown(container.dispose);

    await _pumpPage(tester, container);
    final l10n = tester
        .element(find.byType(BusinessLinesPage))
        .appLocalizations;
    await tester.tap(find.byTooltip(l10n.search));
    await tester.pump();
    await tester.enterText(find.byType(TextField), 'Tokyo');
    await tester.pump();
    expect(find.byType(TjLineRow), findsOneWidget);
    expect(find.text('Osaka'), findsNothing);

    await tester.enterText(find.byType(TextField), 'nothing-matches');
    await tester.pump();
    expect(find.byType(TjLineRow), findsNothing);
    expect(find.text(l10n.noSearchResults), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 1));
  });

  testWidgets('two hundred lines build only the visible rows', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final proxies = [
      for (var index = 0; index < 200; index++)
        Proxy(name: '🇯🇵 Node $index', type: 'ss'),
    ];
    final group = Group(
      name: '🇯🇵 Japan',
      type: GroupType.Selector,
      hidden: false,
      all: proxies,
    );
    final profile = _profile(group: group.name);
    final container = _container(profile, [group]);
    addTearDown(container.dispose);

    await _pumpPage(tester, container);

    expect(find.byType(TjLineRow).evaluate().length, lessThan(30));
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 1));
  });

  testWidgets('the business sidebar no longer lists residential', (
    tester,
  ) async {
    final profile = _profile();
    final container = _container(profile, const [_japan]);
    addTearDown(container.dispose);
    navigationPort = navigation;
    addTearDown(() => navigationPort = null);
    container.read(viewSizeProvider.notifier).value = const Size(1280, 900);

    final subscription = container.listen(
      currentNavigationItemsStateProvider,
      (_, _) {},
    );
    addTearDown(subscription.close);
    final labels = container
        .read(currentNavigationItemsStateProvider)
        .value
        .map((item) => item.label)
        .toList();
    expect(labels, contains(PageLabel.proxies));
    expect(labels, isNot(contains(PageLabel.residential)));
  });
}
