import 'package:fl_clash/common/system.dart';
import 'package:fl_clash/plugins/app.dart';
import 'package:fl_clash/providers/app.dart';
import 'package:fl_clash/providers/config.dart';
import 'package:fl_clash/ui/feedback/feedback.dart';
import 'package:fl_clash/views/theme.dart';
import 'package:fl_clash/views/theme_preview.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/services.dart';
import 'package:prism_ui/shape.dart';

import '../helpers/test_app.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late ProviderContainer container;

  setUp(() {
    container = ProviderContainer();
    system.isDesktopOverride = false;
    system.isAndroidOverride = false;
  });

  tearDown(() {
    container.dispose();
    system.isDesktopOverride = null;
    system.isAndroidOverride = null;
  });

  Future<void> pumpAt(WidgetTester tester, Size size) async {
    container.read(viewSizeProvider.notifier).value = size;
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const TestApp(child: ThemeView(business: true)),
      ),
    );
    await tester.pumpAndSettle();
  }

  for (final size in const [Size(320, 640), Size(390, 844), Size(1280, 800)]) {
    testWidgets('business theme page has no overflow at ${size.width}', (
      tester,
    ) async {
      await pumpAt(tester, size);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('text size presets scale the app text', (tester) async {
    const size = Size(390, 844);
    container.read(viewSizeProvider.notifier).value = size;
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: Consumer(
          builder: (context, ref, _) {
            final textScale = ref.watch(
              themeSettingProvider.select((state) => state.textScale),
            );
            return TestApp(
              textScale: textScale.enable ? textScale.scale : null,
              child: Builder(
                builder: (context) {
                  final factor = MediaQuery.textScalerOf(context).scale(1);
                  return Column(
                    children: [
                      Text('factor=$factor', key: const ValueKey('factor')),
                      const Expanded(child: ThemeView(business: true)),
                    ],
                  );
                },
              ),
            );
          },
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('factor=1.0'), findsOneWidget);

    await tester.ensureVisible(find.text('Large'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Large'));
    await tester.pumpAndSettle();
    expect(find.text('factor=1.1'), findsOneWidget);

    await tester.ensureVisible(find.text('Extra large'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Extra large'));
    await tester.pumpAndSettle();
    expect(find.text('factor=1.2'), findsOneWidget);

    await tester.ensureVisible(find.text('Standard'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Standard'));
    await tester.pumpAndSettle();
    expect(find.text('factor=1.0'), findsOneWidget);
  });

  testWidgets('Android launcher icon selection uses the app platform channel', (
    tester,
  ) async {
    system.isAndroidOverride = true;
    system.isDesktopOverride = false;
    addTearDown(() {
      system.isAndroidOverride = null;
      system.isDesktopOverride = null;
    });
    final channel = App().methodChannel;
    String? selected;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
          if (call.method == 'getLauncherIcon') return 'default';
          if (call.method == 'setLauncherIcon') {
            selected = call.arguments as String;
            return true;
          }
          return null;
        });
    addTearDown(
      () => TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, null),
    );

    await pumpAt(tester, const Size(390, 844));
    expect(
      find.byWidgetPredicate(
        (widget) =>
            widget is Image &&
            widget.image is AssetImage &&
            (widget.image as AssetImage).assetName.startsWith(
              'assets/images/launcher_icons/',
            ),
      ),
      findsNWidgets(6),
    );
    final launcherCard = find.byKey(const ValueKey('launcher-icon-default'));
    final iconAspectRatio = tester.widget<AspectRatio>(
      find.descendant(of: launcherCard, matching: find.byType(AspectRatio)),
    );
    final iconClip = tester.widget<ClipRSuperellipse>(
      find.descendant(
        of: launcherCard,
        matching: find.byType(ClipRSuperellipse),
      ),
    );
    final launcherImage = tester.widget<Image>(
      find.descendant(of: launcherCard, matching: find.byType(Image)),
    );
    expect(iconAspectRatio.aspectRatio, 1);
    expect(iconClip.borderRadius, AppRadius.sm);
    expect(launcherImage.fit, BoxFit.contain);
    await tester.ensureVisible(find.text('White on blue'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('White on blue'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(selected, 'blueWhite');
  });

  testWidgets('launcher icon read failures silently select the default', (
    tester,
  ) async {
    system.isAndroidOverride = true;
    system.isDesktopOverride = false;
    addTearDown(() {
      system.isAndroidOverride = null;
      system.isDesktopOverride = null;
    });
    final channel = App().methodChannel;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
          if (call.method == 'getLauncherIcon') {
            throw PlatformException(
              code: 'missing_plugin',
              message: 'raw launcher exception',
            );
          }
          return null;
        });
    addTearDown(
      () => TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, null),
    );

    await pumpAt(tester, const Size(390, 844));
    await tester.pump();

    expect(
      find.text(
        'Couldn’t read the current app icon. You can still choose one below.',
      ),
      findsNothing,
    );
    expect(find.text('raw launcher exception'), findsNothing);
    expect(find.text('App icon'), findsOneWidget);
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('launcher-icon-default')),
        matching: find.byType(DrawnCheck),
      ),
      findsOneWidget,
    );
  });

  testWidgets('launcher icon change failures use a localized banner', (
    tester,
  ) async {
    system.isAndroidOverride = true;
    system.isDesktopOverride = false;
    addTearDown(() {
      system.isAndroidOverride = null;
      system.isDesktopOverride = null;
    });
    final channel = App().methodChannel;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
          if (call.method == 'getLauncherIcon') return 'default';
          if (call.method == 'setLauncherIcon') {
            throw PlatformException(
              code: 'set_failed',
              message: 'raw launcher switch exception',
            );
          }
          return null;
        });
    addTearDown(
      () => TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, null),
    );

    await pumpAt(tester, const Size(390, 844));
    await tester.ensureVisible(find.text('White on blue'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('White on blue'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(
      find.text('Couldn’t change the app icon. Please try again.'),
      findsOneWidget,
    );
    expect(find.text('raw launcher switch exception'), findsNothing);
  });

  testWidgets('desktop preview uses a window with a sidebar', (tester) async {
    system.isDesktopOverride = true;
    system.isAndroidOverride = false;
    addTearDown(() {
      system.isDesktopOverride = null;
      system.isAndroidOverride = null;
    });

    await pumpAt(tester, const Size(1280, 800));
    await tester.ensureVisible(find.text('Starfield'));
    await tester.pumpAndSettle();

    expect(find.byType(MiniScreen), findsNothing);
    expect(find.byType(ThemeLivePreview), findsOneWidget);
    expect(find.text('Proxies'), findsOneWidget);
    expect(
      find.byKey(const ValueKey('desktop-preview-connect')),
      findsOneWidget,
    );
    for (var index = 0; index < 3; index++) {
      expect(
        find.byKey(ValueKey('desktop-preview-quick-line-$index')),
        findsOneWidget,
      );
    }
  });

  testWidgets('backgrounds use a thumbnail grid without a language list', (
    tester,
  ) async {
    system.isDesktopOverride = false;
    system.isAndroidOverride = false;
    addTearDown(() {
      system.isDesktopOverride = null;
      system.isAndroidOverride = null;
    });

    await pumpAt(tester, const Size(390, 844));

    expect(find.byType(GridView), findsOneWidget);
    expect(find.text('Solid color'), findsOneWidget);
    expect(find.text('Language'), findsNothing);
  });

  testWidgets('desktop background choices use compact wide thumbnails', (
    tester,
  ) async {
    system.isDesktopOverride = true;
    system.isAndroidOverride = false;
    addTearDown(() {
      system.isDesktopOverride = null;
      system.isAndroidOverride = null;
    });

    await pumpAt(tester, const Size(1280, 800));

    final starfield = find.byKey(
      const ValueKey('background-thumbnail-starfield'),
    );
    final thumbnailSize = tester.getSize(starfield);
    expect(thumbnailSize.width, inInclusiveRange(112, 128));
    expect(thumbnailSize.height, inInclusiveRange(64, 92));
    expect(thumbnailSize.width / thumbnailSize.height, greaterThan(1.3));
  });
}
