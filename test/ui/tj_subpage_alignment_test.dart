import 'package:fl_clash/common/system.dart';
import 'package:fl_clash/l10n/l10n.dart';
import 'package:fl_clash/models/models.dart';
import 'package:fl_clash/providers/providers.dart';
import 'package:fl_clash/state.dart';
import 'package:fl_clash/ui/icons/icons.dart';
import 'package:fl_clash/ui/tj/tj.dart';
import 'package:fl_clash/views/about.dart';
import 'package:fl_clash/views/dashboard/business_theme.dart';
import 'package:fl_clash/views/feedback.dart';
import 'package:fl_clash/views/profiles/profiles.dart';
import 'package:fl_clash/views/tools.dart';
import 'package:fl_clash/views/theme.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:prism_ui/prism_ui.dart';

import '../helpers/test_app.dart';
import '../helpers/test_profiles.dart';
import '../helpers/traffic_stats_store.dart';

const _size = Size(390, 844);
const _subscriptionUrl = 'https://sub1.tianjiyun.org/s/acceptance_subscription';

Profile _profile() =>
    Profile.normal(label: 'AI 住宅原生 IP · 年付', url: _subscriptionUrl);

Future<ProviderContainer> _pumpPage(
  WidgetTester tester,
  WidgetBuilder builder,
) async {
  tester.view
    ..physicalSize = _size
    ..devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  final profile = _profile();
  final container = ProviderContainer(
    overrides: [
      idleTrafficStatsOverride(),
      tianjiApiEnabledProvider.overrideWithValue(false),
      profilesProvider.overrideWith(() => TestProfiles([profile])),
      currentProfileIdProvider.overrideWithBuild((_, _) => profile.id),
      subscriptionUpdateIntervalProvider(
        profile.id,
      ).overrideWith((ref) async => 6),
    ],
  );
  addTearDown(container.dispose);
  globalState.container = container;
  container.read(viewSizeProvider.notifier).value = _size;
  system.isDesktopOverride = false;
  system.isAndroidOverride = true;
  addTearDown(() {
    system.isDesktopOverride = null;
    system.isAndroidOverride = null;
  });
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: TestApp(
        locale: const Locale('zh', 'CN'),
        child: _RouteHost(builder: builder),
      ),
    ),
  );
  await tester.pump(const Duration(milliseconds: 700));
  await tester.pump(const Duration(milliseconds: 100));
  return container;
}

void _expectAligned(WidgetTester tester, Finder card, {Finder? action}) {
  final back = find.byType(TjSubpageBackButton);
  expect(back, findsOneWidget);
  final backLeft = tester.getTopLeft(back).dx;
  final cardRect = tester.getRect(card);
  expect(backLeft, closeTo(cardRect.left, 0.01));
  if (action != null) {
    expect(action, findsOneWidget);
    expect(tester.getRect(action).right, closeTo(cardRect.right, 0.01));
  }
}

Finder _firstSectionCard() => find
    .descendant(
      of: find.byType(TjSection).first,
      matching: find.byType(DecoratedBox),
    )
    .first;

Finder _firstSubsCard() => find
    .byWidgetPredicate((widget) => widget.runtimeType.toString() == '_SubsCard')
    .first;

Widget _pushedList() => TjListPage(
  title: '列表',
  actions: [
    TjHeaderAction(glyph: AppGlyphs.search, tooltip: '搜索', onPressed: () {}),
  ],
  body: Builder(
    builder: (context) => ListView(
      padding: TjListPage.listPadding(context),
      children: [
        const TjSection(first: true, gutter: 0, children: [TjRow(title: '行')]),
      ],
    ),
  ),
);

Widget _pushedDetail() => TjDetailPage(
  title: '开发者选项',
  actions: [
    IconButtonData(glyph: AppGlyphs.search, tooltip: '搜索', onPressed: () {}),
  ],
  children: [
    const TjDetailGroup(
      title: '选项',
      children: [TjRow(title: '行')],
    ),
  ],
);

void main() {
  setUpAll(() async {
    await AppLocalizations.load(const Locale('zh', 'CN'));
    globalState.packageInfo = PackageInfo(
      appName: 'TianjiCloud',
      packageName: 'org.tianjiyun.app',
      version: '0.9.104',
      buildNumber: '1',
    );
  });

  testWidgets('settings header aligns with its first card', (tester) async {
    await _pumpPage(
      tester,
      (_) => const BusinessTheme(
        child: BusinessSettingsMobileView(developerMode: false),
      ),
    );
    _expectAligned(tester, _firstSectionCard());
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('appearance header aligns with the preview card', (tester) async {
    await _pumpPage(tester, (_) => const ThemeView(business: true));
    _expectAligned(
      tester,
      find.byKey(const ValueKey('business-appearance-preview')),
    );
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('about header aligns with its first card', (tester) async {
    await _pumpPage(
      tester,
      (_) => const AboutView(business: true, showCheckUpdate: false),
    );
    _expectAligned(tester, _firstSectionCard());
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('feedback header aligns with its first card', (tester) async {
    await _pumpPage(tester, (_) => const FeedbackForm());
    _expectAligned(tester, _firstSectionCard());
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('detail header and its action align with the card', (
    tester,
  ) async {
    await _pumpPage(tester, (_) => _pushedDetail());
    _expectAligned(
      tester,
      _firstSectionCard(),
      action: find.byType(TjHeaderAction),
    );
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('list header and its action align with the card', (tester) async {
    await _pumpPage(tester, (_) => _pushedList());
    _expectAligned(
      tester,
      _firstSectionCard(),
      action: find.byType(TjHeaderAction),
    );
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('subscriptions header aligns with its first card', (
    tester,
  ) async {
    await _pumpPage(tester, (_) => const ProfilesView());
    _expectAligned(tester, _firstSubsCard());
    await tester.pumpWidget(const SizedBox.shrink());
  });
}

class _RouteHost extends StatelessWidget {
  const _RouteHost({required this.builder});

  final WidgetBuilder builder;

  @override
  Widget build(BuildContext context) => Navigator(
    onGenerateInitialRoutes: (navigator, initialRoute) => [
      PageRouteBuilder<void>(pageBuilder: (_, _, _) => const SizedBox.shrink()),
      PageRouteBuilder<void>(pageBuilder: (context, _, _) => builder(context)),
    ],
  );
}
