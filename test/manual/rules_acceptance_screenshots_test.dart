import 'dart:io';
import 'dart:ui' as ui;

import 'package:fl_clash/common/app_localizations.dart';
import 'package:fl_clash/common/system.dart';
import 'package:fl_clash/core/app_proxy.dart';
import 'package:fl_clash/core/custom_routing/site_rules.dart';
import 'package:fl_clash/core/residential.dart';
import 'package:fl_clash/core/traffic/auth.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/manager/theme_manager.dart';
import 'package:fl_clash/models/models.dart';
import 'package:fl_clash/plugins/app.dart';
import 'package:fl_clash/providers/providers.dart';
import 'package:fl_clash/state.dart';
import 'package:fl_clash/ui/fonts.dart';
import 'package:fl_clash/views/proxies/business_line_search_field.dart';
import 'package:fl_clash/ui/tj/tj.dart';
import 'package:fl_clash/views/proxies/custom_routing/custom_routing_view.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:prism_ui/prism_ui.dart' hide ThemeMode;
import 'package:prism_ui/theme_data.dart' show ThemeMode;

import '../helpers/test_app.dart';
import 'fidelity_fonts.dart';
import 'fidelity_shell.dart';

const _acceptDirectory = 'build/_tmp/accept';
const _screenKey = ValueKey('rules-acceptance-capture');
const _runScreenshots = bool.fromEnvironment(
  'RUN_RULES_ACCEPTANCE_SCREENSHOTS',
);
const _probe = 'https://probe.invalid/204';
const _fontFamily = 'Noto Sans CJK SC';

const _regionGroups = <Group>[
  Group(
    name: '🇺🇸 美国 · 02',
    type: GroupType.URLTest,
    hidden: false,
    all: [
      Proxy(name: '🇺🇸 洛杉矶住宅', type: 'ss'),
      Proxy(name: '🇺🇸 美国 · 02', type: 'ss'),
    ],
  ),
  Group(
    name: '🇯🇵 东京 · 10',
    type: GroupType.URLTest,
    hidden: false,
    all: [
      Proxy(name: '🇯🇵 东京 · 10', type: 'ss'),
      Proxy(name: '🇯🇵 东京 · 11', type: 'ss'),
    ],
  ),
  Group(
    name: '🇭🇰 香港 · 06',
    type: GroupType.URLTest,
    hidden: false,
    all: [
      Proxy(name: '🇭🇰 香港 · 06', type: 'ss'),
      Proxy(name: '🇭🇰 香港 · 07', type: 'ss'),
    ],
  ),
  Group(
    name: '🇸🇬 新加坡 · 01',
    type: GroupType.URLTest,
    hidden: false,
    all: [
      Proxy(name: '🇸🇬 新加坡住宅', type: 'ss'),
      Proxy(name: '🇸🇬 新加坡 · 02', type: 'ss'),
    ],
  ),
];

const _residentialGroup = Group(
  name: tianjiResidentialRootName,
  type: GroupType.Selector,
  all: [
    Proxy(name: '🇯🇵 东京家宽 · 04', type: 'selector'),
    Proxy(name: '🇯🇵 大阪家宽', type: 'selector'),
    Proxy(name: '🇺🇸 洛杉矶家宽 · 01', type: 'selector'),
    Proxy(name: '🇬🇧 伦敦家宽 · 01', type: 'selector'),
    Proxy(name: '🇸🇬 新加坡家宽 · 01', type: 'selector'),
    Proxy(name: '🇭🇰 香港家宽 · 01', type: 'selector'),
    Proxy(name: '🇦🇺 悉尼家宽 · 01', type: 'selector'),
  ],
);

const _moreGroup = Group(
  name: '⚡ 自动选择',
  type: GroupType.Selector,
  all: [
    Proxy(name: '🇺🇸 洛杉矶住宅', type: 'ss'),
    Proxy(name: '🇯🇵 东京 · 10', type: 'ss'),
  ],
);

const _groups = <Group>[..._regionGroups, _residentialGroup, _moreGroup];

const _delays = <String, int?>{
  '🇺🇸 洛杉矶住宅': 162,
  '🇺🇸 美国 · 02': 190,
  '🇯🇵 东京 · 10': 37,
  '🇯🇵 东京 · 11': 66,
  '🇭🇰 香港 · 06': 42,
  '🇭🇰 香港 · 07': 71,
  '🇸🇬 新加坡住宅': 159,
  '🇸🇬 新加坡 · 02': 201,
};

const _appleProfile = Profile(
  id: 1,
  type: ProfileType.url,
  label: '天机云',
  url: 'https://api.tianjiyun.org/s/abcdefgh',
  autoUpdateDuration: Duration(days: 1),
  autoUpdate: false,
);

const _nodes = [
  SiteRoutingNode(id: 'n1', name: '美国家宽 · 洛杉矶'),
  SiteRoutingNode(id: 'n2', name: '新加坡 01'),
];

const _packages = <Package>[
  Package(
    packageName: 'com.openai.chatgpt',
    label: 'ChatGPT',
    system: false,
    internet: true,
    lastUpdateTime: 0,
  ),
  Package(
    packageName: 'com.google.android.apps.bard',
    label: 'Gemini',
    system: false,
    internet: true,
    lastUpdateTime: 0,
  ),
  Package(
    packageName: 'org.telegram.messenger',
    label: 'Telegram',
    system: false,
    internet: true,
    lastUpdateTime: 0,
  ),
  Package(
    packageName: 'com.google.android.youtube',
    label: 'YouTube',
    system: false,
    internet: true,
    lastUpdateTime: 0,
  ),
  Package(
    packageName: 'com.tencent.mm',
    label: '微信',
    system: false,
    internet: true,
    lastUpdateTime: 0,
  ),
  Package(
    packageName: 'com.netflix.mediaclient',
    label: 'Netflix',
    system: false,
    internet: true,
    lastUpdateTime: 0,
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
      match: SiteRuleMatch(type: 'suffix', value: '*.netflix.com'),
      target: SiteRuleTarget(type: 'node', value: 'n2'),
    ),
    SiteRoutingRule(
      id: 's3',
      enabled: false,
      note: '',
      match: SiteRuleMatch(type: 'suffix', value: 'bilibili.com'),
      target: SiteRuleTarget(type: 'direct'),
    ),
  ],
  presets: {},
  protected: [],
  groups: [],
  nodes: _nodes,
  appRulesSupported: true,
);

const _cursorKey = 'PROCESS-NAME,cursor.exe';
const _wechatKey = 'PROCESS-NAME,wechat.exe';

var _fontsLoaded = false;

NetworkProps _network({required bool desktop}) => NetworkProps(
  appProxyEnabled: true,
  appProxyPresetIds: desktop
      ? const ['chatgpt', 'claude', 'cursor']
      : const ['chatgpt', 'claude'],
  appProxyCustomEntries: [
    if (!desktop)
      const AppProxyCustomEntry(
        id: _cursorKey,
        label: 'Cursor',
        pattern: 'Cursor.exe',
        matchType: AppProxyMatchType.processName,
      ),
    const AppProxyCustomEntry(
      id: _wechatKey,
      label: '微信',
      pattern: 'WeChat.exe',
      matchType: AppProxyMatchType.processName,
    ),
  ],
  appProxyTargets: {
    'preset:chatgpt': const ['美国家宽 · 洛杉矶'],
    'preset:claude': const ['🇺🇸 美国 · 02'],
    if (desktop) 'preset:cursor': const [appProxyDirectTarget],
    if (!desktop) _cursorKey: const [appProxyDirectTarget],
  },
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  _addCase(
    'phone dark list',
    size: const Size(390, 844),
    desktop: false,
    dark: true,
    platform: TargetPlatform.android,
    filename: 'rules-dark-phone.png',
  );
  _addCase(
    'phone add services',
    size: const Size(390, 844),
    desktop: false,
    dark: false,
    platform: TargetPlatform.android,
    filename: 'rules-add-phone.png',
    open: _OpenSheet.add,
  );
  _addCase(
    'phone exit picker',
    size: const Size(390, 844),
    desktop: false,
    dark: true,
    platform: TargetPlatform.android,
    filename: 'rules-exit-phone.png',
    open: _OpenSheet.exit,
  );
  for (final (name, dark) in [('light', false), ('dark', true)]) {
    _addCase(
      'phone $name picker default',
      size: const Size(390, 844),
      desktop: false,
      dark: dark,
      platform: TargetPlatform.android,
      filename: 'rule-picker-phone-$name-default.png',
      open: _OpenSheet.exit,
    );
    _addCase(
      'phone $name picker search',
      size: const Size(390, 844),
      desktop: false,
      dark: dark,
      platform: TargetPlatform.android,
      filename: 'rule-picker-phone-$name-search.png',
      open: _OpenSheet.exitSearch,
    );
    _addCase(
      'phone $name picker selected',
      size: const Size(390, 844),
      desktop: false,
      dark: dark,
      platform: TargetPlatform.android,
      filename: 'rule-picker-phone-$name-selected.png',
      open: _OpenSheet.exitSelected,
    );
  }
  _addCase(
    'windows picker default',
    size: const Size(1280, 800),
    desktop: true,
    dark: false,
    platform: TargetPlatform.windows,
    filename: 'rule-picker-win-default.png',
    open: _OpenSheet.exit,
  );
  _addCase(
    'windows picker search',
    size: const Size(1280, 800),
    desktop: true,
    dark: false,
    platform: TargetPlatform.windows,
    filename: 'rule-picker-win-search.png',
    open: _OpenSheet.exitSearch,
  );
  _addCase(
    'windows picker selected',
    size: const Size(1280, 800),
    desktop: true,
    dark: false,
    platform: TargetPlatform.windows,
    filename: 'rule-picker-win-selected.png',
    open: _OpenSheet.exitSelected,
  );
  _addCase(
    'desktop windows',
    size: const Size(1280, 800),
    desktop: true,
    dark: false,
    platform: TargetPlatform.windows,
    filename: 'rules-win.png',
  );
  _addCase(
    'desktop macos',
    size: const Size(1280, 800),
    desktop: true,
    dark: true,
    platform: TargetPlatform.macOS,
    filename: 'rules-mac.png',
    tunEnabled: true,
  );
  _addCase(
    'phone add app',
    size: const Size(390, 844),
    desktop: false,
    dark: true,
    platform: TargetPlatform.android,
    filename: 'rules-add-app-phone.png',
    open: _OpenSheet.addApp,
    packages: _packages,
    grantPermission: true,
  );
  _addCase(
    'phone add permission',
    size: const Size(390, 844),
    desktop: false,
    dark: false,
    platform: TargetPlatform.android,
    filename: 'rules-add-perm-phone.png',
    open: _OpenSheet.addPerm,
    packages: _packages,
  );
  _addCase(
    'phone add site',
    size: const Size(390, 844),
    desktop: false,
    dark: false,
    platform: TargetPlatform.android,
    filename: 'rules-add-site-phone.png',
    open: _OpenSheet.addSite,
  );
  _addCase(
    'phone add site error',
    size: const Size(390, 844),
    desktop: false,
    dark: true,
    platform: TargetPlatform.android,
    filename: 'rules-add-siteerr-phone.png',
    open: _OpenSheet.addSiteErr,
  );
  _addCase(
    'desktop add app',
    size: const Size(1280, 800),
    desktop: true,
    dark: false,
    platform: TargetPlatform.windows,
    filename: 'rules-add-win.png',
    open: _OpenSheet.addApp,
  );
}

enum _OpenSheet {
  add,
  exit,
  exitSearch,
  exitSelected,
  addApp,
  addPerm,
  addSite,
  addSiteErr,
}

void _addCase(
  String description, {
  required Size size,
  required bool desktop,
  required bool dark,
  required TargetPlatform platform,
  required String filename,
  _OpenSheet? open,
  bool tunEnabled = false,
  List<Package> packages = const [],
  bool grantPermission = false,
}) {
  testWidgets(
    description,
    (tester) => _render(
      tester,
      size: size,
      desktop: desktop,
      dark: dark,
      platform: platform,
      filename: filename,
      open: open,
      tunEnabled: tunEnabled,
      packages: packages,
      grantPermission: grantPermission,
    ),
    skip: !_runScreenshots,
  );
}

Future<void> _render(
  WidgetTester tester, {
  required Size size,
  required bool desktop,
  required bool dark,
  required TargetPlatform platform,
  required String filename,
  required _OpenSheet? open,
  required bool tunEnabled,
  required List<Package> packages,
  required bool grantPermission,
}) async {
  await _loadFonts(tester);
  await tester.runAsync(
    () => Directory(_acceptDirectory).create(recursive: true),
  );
  final container = ProviderContainer(
    overrides: [
      viewSizeProvider.overrideWithBuild((_, _) => size),
      networkSettingProvider.overrideWithBuild(
        (_, _) => _network(desktop: desktop),
      ),
      groupsProvider.overrideWithBuild((_, _) => _groups),
      delayDataSourceProvider.overrideWithBuild((_, _) => {_probe: _delays}),
      realTestUrlProvider().overrideWithValue(_probe),
      if (open == _OpenSheet.exit ||
          open == _OpenSheet.exitSearch ||
          open == _OpenSheet.exitSelected)
        tianjiApiEnabledProvider.overrideWithValue(false),
      currentProfileProvider.overrideWithValue(
        fidelitySubscriptionProfile(
          _appleProfile.copyWith(label: 'AI 住宅原生 IP · 年付'),
        ),
      ),
      siteRulesProvider.overrideWithBuild(
        (_, _) => const SiteRulesData(_siteRules),
      ),
      patchClashConfigProvider.overrideWithBuild(
        (_, _) => PatchClashConfig(tun: Tun(enable: tunEnabled)),
      ),
      packagesProvider.overrideWithValue(packages),
      if (open == _OpenSheet.addPerm)
        systemActionProvider.overrideWith(_DeniedSystemAction.new)
      else if (grantPermission)
        systemActionProvider.overrideWith(_GrantedSystemAction.new),
    ],
  );
  globalState.container = container;
  addTearDown(container.dispose);
  debugDefaultTargetPlatformOverride = platform;
  system.isDesktopOverride = desktop;
  system.isAndroidOverride = !desktop;
  final previousMatcher = additionalTianjiHostMatcher;
  additionalTianjiHostMatcher = (_) => true;
  addTearDown(() {
    system.isDesktopOverride = null;
    system.isAndroidOverride = null;
    additionalTianjiHostMatcher = previousMatcher;
  });

  final channel = App().methodChannel;
  TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
      .setMockMethodCallHandler(channel, (call) async => null);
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
            ).copyWith(fontFamily: _fontFamily),
            darkTheme: watchAppTheme(
              ref,
              Brightness.dark,
            ).copyWith(fontFamily: _fontFamily),
            themeMode: dark ? ThemeMode.dark : ThemeMode.light,
            debugShowCheckedModeBanner: false,
            child: _RulesHost(
              desktop: desktop,
              macOS: platform == TargetPlatform.macOS,
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pump(const Duration(milliseconds: 200));
  await tester.pump();

  final l10n = currentAppLocalizations;
  expect(find.textContaining(l10n.customRoutingTitle), findsOneWidget);
  expect(find.text('ChatGPT'), findsWidgets);

  switch (open) {
    case _OpenSheet.add:
      await tester.tap(find.text(l10n.customRoutingAdd).first);
      await _pumpSheet(tester);
      expect(find.text(l10n.customRoutingNextChooseExit), findsOneWidget);
      await tester.tap(find.text(l10n.customRoutingServiceTab));
      for (var index = 0; index < 4; index++) {
        await tester.pump(const Duration(milliseconds: 50));
      }
      await tester.tap(find.text('Gemini'));
      FocusManager.instance.primaryFocus?.unfocus();
      for (var index = 0; index < 10; index++) {
        await tester.pump(const Duration(milliseconds: 50));
      }
    case _OpenSheet.addApp:
      await tester.tap(find.text(l10n.customRoutingAdd).first);
      await _pumpSheet(tester);
      if (desktop) {
        expect(find.text(l10n.appProxyAddFromFileExe), findsOneWidget);
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 200)),
        );
        await _pumpSheet(tester);
      } else {
        expect(find.text(l10n.customRoutingPermissionTitle), findsNothing);
        await tester.tap(find.text('Gemini'));
        for (var index = 0; index < 12; index++) {
          await tester.pump(const Duration(milliseconds: 50));
        }
      }
    case _OpenSheet.addPerm:
      await tester.tap(find.text(l10n.customRoutingAdd).first);
      await _pumpSheet(tester);
      expect(find.text(l10n.customRoutingPermissionTitle), findsOneWidget);
      expect(find.text(l10n.authorize), findsOneWidget);
    case _OpenSheet.addSite:
      await tester.tap(find.text(l10n.customRoutingAdd).first);
      await _pumpSheet(tester);
      await tester.tap(
        find.descendant(
          of: find.byType(TjSheet),
          matching: find.text(l10n.customRoutingWebsiteTab),
        ),
      );
      FocusManager.instance.primaryFocus?.unfocus();
      await tester.pump(const Duration(milliseconds: 600));
      await tester.enterText(
        find.byKey(const ValueKey('rules-domain-field')),
        'openai.com',
      );
      for (var index = 0; index < 6; index++) {
        await tester.pump(const Duration(milliseconds: 50));
      }
    case _OpenSheet.addSiteErr:
      await tester.tap(find.text(l10n.customRoutingAdd).first);
      await _pumpSheet(tester);
      await tester.tap(
        find.descendant(
          of: find.byType(TjSheet),
          matching: find.text(l10n.customRoutingWebsiteTab),
        ),
      );
      await tester.pump(const Duration(milliseconds: 600));
      await tester.enterText(
        find.byKey(const ValueKey('rules-domain-field')),
        'openai',
      );
      for (var index = 0; index < 6; index++) {
        await tester.pump(const Duration(milliseconds: 50));
      }
    case _OpenSheet.exit:
    case _OpenSheet.exitSearch:
    case _OpenSheet.exitSelected:
      // Opening the configured app row shows the exit picker for ChatGPT.
      await tester.tap(find.text('ChatGPT').first);
      await _pumpSheet(tester);
      expect(
        find.text(l10n.customRoutingChooseExit('ChatGPT')),
        findsOneWidget,
      );
      if (open == _OpenSheet.exitSearch) {
        await tester.enterText(find.byType(BusinessLineSearchField), '洛杉矶');
        for (var index = 0; index < 8; index++) {
          await tester.pump(const Duration(milliseconds: 50));
        }
      } else if (open == _OpenSheet.exitSelected) {
        await tester.tap(
          find.byKey(const ValueKey('exit-picker:🇺🇸 美国 · 02:🇺🇸 洛杉矶住宅')),
        );
        for (var index = 0; index < 8; index++) {
          await tester.pump(const Duration(milliseconds: 50));
        }
      }
    case null:
      break;
  }

  // Park a mouse in a corner so no control keeps the hover tint of the tap
  // that opened it.
  final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
  await mouse.addPointer(location: const Offset(1, 1));
  addTearDown(mouse.removePointer);
  await mouse.moveTo(const Offset(1, 1));
  await tester.pump(const Duration(milliseconds: 400));

  final boundary = tester.renderObject<RenderRepaintBoundary>(
    find.byKey(_screenKey),
  );
  final image = await tester.runAsync(() => boundary.toImage(pixelRatio: 1));
  if (image == null) throw StateError('Could not render $filename');
  final png = await tester.runAsync(
    () => image.toByteData(format: ui.ImageByteFormat.png),
  );
  image.dispose();
  if (png == null) throw StateError('Could not encode $filename');
  await tester.runAsync(
    () => File(
      '$_acceptDirectory/$filename',
    ).writeAsBytes(png.buffer.asUint8List(), flush: true),
  );
  await tester.pumpWidget(const SizedBox.shrink());
  debugDefaultTargetPlatformOverride = null;
}

class _GrantedSystemAction extends SystemAction {
  @override
  Future<bool> isInstalledAppsPermissionGranted() async => true;
}

class _DeniedSystemAction extends SystemAction {
  @override
  Future<bool> isInstalledAppsPermissionGranted() async => false;
}

Future<void> _pumpSheet(WidgetTester tester) async {
  for (var index = 0; index < 24; index++) {
    await tester.pump(const Duration(milliseconds: 50));
  }
}

Future<void> _loadFonts(WidgetTester tester) async {
  if (_fontsLoaded) return;
  await loadFidelityFonts(tester);
  await _loadFont(
    tester,
    FontFamily.jetBrainsMono.value,
    'assets/fonts/JetBrainsMono-Regular.ttf',
  );
  _fontsLoaded = true;
}

Future<void> _loadFont(WidgetTester tester, String family, String path) async {
  final font = await tester.runAsync(() => File(path).readAsBytes());
  if (font == null) {
    throw StateError('The acceptance font fixture $path is missing');
  }
  final loader = FontLoader(family)
    ..addFont(Future<ByteData>.value(ByteData.sublistView(font)));
  await tester.runAsync(loader.load);
}

class _RulesHost extends StatelessWidget {
  const _RulesHost({required this.desktop, required this.macOS});

  final bool desktop;
  final bool macOS;

  @override
  Widget build(BuildContext context) {
    // A phone pushes the page over the dock; a desktop keeps the sidebar.
    final navigator = _navigator();
    if (!desktop) return navigator;
    return Surface(
      color: SurfaceLevel.page.colorOf(context.colorScheme),
      child: fidelityDesktopShell(macOS: macOS, child: navigator),
    );
  }

  Widget _navigator() => Navigator(
    onGenerateRoute: (_) => PageRouteBuilder<void>(
      transitionDuration: Duration.zero,
      reverseTransitionDuration: Duration.zero,
      pageBuilder: (_, _, _) => const CustomRoutingView(),
    ),
    onGenerateInitialRoutes: (navigator, initialRoute) => <Route<dynamic>>[
      PageRouteBuilder<dynamic>(
        transitionDuration: Duration.zero,
        reverseTransitionDuration: Duration.zero,
        pageBuilder: (_, _, _) => const SizedBox.expand(),
      ),
      PageRouteBuilder<dynamic>(
        transitionDuration: Duration.zero,
        reverseTransitionDuration: Duration.zero,
        pageBuilder: (_, _, _) => const CustomRoutingView(),
      ),
    ],
  );
}
