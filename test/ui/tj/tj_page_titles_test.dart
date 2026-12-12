import 'package:fl_clash/ui/scaffold/scaffold.dart';
import 'package:fl_clash/ui/tj/tj.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:prism_ui/prism_ui.dart';

import '../../helpers/test_app.dart';

/// Pushes [page] over an empty route, as a settings row pushes its page, in
/// the tianji page style on a phone (390) or a desktop window (1280).
Future<void> _pushPage(
  WidgetTester tester,
  Widget page, {
  required bool mobile,
}) async {
  final size = mobile ? const Size(390, 844) : const Size(1280, 800);
  tester.view
    ..physicalSize = size
    ..devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  final navigator = GlobalKey<NavigatorState>();
  Widget scoped(Widget child) => ViewScope(
    size: size,
    isMobile: mobile,
    child: BusinessPageStyle(enabled: true, child: child),
  );
  await tester.pumpWidget(
    TestApp(
      includeNavigatorKey: false,
      homeBuilder: (_) => Navigator(
        key: navigator,
        onGenerateRoute: (_) => PageRouteBuilder(
          transitionDuration: Duration.zero,
          pageBuilder: (_, _, _) => const SizedBox.shrink(),
        ),
      ),
      child: const SizedBox.shrink(),
    ),
  );
  navigator.currentState!.push(
    PageRouteBuilder(
      transitionDuration: Duration.zero,
      pageBuilder: (_, _, _) => scoped(page),
    ),
  );
  await tester.pumpAndSettle();
}

TextStyle _styleOf(WidgetTester tester, Finder text) {
  final paragraph = tester.renderObject<RenderParagraph>(text);
  return (paragraph.text as TextSpan).style!;
}

void _expectStyle(TextStyle style, double size, FontWeight weight) {
  expect(style.fontSize, size);
  expect(style.fontWeight, weight);
}

void main() {
  group('a pushed Scaffold page', () {
    testWidgets('on a phone has the 36 card back button and a 17/600 title', (
      tester,
    ) async {
      await _pushPage(
        tester,
        const Scaffold(title: 'TUN', body: SizedBox.expand()),
        mobile: true,
      );
      _expectStyle(_styleOf(tester, find.text('TUN')), 17, FontWeight.w600);
      final back = find.byType(TjSubpageBackButton);
      expect(back, findsOneWidget);
      expect(tester.getSize(back), const Size(36, 36));
      expect(find.byType(TjBackButton), findsNothing);
    });

    testWidgets('on a desktop has a 22/700 title', (tester) async {
      await _pushPage(
        tester,
        const Scaffold(title: 'TUN', body: SizedBox.expand()),
        mobile: false,
      );
      _expectStyle(_styleOf(tester, find.text('TUN')), 22, FontWeight.w700);
      expect(find.byType(TjBackButton), findsNothing);
      expect(find.byType(TjDesktopBackChevron), findsOneWidget);
    });

    testWidgets('on a desktop reads "crumb / title" when given a crumb', (
      tester,
    ) async {
      await _pushPage(
        tester,
        const BaseScaffold(
          title: 'TUN',
          desktopCrumb: 'Settings',
          body: SizedBox.expand(),
        ),
        mobile: false,
      );
      _expectStyle(
        _styleOf(tester, find.text('Settings / TUN')),
        22,
        FontWeight.w700,
      );
    });

    testWidgets('on a phone ignores the desktop crumb', (tester) async {
      await _pushPage(
        tester,
        const BaseScaffold(
          title: 'TUN',
          desktopCrumb: 'Settings',
          body: SizedBox.expand(),
        ),
        mobile: true,
      );
      expect(find.text('TUN'), findsOneWidget);
      expect(find.text('Settings / TUN'), findsNothing);
    });
  });

  group('the T3 pages on a desktop without a crumb', () {
    testWidgets('TjDetailPage draws a 22/700 "Settings / title" bar', (
      tester,
    ) async {
      await _pushPage(
        tester,
        const TjDetailPage(title: 'Developer', children: [SizedBox()]),
        mobile: false,
      );
      _expectStyle(
        _styleOf(tester, find.text('Settings / Developer')),
        22,
        FontWeight.w700,
      );
    });

    testWidgets('TjListPage draws a 22/700 "Settings / title" bar', (
      tester,
    ) async {
      await _pushPage(
        tester,
        const TjListPage(title: 'Scripts', body: SizedBox.expand()),
        mobile: false,
      );
      _expectStyle(
        _styleOf(tester, find.text('Settings / Scripts')),
        22,
        FontWeight.w700,
      );
    });
  });

  group('TjDesktopSubpageBar', () {
    testWidgets('reads "crumb / title" at 22/700 with no letter spacing', (
      tester,
    ) async {
      await _pushPage(
        tester,
        const Column(
          children: [
            TjDesktopSubpageBar(title: 'Diagnostics', crumb: 'Account'),
          ],
        ),
        mobile: false,
      );
      final style = _styleOf(tester, find.text('Account / Diagnostics'));
      _expectStyle(style, 22, FontWeight.w700);
      expect(style.letterSpacing ?? 0, 0);
      expect(find.byType(TjDesktopBackChevron), findsOneWidget);
    });
  });
}
