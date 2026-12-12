import 'dart:async';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/manager/theme_manager.dart';
import 'package:fl_clash/providers/providers.dart';
import 'package:fl_clash/state.dart';
import 'package:fl_clash/views/theme.dart';
import 'package:fl_clash/widgets/widgets.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../helpers/app_paths.dart';
import '../helpers/test_app.dart';
import 'fidelity_shell.dart';

// Paints shadows as a device does: flutter_test otherwise strokes an
// elevation as a solid outline twice its height wide.
// flutter test --dart-define=RUN_POLISH_ACCEPTANCE_SCREENSHOTS=true \
//   test/manual/polish_acceptance_screenshots_test.dart
const _acceptanceDirectory = 'build/_tmp/accept';
const _screenKey = ValueKey('polish-acceptance-capture');
const _run = bool.fromEnvironment('RUN_POLISH_ACCEPTANCE_SCREENSHOTS');
const _previewTag = 'v0.9.104-preview.2026121101';
var _chineseFontLoaded = false;

enum _Platform { phone, windows, macos }

enum _Subject { message, messageLong, input, update, bannerError, bannerInfo }

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory temp;
  setUp(() async {
    temp = Directory.systemTemp.createTempSync('polish-accept');
    await useAppPaths(temp);
  });
  setUpAll(() {
    globalState.packageInfo = PackageInfo(
      appName: 'FlClash',
      packageName: 'com.follow.clash',
      version: '0.9.103',
      buildNumber: '1',
    );
  });
  for (final platform in _Platform.values) {
    for (final subject in _Subject.values) {
      testWidgets(
        'polish ${platform.name} ${subject.name}',
        (tester) => _render(tester, platform, subject, shadows: true),
        skip: !_run,
        timeout: const Timeout(Duration(seconds: 300)),
      );
    }
  }
  testWidgets(
    'polish phone bannerError as flutter_test paints shadows',
    (tester) =>
        _render(tester, _Platform.phone, _Subject.bannerError, shadows: false),
    skip: !_run,
    timeout: const Timeout(Duration(seconds: 300)),
  );
}

Future<void> _render(
  WidgetTester tester,
  _Platform platform,
  _Subject subject, {
  required bool shadows,
}) async {
  debugDisableShadows = !shadows;
  try {
    await _capture(tester, platform, subject, shadows: shadows);
  } finally {
    debugDisableShadows = true;
  }
}

Future<void> _capture(
  WidgetTester tester,
  _Platform platform,
  _Subject subject, {
  required bool shadows,
}) async {
  await _loadChineseFont(tester);
  await tester.runAsync(
    () => Directory(_acceptanceDirectory).create(recursive: true),
  );
  final phone = platform == _Platform.phone;
  final size = phone ? const Size(390, 844) : const Size(1280, 800);
  final dark = platform == _Platform.macos;
  final container = ProviderContainer(
    overrides: [
      tianjiApiEnabledProvider.overrideWithValue(false),
      if (subject == _Subject.update)
        updateDownloadStateProvider.overrideWithValue(
          const UpdateReady(_previewTag, '/tmp/update.apk'),
        ),
    ],
  );
  addTearDown(container.dispose);
  globalState.container = container;
  container.read(viewSizeProvider.notifier).value = size;
  system.isDesktopOverride = !phone;
  system.isAndroidOverride = phone;
  system.isWindowsOverride = platform == _Platform.windows;
  system.isMacOSOverride = platform == _Platform.macos;
  addTearDown(() {
    system.isDesktopOverride = null;
    system.isAndroidOverride = null;
    system.isWindowsOverride = null;
    system.isMacOSOverride = null;
  });
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  tester.view
    ..physicalSize = size
    ..devicePixelRatio = 1;

  const Widget page = ThemeView(business: true);
  await tester.pumpWidget(
    RepaintBoundary(
      key: _screenKey,
      child: UncontrolledProviderScope(
        container: container,
        child: Consumer(
          builder: (context, ref, _) => TestApp(
            locale: const Locale('zh', 'CN'),
            includeNavigatorKey: true,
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
            child: phone
                ? fidelityPhoneShell(child: page)
                : fidelityDesktopShell(
                    child: page,
                    macOS: platform == _Platform.macos,
                  ),
          ),
        ),
      ),
    ),
  );
  for (var i = 0; i < 6; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 20)),
    );
    await tester.pump(const Duration(milliseconds: 100));
  }

  switch (subject) {
    case _Subject.message:
      unawaited(
        dialogs.showMessage(
          title: '删除主题',
          message: const TextSpan(text: '删除后，这套主题的颜色与背景会一并移除，此操作无法撤销。'),
          confirmText: '删除',
          destructive: true,
        ),
      );
    case _Subject.messageLong:
      unawaited(
        dialogs.showMessage(
          title: '清除数据',
          message: const TextSpan(
            text:
                '将删除以下内容：\n· 所有订阅与线路配置\n· 自定义规则与主题\n· 本地日志\n\n随后关闭应用，重新打开即可从头开始。',
          ),
          confirmText: '清除',
          destructive: true,
        ),
      );
    case _Subject.input:
      unawaited(dialogs.showUrlInput(title: '订阅链接'));
    case _Subject.bannerError:
      dialogs.showBanner('更新失败：网络连接超时', level: BannerLevel.error);
    case _Subject.bannerInfo:
      dialogs.showBanner('已复制到剪贴板', level: BannerLevel.info);
    case _Subject.update:
      unawaited(dialogs.showUpdateReleaseModal(tag: _previewTag));
  }
  for (var i = 0; i < 8; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }

  final boundary = tester.renderObject<RenderRepaintBoundary>(
    find.byKey(_screenKey),
  );
  final image = await boundary.toImage(pixelRatio: 1);
  final png = await tester.runAsync(
    () => image.toByteData(format: ui.ImageByteFormat.png),
  );
  image.dispose();
  final filename = shadows
      ? 'polish-${platform.name}-${subject.name}.png'
      : 'polish-${platform.name}-${subject.name}-test-shadows.png';
  if (png == null) throw StateError('Could not encode $filename');
  await tester.runAsync(
    () => File(
      '$_acceptanceDirectory/$filename',
    ).writeAsBytes(png.buffer.asUint8List(), flush: true),
  );
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pump(const Duration(seconds: 10));
}

Future<void> _loadChineseFont(WidgetTester tester) async {
  if (_chineseFontLoaded) return;
  const fontPath = 'test/manual/assets/NotoSansCJKSC-Acceptance.ttf';
  final font = await tester.runAsync(() => File(fontPath).readAsBytes());
  if (font == null) {
    throw StateError('The manual screenshot font fixture is missing');
  }
  final loader = FontLoader('Noto Sans CJK SC')
    ..addFont(Future<ByteData>.value(ByteData.sublistView(font)));
  await tester.runAsync(loader.load);
  _chineseFontLoaded = true;
}
