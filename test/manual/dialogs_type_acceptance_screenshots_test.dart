import 'dart:async';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:drift/native.dart';
import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/common/mitm_module.dart';
import 'package:fl_clash/database/database.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/manager/theme_manager.dart';
import 'package:fl_clash/models/models.dart';
import 'package:fl_clash/providers/mitm.dart';
import 'package:fl_clash/providers/providers.dart';
import 'package:fl_clash/state.dart';
import 'package:fl_clash/views/config/mitm_modules.dart';
import 'package:fl_clash/widgets/widgets.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/test_app.dart';
import 'fidelity_shell.dart';

// flutter test --dart-define=RUN_DIALOGS_TYPE_ACCEPTANCE_SCREENSHOTS=true \
//   test/manual/dialogs_type_acceptance_screenshots_test.dart
const _acceptanceDirectory = 'build/_tmp/accept';
const _screenKey = ValueKey('dialogs-type-acceptance-capture');
const _runAcceptanceScreenshots = bool.fromEnvironment(
  'RUN_DIALOGS_TYPE_ACCEPTANCE_SCREENSHOTS',
);
var _chineseFontLoaded = false;

const _module = r'''
#!name=去广告
#!desc=移除常见应用开屏与信息流广告。
#!select=过滤强度,"标准","严格","宽松"
#!arguments-desc=过滤强度：严格会同时拦截统计请求。
[MITM]
hostname = %APPEND% *.example.com
[URL Rewrite]
^https://example\.com/a _ reject
''';

final _remote = MitmModule(
  id: 1,
  name: '去广告',
  description: '移除常见应用开屏与信息流广告。',
  url: 'https://example.com/ads.sgmodule',
  lastUpdateTime: DateTime(2026, 12, 10),
  order: 0,
);

enum _Platform { phone, windows, macos }

enum _Subject { message, banner, page }

void main() {
  for (final platform in _Platform.values) {
    for (final subject in _Subject.values) {
      testWidgets(
        'dialogs type ${platform.name} ${subject.name}',
        (tester) => _render(tester, platform, subject),
        skip: !_runAcceptanceScreenshots,
        timeout: const Timeout(Duration(seconds: 300)),
      );
    }
  }
}

Future<void> _render(
  WidgetTester tester,
  _Platform platform,
  _Subject subject,
) async {
  await _loadChineseFont(tester);
  await tester.runAsync(
    () => Directory(_acceptanceDirectory).create(recursive: true),
  );
  final testDatabase = Database(NativeDatabase.memory());
  database = testDatabase;
  addTearDown(testDatabase.close);
  await tester.runAsync(
    () => database.mitmModulesDao.putAll([_remote.toCompanion()]),
  );

  final phone = platform == _Platform.phone;
  final size = phone ? const Size(390, 844) : const Size(1280, 800);
  final dark = platform == _Platform.macos;
  final content = parseMitmModule(_module, resources: const {});
  final container = ProviderContainer(
    overrides: [
      tianjiApiEnabledProvider.overrideWithValue(false),
      mitmModuleDetailsProvider(_remote.id).overrideWith(
        (ref) async =>
            (content: content, issues: const <MitmList, Map<String, String>>{}),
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

  final page = MitmModuleView(id: _remote.id);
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
  expect(find.text('过滤强度'), findsOneWidget);

  switch (subject) {
    case _Subject.message:
      unawaited(
        dialogs.showMessage(
          title: '删除模块',
          message: const TextSpan(text: '删除后，模块的脚本与参数会一并移除，此操作无法撤销。'),
          confirmText: '删除',
          destructive: true,
        ),
      );
    case _Subject.banner:
      dialogs.showBanner('模块更新失败：网络连接超时，请稍后重试。', level: BannerLevel.error);
    case _Subject.page:
      break;
  }
  for (var i = 0; i < 6; i++) {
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
  final filename = 'dialogs-${platform.name}-${subject.name}.png';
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
