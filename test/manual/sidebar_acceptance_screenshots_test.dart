import 'dart:io';
import 'dart:ui' as ui;

import 'package:fl_clash/common/residential.dart';
import 'package:fl_clash/common/system.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/manager/theme_manager.dart';
import 'package:fl_clash/models/models.dart';
import 'package:fl_clash/providers/providers.dart';
import 'package:fl_clash/views/account/account_view.dart';
import 'package:fl_clash/views/dashboard/business.dart';
import 'package:fl_clash/views/proxies/proxies.dart';
import 'package:fl_clash/views/theme_presets.dart';
import 'package:fl_clash/views/tools.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:prism_ui/prism_ui.dart';

import '../helpers/app_paths.dart';
import '../helpers/test_app.dart';
import 'fidelity_fonts.dart';
import 'fidelity_shell.dart';

const _acceptanceDirectory = 'build/_tmp/accept';
const _screenKey = ValueKey('sidebar-acceptance-capture');
const _run = bool.fromEnvironment('RUN_SIDEBAR_ACCEPTANCE_SCREENSHOTS');
const _probeUrl = 'https://sidebar.invalid/ping';
const _groupName = '线路';
const _proxyName = 'JP · 东京家宽 · 04 · 0.50x';
const _groups = [
  Group(
    name: _groupName,
    type: GroupType.Selector,
    testUrl: _probeUrl,
    all: [
      Proxy(name: _proxyName, type: 'anytls'),
      Proxy(name: 'HK · 香港家宽 · 1.50x', type: 'anytls'),
      Proxy(name: 'SG · 新加坡 01 · 1.00x', type: 'anytls'),
    ],
  ),
];

Profile _profile() =>
    Profile.normal(
      label: 'Tianji',
      url: 'https://sub1.tianjiyun.org/s/sidebar1',
    ).copyWith(
      subscriptionInfo: SubscriptionInfo(
        upload: 20 * 1024 * 1024 * 1024,
        download: 26 * 1024 * 1024 * 1024,
        total: 200 * 1024 * 1024 * 1024,
        expire: DateTime(2028, 1, 2).millisecondsSinceEpoch ~/ 1000,
      ),
      currentGroupName: _groupName,
      selectedMap: const {_groupName: _proxyName},
    );

enum _Platform { windowsLight, macosDark, warmGold }

enum _Destination { dashboard, proxies, account, settings }

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() async {
    final temp = Directory.systemTemp.createTempSync('sidebar-accept');
    await useAppPaths(temp);
    addTearDown(() => temp.deleteSync(recursive: true));
  });

  for (final platform in _Platform.values) {
    for (final destination in _Destination.values) {
      testWidgets(
        'sidebar ${platform.name} ${destination.name}',
        (tester) => _capture(tester, platform, destination),
        skip: !_run,
        timeout: const Timeout(Duration(seconds: 300)),
      );
    }
  }
  for (final destination in _Destination.values.where(
    (destination) => destination != _Destination.settings,
  )) {
    testWidgets(
      'sidebar phone dock selected ${destination.name}',
      (tester) => _capturePhone(tester, destination),
      skip: !_run,
      timeout: const Timeout(Duration(seconds: 300)),
    );
  }
}

Future<void> _capture(
  WidgetTester tester,
  _Platform platform,
  _Destination destination,
) async {
  await _prepare(tester);
  final macOS = platform == _Platform.macosDark;
  final warmGold = platform == _Platform.warmGold;
  const size = Size(1280, 800);
  final profile = _profile();
  final theme = warmGold
      ? applyThemePreset(
          defaultThemeProps,
          themePresets.firstWhere((preset) => preset.id == 'warmGold'),
          desktop: true,
        )
      : defaultThemeProps;
  final container = _container(profile, size, theme);
  addTearDown(container.dispose);
  _setPlatform(macOS: macOS, phone: false);
  try {
    _setViewport(tester, size);
    final brightness = macOS ? Brightness.dark : Brightness.light;
    final selected = switch (destination) {
      _Destination.dashboard => PageLabel.dashboard,
      _Destination.proxies => PageLabel.proxies,
      _Destination.account => PageLabel.account,
      _Destination.settings => PageLabel.tools,
    };
    final child = switch (destination) {
      _Destination.dashboard => const BusinessDashboardView(
        platform: SupportPlatform.Windows,
      ),
      _Destination.proxies => const ProxiesView(),
      _Destination.account => const AccountView(),
      _Destination.settings => const ToolsView(),
    };
    await tester.pumpWidget(
      RepaintBoundary(
        key: _screenKey,
        child: UncontrolledProviderScope(
          container: container,
          child: Consumer(
            builder: (_, ref, _) => TestApp(
              locale: const Locale('zh', 'CN'),
              theme: watchAppTheme(
                ref,
                brightness,
              ).copyWith(fontFamily: 'Noto Sans CJK SC'),
              darkTheme: watchAppTheme(
                ref,
                Brightness.dark,
              ).copyWith(fontFamily: 'Noto Sans CJK SC'),
              themeMode: macOS ? ThemeMode.dark : ThemeMode.light,
              debugShowCheckedModeBanner: false,
              child: fidelityDesktopShell(
                macOS: macOS,
                selected: selected,
                child: child,
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump();
    await _captureImage(
      tester,
      'sidebar-${_platformFileName(platform)}-${_destinationFileName(destination)}.png',
      zoomRect: const Rect.fromLTWH(0, 0, 220, 800),
    );
  } finally {
    _resetPlatform();
    debugDisableShadows = true;
  }
}

Future<void> _capturePhone(
  WidgetTester tester,
  _Destination destination,
) async {
  await _prepare(tester);
  const size = Size(390, 844);
  final profile = _profile();
  final container = _container(profile, size, defaultThemeProps);
  addTearDown(container.dispose);
  _setPlatform(macOS: false, phone: true);
  try {
    _setViewport(tester, size);
    await tester.pumpWidget(
      RepaintBoundary(
        key: _screenKey,
        child: UncontrolledProviderScope(
          container: container,
          child: Consumer(
            builder: (_, ref, _) => TestApp(
              locale: const Locale('zh', 'CN'),
              theme: watchAppTheme(
                ref,
                Brightness.light,
              ).copyWith(fontFamily: 'Noto Sans CJK SC'),
              darkTheme: watchAppTheme(
                ref,
                Brightness.dark,
              ).copyWith(fontFamily: 'Noto Sans CJK SC'),
              themeMode: ThemeMode.light,
              debugShowCheckedModeBanner: false,
              child: fidelityPhoneShell(
                selected: switch (destination) {
                  _Destination.dashboard => PageLabel.dashboard,
                  _Destination.proxies => PageLabel.proxies,
                  _Destination.account => PageLabel.account,
                  _Destination.settings => throw StateError(
                    'Settings are not part of the phone dock',
                  ),
                },
                child: const BusinessDashboardView(
                  platform: SupportPlatform.Android,
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump();
    await _captureImage(
      tester,
      'sidebar-phone-dock-${_destinationFileName(destination)}.png',
      zoomRect: const Rect.fromLTWH(0, 730, 390, 114),
    );
  } finally {
    _resetPlatform();
    debugDisableShadows = true;
  }
}

String _platformFileName(_Platform platform) => switch (platform) {
  _Platform.windowsLight => 'windows-light',
  _Platform.macosDark => 'macos-dark',
  _Platform.warmGold => 'warm-gold',
};

String _destinationFileName(_Destination destination) => switch (destination) {
  _Destination.dashboard => 'home',
  _Destination.proxies => 'lines',
  _Destination.account => 'account',
  _Destination.settings => 'settings',
};

Future<void> _prepare(WidgetTester tester) async {
  debugDisableShadows = false;
  await loadFidelityFonts(tester);
  await tester.runAsync(
    () => Directory(_acceptanceDirectory).create(recursive: true),
  );
}

ProviderContainer _container(Profile profile, Size size, ThemeProps theme) {
  final container = ProviderContainer(
    overrides: [
      currentProfileProvider.overrideWithValue(profile),
      groupsProvider.overrideWithBuild((_, _) => _groups),
      currentGroupsStateProvider.overrideWithValue(
        const GroupsState(value: _groups),
      ),
      selectedProxyNameProvider(_groupName).overrideWithValue(_proxyName),
      delayDataSourceProvider.overrideWithBuild(
        (_, _) => {
          _probeUrl: {_proxyName: 37},
        },
      ),
      realTestUrlProvider().overrideWithValue(_probeUrl),
      tianjiApiEnabledProvider.overrideWithValue(false),
      residentialPolicyProvider.overrideWithValue(
        const ResidentialPolicy(
          profileId: 1,
          fingerprint: 'sidebar',
          configuredExit: null,
          selectedExit: null,
          active: false,
          rootAvailable: true,
          choices: [],
          catalogReady: true,
        ),
      ),
      scenePolicyProvider.overrideWithValue(
        const ScenePolicy(available: false, current: null, suspended: false),
      ),
      themeSettingProvider.overrideWithBuild((_, _) => theme),
      coreStatusProvider.overrideWithValue(CoreStatus.connected),
      isStartProvider.overrideWithValue(true),
      runTimeProvider.overrideWithValue(8064000),
      suspendProvider.overrideWithValue(false),
      desktopTakeoverProvider.overrideWithValue(DesktopTakeover.tun),
      healthServiceProvider.overrideWith(_ScreenshotHealthService.new),
    ],
  );
  container.listen(themeSettingProvider, (_, _) {});
  container.read(viewSizeProvider.notifier).value = size;
  container
      .read(trafficsProvider.notifier)
      .addTraffic(const Traffic(down: 2516582, up: 319488));
  return container;
}

class _ScreenshotHealthService extends HealthService {
  @override
  HealthServiceState build() => const HealthServiceState(loaded: true);
}

void _setPlatform({required bool macOS, required bool phone}) {
  debugDefaultTargetPlatformOverride = macOS
      ? TargetPlatform.macOS
      : phone
      ? TargetPlatform.android
      : TargetPlatform.windows;
  system.isDesktopOverride = !phone;
  system.isAndroidOverride = phone;
  system.isWindowsOverride = !phone && !macOS;
  system.isMacOSOverride = macOS;
}

void _resetPlatform() {
  debugDefaultTargetPlatformOverride = null;
  system.isDesktopOverride = null;
  system.isAndroidOverride = null;
  system.isWindowsOverride = null;
  system.isMacOSOverride = null;
}

void _setViewport(WidgetTester tester, Size size) {
  tester.view
    ..physicalSize = size
    ..devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

Future<void> _captureImage(
  WidgetTester tester,
  String filename, {
  required Rect zoomRect,
}) async {
  final boundary = tester.renderObject<RenderRepaintBoundary>(
    find.byKey(_screenKey),
  );
  final image = await boundary.toImage(pixelRatio: 1);
  final png = await tester.runAsync(
    () => image.toByteData(format: ui.ImageByteFormat.png),
  );
  final zoomRecorder = ui.PictureRecorder();
  final zoomCanvas = Canvas(zoomRecorder);
  zoomCanvas.scale(3);
  zoomCanvas.drawImageRect(
    image,
    zoomRect,
    Rect.fromLTWH(0, 0, zoomRect.width, zoomRect.height),
    Paint()..filterQuality = FilterQuality.none,
  );
  final zoomImage = await zoomRecorder.endRecording().toImage(
    (zoomRect.width * 3).round(),
    (zoomRect.height * 3).round(),
  );
  final zoomPng = await tester.runAsync(
    () => zoomImage.toByteData(format: ui.ImageByteFormat.png),
  );
  image.dispose();
  zoomImage.dispose();
  if (png == null) throw StateError('Could not encode $filename');
  if (zoomPng == null) throw StateError('Could not encode zoom for $filename');
  await tester.runAsync(
    () => File(
      '$_acceptanceDirectory/$filename',
    ).writeAsBytes(png.buffer.asUint8List(), flush: true),
  );
  await tester.runAsync(
    () => File(
      '$_acceptanceDirectory/sidebar-zoom-${filename.substring('sidebar-'.length)}',
    ).writeAsBytes(zoomPng.buffer.asUint8List(), flush: true),
  );
  await tester.pumpWidget(const SizedBox.shrink());
}
