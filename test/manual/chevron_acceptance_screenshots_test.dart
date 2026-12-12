import 'dart:io';
import 'dart:ui' as ui;

import 'package:fl_clash/core/app_proxy.dart';
import 'package:fl_clash/core/custom_routing/site_rules.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/manager/theme_manager.dart';
import 'package:fl_clash/models/models.dart';
import 'package:fl_clash/providers/providers.dart';
import 'package:fl_clash/common/system.dart';
import 'package:fl_clash/ui/tj/tj.dart';
import 'package:fl_clash/views/account/account_view.dart';
import 'package:fl_clash/views/dashboard/business.dart';
import 'package:fl_clash/views/proxies/business_lines.dart';
import 'package:fl_clash/views/proxies/custom_routing/custom_routing_view.dart';
import 'package:fl_clash/views/tools.dart';
import 'package:flutter/foundation.dart'
    show debugDefaultTargetPlatformOverride;
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:prism_ui/prism_ui.dart';

import '../helpers/test_app.dart';
import '../helpers/test_profiles.dart';
import 'fidelity_fonts.dart';
import 'fidelity_shell.dart';

// flutter test test/manual/chevron_acceptance_screenshots_test.dart \
//   --dart-define=RUN_CHEVRON_SCREENSHOTS=true
const _run = bool.fromEnvironment('RUN_CHEVRON_SCREENSHOTS');
const _directory = 'build/_tmp/accept';
const _screenKey = ValueKey('chevron-acceptance-capture');
const _probe = 'https://chevron.invalid/ping';
const _subscriptionUrl = 'https://sub1.tianjiyun.org/s/chevron';

const _groups = [
  Group(
    name: '家宽',
    type: GroupType.Selector,
    testUrl: _probe,
    all: [
      Proxy(name: 'JP · 东京家宽 · 04', type: 'ss'),
      Proxy(name: 'HK · 香港家宽 · 01', type: 'ss'),
      Proxy(name: 'US · 洛杉矶住宅', type: 'ss'),
      Proxy(name: 'SG · 新加坡 01', type: 'ss'),
    ],
  ),
  Group(
    name: '自动选择',
    type: GroupType.URLTest,
    testUrl: _probe,
    all: [
      Proxy(name: 'JP · 东京家宽 · 02', type: 'ss'),
      Proxy(name: 'JP · 大阪 01', type: 'ss'),
    ],
  ),
];

const _siteRules = SiteRulesLoaded(
  eligible: true,
  enabled: true,
  version: 3,
  rules: [
    SiteRoutingRule(
      id: 's1',
      enabled: true,
      note: '',
      match: SiteRuleMatch(type: 'suffix', value: 'openai.com'),
      target: SiteRuleTarget(type: 'node', value: 'n1'),
    ),
    SiteRoutingRule(
      id: 's2',
      enabled: true,
      note: '',
      match: SiteRuleMatch(type: 'suffix', value: 'netflix.com'),
      target: SiteRuleTarget(type: 'direct'),
    ),
  ],
  presets: {},
  protected: [],
  groups: [],
  nodes: [SiteRoutingNode(id: 'n1', name: '美国家宽 · 洛杉矶')],
  appRulesSupported: true,
);

NetworkProps _network() => const NetworkProps(
  appProxyEnabled: true,
  appProxyPresetIds: ['chatgpt', 'claude'],
  appProxyCustomEntries: [
    AppProxyCustomEntry(
      id: 'PROCESS-NAME,wechat.exe',
      label: '微信',
      pattern: 'WeChat.exe',
      matchType: AppProxyMatchType.processName,
    ),
  ],
  appProxyTargets: {
    'preset:chatgpt': ['美国家宽 · 洛杉矶'],
    'preset:claude': ['🇺🇸 美国 · 02'],
  },
);

final _profile = fidelitySubscriptionProfile(
  Profile.normal(url: _subscriptionUrl).copyWith(label: 'AI 住宅原生 IP · 年付'),
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  _add(
    'phone light settings',
    size: const Size(390, 844),
    desktop: false,
    dark: false,
    platform: TargetPlatform.android,
    selected: PageLabel.tools,
    filename: 'chevron-phone-settings-light',
    page: (_) => const BusinessSettingsMobileView(developerMode: false),
  );

  _add(
    'phone light mine',
    size: const Size(390, 844),
    desktop: false,
    dark: false,
    platform: TargetPlatform.android,
    selected: PageLabel.account,
    filename: 'chevron-phone-mine-light',
    page: (_) => const AccountView(),
  );

  _add(
    'phone light rules',
    size: const Size(390, 844),
    desktop: false,
    dark: false,
    platform: TargetPlatform.android,
    selected: PageLabel.proxies,
    filename: 'chevron-phone-rules-light',
    overrides: [
      networkSettingProvider.overrideWithValue(_network()),
      siteRulesProvider.overrideWithBuild(
        (_, _) => const SiteRulesData(_siteRules),
      ),
    ],
    page: (_) => const CustomRoutingView(),
  );

  _add(
    'windows home',
    size: const Size(1280, 800),
    desktop: true,
    dark: false,
    platform: TargetPlatform.windows,
    selected: PageLabel.dashboard,
    filename: 'chevron-windows-home-light',
    overrides: [
      groupsProvider.overrideWithValue(_groups),
      currentGroupsStateProvider.overrideWithValue(
        const GroupsState(value: _groups),
      ),
      selectedProxyNameProvider('家宽').overrideWithValue('JP · 东京家宽 · 04'),
      delayDataSourceProvider.overrideWithBuild(
        (_, _) => const {
          _probe: {'JP · 东京家宽 · 04': 37, 'HK · 香港家宽 · 01': 42},
        },
      ),
      realTestUrlProvider().overrideWithValue(_probe),
    ],
    page: (_) => const BusinessDashboardView(platform: SupportPlatform.Windows),
  );

  _add(
    'windows settings advanced',
    size: const Size(1280, 800),
    desktop: true,
    dark: false,
    platform: TargetPlatform.windows,
    selected: PageLabel.tools,
    filename: 'chevron-windows-settings-advanced-light',
    seed: (container) => container
        .read(macOSSettingsSelectionProvider.notifier)
        .select(BusinessSettingsCategory.advanced.name),
    page: (_) => const BusinessSettingsDesktopView(developerMode: false),
  );

  _add(
    'windows lines',
    size: const Size(1280, 800),
    desktop: true,
    dark: false,
    platform: TargetPlatform.windows,
    selected: PageLabel.proxies,
    filename: 'chevron-windows-lines-light',
    overrides: [
      currentProfileIdProvider.overrideWithBuild((_, _) => _profile.id),
      groupsProvider.overrideWithValue(_groups),
      currentGroupsStateProvider.overrideWithValue(
        const GroupsState(value: _groups),
      ),
      selectedProxyNameProvider('家宽').overrideWithValue('JP · 东京家宽 · 04'),
      delayDataSourceProvider.overrideWithBuild(
        (_, _) => const {
          _probe: {'JP · 东京家宽 · 04': 37, 'HK · 香港家宽 · 01': 42},
        },
      ),
      realTestUrlProvider().overrideWithValue(_probe),
      networkSettingProvider.overrideWithValue(_network()),
    ],
    page: (_) => const BusinessLinesPage(),
  );

  _add(
    'macos dark account',
    size: const Size(1280, 800),
    desktop: true,
    dark: true,
    platform: TargetPlatform.macOS,
    selected: PageLabel.account,
    filename: 'chevron-macos-account-dark',
    page: (_) => const AccountView(),
  );
}

void _add(
  String description, {
  required Size size,
  required bool desktop,
  required bool dark,
  required TargetPlatform platform,
  required PageLabel selected,
  required String filename,
  required Widget Function(BuildContext context) page,
  List<Override> overrides = const [],
  void Function(ProviderContainer container)? seed,
}) {
  testWidgets(
    description,
    (tester) => _render(
      tester,
      size: size,
      desktop: desktop,
      dark: dark,
      platform: platform,
      selected: selected,
      filename: filename,
      page: page,
      overrides: overrides,
      seed: seed,
    ),
    skip: !_run,
    timeout: const Timeout(Duration(seconds: 300)),
  );
}

Future<void> _render(
  WidgetTester tester, {
  required Size size,
  required bool desktop,
  required bool dark,
  required TargetPlatform platform,
  required PageLabel selected,
  required String filename,
  required Widget Function(BuildContext context) page,
  required List<Override> overrides,
  void Function(ProviderContainer container)? seed,
}) async {
  await loadFidelityFonts(tester);
  await tester.runAsync(() => Directory(_directory).create(recursive: true));

  final container = ProviderContainer(
    overrides: [
      tianjiApiEnabledProvider.overrideWithValue(false),
      currentProfileProvider.overrideWithValue(_profile),
      profilesProvider.overrideWith(TestProfiles.new),
      ...overrides,
    ],
  );
  seed?.call(container);
  container.read(viewSizeProvider.notifier).value = size;
  final oldDesktop = system.isDesktopOverride;
  final oldAndroid = system.isAndroidOverride;
  final oldWindows = system.isWindowsOverride;
  final oldMacOS = system.isMacOSOverride;
  final oldPlatform = debugDefaultTargetPlatformOverride;
  system.isDesktopOverride = desktop;
  system.isAndroidOverride = !desktop;
  system.isWindowsOverride = platform == TargetPlatform.windows;
  system.isMacOSOverride = platform == TargetPlatform.macOS;
  debugDefaultTargetPlatformOverride = platform;

  tester.view
    ..physicalSize = size
    ..devicePixelRatio = 1;

  try {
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
              ).copyWith(fontFamily: 'Noto Sans CJK SC', platform: platform),
              darkTheme: watchAppTheme(
                ref,
                Brightness.dark,
              ).copyWith(fontFamily: 'Noto Sans CJK SC', platform: platform),
              themeMode: dark ? ThemeMode.dark : ThemeMode.light,
              debugShowCheckedModeBanner: false,
              homeBuilder: (child) => child,
              child: desktop
                  ? fidelityDesktopShell(
                      macOS: platform == TargetPlatform.macOS,
                      selected: selected,
                      child: page(context),
                    )
                  : fidelityPhoneShell(
                      selected: selected,
                      child: page(context),
                    ),
            ),
          ),
        ),
      ),
    );

    for (var i = 0; i < 8; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }

    final boundary = tester.renderObject<RenderRepaintBoundary>(
      find.byKey(_screenKey),
    );
    final image = await boundary.toImage(pixelRatio: 1);
    await _writePng(tester, image, '$_directory/$filename.png');

    final arrow = _arrowArea(tester, size);
    if (arrow != null) {
      await _writeZoom(tester, image, arrow, '$_directory/$filename-zoom.png');
    }
    image.dispose();
    await tester.pumpWidget(const SizedBox.shrink());
  } finally {
    debugDefaultTargetPlatformOverride = oldPlatform;
    system.isDesktopOverride = oldDesktop;
    system.isAndroidOverride = oldAndroid;
    system.isWindowsOverride = oldWindows;
    system.isMacOSOverride = oldMacOS;
    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
    container.dispose();
  }
}

Rect? _arrowArea(WidgetTester tester, Size size) {
  Rect? fallback;
  for (final element in find.byType(TjChevron).evaluate()) {
    final box = element.renderObject;
    if (box is! RenderBox || !box.hasSize) continue;
    final rect = box.localToGlobal(Offset.zero) & box.size;
    if (rect.left < 0 ||
        rect.top < 0 ||
        rect.right > size.width ||
        rect.bottom > size.height) {
      continue;
    }
    fallback ??= rect;
    if (rect.width >= TjChevron.rowSize - 0.5) return rect.inflate(20);
  }
  return fallback?.inflate(20);
}

Future<void> _writeZoom(
  WidgetTester tester,
  ui.Image source,
  Rect area,
  String path,
) async {
  const scale = 3.0;
  final bounds = Rect.fromLTWH(
    0,
    0,
    source.width.toDouble(),
    source.height.toDouble(),
  );
  final src = area.intersect(bounds);
  final width = (src.width * scale).round();
  final height = (src.height * scale).round();
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder);
  canvas.drawImageRect(
    source,
    src,
    Rect.fromLTWH(0, 0, width.toDouble(), height.toDouble()),
    Paint()..filterQuality = FilterQuality.none,
  );
  final picture = recorder.endRecording();
  final zoom = await tester.runAsync(() => picture.toImage(width, height));
  picture.dispose();
  if (zoom == null) return;
  await _writePng(tester, zoom, path);
  zoom.dispose();
}

Future<void> _writePng(WidgetTester tester, ui.Image image, String path) async {
  final png = await tester.runAsync(
    () => image.toByteData(format: ui.ImageByteFormat.png),
  );
  if (png == null) throw StateError('Could not encode $path');
  await tester.runAsync(
    () => File(path).writeAsBytes(png.buffer.asUint8List(), flush: true),
  );
}
