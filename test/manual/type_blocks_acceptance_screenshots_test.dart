import 'dart:io';
import 'dart:ui' as ui;

import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/common/theme_background.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/l10n/l10n.dart';
import 'package:fl_clash/manager/theme_manager.dart';
import 'package:fl_clash/models/models.dart';
import 'package:fl_clash/plugins/app.dart';
import 'package:fl_clash/providers/providers.dart';
import 'package:fl_clash/state.dart';
import 'package:fl_clash/views/activity/activity_view.dart';
import 'package:fl_clash/views/config/general.dart';
import 'package:fl_clash/views/logs.dart';
import 'package:fl_clash/views/theme.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:prism_ui/theme_data.dart' show ThemeMode;

import '../helpers/app_paths.dart';
import '../helpers/test_app.dart';
import '../helpers/test_profiles.dart';
import 'fidelity_shell.dart';
import 'ia_shot_harness.dart' show loadIaFont;

// flutter test test/manual/type_blocks_acceptance_screenshots_test.dart \
//   --dart-define=RUN_TYPE_BLOCKS_SCREENSHOTS=true
const _run = bool.fromEnvironment('RUN_TYPE_BLOCKS_SCREENSHOTS');
const _directory = 'build/_tmp/accept';
const _screenKey = ValueKey('type-blocks-capture');

enum _Platform { phone, windows, macos }

const _profile = Profile(
  id: 1,
  type: ProfileType.url,
  label: '天机云',
  url: 'https://sub1.tianjiyun.org/s/acceptance',
  autoUpdateDuration: Duration(days: 1),
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    await AppLocalizations.load(const Locale('zh', 'CN'));
    globalState.appEnv = 'dev';
    final home = Directory.systemTemp.createTempSync('type-blocks-');
    addTearDown(() => home.deleteSync(recursive: true));
    await useAppPaths(home);
    themeBackgroundPath = () async => '${home.path}/current.jpg';
    savedThemeBackgroundPath = (id) async => '${home.path}/$id.jpg';
    refreshThemeBackground();
  });

  final pages =
      <
        String,
        (PageLabel, Widget Function(), void Function(ProviderContainer)?)
      >{
        'appearance': (
          PageLabel.tools,
          () => const ThemeView(business: true),
          null,
        ),
        'general': (PageLabel.tools, () => const GeneralView(), null),
        'activity': (
          PageLabel.tools,
          () => ActivityView(connectionsReader: () async => const []),
          (container) => container
              .read(activityTabProvider.notifier)
              .select(ActivityTab.connections),
        ),
        'logs-empty': (PageLabel.tools, () => const LogsView(), null),
      };

  for (final MapEntry(key: name, value: (selected, page, seed))
      in pages.entries) {
    for (final platform in _Platform.values) {
      final suffix = switch (platform) {
        _Platform.phone => 'phone',
        _Platform.windows => 'win',
        _Platform.macos => 'mac-dark',
      };
      testWidgets(
        'blocks-$name-$suffix',
        (tester) => _render(
          tester,
          filename: 'blocks-$name-$suffix.png',
          platform: platform,
          selected: selected,
          page: page,
          seed: seed,
        ),
        skip: !_run,
        timeout: const Timeout(Duration(seconds: 300)),
      );
    }
  }
}

Future<void> _render(
  WidgetTester tester, {
  required String filename,
  required _Platform platform,
  required PageLabel selected,
  required Widget Function() page,
  void Function(ProviderContainer container)? seed,
}) async {
  final desktop = platform != _Platform.phone;
  final dark = platform == _Platform.macos;
  final size = desktop ? const Size(1280, 800) : const Size(390, 844);
  await loadIaFont(tester);
  await tester.runAsync(() => Directory(_directory).create(recursive: true));
  final container = ProviderContainer(
    overrides: [
      tianjiApiEnabledProvider.overrideWithValue(false),
      profilesProvider.overrideWith(TestProfiles.new),
      currentProfileProvider.overrideWithValue(_profile),
    ],
  );
  seed?.call(container);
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
    container.dispose();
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
            themeMode: dark ? ThemeMode.dark : ThemeMode.light,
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
      pageBuilder: (context, _, _) => desktop
          ? fidelityDesktopShell(
              child: page(),
              macOS: platform == _Platform.macos,
              selected: selected,
            )
          : page(),
    ),
  );
  await tester.pump();
  for (var i = 0; i < 10; i++) {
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
  if (png == null) throw StateError('Could not encode $filename');
  await tester.runAsync(
    () => File(
      '$_directory/$filename',
    ).writeAsBytes(png.buffer.asUint8List(), flush: true),
  );
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pump(const Duration(seconds: 30));
}
