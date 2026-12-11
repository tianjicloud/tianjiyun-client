import 'dart:async';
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
import 'package:fl_clash/ui/icons/icons.dart';
import 'package:fl_clash/views/theme.dart';
import 'package:fl_clash/widgets/business_navigation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:prism_ui/prism_ui.dart' show ColorStyle;
import 'package:prism_ui/theme_data.dart' show ThemeMode;

import '../helpers/test_app.dart';

const _acceptanceDirectory = 'build/_tmp/accept';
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
    'Main',
    size: const Size(390, 1260),
    platform: _Platform.android,
    dark: false,
    diy: false,
    theme: _midnightTheme,
    filename: 'appearance-Main.png',
  );
  _addScreenshotCase(
    'Diy',
    size: const Size(390, 844),
    platform: _Platform.android,
    dark: false,
    diy: true,
    theme: const ThemeProps(
      primaryColor: 0xFF0A55F5,
      background: 'starfield',
      themeMode: ThemeMode.system,
    ),
    filename: 'appearance-Diy.png',
  );
  _addScreenshotCase(
    'DiyPressed',
    size: const Size(390, 844),
    platform: _Platform.android,
    dark: false,
    diy: true,
    theme: const ThemeProps(
      primaryColor: 0xFF0A55F5,
      background: 'starfield',
      themeMode: ThemeMode.system,
    ),
    filename: 'appearance-DiyPressed.png',
    pressLabel: '极光',
  );
  _addScreenshotCase(
    'Win',
    size: const Size(1280, 860),
    platform: _Platform.windows,
    dark: false,
    diy: false,
    theme: const ThemeProps(
      primaryColor: 0xFF0A55F5,
      themeMode: ThemeMode.system,
      savedThemes: [
        SavedThemeProps(
          id: 'commute',
          name: '通勤',
          primaryColor: 0xFFE5583F,
          background: 'dusk',
        ),
      ],
    ),
    filename: 'appearance-Win.png',
  );
  _addScreenshotCase(
    'Mac',
    size: const Size(1280, 860),
    platform: _Platform.macos,
    dark: true,
    diy: true,
    theme: const ThemeProps(
      primaryColor: 0xFF2F7BFF,
      background: 'starfield',
      themeMode: ThemeMode.dark,
      pureBlack: true,
      sidebarBlur: true,
      liquidGlass: LiquidGlassMode.ultra,
    ),
    filename: 'appearance-Mac.png',
  );
}

enum _Platform { android, windows, macos }

const _midnightTheme = ThemeProps(
  primaryColor: 0xFF38A7FF,
  colorStyle: ColorStyle.vivid,
  background: 'starfield',
  themeMode: ThemeMode.system,
  liquidGlass: LiquidGlassMode.ultra,
  sidebarBlur: true,
  savedThemes: [
    SavedThemeProps(
      id: 'commute',
      name: '通勤',
      primaryColor: 0xFFE5583F,
      background: 'dusk',
    ),
  ],
);

void _addScreenshotCase(
  String description, {
  required Size size,
  required _Platform platform,
  required bool dark,
  required bool diy,
  required ThemeProps theme,
  required String filename,
  String? pressLabel,
}) {
  testWidgets(description, (tester) async {
    await _renderCase(
      tester,
      size: size,
      platform: platform,
      dark: dark,
      diy: diy,
      theme: theme,
      filename: filename,
      pressLabel: pressLabel,
    );
  }, skip: !_runAcceptanceScreenshots);
}

Future<void> _renderCase(
  WidgetTester tester, {
  required Size size,
  required _Platform platform,
  required bool dark,
  required bool diy,
  required ThemeProps theme,
  required String filename,
  String? pressLabel,
}) async {
  final desktop = platform != _Platform.android;
  // The test binding draws shadows hard; the design's are soft.
  debugDisableShadows = false;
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
      themeSettingProvider.overrideWithBuild((_, _) => theme),
      currentProfileProvider.overrideWithValue(_profile()),
    ],
  );
  container.listen(themeSettingProvider, (_, _) {});
  container
      .read(trafficsProvider.notifier)
      .addTraffic(const Traffic(down: 2516582));
  container.read(viewSizeProvider.notifier).value = size;
  system.isDesktopOverride = desktop;
  system.isAndroidOverride = !desktop;
  system.isWindowsOverride = platform == _Platform.windows;
  system.isMacOSOverride = platform == _Platform.macos;
  addTearDown(() {
    system.isDesktopOverride = null;
    system.isAndroidOverride = null;
    system.isWindowsOverride = null;
    system.isMacOSOverride = null;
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
            child: _PushedPage(
              builder: (_) => desktop
                  ? const _DesktopShell(child: ThemeView(business: true))
                  : const ThemeView(business: true),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pump(const Duration(milliseconds: 500));
  await tester.pump();
  await _precacheAppearanceImages(tester);
  await tester.pump(const Duration(seconds: 1));

  expect(find.text('东京家宽 · 04'), findsWidgets);

  if (diy) {
    final customTile = find.text('配色与背景');
    if (!desktop) {
      // Bring the tile into view along the row only; the page stays put.
      await tester.drag(
        find.descendant(
          of: find.byKey(const ValueKey('appearance-theme-section')),
          matching: find.byType(SingleChildScrollView),
        ),
        const Offset(-600, 0),
      );
      await tester.pump();
    }
    await tester.tap(customTile);
    await tester.pumpAndSettle(const Duration(milliseconds: 100));
    expect(find.text('存为我的主题'), findsOneWidget);
    expect(
      tester.getTopLeft(find.text('强调色')).dx,
      closeTo(tester.getTopLeft(find.text('背景')).dx, 0.01),
    );
  }
  TestGesture? holding;
  if (pressLabel != null) {
    // Hold a finger on the card, just above its label, to show the press.
    final label = find.text(pressLabel).last;
    await tester.ensureVisible(label);
    holding = await tester.startGesture(
      tester.getCenter(label) - const Offset(0, 40),
    );
    await tester.pump(const Duration(milliseconds: 400));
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
  await holding?.up();
  debugDisableShadows = true;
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

Profile _profile() => Profile(
  id: 1,
  type: ProfileType.url,
  label: '天机云 · AI 住宅原生 IP',
  url: 'https://appearance.invalid/sub',
  autoUpdateDuration: Duration.zero,
  subscriptionInfo: SubscriptionInfo(
    upload: 0,
    download: 10 * 1024 * 1024 * 1024,
    total: 200 * 1024 * 1024 * 1024,
    expire:
        DateTime.now()
            .add(const Duration(days: 186, hours: 1))
            .millisecondsSinceEpoch ~/
        1000,
  ),
);

class _DesktopShell extends StatelessWidget {
  const _DesktopShell({required this.child});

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

  static Widget _emptyBuilder(BuildContext context) => const SizedBox.shrink();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        BusinessNavigationSidebar(
          items: _items,
          currentIndex: 3,
          expanded: true,
          onSelected: (_) {},
          windowControls: system.isMacOS ? Size.zero : const Size(138, 36),
        ),
        Expanded(child: child),
      ],
    );
  }
}

/// Opens the page above an empty root so that it shows its back arrow, as it
/// does when reached from the tools page.
class _PushedPage extends StatefulWidget {
  const _PushedPage({required this.builder});

  final WidgetBuilder builder;

  @override
  State<_PushedPage> createState() => _PushedPageState();
}

class _PushedPageState extends State<_PushedPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      unawaited(
        Navigator.of(context).push(
          PageRouteBuilder<void>(
            pageBuilder: (context, _, _) => widget.builder(context),
            transitionDuration: Duration.zero,
          ),
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) => const SizedBox.shrink();
}
