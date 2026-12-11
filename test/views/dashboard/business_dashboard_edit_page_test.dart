import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/providers/providers.dart';
import 'package:fl_clash/views/dashboard/business.dart';
import 'package:fl_clash/views/dashboard/business_dashboard_edit_page.dart';
import 'package:fl_clash/views/dashboard/edit.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fl_clash/views/dashboard/widgets/profiles.dart';
import 'package:fl_clash/views/dashboard/widgets/traffic_savings.dart';

import '../../helpers/preferences.dart' as preferences;
import '../../helpers/test_app.dart';

void main() {
  for (final platform in [
    TargetPlatform.android,
    TargetPlatform.windows,
    TargetPlatform.macOS,
    TargetPlatform.linux,
  ]) {
    testWidgets('dashboard no longer offers the card editor on $platform', (
      tester,
    ) async {
      final previousPlatform = debugDefaultTargetPlatformOverride;
      debugDefaultTargetPlatformOverride = platform;
      addTearDown(() => debugDefaultTargetPlatformOverride = previousPlatform);
      await preferences.mockPreferences();
      await tester.pumpWidget(
        const TestApp(
          locale: Locale('zh', 'CN'),
          wrapInProviderScope: true,
          child: BusinessDashboardView(platform: SupportPlatform.Android),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('调整首页卡片'), findsNothing);
      expect(find.byType(BusinessDashboardEditPage), findsNothing);
      debugDefaultTargetPlatformOverride = previousPlatform;
      await _disposeTestApp(tester);
    });
  }

  testWidgets('fixed rows style the docked label and keep one copy', (
    tester,
  ) async {
    final previousPlatform = debugDefaultTargetPlatformOverride;
    debugDefaultTargetPlatformOverride = TargetPlatform.windows;
    await preferences.mockPreferences();
    await tester.pumpWidget(
      const TestApp(
        locale: Locale('zh', 'CN'),
        wrapInProviderScope: true,
        child: BusinessDashboardEditPage(),
      ),
    );
    await tester.pumpAndSettle();
    final docked = find.descendant(
      of: find.byType(BusinessDashboardEditor),
      matching: find.text('固定'),
    );
    expect(docked, findsNWidgets(2));
    expect(
      find.descendant(
        of: find.byType(BusinessDashboardEditor),
        matching: find.text('常用线路'),
      ),
      findsOneWidget,
    );
    for (final element in docked.evaluate()) {
      final text = element.widget as Text;
      expect(text.style, isNotNull);
      expect(text.style!.decoration, isNot(TextDecoration.underline));
    }
    debugDefaultTargetPlatformOverride = previousPlatform;
    await _disposeTestApp(tester);
  });

  testWidgets('removing and adding a card updates its configured order', (
    tester,
  ) async {
    await preferences.mockPreferences();
    await tester.pumpWidget(
      const TestApp(
        locale: Locale('zh', 'CN'),
        wrapInProviderScope: true,
        child: BusinessDashboardEditPage(),
      ),
    );
    await tester.pumpAndSettle();
    final container = ProviderScope.containerOf(
      tester.element(find.byType(BusinessDashboardEditPage)),
    );
    final original = container.read(appSettingProvider).businessDashboardCards;
    final removed = original.first;

    await tester.tap(find.byTooltip('移除').first);
    await tester.pumpAndSettle();
    expect(
      container.read(appSettingProvider).businessDashboardCards,
      original.where((card) => card != removed).toList(),
    );
    await tester.tap(find.byTooltip('添加').first);
    await tester.pumpAndSettle();
    expect(container.read(appSettingProvider).businessDashboardCards, [
      ...original.where((card) => card != removed),
      removed,
    ]);
    await _disposeTestApp(tester);
  });

  testWidgets('reordering cards updates dashboard rendering order', (
    tester,
  ) async {
    await preferences.mockPreferences();
    const cards = [
      BusinessDashboardCard.residentialLines,
      BusinessDashboardCard.monthlyTraffic,
      BusinessDashboardCard.subscription,
    ];
    await tester.pumpWidget(
      const TestApp(
        locale: Locale('zh', 'CN'),
        wrapInProviderScope: true,
        child: BusinessDashboardView(platform: SupportPlatform.Windows),
      ),
    );
    await tester.pumpAndSettle();
    final container = ProviderScope.containerOf(
      tester.element(find.byType(BusinessDashboardView)),
    );
    container
        .read(appSettingProvider.notifier)
        .update((state) => state.copyWith(businessDashboardCards: cards));
    await tester.pump();
    Navigator.of(
      tester.element(find.byType(BusinessDashboardView)),
    ).push(HostPageRoute(builder: (_) => const BusinessDashboardEditPage()));
    await tester.pumpAndSettle();
    final reorderable = tester.widget<SliverReorderableList>(
      find.byType(SliverReorderableList),
    );
    reorderable.onReorderItem!(0, 2);
    await tester.pumpAndSettle();
    final reordered = cards.copyAndReorder(0, 2);
    expect(
      container.read(appSettingProvider).businessDashboardCards,
      reordered,
    );
    Navigator.of(tester.element(find.byType(BusinessDashboardEditPage))).pop();
    await tester.pumpAndSettle();
    final visibleCards = <(double, double)>[
      (
        tester.getTopLeft(find.byType(TrafficSavingsCard).first).dy,
        tester.getTopLeft(find.byType(TrafficSavingsCard).first).dx,
      ),
      (
        tester.getTopLeft(find.byType(ProfilesCard).first).dy,
        tester.getTopLeft(find.byType(ProfilesCard).first).dx,
      ),
      (
        tester.getTopLeft(find.byType(BusinessLineCard).first).dy,
        tester.getTopLeft(find.byType(BusinessLineCard).first).dx,
      ),
    ];
    expect(
      visibleCards,
      [...visibleCards]..sort((a, b) {
        final vertical = a.$1.compareTo(b.$1);
        return vertical == 0 ? a.$2.compareTo(b.$2) : vertical;
      }),
    );
    await _disposeTestApp(tester);
  });
}

Future<void> _disposeTestApp(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox());
  await tester.pump(const Duration(milliseconds: 1));
}
