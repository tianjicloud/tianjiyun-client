import 'package:fl_clash/common/app_localizations.dart';
import 'package:fl_clash/common/app_ports.dart';
import 'package:fl_clash/common/layout.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/models/models.dart';
import 'package:fl_clash/pages/home.dart';
import 'package:fl_clash/providers/providers.dart';
import 'package:fl_clash/state.dart';
import 'package:fl_clash/ui/app_background.dart';
import 'package:fl_clash/ui/business_style.dart';
import 'package:fl_clash/ui/icons/icons.dart';
import 'package:fl_clash/ui/tj/tj.dart';
import 'package:fl_clash/views/navigation.dart';
import 'package:fl_clash/widgets/business_navigation.dart';
import 'package:fl_clash/widgets/widgets.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import '../helpers/test_app.dart';
import '../helpers/traffic_stats_store.dart';

const _subscriptionUrl = 'https://sub1.tianjiyun.org/s/test_subscription_001';

Profile _profile({
  required bool business,
  Duration? expiry,
  bool hasExpiry = true,
}) {
  if (!business) return Profile.normal(label: 'Regular profile');
  final expireAt = DateTime.now().add(expiry ?? const Duration(days: 30));
  return Profile.normal(label: 'Tianji Plan', url: _subscriptionUrl).copyWith(
    subscriptionInfo: hasExpiry
        ? SubscriptionInfo(
            upload: 150,
            download: 100,
            total: 1000,
            expire: expireAt.millisecondsSinceEpoch ~/ 1000,
          )
        : null,
  );
}

List<NavigationItem> _items() => [
  NavigationItem(
    glyph: AppGlyphs.dashboard,
    label: PageLabel.dashboard,
    builder: (_) => const _InsetAwarePage(),
  ),
  NavigationItem(
    glyph: AppGlyphs.proxies,
    label: PageLabel.proxies,
    builder: (_) => const Text('proxy route'),
  ),
  NavigationItem(
    glyph: AppGlyphs.requests,
    label: PageLabel.requests,
    builder: (_) => const Text('request route'),
  ),
  NavigationItem(
    glyph: AppGlyphs.account,
    label: PageLabel.account,
    builder: (_) => const Text('account route'),
  ),
  NavigationItem(
    glyph: AppGlyphs.tools,
    label: PageLabel.tools,
    builder: (_) => const Text('tools route'),
  ),
];

ProviderContainer _container(Profile profile) {
  final container = ProviderContainer(
    overrides: [
      idleTrafficStatsOverride(),
      profilesProvider.overrideWith(() => _TestProfiles([profile])),
      currentProfileIdProvider.overrideWithBuild((_, _) => profile.id),
      navigationItemsStateProvider.overrideWithValue(
        NavigationItemsState(value: _items()),
      ),
    ],
  );
  globalState.container = container;
  return container;
}

void _setSize(WidgetTester tester, ProviderContainer container, Size size) {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  container.read(viewSizeProvider.notifier).value = size;
}

Future<ProviderContainer> _pumpSidebar(
  WidgetTester tester,
  Profile profile, {
  Size size = const Size(1568, 1024),
  bool macOS = false,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  final container = _container(profile);
  addTearDown(container.dispose);
  _setSize(tester, container, size);
  final home = macOS
      ? const MacOSStyle(enabled: true, child: HomePage())
      : const HomePage();
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: TestApp(includeNavigatorKey: false, child: home),
    ),
  );
  await tester.pumpAndSettle();
  return container;
}

void main() {
  testWidgets('selected navigation glyphs use opaque body fill', (
    tester,
  ) async {
    const glyphs = [
      AppGlyphs.businessHomeFilled,
      AppGlyphs.route,
      AppGlyphs.userFilled,
      AppGlyphs.gear,
    ];
    for (final glyph in glyphs) {
      await tester.pumpWidget(
        BusinessNavigationGlyph(
          glyph: glyph,
          selected: true,
          color: const Color(0xFF2675E8),
          size: 24,
        ),
      );
      final glyphFinder = find.byType(BusinessNavigationGlyph);
      expect(glyphFinder, findsOneWidget);
      final selectedGlyph = tester.widget<BusinessNavigationGlyph>(glyphFinder);
      expect(selectedGlyph.fill, 1.0);
      expect(selectedGlyph.fillColor.a, 1.0);

      await tester.pumpWidget(
        BusinessNavigationGlyph(
          glyph: glyph,
          selected: false,
          color: const Color(0xFF2675E8),
          size: 24,
        ),
      );
      final unselectedGlyph = tester.widget<BusinessNavigationGlyph>(
        find.byType(BusinessNavigationGlyph),
      );
      expect(unselectedGlyph.fill, 0.0);
      expect(unselectedGlyph.fillColor.a, 0.0);
    }
  });

  setUp(() {
    navigationPort = navigation;
    addTearDown(() => navigationPort = null);
  });

  testWidgets('business desktop sidebar routes and keeps keyboard focus', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1568, 1024);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final container = _container(_profile(business: true));
    addTearDown(container.dispose);
    _setSize(tester, container, const Size(1568, 1024));

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const TestApp(includeNavigatorKey: false, child: HomePage()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(BusinessNavigationSidebar), findsOneWidget);
    expect(tester.getSize(find.byType(BusinessNavigationSidebar)).width, 220);
    expect(
      find.descendant(
        of: find.byType(BusinessNavigationSidebar),
        matching: find.byType(TjBetaBadge),
      ),
      findsOneWidget,
    );
    expect(find.text('Orders'), findsNothing);

    const labels = ['Home', 'Lines', 'Account', 'Settings'];
    for (final label in labels) {
      expect(find.text(label), findsOneWidget);
    }
    final labelTops = [
      for (final label in labels) tester.getTopLeft(find.text(label)).dy,
    ];
    for (var index = 1; index < labelTops.length; index++) {
      expect(labelTops[index], greaterThan(labelTops[index - 1]));
    }

    final sidebarRow = find.byKey(const ValueKey('business-sidebar-dashboard'));
    final rowCenter = tester.getRect(sidebarRow).center.dy;
    final dashboardGlyph = find.descendant(
      of: find.byType(BusinessNavigationSidebar),
      matching: find.byWidgetPredicate(
        (widget) =>
            widget is BusinessNavigationGlyph &&
            widget.glyph == AppGlyphs.businessHomeFilled,
      ),
    );
    expect(tester.getCenter(dashboardGlyph).dy, moreOrLessEquals(rowCenter));
    expect(tester.getCenter(find.text('Home')).dy, moreOrLessEquals(rowCenter));
    final selectedDashboardGlyph = tester.widget<BusinessNavigationGlyph>(
      dashboardGlyph,
    );
    expect(selectedDashboardGlyph.selected, isTrue);
    expect(selectedDashboardGlyph.size, 17);
    expect(
      selectedDashboardGlyph.color,
      accentInkOf(tester.element(dashboardGlyph).colorScheme),
    );
    final unselectedLinesGlyph = tester.widget<BusinessNavigationGlyph>(
      find.descendant(
        of: find.byKey(const ValueKey('business-sidebar-proxies')),
        matching: find.byType(BusinessNavigationGlyph),
      ),
    );
    expect(unselectedLinesGlyph.selected, isFalse);
    expect(unselectedLinesGlyph.size, 17);
    expect(
      unselectedLinesGlyph.color,
      tester.element(dashboardGlyph).colorScheme.onSurfaceVariant,
    );

    final dashboardLabel = find.text('Home');
    final proxiesLabel = find.text('Lines');
    bool navigationItemHasFocus(Finder label) {
      final focus = FocusManager.instance.primaryFocus;
      return focus?.context
                  ?.findAncestorWidgetOfExactType<
                    BusinessNavigationSidebar
                  >() !=
              null &&
          focus!.rect.contains(tester.getCenter(label));
    }

    for (
      var index = 0;
      index < 30 && !navigationItemHasFocus(dashboardLabel);
      index++
    ) {
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
    }
    expect(navigationItemHasFocus(dashboardLabel), isTrue);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.pump();
    expect(navigationItemHasFocus(proxiesLabel), isTrue);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(container.read(currentPageLabelProvider), PageLabel.proxies);
    expect(find.text('proxy route'), findsOneWidget);
    expect(navigationItemHasFocus(proxiesLabel), isTrue);

    await tester.tap(find.text('Home'));
    await tester.pumpAndSettle();
    expect(container.read(currentPageLabelProvider), PageLabel.dashboard);
    expect(tester.takeException(), isNull);
  });

  Finder planCardFinder() => find.byWidgetPredicate(
    (widget) => widget is Tooltip && widget.message.contains('Tianji Plan'),
  );

  Finder usageLabel(int percent) => find.byWidgetPredicate(
    (widget) =>
        widget is Text &&
        widget.data?.contains(
              currentAppLocalizations.businessUsagePercent(percent),
            ) ==
            true,
  );

  testWidgets('sidebar plan card shows the remaining days and usage', (
    tester,
  ) async {
    await _pumpSidebar(
      tester,
      _profile(business: true, expiry: const Duration(days: 30)),
    );
    expect(find.text('Tianji Plan'), findsOneWidget);
    expect(usageLabel(25), findsOneWidget);
    final context = tester.element(find.byType(BusinessNavigationSidebar));
    final dark = context.colorScheme.brightness == Brightness.dark;
    expect(
      tester.widget<Text>(usageLabel(25)).style?.color,
      dark
          ? BusinessPalette.sidebarDarkSecondary
          : context.colorScheme.onSurfaceVariant,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('sidebar items set 13.5 and the plan name 12.5 semibold', (
    tester,
  ) async {
    await _pumpSidebar(
      tester,
      _profile(business: true, expiry: const Duration(days: 30)),
    );
    final sidebar = find.byType(BusinessNavigationSidebar);
    final item = tester.widget<Text>(
      find.descendant(of: sidebar, matching: find.text('Home')),
    );
    expect(item.style?.fontSize, 13.5);
    final plan = tester.widget<Text>(find.text('Tianji Plan'));
    expect(plan.style?.fontSize, 12.5);
    expect(plan.style?.fontWeight, FontWeight.w600);
  });

  testWidgets('sidebar plan card turns orange when renewal is due', (
    tester,
  ) async {
    await _pumpSidebar(
      tester,
      _profile(business: true, expiry: const Duration(days: 7, hours: 1)),
    );
    final context = tester.element(find.byType(BusinessNavigationSidebar));
    final dark = context.colorScheme.brightness == Brightness.dark;
    expect(
      tester.widget<Text>(usageLabel(25)).style?.color,
      dark ? BusinessPalette.warningTextDark : BusinessPalette.warningText,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('sidebar plan card turns red and offers renewal when expired', (
    tester,
  ) async {
    await _pumpSidebar(
      tester,
      _profile(business: true, expiry: const Duration(days: -1)),
    );
    final l = currentAppLocalizations;
    final label = find.text('${l.expiredStatus} \u00b7 ${l.renew}');
    expect(label, findsOneWidget);
    final context = tester.element(find.byType(BusinessNavigationSidebar));
    expect(tester.widget<Text>(label).style?.color, context.colorScheme.error);
    expect(tester.takeException(), isNull);
  });

  testWidgets('sidebar plan card stays hidden without subscription data', (
    tester,
  ) async {
    await _pumpSidebar(tester, _profile(business: true, hasExpiry: false));
    expect(find.text('Tianji Plan'), findsNothing);
    expect(find.textContaining('%'), findsNothing);
    expect(planCardFinder(), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('sidebar plan card opens the account page', (tester) async {
    final container = await _pumpSidebar(
      tester,
      _profile(business: true, expiry: const Duration(days: 30)),
    );
    await tester.tap(find.text('Tianji Plan'));
    await tester.pumpAndSettle();
    expect(container.read(currentPageLabelProvider), PageLabel.account);
    expect(tester.takeException(), isNull);
  });

  testWidgets('collapsed sidebar shows the plan card as a tooltip icon', (
    tester,
  ) async {
    await _pumpSidebar(
      tester,
      _profile(business: true, expiry: const Duration(days: 7, hours: 1)),
      size: const Size(800, 800),
    );
    expect(tester.getSize(find.byType(BusinessNavigationSidebar)).width, 56);
    expect(find.text('Tianji Plan'), findsNothing);
    expect(
      find.descendant(
        of: find.byType(BusinessNavigationSidebar),
        matching: find.byType(TjBetaBadge),
      ),
      findsOneWidget,
    );
    expect(planCardFinder(), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('macOS sidebar uses the Windows rows and top brand', (
    tester,
  ) async {
    Future<
      ({double rowHeight, double brandTop, double sidebarTop, Rect planCard})
    >
    measure(bool macOS) async {
      await _pumpSidebar(
        tester,
        _profile(business: true),
        size: const Size(1280, 800),
        macOS: macOS,
      );
      final l = currentAppLocalizations;
      final sidebar = find.byType(BusinessNavigationSidebar);
      final row = find.byKey(const ValueKey('business-sidebar-dashboard'));
      final brand = find.descendant(
        of: sidebar,
        matching: find.text(l.brandName),
      );
      expect(brand, findsOneWidget);
      final sidebarTop = tester.getTopLeft(sidebar).dy;
      final brandTop = tester.getTopLeft(brand).dy;
      expect(brandTop, lessThan(tester.getTopLeft(row).dy));
      expect(brandTop, lessThan(sidebarTop + 80));
      if (macOS) {
        expect(
          brandTop,
          greaterThanOrEqualTo(sidebarTop + macOSTrafficLightsArea.height),
        );
      }
      final result = (
        rowHeight: tester.getSize(row).height,
        brandTop: brandTop,
        sidebarTop: sidebarTop,
        planCard: tester.getRect(planCardFinder()),
      );
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(milliseconds: 1));
      return result;
    }

    final windows = await measure(false);
    final macos = await measure(true);
    expect(windows.rowHeight, 38);
    expect(macos.rowHeight, windows.rowHeight);
    expect(macos.planCard, windows.planCard);
    expect(tester.takeException(), isNull);
  });

  testWidgets('business sidebar width follows the window without a toggle', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1200, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final container = _container(_profile(business: true));
    addTearDown(container.dispose);
    _setSize(tester, container, const Size(1200, 800));
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const TestApp(includeNavigatorKey: false, child: HomePage()),
      ),
    );
    await tester.pumpAndSettle();
    final sidebar = find.byType(BusinessNavigationSidebar);
    expect(tester.getSize(sidebar).width, 220);
    expect(find.byTooltip('Collapse'), findsNothing);
    expect(find.byTooltip('Expand'), findsNothing);

    tester.view.physicalSize = const Size(800, 800);
    container.read(viewSizeProvider.notifier).value = const Size(800, 800);
    await tester.pumpAndSettle();
    expect(tester.getSize(sidebar).width, 56);
    expect(find.byTooltip('Collapse'), findsNothing);
    expect(find.byTooltip('Expand'), findsNothing);
    expect(
      find.byKey(const ValueKey('business-sidebar-dashboard')),
      findsOneWidget,
    );
  });

  testWidgets('business sidebar leaves the shared wallpaper visible', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1200, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final container = _container(_profile(business: true));
    addTearDown(container.dispose);
    _setSize(tester, container, const Size(1200, 800));

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const AppBackgroundScope(
          preset: 'starfield',
          child: TestApp(includeNavigatorKey: false, child: HomePage()),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final sidebar = find.byType(BusinessNavigationSidebar);
    final sidebarFill = find.descendant(
      of: sidebar,
      matching: find.byWidgetPredicate(
        (widget) =>
            widget is DecoratedBox &&
            widget.decoration is ShapeDecoration &&
            (widget.decoration as ShapeDecoration).color ==
                const Color(0xFFF7F8FA),
      ),
    );
    expect(sidebarFill, findsNothing);
    final wallpaperImage = find.byWidgetPredicate(
      (widget) =>
          widget is Image &&
          widget.image is AssetImage &&
          (widget.image as AssetImage).assetName ==
              'assets/images/backgrounds/starfield.jpg',
    );
    expect(wallpaperImage, findsOneWidget);
    expect(
      tester.getRect(wallpaperImage),
      const Rect.fromLTWH(0, 0, 1200, 800),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('business mobile dock leaves its content inset available', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    tester.view.padding = const FakeViewPadding(bottom: 34);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPadding);
    final container = _container(_profile(business: true));
    addTearDown(container.dispose);
    _setSize(tester, container, const Size(390, 844));

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const TestApp(includeNavigatorKey: false, child: HomePage()),
      ),
    );
    await tester.pumpAndSettle();

    final dockBar = find.byKey(const ValueKey('business-navigation-dock-bar'));
    final dockRect = tester.getRect(dockBar);
    expect(dockRect.width, 358);
    expect(dockRect.height, 64);
    expect(dockRect.left, 16);
    expect(dockRect.bottom, 790);
    final dockDecoration = tester.widget<DecoratedBox>(
      find.descendant(of: dockBar, matching: find.byType(DecoratedBox)).first,
    );
    final dockShape = dockDecoration.decoration as ShapeDecoration;
    expect(dockShape.shape, isA<RoundedSuperellipseBorder>());
    expect((dockShape.shape as RoundedSuperellipseBorder).side.width, 0.5);
    expect(dockShape.shadows, isNotEmpty);
    final insetContext = tester.element(
      find.byKey(const ValueKey('bottom-content')),
    );
    expect(BottomInsetScope.of(insetContext), 134);
    expect(find.text('Orders'), findsNothing);
    expect(find.text('Tianji Plan'), findsNothing);
    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Lines'), findsOneWidget);
    expect(find.text('Me'), findsOneWidget);
    expect(find.text('Activity'), findsNothing);
    expect(find.text('Account'), findsNothing);
    expect(find.text('Settings'), findsNothing);

    final contentRect = tester.getRect(
      find.byKey(const ValueKey('bottom-content')),
    );
    expect(contentRect.bottom, lessThanOrEqualTo(dockRect.top));
    final selectedItem = find.byKey(
      const ValueKey('business-navigation-item-dashboard'),
    );
    final indicator = tester.widget<DecoratedBox>(
      find.descendant(
        of: selectedItem,
        matching: find.byKey(
          const ValueKey('business-navigation-item-dashboard-indicator'),
        ),
      ),
    );
    final decoration = indicator.decoration as ShapeDecoration;
    expect(decoration.shape, isA<RoundedSuperellipseBorder>());
    final label = tester.widget<Text>(
      find.descendant(of: selectedItem, matching: find.text('Home')),
    );
    expect(label.style?.fontSize, 11.5);
    expect(label.style?.fontWeight, FontWeight.w600);
    expect(
      tester
          .widget<BusinessNavigationGlyph>(
            find.descendant(
              of: selectedItem,
              matching: find.byType(BusinessNavigationGlyph),
            ),
          )
          .selected,
      isTrue,
    );
    final unselectedItem = find.byKey(
      const ValueKey('business-navigation-item-proxies'),
    );
    expect(
      tester
          .widget<BusinessNavigationGlyph>(
            find.descendant(
              of: unselectedItem,
              matching: find.byType(BusinessNavigationGlyph),
            ),
          )
          .selected,
      isFalse,
    );

    await tester.tap(find.text('Lines'));
    await tester.pumpAndSettle();
    expect(container.read(currentPageLabelProvider), PageLabel.proxies);
    expect(tester.takeException(), isNull);
  });

  testWidgets('regular profiles keep the existing navigation widgets', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1200, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final container = _container(_profile(business: false));
    addTearDown(container.dispose);
    _setSize(tester, container, const Size(1200, 800));

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const TestApp(includeNavigatorKey: false, child: HomePage()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(NavigationSidebar), findsOneWidget);
    expect(find.byType(BusinessNavigationSidebar), findsNothing);
  });
}

class _InsetAwarePage extends StatelessWidget {
  const _InsetAwarePage();

  @override
  Widget build(BuildContext context) {
    return SizedBox.expand(
      child: Stack(
        children: [
          Padding(
            padding: EdgeInsets.only(bottom: BottomInsetScope.of(context)),
            child: const Align(
              alignment: Alignment.bottomCenter,
              child: SizedBox(
                key: ValueKey('bottom-content'),
                height: 20,
                child: Text('bottom content'),
              ),
            ),
          ),
          Positioned(
            left: 0,
            top: 0,
            child: IconButton(
              onPressed: () {},
              icon: const SizedBox.square(dimension: 24),
            ),
          ),
        ],
      ),
    );
  }
}

class _TestProfiles extends Profiles {
  _TestProfiles(this.initial);

  final List<Profile> initial;

  @override
  List<Profile> build() => initial;
}
