import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/models/models.dart';
import 'package:fl_clash/providers/providers.dart';
import 'package:fl_clash/ui/icons/icons.dart';
import 'package:fl_clash/views/dashboard/business.dart';
import 'package:fl_clash/views/dashboard/business_dashboard_edit_page.dart';
import 'package:fl_clash/views/dashboard/edit.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/preferences.dart' as preferences;
import '../../helpers/test_app.dart';

void main() {
  for (final platform in [
    TargetPlatform.android,
    TargetPlatform.windows,
    TargetPlatform.macOS,
    TargetPlatform.linux,
  ]) {
    testWidgets('home offers the card editor on $platform', (tester) async {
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

      expect(find.byKey(const ValueKey('home-edit-cards')), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('home-edit-cards')));
      await tester.pumpAndSettle();
      expect(find.byType(BusinessDashboardEditPage), findsOneWidget);
      debugDefaultTargetPlatformOverride = previousPlatform;
      await _disposeTestApp(tester);
    });
  }

  testWidgets('the editor names the fixed status card and the home cards', (
    tester,
  ) async {
    final previousPlatform = debugDefaultTargetPlatformOverride;
    debugDefaultTargetPlatformOverride = TargetPlatform.windows;
    addTearDown(() => debugDefaultTargetPlatformOverride = previousPlatform);
    await preferences.mockPreferences();
    await tester.pumpWidget(
      const TestApp(
        locale: Locale('zh', 'CN'),
        wrapInProviderScope: true,
        child: BusinessDashboardEditPage(),
      ),
    );
    await tester.pumpAndSettle();
    expect(
      find.descendant(
        of: find.byType(BusinessDashboardEditor),
        matching: find.text('固定'),
      ),
      findsNWidgets(2),
    );
    expect(
      find.descendant(
        of: find.byType(BusinessDashboardEditor),
        matching: find.text('常用线路'),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.byType(BusinessDashboardEditor),
        matching: find.text('订阅与流量'),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.byType(BusinessDashboardEditor),
        matching: find.text('固定在顶部'),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.byType(BusinessDashboardEditor),
        matching: find.text('首页显示（拖动排序）'),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.byType(BusinessDashboardEditor),
        matching: find.text('可添加'),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.byType(BusinessDashboardEditor),
        matching: find.text('状态'),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.byType(BusinessDashboardEditor),
        matching: find.text('出站模式'),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.byType(BusinessDashboardEditor),
        matching: find.text('AI 可用性'),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.byType(BusinessDashboardEditor),
        matching: find.text('策略组'),
      ),
      findsNothing,
    );
    expect(
      find.descendant(
        of: find.byType(BusinessDashboardEditor),
        matching: find.text('连接统计'),
      ),
      findsOneWidget,
    );
    debugDefaultTargetPlatformOverride = previousPlatform;
    await _disposeTestApp(tester);
  });

  testWidgets('editor icon wells align across all three groups', (
    tester,
  ) async {
    tester.view
      ..physicalSize = const Size(390, 844)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    system.isAndroidOverride = false;
    addTearDown(() => system.isAndroidOverride = null);
    await preferences.mockPreferences();
    await tester.pumpWidget(
      const TestApp(
        locale: Locale('zh', 'CN'),
        wrapInProviderScope: true,
        child: BusinessDashboardEditPage(),
      ),
    );
    await tester.pumpAndSettle();

    const glyphs = {
      'status': AppGlyphs.status,
      'outboundMode': AppGlyphs.split,
      'subscription': AppGlyphs.profiles,
      'networkTakeover': AppGlyphs.vpn,
      'residentialLines': AppGlyphs.shuffle,
      'realtimeTraffic': AppGlyphs.dataUsage,
      'exitIp': AppGlyphs.devices,
      'aiAvailability': AppGlyphs.verified,
      'connectionStats': AppGlyphs.connections,
    };
    final iconFinders = [
      for (final entry in glyphs.entries)
        find.byKey(ValueKey('business-dashboard-editor-icon-${entry.key}')),
    ];
    for (final (index, entry) in glyphs.entries.indexed) {
      final finder = iconFinders[index];
      expect(finder, findsOneWidget);
      expect(tester.getSize(finder), const Size(30, 30));
      expect(
        tester
            .widget<GlyphIcon>(
              find.descendant(of: finder, matching: find.byType(GlyphIcon)),
            )
            .glyph,
        entry.value,
      );
    }
    final iconLefts = [
      for (final finder in iconFinders) tester.getTopLeft(finder).dx,
    ];
    expect(iconLefts.toSet(), hasLength(1));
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
    const cards = [
      BusinessDashboardCard.outboundMode,
      BusinessDashboardCard.subscription,
      BusinessDashboardCard.residentialLines,
    ];
    container
        .read(appSettingProvider.notifier)
        .update((state) => state.copyWith(businessDashboardCards: cards));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('移除').first);
    await tester.pumpAndSettle();
    expect(container.read(appSettingProvider).businessDashboardCards, const [
      BusinessDashboardCard.outboundMode,
      BusinessDashboardCard.residentialLines,
    ]);
    await tester.tap(find.byTooltip('添加').first);
    await tester.pumpAndSettle();
    expect(container.read(appSettingProvider).businessDashboardCards, const [
      BusinessDashboardCard.outboundMode,
      BusinessDashboardCard.residentialLines,
      BusinessDashboardCard.subscription,
    ]);
    await _disposeTestApp(tester);
  });

  testWidgets('reordering cards updates dashboard rendering order', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1280, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await preferences.mockPreferences();
    const cards = [
      BusinessDashboardCard.outboundMode,
      BusinessDashboardCard.subscription,
      BusinessDashboardCard.residentialLines,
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
    reorderable.onReorderItem!(0, 1);
    await tester.pumpAndSettle();
    final reordered = [
      BusinessDashboardCard.outboundMode,
      BusinessDashboardCard.residentialLines,
      BusinessDashboardCard.subscription,
    ];
    expect(
      container.read(appSettingProvider).businessDashboardCards,
      reordered,
    );
    Navigator.of(tester.element(find.byType(BusinessDashboardEditPage))).pop();
    await tester.pumpAndSettle();
    final outbound = tester.getTopLeft(find.text('出站模式')).dy;
    final subscription = tester.getTopLeft(find.text('订阅与流量')).dy;
    final quickLines = tester.getTopLeft(find.text('常用线路')).dy;
    expect(outbound, lessThan(quickLines));
    expect(quickLines, lessThan(subscription));
    await _disposeTestApp(tester);
  });

  testWidgets(
    'hidden desktop cards keep their place while editing on Android',
    (tester) async {
      system.isAndroidOverride = true;
      addTearDown(() => system.isAndroidOverride = null);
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
      container
          .read(appSettingProvider.notifier)
          .update(
            (state) => state.copyWith(
              businessDashboardCards: const [
                BusinessDashboardCard.outboundMode,
                BusinessDashboardCard.networkTakeover,
                BusinessDashboardCard.subscription,
                BusinessDashboardCard.realtimeTraffic,
                BusinessDashboardCard.exitIp,
              ],
            ),
          );
      await tester.pumpAndSettle();
      expect(find.text('网络接管'), findsNothing);
      expect(find.text('实时流量'), findsNothing);
      expect(find.text('出口 IP'), findsNothing);
      await tester.tap(find.byTooltip('移除').first);
      await tester.pumpAndSettle();
      expect(container.read(appSettingProvider).businessDashboardCards, const [
        BusinessDashboardCard.outboundMode,
        BusinessDashboardCard.networkTakeover,
        BusinessDashboardCard.realtimeTraffic,
        BusinessDashboardCard.exitIp,
      ]);
      await _disposeTestApp(tester);
    },
  );

  testWidgets('the editor reset restores the phone home cards', (tester) async {
    system.isAndroidOverride = true;
    addTearDown(() => system.isAndroidOverride = null);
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
    container
        .read(appSettingProvider.notifier)
        .update(
          (state) => state.copyWith(
            businessDashboardCards: const [BusinessDashboardCard.subscription],
          ),
        );
    await tester.pumpAndSettle();
    await tester.tap(find.text('重置'));
    await tester.pumpAndSettle();
    expect(
      container.read(appSettingProvider).businessDashboardCards,
      platformDefaultBusinessDashboardCards,
    );
    await _disposeTestApp(tester);
  });
}

Future<void> _disposeTestApp(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox());
  await tester.pump(const Duration(milliseconds: 1));
}
