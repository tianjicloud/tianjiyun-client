import 'dart:io';
import 'dart:ui' as ui;

import 'package:fl_clash/common/app_update.dart';
import 'package:fl_clash/common/preferences.dart';
import 'package:fl_clash/common/system.dart';
import 'package:fl_clash/common/theme_background.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/manager/theme_manager.dart';
import 'package:fl_clash/models/models.dart';
import 'package:fl_clash/providers/providers.dart';
import 'package:fl_clash/state.dart';
import 'package:fl_clash/ui/icons/icons.dart';
import 'package:fl_clash/views/about.dart';
import 'package:fl_clash/views/dashboard/business_theme.dart';
import 'package:fl_clash/views/system_service.dart';
import 'package:fl_clash/views/tools.dart';
import 'package:fl_clash/widgets/business_navigation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:prism_ui/prism_ui.dart';

import '../helpers/app_paths.dart';
import '../helpers/preferences.dart';
import '../helpers/test_app.dart';
import '../helpers/test_profiles.dart';
import '../helpers/traffic_stats_store.dart';

const _acceptanceDirectory = 'build/_tmp/accept';
const _screenKey = ValueKey('settings-details-acceptance-capture');
const _runAcceptanceScreenshots = bool.fromEnvironment(
  'RUN_SETTINGS_DETAILS_ACCEPTANCE_SCREENSHOTS',
);
const _subscriptionUrl = 'https://sub1.tianjiyun.org/s/test_subscription_001';
var _chineseFontLoaded = false;

const _gigabyte = 1024 * 1024 * 1024;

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

  setUpAll(() async {
    await useAppPaths(Directory('$_acceptanceDirectory/app'));
    await mockPreferences();
    globalState.appEnv = 'dev';
    globalState.packageInfo = PackageInfo(
      appName: 'TianjiCloud',
      packageName: 'org.tianjiyun.app',
      version: '0.9.104',
      buildNumber: '1',
    );
    await preferences.setLastBackupAt(DateTime(2025, 12, 10, 9, 12));
    themeBackgroundPath = () async => '$_acceptanceDirectory/current.jpg';
    savedThemeBackgroundPath = (id) async => '$_acceptanceDirectory/$id.jpg';
    refreshThemeBackground();
  });

  setUp(() {
    globalState.appEnv = 'dev';
    globalState.previewBuild = 0;
  });

  _addCase(
    'settings SettingsDark phone',
    size: const Size(390, 844),
    dark: true,
    filename: 'settings-dark-phone.png',
    build: (tester) async {
      final container = _container(profile: _profile(), android: true);
      await _pump(
        tester,
        container: container,
        dark: true,
        child: _RouteHost(
          builder: (_) => const BusinessTheme(
            child: BusinessSettingsMobileView(developerMode: false),
          ),
        ),
      );
    },
  );

  _addCase(
    'settings SettingsAbout phone',
    size: const Size(390, 844),
    dark: false,
    filename: 'settings-about-phone.png',
    build: (tester) async {
      globalState.appEnv = 'preview';
      globalState.previewBuild = 2026121102;
      final profile = _profile();
      final container = _container(
        profile: profile,
        android: true,
        subscriptionHours: 6,
      );
      container
          .read(appSettingProvider.notifier)
          .update((state) => state.copyWith(updateChannel: UpdateChannel.beta));
      await _pump(
        tester,
        container: container,
        dark: false,
        child: _RouteHost(
          builder: (_) => const BusinessTheme(
            child: BusinessSettingsCategoryView(
              category: BusinessSettingsCategory.update,
              developerMode: false,
            ),
          ),
        ),
      );
    },
  );

  _addCase(
    'settings SettingsWin',
    size: const Size(1280, 1100),
    dark: false,
    filename: 'settings-win.png',
    build: (tester) async {
      final container = _container(profile: _profile());
      container
          .read(macOSSettingsSelectionProvider.notifier)
          .select(BusinessSettingsCategory.network.name);
      await _pump(
        tester,
        container: container,
        dark: false,
        child: const BusinessTheme(
          child: BusinessSettingsDesktopView(developerMode: false),
        ),
      );
    },
  );

  _addCase(
    'settings SetGeneral phone',
    size: const Size(390, 844),
    dark: true,
    filename: 'settings-set-general-phone.png',
    build: (tester) async {
      final profile = _profile();
      final container = _container(profile: profile, android: true);
      await _pump(
        tester,
        container: container,
        dark: true,
        child: _RouteHost(
          builder: (_) => const BusinessTheme(
            child: BusinessSettingsCategoryView(
              category: BusinessSettingsCategory.general,
              developerMode: false,
            ),
          ),
        ),
      );
    },
  );

  _addCase(
    'settings SetNetwork phone',
    size: const Size(390, 844),
    dark: false,
    filename: 'settings-set-network-phone.png',
    build: (tester) async {
      final profile = _profile();
      final container = _container(
        profile: profile,
        android: true,
        tianjiLineActive: true,
      );
      container
          .read(appSettingProvider.notifier)
          .update((state) => state.copyWith(backgroundResidentialCheck: true));
      await _pump(
        tester,
        container: container,
        dark: false,
        child: _RouteHost(
          builder: (_) => const BusinessTheme(
            child: BusinessSettingsCategoryView(
              category: BusinessSettingsCategory.network,
              developerMode: false,
            ),
          ),
        ),
      );
    },
  );

  _addCase(
    'settings SetAdvanced phone',
    size: const Size(390, 1500),
    dark: true,
    filename: 'settings-set-advanced-phone.png',
    build: (tester) async {
      system.hasHelperServiceOverride = false;
      addTearDown(() => system.hasHelperServiceOverride = null);
      final container = _container(profile: _profile(), android: true);
      _advancedState(container, findProcess: false, desktop: false);
      await _pump(
        tester,
        container: container,
        dark: true,
        child: _RouteHost(
          builder: (_) => const BusinessTheme(
            child: BusinessSettingsCategoryView(
              category: BusinessSettingsCategory.advanced,
              developerMode: false,
            ),
          ),
        ),
      );
    },
  );

  _addCase(
    'settings SetGeneralWin',
    size: const Size(1280, 1100),
    dark: false,
    filename: 'settings-set-general-win.png',
    build: (tester) async {
      final container = _container(profile: _profile());
      container
          .read(appSettingProvider.notifier)
          .update(
            (state) => state.copyWith(
              autoLaunch: true,
              silentLaunch: false,
              autoRun: true,
              minimizeOnExit: true,
            ),
          );
      container
          .read(macOSSettingsSelectionProvider.notifier)
          .select(BusinessSettingsCategory.general.name);
      await _pump(
        tester,
        container: container,
        dark: false,
        child: const BusinessTheme(
          child: BusinessSettingsDesktopView(developerMode: false),
        ),
      );
    },
  );

  _addCase(
    'settings SetAboutMac',
    size: const Size(1280, 800),
    dark: true,
    filename: 'settings-set-about-mac.png',
    build: (tester) async {
      globalState.appEnv = 'preview';
      globalState.previewBuild = 2026121104;
      final profile = _profile();
      final container = _container(profile: profile, subscriptionHours: 6);
      container
          .read(appSettingProvider.notifier)
          .update((state) => state.copyWith(updateChannel: UpdateChannel.beta));
      container
          .read(macOSSettingsSelectionProvider.notifier)
          .select(BusinessSettingsCategory.update.name);
      await _pump(
        tester,
        container: container,
        dark: true,
        child: const BusinessTheme(
          child: BusinessSettingsDesktopView(developerMode: false),
        ),
      );
    },
  );

  _addCase(
    'settings SetAdvancedWin',
    size: const Size(1280, 1100),
    dark: false,
    filename: 'settings-set-advanced-win.png',
    build: (tester) async {
      system.hasHelperServiceOverride = true;
      addTearDown(() => system.hasHelperServiceOverride = null);
      final container = _container(profile: _profile());
      _advancedState(container, findProcess: true, desktop: true);
      container
          .read(macOSSettingsSelectionProvider.notifier)
          .select(BusinessSettingsCategory.advanced.name);
      await _pump(
        tester,
        container: container,
        dark: false,
        child: const BusinessTheme(
          child: BusinessSettingsDesktopView(developerMode: false),
        ),
      );
    },
  );

  _addCase(
    'settings AboutPhone',
    size: const Size(390, 844),
    dark: true,
    filename: 'about-phone.png',
    build: (tester) async {
      final container = _container();
      container.read(updateCheckResultProvider.notifier).record(true);
      await _pump(
        tester,
        container: container,
        dark: true,
        child: _RouteHost(
          builder: (_) =>
              const AboutView(business: true, showCheckUpdate: false),
        ),
      );
    },
  );

  _addCase(
    'settings AboutMac',
    size: const Size(1280, 800),
    dark: true,
    filename: 'settings-about-mac.png',
    build: (tester) async {
      globalState.appEnv = 'preview';
      globalState.previewBuild = 2026121104;
      final container = _container();
      container.read(updateCheckResultProvider.notifier).record(false);
      container.read(updateDownloadStateProvider.notifier).value =
          const UpdateReady('v0.9.105', '');
      await _pump(
        tester,
        container: container,
        dark: true,
        child: const AboutView(business: true, showCheckUpdate: false),
      );
    },
  );
}

void _advancedState(
  ProviderContainer container, {
  required bool findProcess,
  required bool desktop,
}) {
  container
      .read(appSettingProvider.notifier)
      .update(
        (state) => state.copyWith(
          delayTestTimeout: 5000,
          checkCertificate: true,
          closeConnections: true,
          onlyStatisticsProxy: true,
        ),
      );
  container
      .read(vpnSettingProvider.notifier)
      .update(
        (state) => state.copyWith(
          enable: true,
          dnsHijacking: true,
          allowBypass: false,
          systemProxy: false,
        ),
      );
  container
      .read(patchClashConfigProvider.notifier)
      .update(
        (state) => state.copyWith(
          mixedPort: 7890,
          geoAutoUpdate: true,
          geoUpdateInterval: 24,
          findProcessMode: findProcess
              ? FindProcessMode.always
              : FindProcessMode.off,
        ),
      );
  container
      .read(macOSSettingsSelectionProvider.notifier)
      .select(BusinessSettingsCategory.advanced.name);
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
  bool android = false,
  bool tianjiLineActive = false,
  int? subscriptionHours,
}) {
  final container = ProviderContainer(
    overrides: [
      idleTrafficStatsOverride(),
      healthServiceProvider.overrideWithBuild(
        (_, _) => const HealthServiceState(enabled: true, loaded: true),
      ),
      tianjiApiEnabledProvider.overrideWithValue(false),
      systemServiceReadinessNameProvider.overrideWithValue(() async => 'ready'),
      desktopTakeoverProvider.overrideWithValue(DesktopTakeover.tun),
      if (profile != null) ...[
        profilesProvider.overrideWith(() => TestProfiles([profile])),
        currentProfileIdProvider.overrideWithBuild((_, _) => profile.id),
        if (subscriptionHours != null)
          subscriptionUpdateIntervalProvider(
            profile.id,
          ).overrideWith((ref) async => subscriptionHours),
        if (tianjiLineActive)
          tianjiIpNodesActiveSinceProvider(
            profile.id,
          ).overrideWith((ref) async => DateTime.now()),
      ],
    ],
  );
  addTearDown(container.dispose);
  container.listen(appSettingProvider, (_, _) {});
  container.listen(themeSettingProvider, (_, _) {});
  container.listen(vpnSettingProvider, (_, _) {});
  container.listen(networkSettingProvider, (_, _) {});
  container.listen(patchClashConfigProvider, (_, _) {});
  container.listen(macOSSettingsSelectionProvider, (_, _) {});
  system.isDesktopOverride = !android;
  system.isAndroidOverride = android;
  addTearDown(() {
    system.isDesktopOverride = null;
    system.isAndroidOverride = null;
  });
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
            child: tester.view.physicalSize.width >= 1000
                ? _SettingsDesktopShell(child: child)
                : child,
          ),
        ),
      ),
    ),
  );
  await tester.pump(const Duration(milliseconds: 700));
  await tester.pump(const Duration(milliseconds: 100));
  final about = find.byType(AboutView);
  final context = about.evaluate().isNotEmpty
      ? tester.element(about)
      : tester.element(find.byKey(_screenKey));
  await tester.runAsync(() async {
    for (final size in [96, 72, 100, 75]) {
      await precacheImage(
        ResizeImage(
          const AssetImage('assets/images/icon.png'),
          width: size,
          height: size,
        ),
        context,
      );
    }
  });
  await tester.pump();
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
