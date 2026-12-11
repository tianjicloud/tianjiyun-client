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
import 'package:fl_clash/views/proxies/custom_routing/custom_routing_view.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:prism_ui/theme_data.dart' show ThemeMode;

import '../helpers/test_app.dart';

const _acceptDirectory = 'build/_tmp/accept';
const _regularFontPath = 'build/_tmp/fonts/NotoSansCJK-Regular.ttc';
const _boldFontPath = 'build/_tmp/fonts/NotoSansCJK-Bold.ttc';
const _screenKey = ValueKey('rules-acceptance-capture');
const _runScreenshots = bool.fromEnvironment(
  'RUN_RULES_ACCEPTANCE_SCREENSHOTS',
);
const _probe = 'https://probe.invalid/204';
const _fontFamily = 'Noto Sans CJK SC';

const _regionGroups = <Group>[
  Group(
    name: '🇺🇸 美国',
    type: GroupType.URLTest,
    all: [
      Proxy(name: 'US - 1', type: 'ss'),
      Proxy(name: 'US - 2', type: 'ss'),
    ],
  ),
  Group(
    name: '🇯🇵 日本',
    type: GroupType.URLTest,
    all: [
      Proxy(name: 'JP - 1', type: 'ss'),
      Proxy(name: 'JP - 2', type: 'ss'),
    ],
  ),
  Group(
    name: '🇭🇰 香港',
    type: GroupType.URLTest,
    all: [
      Proxy(name: 'HK - 1', type: 'ss'),
      Proxy(name: 'HK - 2', type: 'ss'),
    ],
  ),
  Group(
    name: '🇸🇬 新加坡',
    type: GroupType.URLTest,
    all: [
      Proxy(name: 'SG - 1', type: 'ss'),
      Proxy(name: 'SG - 2', type: 'ss'),
    ],
  ),
];

const _residentialGroup = Group(
  name: tianjiResidentialRootName,
  type: GroupType.Selector,
  all: [
    Proxy(name: '🇯🇵 东京家宽 · 01', type: 'selector'),
    Proxy(name: '🇯🇵 东京家宽 · 02', type: 'selector'),
    Proxy(name: '🇺🇸 洛杉矶家宽 · 01', type: 'selector'),
    Proxy(name: '🇺🇸 洛杉矶家宽 · 02', type: 'selector'),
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
    Proxy(name: 'US - 1', type: 'ss'),
    Proxy(name: 'JP - 1', type: 'ss'),
  ],
);

const _groups = <Group>[..._regionGroups, _residentialGroup, _moreGroup];

const _delays = <String, int?>{
  'US - 1': 162,
  'US - 2': 190,
  'JP - 1': 37,
  'JP - 2': 66,
  'HK - 1': 42,
  'HK - 2': 71,
  'SG - 1': 159,
  'SG - 2': 201,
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
    'preset:claude': const ['🇺🇸 美国'],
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
}

enum _OpenSheet { add, exit }

void _addCase(
  String description, {
  required Size size,
  required bool desktop,
  required bool dark,
  required TargetPlatform platform,
  required String filename,
  _OpenSheet? open,
  bool tunEnabled = false,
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
      currentProfileProvider.overrideWithValue(_appleProfile),
      siteRulesProvider.overrideWithBuild(
        (_, _) => const SiteRulesData(_siteRules),
      ),
      patchClashConfigProvider.overrideWithBuild(
        (_, _) => PatchClashConfig(tun: Tun(enable: tunEnabled)),
      ),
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
            child: const _RulesHost(),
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
      await tester.pump();
      await tester.tap(find.text('Gemini'));
      await tester.pump();
    case _OpenSheet.exit:
      await tester.ensureVisible(find.text('Claude'));
      await tester.tap(find.text('Claude'));
      await _pumpSheet(tester);
      expect(find.text(l10n.customRoutingChooseExit('Claude')), findsOneWidget);
    case null:
      break;
  }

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

Future<void> _pumpSheet(WidgetTester tester) async {
  for (var index = 0; index < 24; index++) {
    await tester.pump(const Duration(milliseconds: 50));
  }
}

Future<void> _loadFonts(WidgetTester tester) async {
  if (_fontsLoaded) return;
  final regular = await tester.runAsync(
    () => File(_regularFontPath).readAsBytes(),
  );
  final bold = await tester.runAsync(() => File(_boldFontPath).readAsBytes());
  if (regular == null || bold == null) {
    throw StateError('The acceptance font fixtures are missing');
  }
  final regularLoader = FontLoader(_fontFamily)
    ..addFont(Future<ByteData>.value(ByteData.sublistView(regular)));
  await tester.runAsync(regularLoader.load);
  final boldLoader = FontLoader('$_fontFamily Bold')
    ..addFont(Future<ByteData>.value(ByteData.sublistView(bold)));
  await tester.runAsync(boldLoader.load);
  _fontsLoaded = true;
}

class _RulesHost extends StatelessWidget {
  const _RulesHost();

  @override
  Widget build(BuildContext context) => Navigator(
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
