import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/common/residential.dart';
import 'package:fl_clash/core/residential.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/models/models.dart';
import 'package:fl_clash/providers/providers.dart';
import 'package:fl_clash/providers/selection_check.dart';
import 'package:fl_clash/providers/selection_verification.dart';
import 'package:fl_clash/state.dart';
import 'package:fl_clash/ui/business_style.dart';
import 'package:fl_clash/ui/feedback/feedback.dart';
import 'package:fl_clash/ui/icons/icons.dart';
import 'package:fl_clash/ui/tj/tj.dart';
import 'package:fl_clash/views/navigation.dart';
import 'package:fl_clash/views/proxies/business_lines.dart';
import 'package:fl_clash/views/proxies/custom_routing/custom_routing_view.dart';
import 'package:fl_clash/views/proxies/custom_routing/custom_routing_entry.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:prism_ui/prism_ui.dart';
import 'package:flutter_riverpod/misc.dart' show Override;

import '../../helpers/host_scaffold.dart';
import '../../helpers/test_app.dart';
import '../../helpers/test_profiles.dart';

const _url = 'https://sub1.tianjiyun.org/s/test_subscription_001';

Profile _profile({String? group, Map<String, String> selectedMap = const {}}) =>
    Profile.normal(
      url: _url,
    ).copyWith(currentGroupName: group, selectedMap: selectedMap);

ProviderContainer _container(
  Profile profile,
  List<Group> groups, {
  List<Override> extra = const [],
  Mode mode = Mode.rule,
}) {
  final container = ProviderContainer(
    overrides: [
      tianjiApiEnabledProvider.overrideWithValue(false),
      profilesProvider.overrideWith(() => TestProfiles([profile])),
      currentProfileIdProvider.overrideWithBuild((_, _) => profile.id),
      groupsProvider.overrideWithValue(groups),
      currentGroupsStateProvider.overrideWithValue(GroupsState(value: groups)),
      patchClashConfigProvider.overrideWithBuild(
        (_, _) => PatchClashConfig(testUrl: '', mode: mode),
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

  testWidgets(
    'exit picker shows the same names and regions as the lines page',
    (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      const group = Group(
        name: '🇺🇸 美国 · 02',
        type: GroupType.URLTest,
        hidden: false,
        all: [
          Proxy(name: '🇺🇸 洛杉矶住宅', type: 'ss'),
          Proxy(name: '🇺🇸 美国 · 02', type: 'ss'),
        ],
      );
      final profile = _profile(group: group.name);
      final container = _container(profile, const [group]);
      addTearDown(container.dispose);

      await _pumpPage(tester, container);
      final lines = {
        for (final row in tester.widgetList<TjLineRow>(find.byType(TjLineRow)))
          row.name: row.regionCode,
      };
      expect(lines, {'洛杉矶住宅': 'US', '美国 · 02': 'US'});

      final draft = ValueNotifier<List<String>>([]);
      addTearDown(draft.dispose);
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: TestApp(
            child: SizedBox(
              width: 390,
              height: 600,
              child: CustomRoutingExitPicker(
                draft: draft,
                objectName: 'ChatGPT',
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final picker = {
        for (final row in tester.widgetList<TjLineRow>(find.byType(TjLineRow)))
          row.name: row.regionCode,
      };
      expect(picker, lines);
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(seconds: 1));
    },
  );

  testWidgets('mobile lines show the routing card without any groups', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    for (final mode in [Mode.rule, Mode.global, Mode.direct]) {
      final container = _container(_profile(), const [], mode: mode);
      addTearDown(container.dispose);
      await _pumpPage(tester, container);
      expect(
        find.byType(CustomRoutingEntryCard),
        findsOneWidget,
        reason: mode.name,
      );
      expect(
        find.text(currentAppLocalizations.customRoutingTitle),
        findsOneWidget,
      );
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(seconds: 1));
    }
  });

  testWidgets('mobile header actions share one 36 square', (tester) async {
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
    final search = tester.getSize(find.byTooltip(l10n.search));
    final delayTest = tester.getSize(find.byTooltip(l10n.delayTest));
    expect(search, const Size(36, 36));
    expect(delayTest, const Size(36, 36));
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 1));
  });

  testWidgets('desktop header holds the search field and speed test label', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1280, 900);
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
    expect(find.byType(TextField), findsOneWidget);
    expect(find.text(l10n.businessSearchHint), findsOneWidget);
    expect(find.text(l10n.businessDelayTestShort), findsOneWidget);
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

  testWidgets(
    'group header more button is a 30-unit circle of horizontal dots',
    (tester) async {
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

      expect(tester.getSize(find.byTooltip(l10n.more)), const Size(30, 30));
      expect(
        find.byWidgetPredicate(
          (widget) =>
              widget is GlyphIcon && widget.glyph == AppGlyphs.moreHorizontal,
        ),
        findsOneWidget,
      );
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(seconds: 1));
    },
  );

  testWidgets('desktop more button shares the 30-unit circle shape', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1280, 900);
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

    expect(tester.getSize(find.byTooltip(l10n.more)), const Size(30, 30));
    expect(
      find.byWidgetPredicate(
        (widget) =>
            widget is GlyphIcon && widget.glyph == AppGlyphs.moreHorizontal,
      ),
      findsOneWidget,
    );
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 1));
  });

  testWidgets('desktop routing entry shows its subtitle on two lines', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final profile = _profile(group: _japan.name);
    final container = _container(
      profile,
      const [_japan],
      extra: [
        networkSettingProvider.overrideWithValue(
          const NetworkProps(
            appProxyPresetIds: [],
            appProxyCustomEntries: [
              AppProxyCustomEntry(
                id: 'chatgpt',
                label: 'ChatGPT',
                pattern: 'chatgpt',
              ),
              AppProxyCustomEntry(
                id: 'claude',
                label: 'Claude',
                pattern: 'claude',
              ),
              AppProxyCustomEntry(
                id: 'gemini',
                label: 'Gemini',
                pattern: 'gemini',
              ),
            ],
          ),
        ),
      ],
    );
    addTearDown(container.dispose);

    await _pumpPage(tester, container);
    final l10n = tester
        .element(find.byType(BusinessLinesPage))
        .appLocalizations;
    final subtitle = find.text(
      l10n.customRoutingEntryCount(3, 'ChatGPT、Claude'),
    );

    expect(subtitle, findsOneWidget);
    expect(tester.getSize(subtitle).height, greaterThan(16));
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
    final rows = [
      for (final group in groups)
        find.byKey(ValueKey('business-group-row:${group.name}')),
    ];
    expect(rows, hasLength(groups.length));
    for (final row in rows) {
      expect(row, findsOneWidget);
      expect(tester.getSize(row).height, 38);
    }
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
    expect(find.byType(TjLineRow), findsOneWidget);
    expect(find.text('US'), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 1));
  });

  testWidgets('exit mismatch notice fills both country names', (tester) async {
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
    final notifier = container.read(selectionCheckProvider.notifier);
    notifier.egressMismatchCountries = (actual: 'SG', expected: 'JP');
    notifier.state = SelectionVerdict.egressMismatch;
    await tester.pump();

    expect(
      find.text(
        l10n.businessExitMismatchNotice(
          l10n.businessRegionJP,
          l10n.businessRegionSG,
        ),
      ),
      findsOneWidget,
    );
    expect(find.text(l10n.selectionRecheck), findsOneWidget);
    expect(find.textContaining('出口在，'), findsNothing);

    notifier.state = SelectionVerdict.consistent;
    await tester.pump();
    expect(find.text(l10n.selectionRecheck), findsNothing);
    expect(tester.takeException(), isNull);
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
    expect(find.byType(BusinessSelectionBadge), findsOneWidget);
    debouncer.cancel((FunctionTag.changeProxy, _japan.name));
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 1));
  });

  testWidgets('tapping a residential line selects it immediately', (
    tester,
  ) async {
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
    final container = _container(profile, const [residential]);
    addTearDown(container.dispose);

    await _pumpPage(tester, container);
    await tester.tap(find.text(exit));
    await tester.pump();

    expect(
      container.read(selectedProxyNameProvider(tianjiResidentialRootName)),
      exit,
    );
    expect(find.byType(TjSheet), findsNothing);
    debouncer.cancel((FunctionTag.changeProxy, tianjiResidentialRootName));
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 1));
  });

  testWidgets('auto-select group highlights its active realNow node', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    const autoGroup = Group(
      name: '⚡ 自动选择',
      type: GroupType.URLTest,
      hidden: false,
      now: '🇯🇵 Osaka',
      all: [
        Proxy(name: '🇯🇵 Tokyo', type: 'ss'),
        Proxy(name: '🇯🇵 Osaka', type: 'ss'),
      ],
    );
    final profile = _profile(group: autoGroup.name);
    final container = _container(profile, const [autoGroup]);
    addTearDown(container.dispose);

    await _pumpPage(tester, container);
    final rows = tester.widgetList<TjLineRow>(find.byType(TjLineRow)).toList();
    expect(rows, hasLength(2));
    expect(rows[0].selected, isFalse);
    expect(rows[1].selected, isTrue);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 1));
  });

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
    expect(before.height, 67);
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
    expect(
      tester.widget<TextField>(find.byType(TextField)).controller?.text,
      'Tokyo',
    );
    expect(find.byType(TjLineRow), findsOneWidget);
    expect(find.text('Osaka'), findsNothing);
    expect(find.text(l10n.businessSearchResultCount(1)), findsOneWidget);
    expect(find.text(l10n.businessSearchFilterHint), findsOneWidget);
    expect(find.text(l10n.businessSearchEscClose), findsNothing);

    await tester.enterText(find.byType(TextField), 'nothing-matches');
    await tester.pump();
    expect(find.byType(TjLineRow), findsNothing);
    expect(find.text(l10n.noSearchResults), findsOneWidget);
    expect(find.text(l10n.businessSearchNoMatchHint), findsOneWidget);
    expect(find.text(l10n.businessSearchFilterHint), findsNothing);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 1));
  });

  testWidgets('search counts lines across every group', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    const other = Group(
      name: '🇯🇵 Japan backup',
      type: GroupType.Selector,
      hidden: false,
      all: [Proxy(name: '🇯🇵 Tokyo night', type: 'ss')],
    );
    final profile = _profile(group: _japan.name);
    final container = _container(profile, const [_japan, other]);
    addTearDown(container.dispose);

    await _pumpPage(tester, container);
    final l10n = tester
        .element(find.byType(BusinessLinesPage))
        .appLocalizations;
    await tester.tap(find.byTooltip(l10n.search));
    await tester.pump();
    await tester.enterText(find.byType(TextField), 'Tokyo');
    await tester.pump();

    expect(find.byType(TjLineRow), findsNWidgets(2));
    expect(find.text(l10n.businessSearchResultCount(2)), findsOneWidget);
    expect(
      find.descendant(of: find.byType(TjLineRow), matching: find.text('Tokyo')),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.byType(TjLineRow),
        matching: find.text('Tokyo night'),
      ),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 1));
  });

  testWidgets('desktop more opens the two-item display menu', (tester) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final profile = _profile(group: _japan.name);
    final container = _container(profile, const [_japan, _us]);
    addTearDown(container.dispose);

    await _pumpPage(tester, container);
    final l10n = tester
        .element(find.byType(BusinessLinesPage))
        .appLocalizations;
    final more = find.byTooltip(l10n.more);
    await tester.tap(more);
    await tester.pumpAndSettle(const Duration(milliseconds: 100));

    final menu = find.byKey(const ValueKey('business-lines-desktop-menu'));
    expect(menu, findsOneWidget);
    expect(tester.getSize(menu).width, 220);
    expect(find.byType(TjMenu), findsOneWidget);
    final scheme = Theme.of(tester.element(menu)).colorScheme;
    expect(
      tester
          .widget<PressSurface>(
            find.descendant(of: more, matching: find.byType(PressSurface)),
          )
          .fill,
      accentSoftOf(scheme),
    );
    expect(find.text(l10n.businessLineLayoutTitle), findsOneWidget);
    expect(find.text(l10n.businessLineGroupOrder), findsOneWidget);
    expect(find.text(l10n.businessProvidersTitle), findsNothing);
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

  testWidgets('the layout panel shows density, columns and group actions', (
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
    final l10n = tester
        .element(find.byType(BusinessLinesPage))
        .appLocalizations;
    await tester.tap(find.byTooltip(l10n.more));
    await tester.pumpAndSettle(const Duration(milliseconds: 100));

    expect(find.text(l10n.businessLineLayoutTitle), findsOneWidget);
    expect(find.byTooltip(l10n.close), findsOneWidget);
    expect(find.text(l10n.businessProxyCardDensity), findsOneWidget);
    expect(find.text(l10n.businessLineColumnsTitle), findsOneWidget);
    expect(find.text(l10n.businessLineGroupOrder), findsOneWidget);
    expect(find.text(l10n.businessProvidersTitle), findsNothing);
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
