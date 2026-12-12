import 'dart:io';
import 'dart:ui' as ui;

import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/core/health/log_records.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/l10n/l10n.dart';
import 'package:fl_clash/manager/theme_manager.dart';
import 'package:fl_clash/models/models.dart';
import 'package:fl_clash/providers/providers.dart';
import 'package:fl_clash/state.dart';
import 'package:fl_clash/ui/tj/tj.dart';
import 'package:fl_clash/views/about.dart';
import 'package:fl_clash/views/config/advanced.dart';
import 'package:fl_clash/views/diagnostics.dart';
import 'package:fl_clash/views/hotkey.dart';
import 'package:fl_clash/views/logs.dart';
import 'package:fl_clash/views/log_records.dart';
import 'package:fl_clash/views/profiles/custom/rules.dart';
import 'package:fl_clash/views/profiles/profiles.dart';
import 'package:fl_clash/views/dashboard/business_dashboard_edit_page.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:prism_ui/prism_ui.dart' show ThemeMode;

import '../helpers/test_app.dart';
import '../helpers/app_paths.dart';
import '../helpers/preferences.dart';
import '../helpers/test_profiles.dart';
import '../helpers/traffic_stats_store.dart';
import 'fidelity_fonts.dart';
import 'fidelity_shell.dart';

const _run = bool.fromEnvironment('RUN_LAYOUT_ACCEPTANCE_SCREENSHOTS');
const _directory = 'build/_tmp/accept';
const _captureKey = ValueKey('layout-acceptance-capture');
final _profile = Profile.normal(
  label: '测试订阅',
  url: 'https://sub1.tianjiyun.org/s/layout_acceptance',
);

enum _Target { windows, macos }

class _PageCase {
  const _PageCase(this.name, this.build);

  final String name;
  final Widget Function(ProviderContainer container) build;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    await AppLocalizations.load(const Locale('zh', 'CN'));
    await useAppPaths(Directory('$_directory/app'));
    await mockPreferences();
    globalState.packageInfo = PackageInfo(
      appName: 'TianjiCloud',
      packageName: 'org.tianjiyun.app',
      version: '0.9.104',
      buildNumber: '1',
    );
  });

  final pages = [
    _PageCase('log-records', (_) => const LogRecordsView()),
    _PageCase('runtime-logs', (_) => const LogsView()),
    _PageCase('diagnostics', (_) => const DiagnosticsView()),
    _PageCase('settings-advanced', (_) => const AdvancedConfigView()),
    _PageCase(
      'about',
      (_) => const AboutView(business: true, showCheckUpdate: false),
    ),
    _PageCase('hotkey-management', (_) => const HotKeyView()),
    _PageCase('subscription-management', (_) => const ProfilesView()),
    _PageCase('home-card-editor', (_) => const BusinessDashboardEditPage()),
    _PageCase('custom-rules', (_) => CustomRulesView(_profile.id)),
  ];
  for (final page in pages) {
    for (final target in _Target.values) {
      testWidgets(
        '${page.name} ${target.name} at 1600x1000',
        (tester) => _capture(tester, page, target),
        skip: !_run,
        timeout: const Timeout(Duration(seconds: 300)),
      );
    }
  }
}

Future<void> _capture(
  WidgetTester tester,
  _PageCase page,
  _Target target,
) async {
  await loadFidelityFonts(tester);
  await tester.runAsync(() => Directory(_directory).create(recursive: true));
  const size = Size(1600, 1000);
  final oldPlatform = debugDefaultTargetPlatformOverride;
  final oldShadows = debugDisableShadows;
  final oldDesktop = system.isDesktopOverride;
  final oldAndroid = system.isAndroidOverride;
  final oldWindows = system.isWindowsOverride;
  final oldMacOS = system.isMacOSOverride;
  debugDefaultTargetPlatformOverride = target == _Target.windows
      ? TargetPlatform.windows
      : TargetPlatform.macOS;
  debugDisableShadows = false;
  system.isDesktopOverride = true;
  system.isAndroidOverride = false;
  system.isWindowsOverride = target == _Target.windows;
  system.isMacOSOverride = target == _Target.macos;
  void restoreOverrides() {
    debugDefaultTargetPlatformOverride = oldPlatform;
    debugDisableShadows = oldShadows;
    system.isDesktopOverride = oldDesktop;
    system.isAndroidOverride = oldAndroid;
    system.isWindowsOverride = oldWindows;
    system.isMacOSOverride = oldMacOS;
  }

  addTearDown(restoreOverrides);
  tester.view
    ..physicalSize = size
    ..devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  final container = ProviderContainer(
    overrides: [
      tianjiApiEnabledProvider.overrideWithValue(false),
      idleTrafficStatsOverride(),
      profilesProvider.overrideWith(() => TestProfiles([_profile])),
      logRecordsProvider.overrideWith(
        (ref) async => const LogRecordsData(
          items: [
            LogRecord(code: 'TJ-7K3M-Q9'),
            LogRecord(code: 'TJ-4P8D-B2'),
          ],
          remoteFailed: false,
        ),
      ),
    ],
  );
  addTearDown(container.dispose);
  container.read(viewSizeProvider.notifier).value = size;
  container.read(hotKeyActionsProvider.notifier).value = [
    HotKeyAction(
      action: HotAction.start,
      key: PhysicalKeyboardKey.keyT.usbHidUsage,
      modifiers: const {KeyboardModifier.control, KeyboardModifier.shift},
    ),
  ];
  container.read(logsProvider.notifier).value = FixedList(
    100,
    list: [
      const Log(
        logLevel: LogLevel.info,
        payload: '[TCP] 192.168.1.5:51022 → chatgpt.com:443 使用 东京家宽',
        dateTime: '21:40:12',
      ),
      const Log(
        logLevel: LogLevel.warning,
        payload: '延迟测试超时：伦敦 01',
        dateTime: '21:40:11',
      ),
    ],
  );
  globalState.container = container;
  await tester.pumpWidget(
    RepaintBoundary(
      key: _captureKey,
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
            themeMode: target == _Target.macos
                ? ThemeMode.dark
                : ThemeMode.light,
            debugShowCheckedModeBanner: false,
            homeBuilder: (child) => ScrollConfiguration(
              behavior: const TjScrollBehavior(),
              child: fidelityDesktopShell(
                child: child,
                macOS: target == _Target.macos,
                selected: PageLabel.tools,
              ),
            ),
            child: page.build(container),
          ),
        ),
      ),
    ),
  );
  for (var index = 0; index < 8; index++) {
    await tester.pump(const Duration(milliseconds: 100));
  }

  final boundary = tester.renderObject<RenderRepaintBoundary>(
    find.byKey(_captureKey),
  );
  final image = await boundary.toImage(pixelRatio: 1);
  final bytes = await tester.runAsync(
    () => image.toByteData(format: ui.ImageByteFormat.png),
  );
  image.dispose();
  if (bytes == null) throw StateError('Unable to encode ${page.name}');
  final filename =
      '$_directory/layout-${page.name}-${target.name}-1600x1000.png';
  await tester.runAsync(
    () => File(filename).writeAsBytes(bytes.buffer.asUint8List(), flush: true),
  );
  await tester.pumpWidget(const SizedBox.shrink());
  restoreOverrides();
}
