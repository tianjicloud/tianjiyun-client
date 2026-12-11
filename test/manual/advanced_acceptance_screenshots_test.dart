import 'dart:io';
import 'dart:ui' as ui;

import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/l10n/l10n.dart';
import 'package:fl_clash/manager/theme_manager.dart';
import 'package:fl_clash/models/models.dart';
import 'package:fl_clash/providers/providers.dart';
import 'package:fl_clash/views/activity/activity_view.dart';
import 'package:fl_clash/views/config/advanced.dart';
import 'package:fl_clash/views/logs.dart';
import 'package:fl_clash/ui/icons/icons.dart';
import 'package:fl_clash/widgets/business_navigation.dart';
import 'package:fl_clash/widgets/widgets.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../helpers/test_app.dart';
import '../helpers/test_profiles.dart';

const _acceptanceDirectory = 'build/_tmp/accept';
const _screenKey = ValueKey('advanced-acceptance-capture');
const _runAcceptanceScreenshots = bool.fromEnvironment(
  'RUN_ADVANCED_ACCEPTANCE_SCREENSHOTS',
);
var _chineseFontLoaded = false;

const _profile = Profile(
  id: 1,
  type: ProfileType.url,
  label: '天机云',
  url: 'https://sub1.tianjiyun.org/s/acceptance',
  autoUpdateDuration: Duration(days: 1),
);

const _logs = [
  Log(
    logLevel: LogLevel.info,
    payload: '[TCP] 192.168.1.5:51022 → chatgpt.com:443 使用 美国家宽 · 洛杉矶',
    dateTime: '21:39:02',
  ),
  Log(
    logLevel: LogLevel.error,
    payload: '订阅更新失败：网络超时，将在 10 分钟后重试',
    dateTime: '21:39:40',
  ),
  Log(
    logLevel: LogLevel.warning,
    payload: '延迟测试超时：伦敦 01',
    dateTime: '21:39:58',
  ),
  Log(
    logLevel: LogLevel.info,
    payload: '[DNS] chatgpt.com → fake-ip 198.18.0.12',
    dateTime: '21:40:11',
  ),
  Log(
    logLevel: LogLevel.info,
    payload: '[TCP] 192.168.1.5:51022 → chatgpt.com:443 使用 美国家宽 · 洛杉矶',
    dateTime: '21:40:12',
  ),
];

TrackerInfo _tracker({
  required String id,
  required String host,
  required String exit,
  required String rule,
  required String rulePayload,
  required int download,
  required int upload,
  required Duration age,
}) {
  return TrackerInfo(
    id: id,
    download: download,
    upload: upload,
    start: DateTime.now().subtract(age),
    metadata: Metadata(
      network: 'tcp',
      host: host,
      destinationIP: '1.1.1.1',
      destinationPort: '443',
      process: 'chrome',
    ),
    chains: [exit],
    rule: rule,
    rulePayload: rulePayload,
  );
}

final _connections = [
  _tracker(
    id: 'a',
    host: 'chatgpt.com',
    exit: '美国家宽 · 洛杉矶',
    rule: 'App 规则',
    rulePayload: 'ChatGPT',
    download: 1258291,
    upload: 0,
    age: const Duration(minutes: 2, seconds: 14),
  ),
  _tracker(
    id: 'b',
    host: 'api.anthropic.com',
    exit: '美国家宽 · 洛杉矶',
    rule: 'App 规则',
    rulePayload: 'Claude',
    download: 866304,
    upload: 0,
    age: const Duration(minutes: 5, seconds: 40),
  ),
  _tracker(
    id: 'c',
    host: 'www.bilibili.com',
    exit: '直连',
    rule: '网站规则',
    rulePayload: '',
    download: 13000000,
    upload: 0,
    age: const Duration(minutes: 11, seconds: 2),
  ),
  _tracker(
    id: 'd',
    host: 'github.com',
    exit: '东京家宽 · 04',
    rule: '规则模式',
    rulePayload: '',
    download: 327680,
    upload: 0,
    age: const Duration(seconds: 48),
  ),
];

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    await AppLocalizations.load(const Locale('zh', 'CN'));
  });

  testWidgets(
    'phone runtime logs',
    (tester) async => _render(
      tester,
      filename: 'advanced-act-logs.png',
      size: const Size(390, 844),
      desktop: false,
      dark: true,
      page: (context) => const LogsView(),
      seed: (container) {
        final notifier = container.read(logsProvider.notifier);
        for (final log in _logs) {
          notifier.add(log);
        }
      },
      verify: () => expect(find.text('运行日志'), findsOneWidget),
    ),
    skip: !_runAcceptanceScreenshots,
    timeout: const Timeout(Duration(seconds: 300)),
  );

  testWidgets(
    'phone advanced config',
    (tester) async => _render(
      tester,
      filename: 'advanced-adv-config.png',
      size: const Size(390, 844),
      desktop: false,
      dark: false,
      page: (context) => const AdvancedConfigView(),
      verify: () =>
          expect(find.text('这里的改动可能导致无法连接，建议只在客服指导下修改。'), findsOneWidget),
    ),
    skip: !_runAcceptanceScreenshots,
    timeout: const Timeout(Duration(seconds: 300)),
  );

  testWidgets(
    'desktop network activity',
    (tester) async => _render(
      tester,
      filename: 'advanced-act-conn-win.png',
      size: const Size(1280, 800),
      desktop: true,
      dark: false,
      page: (context) =>
          ActivityView(connectionsReader: () async => _connections),
      overrides: [currentProfileProvider.overrideWithValue(_profile)],
      seed: (container) {
        container
            .read(activityTabProvider.notifier)
            .select(ActivityTab.connections);
      },
      verify: () => expect(find.text('主机'), findsOneWidget),
    ),
    skip: !_runAcceptanceScreenshots,
    timeout: const Timeout(Duration(seconds: 300)),
  );
}

Future<void> _render(
  WidgetTester tester, {
  required String filename,
  required Size size,
  required bool desktop,
  required bool dark,
  required Widget Function(BuildContext context) page,
  List<Override> overrides = const [],
  void Function(ProviderContainer container)? seed,
  void Function()? verify,
}) async {
  await _loadChineseFont(tester);
  await tester.runAsync(
    () => Directory(_acceptanceDirectory).create(recursive: true),
  );
  final container = ProviderContainer(
    overrides: [
      tianjiApiEnabledProvider.overrideWithValue(false),
      profilesProvider.overrideWith(TestProfiles.new),
      ...overrides,
    ],
  );
  seed?.call(container);
  container.read(viewSizeProvider.notifier).value = size;
  system.isDesktopOverride = desktop;
  system.isAndroidOverride = !desktop;
  addTearDown(() {
    system.isDesktopOverride = null;
    system.isAndroidOverride = null;
    container.dispose();
  });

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
      pageBuilder: (context, _, _) =>
          desktop ? _DesktopShell(child: page(context)) : page(context),
    ),
  );
  await tester.pump();
  // Give async providers a beat without settling repeating animations.
  for (var i = 0; i < 8; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
  verify?.call();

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
  final font = await tester.runAsync(() async {
    return File(fontPath).readAsBytes();
  });
  if (font == null) throw StateError('Could not load Noto Sans CJK SC');
  final loader = FontLoader('Noto Sans CJK SC')
    ..addFont(Future<ByteData>.value(ByteData.sublistView(font)));
  await tester.runAsync(loader.load);
  // The log and activity rows ask for JetBrains Mono; give that family the
  // mono face first and the CJK subset after it so Chinese still fills in.
  final monoBytes = await tester.runAsync(
    () => File('assets/fonts/JetBrainsMono-Regular.ttf').readAsBytes(),
  );
  final monoLoader = FontLoader('JetBrainsMono');
  if (monoBytes != null) {
    monoLoader.addFont(Future<ByteData>.value(ByteData.sublistView(monoBytes)));
  }
  await tester.runAsync(monoLoader.load);
  _chineseFontLoaded = true;
}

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

  @override
  Widget build(BuildContext context) => Row(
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

  static Widget _emptyBuilder(BuildContext context) => const SizedBox.shrink();

  static void _ignoreIndex(int index) {}
}
