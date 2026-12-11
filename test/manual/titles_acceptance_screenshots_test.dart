import 'dart:io';
import 'dart:ui' as ui;

import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/l10n/l10n.dart';
import 'package:fl_clash/manager/theme_manager.dart';
import 'package:fl_clash/models/models.dart';
import 'package:fl_clash/providers/providers.dart';
import 'package:fl_clash/state.dart';
import 'package:fl_clash/views/dashboard/business_theme.dart';
import 'package:fl_clash/views/developer.dart';
import 'package:fl_clash/views/diagnostics.dart';
import 'package:fl_clash/views/profiles/edit.dart';
import 'package:fl_clash/views/profiles/profiles.dart';
import 'package:fl_clash/views/system_service.dart';
import 'package:fl_clash/views/tools.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:prism_ui/prism_ui.dart' show ThemeMode;

import '../helpers/app_paths.dart';
import '../helpers/test_app.dart';
import '../helpers/test_profiles.dart';
import '../helpers/traffic_stats_store.dart';
import 'ia_shot_harness.dart';

// The page titles of one spec, side by side on a phone, Windows and macOS:
//
// flutter test test/manual/titles_acceptance_screenshots_test.dart \
//   --dart-define=RUN_TITLES_SCREENSHOTS=true
//
// Writes build/_tmp/accept/titles-<page>-<target>.png.
const _run = bool.fromEnvironment('RUN_TITLES_SCREENSHOTS');
const _directory = 'build/_tmp/accept';
const _screenKey = ValueKey('titles-acceptance-capture');
const _subscriptionUrl = 'https://sub1.tianjiyun.org/s/test_subscription_001';
const _gigabyte = 1024 * 1024 * 1024;

Profile _profile() =>
    Profile.normal(label: 'AI 住宅原生 IP · 年付', url: _subscriptionUrl).copyWith(
      subscriptionInfo: SubscriptionInfo(
        upload: 20 * _gigabyte,
        download: 26 * _gigabyte,
        total: 200 * _gigabyte,
        expire:
            DateTime.now()
                .add(const Duration(days: 386))
                .millisecondsSinceEpoch ~/
            1000,
      ),
    );

enum _Target {
  phone('phone', Size(390, 844), desktop: false, dark: false),
  windows('win', Size(1280, 800), desktop: true, dark: false),
  macos('mac', Size(1280, 800), desktop: true, dark: true);

  const _Target(
    this.label,
    this.size, {
    required this.desktop,
    required this.dark,
  });

  final String label;
  final Size size;
  final bool desktop;
  final bool dark;

  TargetPlatform get platform => switch (this) {
    _Target.phone => TargetPlatform.android,
    _Target.windows => TargetPlatform.windows,
    _Target.macos => TargetPlatform.macOS,
  };
}

Future<void> _render(
  WidgetTester tester, {
  required _Target target,
  required String filename,
  required Widget Function(BuildContext context) page,
  void Function(ProviderContainer container)? seed,
  Future<void> Function(WidgetTester tester)? afterPump,
}) async {
  await loadIaFont(tester);
  await tester.runAsync(() => Directory(_directory).create(recursive: true));
  final profile = _profile();
  final container = ProviderContainer(
    overrides: [
      idleTrafficStatsOverride(),
      tianjiApiEnabledProvider.overrideWithValue(false),
      profilesProvider.overrideWith(() => TestProfiles([profile])),
      currentProfileIdProvider.overrideWithBuild((_, _) => profile.id),
      healthServiceProvider.overrideWithBuild(
        (_, _) => const HealthServiceState(enabled: true, loaded: true),
      ),
      systemServiceReadinessNameProvider.overrideWithValue(() async => 'ready'),
      desktopTakeoverProvider.overrideWithValue(DesktopTakeover.tun),
    ],
  );
  container.listen(appSettingProvider, (_, _) {});
  container.listen(vpnSettingProvider, (_, _) {});
  container.listen(patchClashConfigProvider, (_, _) {});
  container.listen(macOSSettingsSelectionProvider, (_, _) {});
  globalState.container = container;
  seed?.call(container);
  container.read(viewSizeProvider.notifier).value = target.size;
  system.isDesktopOverride = target.desktop;
  system.isAndroidOverride = !target.desktop;
  system.isWindowsOverride = target == _Target.windows;
  system.isMacOSOverride = target == _Target.macos;
  debugDefaultTargetPlatformOverride = target.platform;
  addTearDown(() {
    system.isDesktopOverride = null;
    system.isAndroidOverride = null;
    system.isWindowsOverride = null;
    system.isMacOSOverride = null;
    container.dispose();
  });
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  tester.view
    ..physicalSize = target.size
    ..devicePixelRatio = 1;

  final pageKey = GlobalKey<NavigatorState>();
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
            themeMode: target.dark ? ThemeMode.dark : ThemeMode.light,
            debugShowCheckedModeBanner: false,
            homeBuilder: (child) => Navigator(
              key: pageKey,
              onGenerateRoute: (_) => PageRouteBuilder(
                transitionDuration: Duration.zero,
                pageBuilder: (_, _, _) => const SizedBox.shrink(),
              ),
            ),
            child: const SizedBox.shrink(),
          ),
        ),
      ),
    ),
  );
  await tester.pump();
  pageKey.currentState!.push(
    PageRouteBuilder(
      transitionDuration: Duration.zero,
      pageBuilder: (context, _, _) =>
          target.desktop ? IaDesktopShell(child: page(context)) : page(context),
    ),
  );
  await tester.pump();
  for (var i = 0; i < 8; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
  if (afterPump != null) await afterPump(tester);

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
      '$_directory/$filename',
    ).writeAsBytes(png.buffer.asUint8List(), flush: true),
  );
  await tester.pumpWidget(const SizedBox.shrink());
  debugDefaultTargetPlatformOverride = null;
}

Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 8; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    await useAppPaths(Directory('$_directory/app'));
    await AppLocalizations.load(const Locale('zh', 'CN'));
  });

  for (final target in _Target.values) {
    void shot(
      String page,
      Widget Function(BuildContext context) build, {
      void Function(ProviderContainer container)? seed,
      Future<void> Function(WidgetTester tester)? afterPump,
    }) => testWidgets(
      'titles $page ${target.label}',
      (tester) async => _render(
        tester,
        target: target,
        filename: 'titles-$page-${target.label}.png',
        page: build,
        seed: seed,
        afterPump: afterPump,
      ),
      skip: !_run,
      timeout: const Timeout(Duration(seconds: 300)),
    );

    // TUN is a settings row pushed through the shared bar.
    shot(
      'tun',
      (context) => BusinessTheme(
        child: target.desktop
            ? const BusinessSettingsDesktopView(developerMode: false)
            : const BusinessSettingsCategoryView(
                category: BusinessSettingsCategory.advanced,
                developerMode: false,
              ),
      ),
      seed: (container) => container
          .read(macOSSettingsSelectionProvider.notifier)
          .select(BusinessSettingsCategory.advanced.name),
      afterPump: (tester) async {
        final row = find.text('虚拟网卡参数').first;
        await tester.ensureVisible(row);
        await tester.tap(row);
        await _settle(tester);
      },
    );
    shot('edit', (context) => EditProfileView(profile: _profile()));
    shot('developer', (context) => const DeveloperView(business: true));
    shot('subscriptions', (context) => const ProfilesView(desktopCrumb: '账户'));
    shot('diagnostics', (context) => const DiagnosticsView(desktopCrumb: '账户'));
  }
}
