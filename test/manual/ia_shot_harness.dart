import 'dart:io';
import 'dart:ui' as ui;

import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/models/models.dart';
import 'package:fl_clash/manager/theme_manager.dart';
import 'package:fl_clash/providers/providers.dart';
import 'package:fl_clash/ui/icons/icons.dart';
import 'package:fl_clash/widgets/business_navigation.dart';
import 'package:fl_clash/widgets/widgets.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../helpers/test_app.dart';
import '../helpers/test_profiles.dart';

/// Shared by the `ia_*_acceptance_screenshots_test.dart` files: renders one
/// page on the real shell and writes `build/_tmp/impl/<filename>`.
const iaScreenshotDirectory = 'build/_tmp/impl';
const _screenKey = ValueKey('ia-acceptance-capture');
var _chineseFontLoaded = false;

Future<void> renderIaPage(
  WidgetTester tester, {
  required String filename,
  required Size size,
  required bool desktop,
  required bool dark,
  required Widget Function(BuildContext context) page,
  String directory = iaScreenshotDirectory,
  List<Override> overrides = const [],
  bool defaultProfiles = true,
  double bottomInset = 0,
  void Function(ProviderContainer container)? seed,
  void Function()? verify,
  Future<void> Function(WidgetTester tester)? afterPump,
}) async {
  await loadIaFont(tester);
  await tester.runAsync(() => Directory(directory).create(recursive: true));
  final container = ProviderContainer(
    overrides: [
      tianjiApiEnabledProvider.overrideWithValue(false),
      if (defaultProfiles) profilesProvider.overrideWith(TestProfiles.new),
      ...overrides,
    ],
  );
  seed?.call(container);
  container.read(viewSizeProvider.notifier).value = size;
  system.isDesktopOverride = desktop;
  system.isAndroidOverride = !desktop;
  addTearDown(() {
    system.isDesktopOverride = null;
    system.isAndroidOverride = null;
    container.dispose();
  });

  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  addTearDown(tester.view.resetPadding);
  tester.view
    ..physicalSize = size
    ..devicePixelRatio = 1
    ..padding = FakeViewPadding(bottom: bottomInset);

  final pageKey = GlobalKey<NavigatorState>();
  await tester.pumpWidget(
    RepaintBoundary(
      key: _screenKey,
      child: UncontrolledProviderScope(
        container: container,
        child: Consumer(
          builder: (context, ref, _) => TestApp(
            locale: const Locale('zh', 'CN'),
            theme: watchAppTheme(
              ref,
              Brightness.light,
            ).copyWith(fontFamily: 'Noto Sans CJK SC'),
            darkTheme: watchAppTheme(
              ref,
              Brightness.dark,
            ).copyWith(fontFamily: 'Noto Sans CJK SC'),
            themeMode: dark ? ThemeMode.dark : ThemeMode.light,
            debugShowCheckedModeBanner: false,
            homeBuilder: (child) => Navigator(
              key: pageKey,
              onGenerateRoute: (_) => PageRouteBuilder(
                transitionDuration: Duration.zero,
                pageBuilder: (_, _, _) => const SizedBox.shrink(),
              ),
            ),
            child: const SizedBox.shrink(),
          ),
        ),
      ),
    ),
  );
  await tester.pump();
  pageKey.currentState!.push(
    PageRouteBuilder(
      transitionDuration: Duration.zero,
      pageBuilder: (context, _, _) =>
          desktop ? IaDesktopShell(child: page(context)) : page(context),
    ),
  );
  await tester.pump();
  // Give async providers a beat without settling repeating animations.
  for (var i = 0; i < 8; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
  if (afterPump != null) await afterPump(tester);
  verify?.call();

  final boundary = tester.renderObject<RenderRepaintBoundary>(
    find.byKey(_screenKey),
  );
  final image = await boundary.toImage(pixelRatio: 1);
  final png = await tester.runAsync(
    () => image.toByteData(format: ui.ImageByteFormat.png),
  );
  image.dispose();
  if (png == null) throw StateError('Could not encode $filename');
  await tester.runAsync(
    () => File(
      '$directory/$filename',
    ).writeAsBytes(png.buffer.asUint8List(), flush: true),
  );
  await tester.pumpWidget(const SizedBox.shrink());
}

Future<void> loadIaFont(WidgetTester tester) async {
  if (_chineseFontLoaded) return;
  if (!Platform.isLinux) {
    throw UnsupportedError('The manual screenshot test expects Linux Noto CJK');
  }
  const fontPath = 'test/manual/assets/NotoSansCJKSC-Acceptance.ttf';
  final fontExists = await tester.runAsync(() => File(fontPath).exists());
  if (fontExists != true) {
    throw StateError('The manual screenshot font fixture is missing');
  }
  final font = await tester.runAsync(() async {
    return File(fontPath).readAsBytes();
  });
  if (font == null) throw StateError('Could not load Noto Sans CJK SC');
  final loader = FontLoader('Noto Sans CJK SC')
    ..addFont(Future<ByteData>.value(ByteData.sublistView(font)));
  await tester.runAsync(loader.load);
  // The log and activity rows ask for JetBrains Mono; give that family the
  // mono face first and the CJK subset after it so Chinese still fills in.
  final monoBytes = await tester.runAsync(
    () => File('assets/fonts/JetBrainsMono-Regular.ttf').readAsBytes(),
  );
  final monoLoader = FontLoader('JetBrainsMono');
  if (monoBytes != null) {
    monoLoader.addFont(Future<ByteData>.value(ByteData.sublistView(monoBytes)));
  }
  await tester.runAsync(monoLoader.load);
  _chineseFontLoaded = true;
}

class IaDesktopShell extends StatelessWidget {
  const IaDesktopShell({super.key, required this.child});

  final Widget child;

  static const _items = [
    NavigationItem(
      glyph: AppGlyphs.dashboard,
      label: PageLabel.dashboard,
      builder: _emptyBuilder,
    ),
    NavigationItem(
      glyph: AppGlyphs.proxies,
      label: PageLabel.proxies,
      builder: _emptyBuilder,
    ),
    NavigationItem(
      glyph: AppGlyphs.account,
      label: PageLabel.account,
      builder: _emptyBuilder,
    ),
    NavigationItem(
      glyph: AppGlyphs.settings,
      label: PageLabel.tools,
      builder: _emptyBuilder,
    ),
  ];

  @override
  Widget build(BuildContext context) => Row(
    children: [
      const BusinessNavigationSidebar(
        items: _items,
        currentIndex: 3,
        expanded: true,
        onSelected: _ignoreIndex,
        windowControls: Size.zero,
      ),
      Expanded(child: child),
    ],
  );

  static Widget _emptyBuilder(BuildContext context) => const SizedBox.shrink();

  static void _ignoreIndex(int index) {}
}
