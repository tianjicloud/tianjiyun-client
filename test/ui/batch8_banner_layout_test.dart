import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/providers/providers.dart';
import 'package:fl_clash/ui/icons/icons.dart';
import 'package:fl_clash/ui/tj/tj.dart';
import 'package:fl_clash/ui/ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/test_app.dart';

const _message = '更新失败：网络连接超时';

ProviderContainer _container(Size size) {
  final container = ProviderContainer(
    overrides: [
      viewSizeProvider.overrideWithValue(size),
      versionProvider.overrideWithValue(11),
    ],
  );
  addTearDown(container.dispose);
  return container;
}

void _overrideSystem({required bool desktop, bool windows = false}) {
  system.isDesktopOverride = desktop;
  system.isWindowsOverride = windows;
  system.isMacOSOverride = !windows && desktop;
  addTearDown(() {
    system.isDesktopOverride = null;
    system.isWindowsOverride = null;
    system.isMacOSOverride = null;
  });
}

Widget _desktopPage() {
  return Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      const SizedBox(height: 32),
      Expanded(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(width: 220),
            Expanded(
              child: Column(
                children: [
                  TjPageHeader(
                    title: '设置 / 外观与个性化',
                    actions: [
                      TjHeaderAction(
                        glyph: AppGlyphs.settings,
                        tooltip: '页面操作',
                        onPressed: () {},
                      ),
                    ],
                  ),
                  const Expanded(child: SizedBox()),
                ],
              ),
            ),
          ],
        ),
      ),
    ],
  );
}

Rect _bannerRect(WidgetTester tester) {
  final text = find.text(_message);
  expect(text, findsOneWidget);
  return tester.getRect(
    find.ancestor(of: text, matching: find.byType(Surface)).first,
  );
}

void main() {
  test('the desktop banner top clears the window header and title bar', () {
    _overrideSystem(desktop: true, windows: true);
    final container = _container(const Size(1280, 800));
    expect(container.read(overlayTopOffsetProvider), 32 + 72 + 12);
  });

  test('the phone banner top keeps its clearance', () {
    _overrideSystem(desktop: true, windows: true);
    final container = _container(const Size(390, 844));
    expect(container.read(overlayTopOffsetProvider), 59);
  });

  testWidgets('a desktop banner clears the page title and its actions', (
    tester,
  ) async {
    tester.view
      ..physicalSize = const Size(1280, 800)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    _overrideSystem(desktop: true, windows: true);
    final container = _container(const Size(1280, 800));
    final topInset = container.read(overlayTopOffsetProvider);
    final host = GlobalKey<BannerHostState>();
    await tester.pumpWidget(
      TestApp(
        wrapInProviderScope: true,
        homeBuilder: (child) => BannerHost(
          key: host,
          stacked: false,
          topInset: topInset,
          leftInset: 220,
          child: child,
        ),
        child: _desktopPage(),
      ),
    );
    await tester.pump();

    final title = tester.getRect(find.text('设置 / 外观与个性化'));
    final action = tester.getRect(find.byType(TjHeaderAction));
    expect(title.bottom, lessThanOrEqualTo(action.bottom));

    host.currentState!.show(_message, level: BannerLevel.error);
    await tester.pumpAndSettle();

    final banner = _bannerRect(tester);
    expect(banner.top, greaterThanOrEqualTo(title.bottom + 8));
    expect(banner.top, greaterThanOrEqualTo(action.bottom + 8));
    // Centred in the content beside the 220 wide sidebar.
    expect(banner.center.dx, moreOrLessEquals(220 + (1280 - 220) / 2));
    expect(banner.left, greaterThanOrEqualTo(220));
  });

  testWidgets('a phone banner keeps its place across the screen', (
    tester,
  ) async {
    tester.view
      ..physicalSize = const Size(390, 844)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    _overrideSystem(desktop: true, windows: true);
    final container = _container(const Size(390, 844));
    final topInset = container.read(overlayTopOffsetProvider);
    final host = GlobalKey<BannerHostState>();
    await tester.pumpWidget(
      TestApp(
        wrapInProviderScope: true,
        homeBuilder: (child) => BannerHost(
          key: host,
          stacked: false,
          topInset: topInset,
          child: child,
        ),
        child: const ColoredBox(color: Color(0xFFFFFFFF)),
      ),
    );
    await tester.pump();

    host.currentState!.show(_message, level: BannerLevel.error);
    await tester.pumpAndSettle();

    final banner = _bannerRect(tester);
    expect(banner.top, moreOrLessEquals(59));
    expect(banner.left, moreOrLessEquals(8));
    expect(banner.width, moreOrLessEquals(390 - 16));
  });
}
