import 'dart:async';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/manager/theme_manager.dart';
import 'package:fl_clash/providers/providers.dart';
import 'package:fl_clash/state.dart';
import 'package:fl_clash/ui/tj/tj.dart';
import 'package:fl_clash/ui/ui.dart';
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

const _acceptanceDirectory = 'build/_tmp/accept';
const _screenKey = ValueKey('batch8-acceptance-capture');
const _run = bool.fromEnvironment('RUN_BATCH8_ACCEPTANCE_SCREENSHOTS');
var _chineseFontLoaded = false;

enum _Platform { phone, windows, macos }

enum _Subject { bannerError, dialog, search }

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory temp;
  setUp(() async {
    temp = Directory.systemTemp.createTempSync('batch8-accept');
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
        'batch8 ${platform.name} ${subject.name}',
        (tester) => _capture(tester, platform, subject),
        skip: !_run,
        timeout: const Timeout(Duration(seconds: 300)),
      );
    }
  }
}

Future<void> _capture(
  WidgetTester tester,
  _Platform platform,
  _Subject subject,
) async {
  debugDisableShadows = false;
  try {
    await _loadChineseFont(tester);
    await tester.runAsync(
      () => Directory(_acceptanceDirectory).create(recursive: true),
    );
    final phone = platform == _Platform.phone;
    final size = phone ? const Size(390, 844) : const Size(1280, 800);
    final dark = platform == _Platform.macos;
    final container = ProviderContainer(
      overrides: [tianjiApiEnabledProvider.overrideWithValue(false)],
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

    final topInset = container.read(overlayTopOffsetProvider);
    final bannerHost = GlobalKey<BannerHostState>();
    final page = subject == _Subject.search
        ? const _LogListPage()
        : const ThemeView(business: true);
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
              homeBuilder: (child) => BannerHost(
                key: bannerHost,
                stacked: !phone,
                topInset: topInset,
                leftInset: phone ? 0 : 220,
                child: phone
                    ? fidelityPhoneShell(child: child)
                    : fidelityDesktopShell(
                        child: child,
                        macOS: platform == _Platform.macos,
                      ),
              ),
              child: page,
            ),
          ),
        ),
      ),
    );
    for (var i = 0; i < 8; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 20)),
      );
      await tester.pump(const Duration(milliseconds: 100));
    }

    switch (subject) {
      case _Subject.bannerError:
        bannerHost.currentState!.show('更新失败：网络连接超时', level: BannerLevel.error);
      case _Subject.dialog:
        unawaited(
          dialogs.showMessage(
            title: '同步订阅',
            message: const TextSpan(text: '同步后将用云端配置替换本地订阅，是否继续？'),
            confirmText: '立即同步',
          ),
        );
      case _Subject.search:
        await tester.tap(find.byTooltip('搜索').first);
        await tester.pumpAndSettle();
    }
    for (var i = 0; i < 15; i++) {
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
    final filename = 'batch8-${platform.name}-${subject.name}.png';
    if (png == null) throw StateError('Could not encode $filename');
    await tester.runAsync(
      () => File(
        '$_acceptanceDirectory/$filename',
      ).writeAsBytes(png.buffer.asUint8List(), flush: true),
    );
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 10));
  } finally {
    debugDisableShadows = true;
  }
}

class _LogListPage extends StatelessWidget {
  const _LogListPage();

  static const _logs = [
    ('13:42:05', '已连接线路「日本东京 · 东京中转」'),
    ('13:42:07', '当前规则匹配 DOMAIN-SUFFIX,google.com'),
    ('13:42:11', '网络请求经由 socks5 代理转发'),
    ('13:42:18', '线路延迟测试完成：86 ms'),
    ('13:42:26', 'DNS 查询 example.com 返回 93.184.216.34'),
  ];

  @override
  Widget build(BuildContext context) {
    return TjListPage(
      title: '运行日志',
      searchState: AppBarSearchState(onSearch: (_) {}),
      body: Builder(
        builder: (context) => ListView(
          padding: TjListPage.listPadding(context),
          children: [
            for (final (time, message) in _logs)
              TjRow(
                title: message,
                subtitle: time,
                trailing: const SizedBox.shrink(),
              ),
          ],
        ),
      ),
    );
  }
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
