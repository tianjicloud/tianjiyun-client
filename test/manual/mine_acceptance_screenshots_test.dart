import 'dart:io';
import 'dart:ui' as ui;

import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/manager/theme_manager.dart';
import 'package:fl_clash/models/models.dart';
import 'package:fl_clash/providers/providers.dart';
import 'package:fl_clash/state.dart';
import 'package:fl_clash/views/account/account_view.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:prism_ui/prism_ui.dart';

import '../helpers/test_app.dart';
import '../helpers/test_profiles.dart';
import '../helpers/traffic_stats_store.dart';

const _acceptanceDirectory =
    '/home/nianyi778/orca/workspaces/tianjiyun-flclash/ui-mine/build/_tmp/accept';
const _screenKey = ValueKey('mine-acceptance-capture');
const _runAcceptanceScreenshots = bool.fromEnvironment(
  'RUN_MINE_ACCEPTANCE_SCREENSHOTS',
);
const _runAcceptanceTimeout = Timeout(Duration(seconds: 300));
const _subscriptionUrl = 'https://sub1.tianjiyun.org/s/acceptance_subscription';
const _gigabyte = 1024 * 1024 * 1024;
const _supportLinks = RemoteSupportLinks(
  telegram: 'https://t.me/tianjiyun_support',
  email: 'support@tianjiyun.org',
  renewUrl: 'https://tianjiyun.org/renew',
);
var _chineseFontLoaded = false;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() {
    globalState.appEnv = 'dev';
    globalState.packageInfo = PackageInfo(
      appName: 'TianjiCloud',
      packageName: 'org.tianjiyun.app',
      version: '0.9.104',
      buildNumber: '1',
    );
  });

  _addScreenshotCase(
    'phone dark',
    size: const Size(390, 844),
    mode: ViewMode.mobile,
    dark: true,
    filename: 'mine-phone-dark.png',
  );
  _addScreenshotCase(
    'phone light',
    size: const Size(390, 844),
    mode: ViewMode.mobile,
    dark: false,
    filename: 'mine-phone-light.png',
  );
  _addScreenshotCase(
    'windows light',
    size: const Size(1280, 800),
    mode: ViewMode.desktop,
    dark: false,
    filename: 'mine-win-light.png',
  );
  _addScreenshotCase(
    'macos dark',
    size: const Size(1280, 800),
    mode: ViewMode.desktop,
    dark: true,
    filename: 'mine-mac-dark.png',
  );
}

void _addScreenshotCase(
  String description, {
  required Size size,
  required ViewMode mode,
  required bool dark,
  required String filename,
}) {
  testWidgets(
    description,
    (tester) async {
      await _renderCase(
        tester,
        size: size,
        mode: mode,
        dark: dark,
        filename: filename,
      );
    },
    skip: !_runAcceptanceScreenshots,
    timeout: _runAcceptanceTimeout,
  );
}

Future<void> _renderCase(
  WidgetTester tester, {
  required Size size,
  required ViewMode mode,
  required bool dark,
  required String filename,
}) async {
  await _loadChineseFont(tester);
  await tester.runAsync(
    () => Directory(_acceptanceDirectory).create(recursive: true),
  );
  final now = DateTime.now();
  final profile =
      Profile.normal(label: 'AI 住宅原生 IP · 年付', url: _subscriptionUrl).copyWith(
        lastUpdateDate: now.subtract(const Duration(minutes: 10)),
        subscriptionInfo: SubscriptionInfo(
          upload: 20 * _gigabyte,
          download: (26.7 * _gigabyte).round(),
          total: 200 * _gigabyte,
          expire: DateTime(2028, 1, 2).millisecondsSinceEpoch ~/ 1000,
        ),
      );
  final container = ProviderContainer(
    overrides: [
      idleTrafficStatsOverride(),
      remoteSupportLinksProvider.overrideWithValue(_supportLinks),
      viewModeProvider.overrideWithValue(mode),
      profilesProvider.overrideWith(() => TestProfiles([profile])),
      currentProfileIdProvider.overrideWithBuild((_, _) => profile.id),
    ],
  );
  addTearDown(container.dispose);
  globalState.container = container;
  container.read(viewSizeProvider.notifier).value = size;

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
            child: Builder(
              builder: (context) => ColoredBox(
                color: SurfaceLevel.page.colorOf(context.colorScheme),
                child: const AccountView(),
              ),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pump(const Duration(milliseconds: 700));
  await tester.pump();

  expect(find.text('AI 住宅原生 IP · 年付'), findsOneWidget);
  expect(find.text('管理订阅'), findsOneWidget);
  expect(find.text('一键诊断'), findsOneWidget);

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
  final font = await tester.runAsync(() => File(fontPath).readAsBytes());
  if (font == null) throw StateError('Could not load Noto Sans CJK SC');
  final loader = FontLoader('Noto Sans CJK SC')
    ..addFont(Future<ByteData>.value(ByteData.sublistView(font)));
  await tester.runAsync(loader.load);
  _chineseFontLoaded = true;
}
