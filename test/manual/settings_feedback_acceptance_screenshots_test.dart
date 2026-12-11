import 'dart:io';
import 'dart:ui' as ui;

import 'package:fl_clash/common/theme_background.dart';
import 'package:fl_clash/core/health/feedback.dart';
import 'package:fl_clash/core/health/log_uploader.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/manager/theme_manager.dart';
import 'package:fl_clash/models/models.dart';
import 'package:fl_clash/providers/providers.dart';
import 'package:fl_clash/state.dart';
import 'package:fl_clash/widgets/business_navigation.dart';
import 'package:fl_clash/ui/icons/icons.dart';
import 'package:fl_clash/views/account/account_view.dart';
import 'package:fl_clash/views/dashboard/business_theme.dart';
import 'package:fl_clash/views/feedback.dart';
import 'package:fl_clash/views/tools.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:prism_ui/prism_ui.dart';

import '../helpers/app_paths.dart';
import '../helpers/test_app.dart';
import '../helpers/test_profiles.dart';
import '../helpers/traffic_stats_store.dart';

const _acceptanceDirectory = 'build/_tmp/accept';
const _screenKey = ValueKey('settings-feedback-acceptance-capture');
const _runAcceptanceScreenshots = bool.fromEnvironment(
  'RUN_SETTINGS_FEEDBACK_ACCEPTANCE_SCREENSHOTS',
);
const _subscriptionUrl = 'https://sub1.tianjiyun.org/s/test_subscription_001';
const _feedbackText = '线路页测速按钮点了没反应，切换到「家宽」分组后才恢复。';
const _gigabyte = 1024 * 1024 * 1024;
const _supportLinks = RemoteSupportLinks(
  telegram: 'https://t.me/tianjiyun_support',
  email: 'support@tianjiyun.org',
  renewUrl: 'https://tianjiyun.org/renew',
);
var _chineseFontLoaded = false;
final _originalThemeBackgroundPath = themeBackgroundPath;
final _originalSavedThemeBackgroundPath = savedThemeBackgroundPath;

Profile _profile() =>
    Profile.normal(label: 'AI 住宅原生 IP · 年付', url: _subscriptionUrl).copyWith(
      subscriptionInfo: SubscriptionInfo(
        upload: 20 * _gigabyte,
        download: 26 * _gigabyte,
        total: 200 * _gigabyte,
        expire:
            DateTime.now()
                .add(const Duration(days: 386, hours: 12))
                .millisecondsSinceEpoch ~/
            1000,
      ),
    );

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    themeBackgroundPath = () async => '$_acceptanceDirectory/current.jpg';
    savedThemeBackgroundPath = (id) async => '$_acceptanceDirectory/$id.jpg';
    refreshThemeBackground();
  });

  tearDown(() {
    themeBackgroundPath = _originalThemeBackgroundPath;
    savedThemeBackgroundPath = _originalSavedThemeBackgroundPath;
    refreshThemeBackground();
  });

  setUpAll(() async {
    await useAppPaths(Directory('$_acceptanceDirectory/app'));
    globalState.appEnv = 'dev';
    globalState.packageInfo = PackageInfo(
      appName: 'TianjiCloud',
      packageName: 'org.tianjiyun.app',
      version: '0.9.104',
      buildNumber: '1',
    );
  });

  _addCase(
    'settings dark phone home',
    size: const Size(390, 844),
    dark: true,
    filename: 'settings-dark-phone.png',
    build: (tester) async {
      final container = _container(
        theme: const ThemeProps(
          primaryColor: 0xFF38A7FF,
          colorStyle: ColorStyle.vivid,
          background: 'starfield',
          liquidGlass: LiquidGlassMode.ultra,
          sidebarBlur: true,
        ),
        appSettings: const AppSettingProps(updateChannel: UpdateChannel.beta),
      );
      final host = _RouteHost(
        builder: (_) => const BusinessSettingsMobileView(developerMode: false),
      );
      await _pump(tester, container: container, child: host, dark: true);
    },
  );

  _addCase(
    'settings about phone',
    size: const Size(390, 844),
    dark: false,
    filename: 'settings-about-phone.png',
    build: (tester) async {
      globalState.appEnv = 'preview';
      globalState.previewBuild = 2026121102;
      addTearDown(() {
        globalState.appEnv = 'dev';
        globalState.previewBuild = 0;
      });
      final profile = _profile();
      final container = _container(profile: profile);
      container
          .read(appSettingProvider.notifier)
          .update((state) => state.copyWith(updateChannel: UpdateChannel.beta));
      final host = _RouteHost(
        builder: (_) => const BusinessSettingsCategoryView(
          category: BusinessSettingsCategory.update,
          developerMode: false,
        ),
      );
      await _pump(tester, container: container, child: host, dark: false);
    },
  );

  _addCase(
    'settings windows network',
    size: const Size(1280, 800),
    dark: false,
    filename: 'settings-win.png',
    build: (tester) async {
      final container = _container();
      container
          .read(macOSSettingsSelectionProvider.notifier)
          .select(BusinessSettingsCategory.network.name);
      container
          .read(appSettingProvider.notifier)
          .update((state) => state.copyWith(backgroundResidentialCheck: true));
      const child = BusinessTheme(
        child: _SettingsDesktopShell(
          child: BusinessSettingsDesktopView(developerMode: false),
        ),
      );
      await _pump(tester, container: container, child: child, dark: false);
    },
  );

  _addCase(
    'settings macos network',
    size: const Size(1280, 800),
    dark: true,
    filename: 'settings-mac.png',
    build: (tester) async {
      final container = _container();
      container
          .read(macOSSettingsSelectionProvider.notifier)
          .select(BusinessSettingsCategory.network.name);
      container
          .read(appSettingProvider.notifier)
          .update((state) => state.copyWith(backgroundResidentialCheck: true));
      const child = BusinessTheme(
        child: _SettingsDesktopShell(
          child: BusinessSettingsDesktopView(developerMode: false),
        ),
      );
      await _pump(tester, container: container, child: child, dark: true);
    },
  );

  _addCase(
    'feedback light phone',
    size: const Size(390, 844),
    dark: false,
    filename: 'feedback-light-phone.png',
    build: (tester) async {
      final container = _container();
      await _pump(
        tester,
        container: container,
        child: _RouteHost(builder: (_) => const FeedbackForm()),
        dark: false,
      );
      tester.widget<TextField>(find.byType(TextField)).controller!.text =
          _feedbackText;
      await tester.pump(const Duration(milliseconds: 300));
    },
  );

  _addCase(
    'feedback error phone',
    size: const Size(390, 844),
    dark: true,
    filename: 'feedback-err-phone.png',
    build: (tester) async {
      final container = _container();
      await _pump(
        tester,
        container: container,
        child: _RouteHost(builder: (_) => const FeedbackForm()),
        dark: true,
      );
      await tester.tap(find.text('提交'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 1800));
    },
  );

  _addCase(
    'feedback done phone',
    size: const Size(390, 844),
    dark: true,
    filename: 'feedback-done-phone.png',
    build: (tester) async {
      final container = _container();
      await _pump(
        tester,
        container: container,
        child: _RouteHost(
          builder: (_) => FeedbackForm(
            submit: (_, _, _) async => const FeedbackResult.success(
              ticketId: 42,
              ticketUrl: 'https://support.example/42',
            ),
            uploadLogs: (_) async => const LogUploadResult.success('TJ-CODE'),
          ),
        ),
        dark: true,
      );
      await tester.enterText(find.byType(TextField), _feedbackText);
      FocusManager.instance.primaryFocus?.unfocus();
      await tester.tap(find.text('提交'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 700));
      await tester.pump(const Duration(milliseconds: 1300));
      await tester.pump(const Duration(milliseconds: 400));
    },
  );

  _addCase(
    'feedback windows form',
    size: const Size(1280, 800),
    dark: false,
    filename: 'feedback-win.png',
    build: (tester) async {
      final now = DateTime.now();
      final profile = _profile().copyWith(
        lastUpdateDate: now.subtract(const Duration(minutes: 10)),
        subscriptionInfo: SubscriptionInfo(
          upload: 20 * _gigabyte,
          download: (26.7 * _gigabyte).round(),
          total: 200 * _gigabyte,
          expire:
              DateTime.now()
                  .add(const Duration(days: 386, hours: 12))
                  .millisecondsSinceEpoch ~/
              1000,
        ),
      );
      final container = _container(profile: profile);
      await _pump(
        tester,
        container: container,
        child: _ModalHost(
          builder: (_) => const FeedbackForm(),
          base: const _AccountShell(),
        ),
        dark: false,
      );
      await tester.enterText(find.byType(TextField), _feedbackText);
      FocusManager.instance.primaryFocus?.unfocus();
      for (var i = 0; i < 6; i++) {
        await tester.pump(const Duration(milliseconds: 200));
      }
    },
  );
}

void _addCase(
  String description, {
  required Size size,
  required bool dark,
  required String filename,
  required Future<void> Function(WidgetTester tester) build,
}) {
  testWidgets(
    description,
    (tester) async {
      await _loadChineseFont(tester);
      await tester.runAsync(
        () => Directory(_acceptanceDirectory).create(recursive: true),
      );
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = size;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await build(tester);
      await _capture(tester, filename);
    },
    skip: !_runAcceptanceScreenshots,
    timeout: const Timeout(Duration(seconds: 300)),
  );
}

ProviderContainer _container({
  Profile? profile,
  ThemeProps? theme,
  AppSettingProps? appSettings,
}) {
  final container = ProviderContainer(
    overrides: [
      idleTrafficStatsOverride(),
      tianjiApiEnabledProvider.overrideWithValue(false),
      remoteSupportLinksProvider.overrideWithValue(_supportLinks),
      desktopTakeoverProvider.overrideWithValue(DesktopTakeover.tun),
      if (theme != null)
        themeSettingProvider.overrideWithBuild((_, _) => theme),
      if (appSettings != null)
        appSettingProvider.overrideWithBuild((_, _) => appSettings),
      if (profile != null) ...[
        profilesProvider.overrideWith(() => TestProfiles([profile])),
        currentProfileIdProvider.overrideWithBuild((_, _) => profile.id),
        subscriptionUpdateIntervalProvider(
          profile.id,
        ).overrideWith((ref) async => 6),
      ],
    ],
  );
  addTearDown(container.dispose);
  container.listen(appSettingProvider, (_, _) {});
  container.listen(themeSettingProvider, (_, _) {});
  globalState.container = container;
  return container;
}

Future<void> _pump(
  WidgetTester tester, {
  required ProviderContainer container,
  required Widget child,
  required bool dark,
}) async {
  container.read(viewSizeProvider.notifier).value = tester.view.physicalSize;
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
            child: child,
          ),
        ),
      ),
    ),
  );
  await tester.pump(const Duration(milliseconds: 700));
  await tester.pump(const Duration(milliseconds: 100));
}

Future<void> _capture(WidgetTester tester, String filename) async {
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
}

class _RouteHost extends StatelessWidget {
  const _RouteHost({required this.builder});

  final WidgetBuilder builder;

  @override
  Widget build(BuildContext context) {
    return Navigator(
      onGenerateInitialRoutes: (navigator, initialRoute) => [
        PageRouteBuilder<void>(
          pageBuilder: (_, _, _) => const ColoredBox(color: Color(0xFFF2F2F7)),
        ),
        PageRouteBuilder<void>(
          pageBuilder: (context, _, _) => builder(context),
        ),
      ],
    );
  }
}

class _ModalHost extends StatefulWidget {
  const _ModalHost({
    required this.builder,
    this.base = const ColoredBox(color: Color(0xFFF2F4F7)),
  });

  final WidgetBuilder builder;
  final Widget base;

  @override
  State<_ModalHost> createState() => _ModalHostState();
}

class _ModalHostState extends State<_ModalHost> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      showFormSheet<void>(context: context, builder: widget.builder);
    });
  }

  @override
  Widget build(BuildContext context) => widget.base;
}

/// The account page the feedback panel opens over, with the real sidebar.
class _AccountShell extends StatelessWidget {
  const _AccountShell();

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
  Widget build(BuildContext context) {
    return ColoredBox(
      color: SurfaceLevel.page.colorOf(context.colorScheme),
      child: const Row(
        children: [
          BusinessNavigationSidebar(
            items: _items,
            currentIndex: 2,
            expanded: true,
            onSelected: _ignoreIndex,
            windowControls: Size.zero,
          ),
          Expanded(child: AccountView()),
        ],
      ),
    );
  }

  static Widget _emptyBuilder(BuildContext context) => const SizedBox.shrink();

  static void _ignoreIndex(int index) {}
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

class _SettingsDesktopShell extends StatelessWidget {
  const _SettingsDesktopShell({required this.child});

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
  Widget build(BuildContext context) {
    return Row(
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
  }

  static Widget _emptyBuilder(BuildContext context) => const SizedBox.shrink();

  static void _ignoreIndex(int index) {}
}
