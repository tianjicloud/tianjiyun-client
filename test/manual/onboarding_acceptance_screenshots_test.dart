import 'dart:io';
import 'dart:ui' as ui;

import 'package:fl_clash/common/system.dart';
import 'package:fl_clash/l10n/l10n.dart';
import 'package:fl_clash/manager/theme_manager.dart';
import 'package:fl_clash/providers/providers.dart';
import 'package:fl_clash/views/onboarding/onboarding.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:prism_ui/theme_data.dart' show ThemeMode;

import '../helpers/test_app.dart';

const _acceptanceDirectory = 'build/_tmp/accept';
const _screenKey = ValueKey('onboarding-acceptance-capture');
const _runAcceptanceScreenshots = bool.fromEnvironment(
  'RUN_ONBOARDING_ACCEPTANCE_SCREENSHOTS',
);
var _chineseFontLoaded = false;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  _addCase(
    'phone welcome',
    size: const Size(390, 844),
    platform: _Platform.android,
    dark: false,
    filename: 'onboarding-phone.png',
  );
  _addCase(
    'phone bind error',
    size: const Size(390, 844),
    platform: _Platform.android,
    dark: true,
    filename: 'onboarding-bind.png',
    showBindError: true,
  );
  _addCase(
    'macOS wide welcome',
    size: const Size(1280, 800),
    platform: _Platform.macos,
    dark: true,
    filename: 'onboarding-mac.png',
  );
  _addCase(
    'Windows wide welcome',
    size: const Size(1280, 800),
    platform: _Platform.windows,
    dark: false,
    filename: 'onboarding-win.png',
  );
}

enum _Platform { android, macos, windows }

void _addCase(
  String description, {
  required Size size,
  required _Platform platform,
  required bool dark,
  required String filename,
  bool showBindError = false,
}) {
  testWidgets(
    description,
    (tester) async {
      await _renderCase(
        tester,
        size: size,
        platform: platform,
        dark: dark,
        filename: filename,
        showBindError: showBindError,
      );
    },
    skip: !_runAcceptanceScreenshots,
    timeout: const Timeout(Duration(seconds: 300)),
  );
}

Future<void> _renderCase(
  WidgetTester tester, {
  required Size size,
  required _Platform platform,
  required bool dark,
  required String filename,
  required bool showBindError,
}) async {
  await _loadChineseFont(tester);
  await tester.runAsync(
    () => Directory(_acceptanceDirectory).create(recursive: true),
  );
  final mobile = platform == _Platform.android;
  system.isDesktopOverride = !mobile;
  system.isAndroidOverride = mobile;
  system.isWindowsOverride = platform == _Platform.windows;
  system.isMacOSOverride = platform == _Platform.macos;
  system.isLinuxOverride = false;
  addTearDown(() {
    system.isDesktopOverride = null;
    system.isAndroidOverride = null;
    system.isWindowsOverride = null;
    system.isMacOSOverride = null;
    system.isLinuxOverride = null;
  });

  final container = ProviderContainer();
  container.read(viewSizeProvider.notifier).value = size;
  addTearDown(container.dispose);

  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  tester.view
    ..physicalSize = size
    ..devicePixelRatio = 1;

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
            child: const OnboardingView(),
          ),
        ),
      ),
    ),
  );
  await _precacheBrandMark(tester);
  await tester.pump(const Duration(milliseconds: 300));
  await tester.pump();

  final l10n = await AppLocalizations.load(const Locale('zh', 'CN'));
  expect(find.text(l10n.onboardingTitle), findsOneWidget);

  if (showBindError) {
    await tester.tap(find.text(l10n.enterBindCode));
    await tester.pump(const Duration(milliseconds: 400));
    await tester.enterText(find.byType(EditableText), 'ABCD-EFGU');
    await tester.pump(const Duration(milliseconds: 100));
    await tester.tap(find.text(l10n.bind));
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text(l10n.bindCodeInvalidError), findsOneWidget);
  }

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
      '$_acceptanceDirectory/$filename',
    ).writeAsBytes(png.buffer.asUint8List(), flush: true),
  );
  await tester.pumpWidget(const SizedBox.shrink());
}

Future<void> _precacheBrandMark(WidgetTester tester) async {
  final context = tester.element(find.byType(OnboardingView));
  await tester.runAsync(() async {
    for (final cacheSize in [46, 125]) {
      await precacheImage(
        ResizeImage(
          const AssetImage('assets/images/icon.png'),
          width: cacheSize,
          height: cacheSize,
        ),
        context,
      );
    }
  });
}

Future<void> _loadChineseFont(WidgetTester tester) async {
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
  _chineseFontLoaded = true;
}
