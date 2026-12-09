import 'package:fl_clash/common/constant.dart';
import 'package:fl_clash/common/dialog.dart';
import 'package:fl_clash/ui/ui.dart';
import 'package:fl_clash/widgets/brand_splash.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/test_app.dart';

final _light = ThemeData(
  colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF6666FB)),
);

final _dark = ThemeData(
  colorScheme: ColorScheme.fromSeed(
    seedColor: const Color(0xFF6666FB),
    brightness: Brightness.dark,
  ),
);

String _assetName(WidgetTester tester) =>
    (tester.widget<Image>(find.byType(Image)).image as AssetImage).assetName;

void main() {
  tearDown(dialogs.releaseBanners);

  testWidgets('a disabled gate shows the child and never the splash', (
    tester,
  ) async {
    await tester.pumpWidget(
      TestApp(
        theme: _light,
        child: const BrandSplashGate(enabled: false, child: Text('home')),
      ),
    );
    await tester.pump();
    expect(find.text('home'), findsOneWidget);
    expect(find.text(appSlogan), findsNothing);
    expect(find.byType(Image), findsNothing);
    expect(dialogs.bannersHeld, isFalse);
  });

  testWidgets('the gate holds banners while it plays and releases them after', (
    tester,
  ) async {
    await tester.pumpWidget(
      TestApp(
        theme: _light,
        child: const BrandSplashGate(child: Text('home')),
      ),
    );
    await tester.pump();
    expect(dialogs.bannersHeld, isTrue);
    await tester.pumpAndSettle();
    expect(dialogs.bannersHeld, isFalse);
  });

  test('held banners queue up and replay when the splash releases', () {
    dialogs.holdBanners();
    dialogs.showBanner('first');
    dialogs.showBanner('second');
    expect(dialogs.heldBannerCount, 2);
    dialogs.releaseBanners();
    expect(dialogs.bannersHeld, isFalse);
    expect(dialogs.heldBannerCount, 0);
  });

  test('afterLaunchSplash completes only once the splash releases', () async {
    dialogs.holdBanners();
    var done = false;
    final settled = dialogs.afterLaunchSplash.then((_) => done = true);
    await pumpEventQueue();
    expect(done, isFalse);
    dialogs.releaseBanners();
    await settled;
    expect(done, isTrue);
  });

  testWidgets('an enabled gate plays the splash then dissolves to the child', (
    tester,
  ) async {
    await tester.pumpWidget(
      TestApp(
        theme: _light,
        child: const BrandSplashGate(child: Text('home')),
      ),
    );
    await tester.pump();
    expect(find.text(appSlogan), findsOneWidget);
    expect(find.byType(Image), findsOneWidget);
    await tester.pumpAndSettle();
    expect(find.text(appSlogan), findsNothing);
    expect(find.byType(Image), findsNothing);
    expect(find.text('home'), findsOneWidget);
  });

  testWidgets('the gate picks the artwork for the resolved brightness', (
    tester,
  ) async {
    await tester.pumpWidget(
      TestApp(
        theme: _light,
        darkTheme: _dark,
        themeMode: ThemeMode.dark,
        child: const BrandSplashGate(child: Text('home')),
      ),
    );
    await tester.pump();
    expect(_assetName(tester), 'assets/images/splash_dark.jpg');

    await tester.pumpWidget(
      TestApp(
        theme: _light,
        darkTheme: _dark,
        themeMode: ThemeMode.light,
        child: const BrandSplashGate(child: Text('home')),
      ),
    );
    await tester.pump();
    expect(_assetName(tester), 'assets/images/splash_light.jpg');
    await tester.pumpAndSettle();
  });
}
