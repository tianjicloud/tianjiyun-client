import 'dart:io';
import 'dart:ui' as ui;

import 'package:fl_clash/common/residential.dart';
import 'package:fl_clash/common/system.dart';
import 'package:fl_clash/common/theme_background.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/manager/theme_manager.dart';
import 'package:fl_clash/models/models.dart';
import 'package:fl_clash/plugins/app.dart';
import 'package:fl_clash/providers/providers.dart';
import 'package:fl_clash/ui/tj/tj.dart';
import 'package:fl_clash/views/theme.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:prism_ui/theme_data.dart' show ThemeMode;

import '../helpers/test_app.dart';

const _acceptanceDirectory =
    '/home/nianyi778/wsl2/github/tianjiyun-flclash/build/_preview/accept';
const _screenKey = ValueKey('appearance-acceptance-capture');
const _runAcceptanceScreenshots = bool.fromEnvironment(
  'RUN_APPEARANCE_ACCEPTANCE_SCREENSHOTS',
);
const _probeUrl = 'https://appearance.invalid/ping';
const _acceptanceGroups = [
  Group(
    name: '线路',
    type: GroupType.Selector,
    all: [Proxy(name: '东京家宽 · 04', type: 'anytls')],
  ),
];
const _inactivePolicy = ResidentialPolicy(
  profileId: 1,
  fingerprint: 'appearance-acceptance',
  configuredExit: null,
  selectedExit: null,
  active: false,
  rootAvailable: true,
  choices: [],
  catalogReady: true,
);
const _inactiveScene = ScenePolicy(
  available: false,
  current: null,
  suspended: false,
);
var _chineseFontLoaded = false;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  _addScreenshotCase(
    'phone light home',
    size: const Size(390, 844),
    desktop: false,
    dark: false,
    diy: false,
    filename: 'appearance-phone-light.png',
  );
  _addScreenshotCase(
    'phone custom panel',
    size: const Size(390, 844),
    desktop: false,
    dark: false,
    diy: true,
    filename: 'appearance-phone-custom.png',
  );
  _addScreenshotCase(
    'desktop light home',
    size: const Size(1280, 860),
    desktop: true,
    dark: false,
    diy: false,
    filename: 'appearance-desktop-light.png',
  );
  _addScreenshotCase(
    'desktop dark custom panel',
    size: const Size(1280, 860),
    desktop: true,
    dark: true,
    diy: true,
    filename: 'appearance-desktop-dark-custom.png',
  );
}

void _addScreenshotCase(
  String description, {
  required Size size,
  required bool desktop,
  required bool dark,
  required bool diy,
  required String filename,
}) {
  testWidgets(description, (tester) async {
    await _renderCase(
      tester,
      size: size,
      desktop: desktop,
      dark: dark,
      diy: diy,
      filename: filename,
    );
  }, skip: !_runAcceptanceScreenshots);
}

Future<void> _renderCase(
  WidgetTester tester, {
  required Size size,
  required bool desktop,
  required bool dark,
  required bool diy,
  required String filename,
}) async {
  await _loadChineseFont(tester);
  final originalBackgroundPath = themeBackgroundPath;
  final originalSavedBackgroundPath = savedThemeBackgroundPath;
  themeBackgroundPath = () async => '$_acceptanceDirectory/current.jpg';
  savedThemeBackgroundPath = (id) async => '$_acceptanceDirectory/$id.jpg';
  refreshThemeBackground();
  addTearDown(() {
    themeBackgroundPath = originalBackgroundPath;
    savedThemeBackgroundPath = originalSavedBackgroundPath;
    refreshThemeBackground();
  });
  await tester.runAsync(
    () => Directory(_acceptanceDirectory).create(recursive: true),
  );
  final container = ProviderContainer(
    overrides: [
      groupsProvider.overrideWithBuild((_, _) => _acceptanceGroups),
      currentGroupsStateProvider.overrideWithValue(
        const GroupsState(value: _acceptanceGroups),
      ),
      selectedProxyNameProvider('线路').overrideWithValue('东京家宽 · 04'),
      delayDataSourceProvider.overrideWithBuild(
        (_, _) => {
          _probeUrl: {'东京家宽 · 04': 37},
        },
      ),
      realTestUrlProvider().overrideWithValue(_probeUrl),
      coreStatusProvider.overrideWithValue(CoreStatus.connected),
      residentialPolicyProvider.overrideWithValue(_inactivePolicy),
      scenePolicyProvider.overrideWithValue(_inactiveScene),
      tianjiApiEnabledProvider.overrideWithValue(false),
    ],
  );
  container
      .read(trafficsProvider.notifier)
      .addTraffic(const Traffic(down: 2516582));
  container.read(viewSizeProvider.notifier).value = size;
  system.isDesktopOverride = desktop;
  system.isAndroidOverride = !desktop;
  addTearDown(() {
    system.isDesktopOverride = null;
    system.isAndroidOverride = null;
  });

  final channel = App().methodChannel;
  TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
      .setMockMethodCallHandler(channel, (call) async {
        if (call.method == 'getLauncherIcon') return 'default';
        return null;
      });
  addTearDown(
    () => TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null),
  );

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
            child: const ThemeView(business: true),
          ),
        ),
      ),
    ),
  );
  await tester.pump(const Duration(milliseconds: 500));
  await tester.pump();
  await _precacheAppearanceImages(tester);

  expect(find.text('东京家宽 · 04'), findsWidgets);
  if (desktop) {
    expect(find.text('文字大小'), findsOneWidget);
    expect(find.text('2.4 MB/s'), findsOneWidget);
    if (!diy) {
      for (final name in ['默认', '星轨', '极光', '极简', '暖金']) {
        expect(
          find.text(name),
          name == '默认' ? findsNWidgets(2) : findsOneWidget,
        );
      }
    }
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('appearance-text-section')),
        matching: find.text('东京家宽 · 04'),
      ),
      findsNothing,
    );
  } else {
    expect(find.text('已连接 · 37 ms'), findsWidgets);
  }

  if (diy) {
    final customTile = find.text('配色与背景');
    await tester.ensureVisible(customTile);
    await tester.tap(customTile);
    await tester.pumpAndSettle(const Duration(milliseconds: 100));
    expect(find.byType(TjSheet), findsOneWidget);
    expect(find.text('把当前搭配存为我的主题'), findsOneWidget);
    expect(
      tester.getTopLeft(find.text('强调色')).dx,
      closeTo(tester.getTopLeft(find.text('背景')).dx, 0.01),
    );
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
  container.dispose();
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

Future<void> _precacheAppearanceImages(WidgetTester tester) async {
  final context = tester.element(find.byType(ThemeView));
  await tester.runAsync(() async {
    for (final name in [
      'starfield',
      'mist',
      'aurora',
      'gold',
      'halo',
      'dusk',
    ]) {
      await precacheImage(
        ResizeImage(
          AssetImage('assets/images/backgrounds/$name.jpg'),
          height: 64,
        ),
        context,
      );
    }
  });
  await tester.pump();
}
