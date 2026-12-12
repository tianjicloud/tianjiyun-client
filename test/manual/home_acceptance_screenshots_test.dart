import 'dart:io';
import 'dart:ui' as ui;

import 'package:fl_clash/common/residential.dart';
import 'package:fl_clash/common/service_probe.dart';
import 'package:fl_clash/common/system.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/manager/theme_manager.dart';
import 'package:fl_clash/models/models.dart';
import 'package:fl_clash/providers/ip_quality.dart';
import 'package:fl_clash/providers/outbound_ip.dart';
import 'package:fl_clash/providers/providers.dart';
import 'package:fl_clash/providers/routed_probe.dart';
import 'package:fl_clash/ui/icons/icons.dart';
import 'package:fl_clash/views/dashboard/business.dart';
import 'package:fl_clash/views/dashboard/business_dashboard_edit_page.dart';
import 'package:fl_clash/views/dashboard/widgets/tun_fallback_notice.dart';
import 'package:fl_clash/widgets/business_navigation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:prism_ui/prism_ui.dart';

import '../helpers/preferences.dart' as preferences;
import '../helpers/test_app.dart';

const _acceptanceDirectory = 'build/_tmp/accept';
const _screenKey = ValueKey('home-acceptance-capture');
const _runAcceptanceScreenshots = bool.fromEnvironment(
  'RUN_HOME_ACCEPTANCE_SCREENSHOTS',
);
const _probeUrl = 'https://home.invalid/ping';
const _lineGroup = '线路';
const _selectedGroup = '指定节点';
const _automaticGroup = '自动选择';
const _lineName = '🇯🇵 东京 · 10';
const _groups = [
  Group(
    name: _lineGroup,
    type: GroupType.Selector,
    testUrl: _probeUrl,
    all: [
      Proxy(name: _selectedGroup, type: 'selector'),
      Proxy(name: 'HK · 香港家宽 · 1.50x', type: 'anytls'),
      Proxy(name: 'SG · 新加坡 01 · 1.00x', type: 'anytls'),
      Proxy(name: 'US · 洛杉矶住宅 · 1.50x', type: 'anytls'),
    ],
  ),
  Group(
    name: _selectedGroup,
    type: GroupType.Selector,
    testUrl: _probeUrl,
    all: [Proxy(name: _automaticGroup, type: 'url-test')],
  ),
  Group(
    name: _automaticGroup,
    type: GroupType.URLTest,
    now: _lineName,
    testUrl: _probeUrl,
    all: [Proxy(name: _lineName, type: 'anytls')],
  ),
];

Profile _profile({required DateTime expire}) => Profile(
  id: 1,
  type: ProfileType.url,
  label: 'Tianji',
  url: 'https://sub1.tianjiyun.org/s/home',
  autoUpdateDuration: Duration.zero,
  currentGroupName: _lineGroup,
  selectedMap: const {
    _lineGroup: _selectedGroup,
    _selectedGroup: _automaticGroup,
  },
  subscriptionInfo: SubscriptionInfo(
    upload: 20 * 1024 * 1024 * 1024,
    download: (26.7 * 1024 * 1024 * 1024).round(),
    total: 200 * 1024 * 1024 * 1024,
    expire: expire.millisecondsSinceEpoch ~/ 1000,
  ),
);

const _residential = ResidentialPolicy(
  profileId: 1,
  fingerprint: 'home',
  configuredExit: null,
  selectedExit: null,
  active: false,
  rootAvailable: true,
  choices: [],
  catalogReady: true,
);

const _inactiveScene = ScenePolicy(
  available: false,
  current: null,
  suspended: false,
);

const _verifiedProbe = RoutedProbeState<String, IpInfo>({
  routedOutbound: ProbeEntry(
    phase: ProbePhase.fresh,
    value: IpInfo(ip: '60.66.1.43', countryCode: 'JP', city: 'Tokyo'),
  ),
});

class _ScreenshotProbe extends OutboundIpProbe {
  @override
  RoutedProbeState<String, IpInfo> build() => _verifiedProbe;

  @override
  void watch(String target) {}

  @override
  void unwatch(String target) {}
}

class _FailedScreenshotProbe extends OutboundIpProbe {
  @override
  RoutedProbeState<String, IpInfo> build() => const RoutedProbeState({
    routedOutbound: ProbeEntry(phase: ProbePhase.failed),
  });

  @override
  void watch(String target) {}

  @override
  void unwatch(String target) {}
}

class _HotKeys extends HotKeyActions {
  @override
  List<HotKeyAction> build() => [
    HotKeyAction(
      action: HotAction.start,
      key: PhysicalKeyboardKey.keyT.usbHidUsage,
      modifiers: const {KeyboardModifier.control, KeyboardModifier.shift},
    ),
  ];
}

var _fontsLoaded = false;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final farExpiry = DateTime(2028, 1, 2);
  final soonExpiry = DateTime.now().add(const Duration(days: 5, hours: 1));
  final expired = DateTime.now().subtract(const Duration(days: 1));

  _case(
    'HomeDark',
    size: const Size(390, 844),
    desktop: false,
    dark: true,
    filename: 'home-phone-dark.png',
    profile: _profile(expire: farExpiry),
  );
  _case(
    'HomeLight',
    size: const Size(390, 844),
    desktop: false,
    dark: false,
    filename: 'home-exit-phone-light.png',
    profile: _profile(expire: farExpiry),
  );
  _case(
    'phone off',
    size: const Size(390, 844),
    desktop: false,
    dark: true,
    filename: 'home-phone-off.png',
    profile: _profile(expire: farExpiry),
    started: false,
  );
  _case(
    'HomeWin',
    size: const Size(1280, 800),
    desktop: true,
    dark: false,
    filename: 'home-exit-windows.png',
    profile: _profile(expire: farExpiry),
    sidebar: _SidebarMode.expanded,
  );
  _case(
    'HomeMac',
    size: const Size(1280, 800),
    desktop: true,
    dark: true,
    filename: 'home-exit-macos.png',
    profile: _profile(expire: farExpiry),
    sidebar: _SidebarMode.expanded,
  );
  _case(
    'HomeWinExitIpFailed',
    size: const Size(1280, 800),
    desktop: true,
    dark: false,
    filename: 'home-exit-probe-failed.png',
    profile: _profile(expire: farExpiry),
    failedProbe: true,
    sidebar: _SidebarMode.expanded,
  );
  _case(
    'HomeWinOff',
    size: const Size(1280, 800),
    desktop: true,
    dark: false,
    filename: 'home-windows-off.png',
    profile: _profile(expire: farExpiry),
    started: false,
    sidebar: _SidebarMode.collapsed,
  );
  _case(
    'EditCards',
    size: const Size(390, 844),
    desktop: false,
    dark: true,
    filename: 'home-edit-phone.png',
    profile: _profile(expire: farExpiry),
    editor: true,
  );
  _case(
    'EditCardsWin',
    size: const Size(1280, 800),
    desktop: true,
    dark: false,
    filename: 'home-edit-windows.png',
    profile: _profile(expire: farExpiry),
    editor: true,
    sidebar: _SidebarMode.expanded,
  );
  _case(
    'HomeExpired',
    size: const Size(390, 844),
    desktop: false,
    dark: true,
    filename: 'home-phone-expired.png',
    profile: _profile(expire: expired),
    started: false,
  );
  _case(
    'HomeSoon',
    size: const Size(390, 844),
    desktop: false,
    dark: false,
    filename: 'home-phone-soon.png',
    profile: _profile(expire: soonExpiry),
  );
  _case(
    'HomeTunWin',
    size: const Size(1280, 800),
    desktop: true,
    dark: false,
    filename: 'home-windows-tun.png',
    profile: _profile(expire: farExpiry),
    sidebar: _SidebarMode.expanded,
    tunNotice: true,
  );
}

enum _SidebarMode { none, collapsed, expanded }

void _case(
  String description, {
  required Size size,
  required bool desktop,
  required bool dark,
  required String filename,
  required Profile profile,
  bool started = true,
  bool editor = false,
  bool failedProbe = false,
  bool tunNotice = false,
  _SidebarMode sidebar = _SidebarMode.none,
}) {
  testWidgets(
    description,
    (tester) async {
      await _render(
        tester,
        size: size,
        desktop: desktop,
        dark: dark,
        filename: filename,
        profile: profile,
        started: started,
        failedProbe: failedProbe,
        editor: editor,
        tunNotice: tunNotice,
        sidebar: sidebar,
      );
    },
    skip: !_runAcceptanceScreenshots,
    timeout: const Timeout(Duration(seconds: 300)),
  );
}

Future<void> _render(
  WidgetTester tester, {
  required Size size,
  required bool desktop,
  required bool dark,
  required String filename,
  required Profile profile,
  required bool started,
  required bool failedProbe,
  required bool editor,
  required bool tunNotice,
  required _SidebarMode sidebar,
}) async {
  await _loadFonts(tester);
  // Automated tests paint BoxShadow without its blur by default, which turns
  // the floating switch's soft glow into what reads as a second circle.
  debugDisableShadows = false;
  await preferences.mockPreferences();
  await tester.runAsync(
    () => Directory(_acceptanceDirectory).create(recursive: true),
  );
  final container = ProviderContainer(
    overrides: [
      if (tunNotice) showTunFallbackNoticeProvider.overrideWithValue(true),
      currentProfileProvider.overrideWithValue(profile),
      groupsProvider.overrideWithBuild((_, _) => _groups),
      currentGroupsStateProvider.overrideWithValue(
        const GroupsState(value: _groups),
      ),
      selectedProxyNameProvider(_lineGroup).overrideWithValue(_selectedGroup),
      delayDataSourceProvider.overrideWithBuild(
        (_, _) => const {
          _probeUrl: {
            _lineName: 37,
            'HK · 香港家宽 · 1.50x': 42,
            'SG · 新加坡 01 · 1.00x': 159,
            'US · 洛杉矶住宅 · 1.50x': 342,
          },
        },
      ),
      realTestUrlProvider().overrideWithValue(_probeUrl),
      tianjiApiEnabledProvider.overrideWithValue(false),
      residentialPolicyProvider.overrideWithValue(_residential),
      scenePolicyProvider.overrideWithValue(_inactiveScene),
      coreStatusProvider.overrideWithValue(
        started ? CoreStatus.connected : CoreStatus.disconnected,
      ),
      isStartProvider.overrideWithValue(started),
      runTimeProvider.overrideWithValue(8064000),
      suspendProvider.overrideWithValue(false),
      if (started)
        outboundIpProbeProvider.overrideWith(
          failedProbe ? _FailedScreenshotProbe.new : _ScreenshotProbe.new,
        ),
      ipQualityProvider.overrideWith(
        (_, _) async => const IpQuality(
          ip: '60.66.1.43',
          source: IpQualitySource.identMe,
          type: IpType.residential,
        ),
      ),
      desktopTakeoverProvider.overrideWithValue(DesktopTakeover.tun),
      vpnSettingProvider.overrideWithBuild(
        (_, _) => const VpnProps(enable: true),
      ),
      hotKeyActionsProvider.overrideWith(_HotKeys.new),
    ],
  );
  container.read(viewSizeProvider.notifier).value = size;
  if (started) {
    container
        .read(trafficsProvider.notifier)
        .addTraffic(const Traffic(down: 2516582, up: 319488));
  }
  container
      .read(appSettingProvider.notifier)
      .update((state) => state.copyWith(hideIp: false));
  system.isDesktopOverride = desktop;
  system.isAndroidOverride = !desktop;
  addTearDown(() {
    system.isDesktopOverride = null;
    system.isAndroidOverride = null;
  });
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
            theme: watchAppTheme(ref, Brightness.light).copyWith(
              fontFamily: 'Noto Sans CJK SC',
              fontFamilyFallback: const ['Acceptance fallback'],
            ),
            darkTheme: watchAppTheme(ref, Brightness.dark).copyWith(
              fontFamily: 'Noto Sans CJK SC',
              fontFamilyFallback: const ['Acceptance fallback'],
            ),
            themeMode: dark ? ThemeMode.dark : ThemeMode.light,
            debugShowCheckedModeBanner: false,
            child: _frame(desktop: desktop, editor: editor, sidebar: sidebar),
          ),
        ),
      ),
    ),
  );
  await tester.pump(const Duration(milliseconds: 500));
  await tester.pump();
  await _precacheBrand(tester);

  if (editor) {
    expect(find.textContaining('首页卡片'), findsWidgets);
    expect(find.text('固定在顶部'), findsOneWidget);
  } else if (desktop) {
    expect(find.text('首页'), findsWidgets);
  } else {
    expect(find.text('天机云'), findsOneWidget);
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
      '$_acceptanceDirectory/$filename',
    ).writeAsBytes(png.buffer.asUint8List(), flush: true),
  );
  debugDisableShadows = true;
  await tester.pumpWidget(const SizedBox.shrink());
  container.dispose();
}

Widget _frame({
  required bool desktop,
  required bool editor,
  required _SidebarMode sidebar,
}) {
  final content = editor
      ? const BusinessDashboardEditPage()
      : BusinessDashboardView(
          platform: desktop ? SupportPlatform.Windows : SupportPlatform.Android,
        );
  if (!desktop) {
    if (editor) return content;
    return _PhoneShell(child: content);
  }
  if (sidebar == _SidebarMode.none) return content;
  return _DesktopShell(
    expanded: sidebar == _SidebarMode.expanded,
    child: content,
  );
}

class _DesktopShell extends StatelessWidget {
  const _DesktopShell({required this.expanded, required this.child});

  final bool expanded;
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
        BusinessNavigationSidebar(
          items: _items,
          currentIndex: 0,
          expanded: expanded,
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

class _PhoneShell extends StatelessWidget {
  const _PhoneShell({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    const items = [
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
    ];
    return Builder(
      builder: (context) => Stack(
        children: [
          Positioned.fill(
            child: BottomInsetScope(
              inset: BusinessNavigationDock.insetOf(context),
              child: child,
            ),
          ),
          const Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: BusinessNavigationDock(
              items: items,
              selectedIndex: 0,
              onSelected: _ignoreIndex,
            ),
          ),
        ],
      ),
    );
  }

  static Widget _emptyBuilder(BuildContext context) => const SizedBox.shrink();

  static void _ignoreIndex(int index) {}
}

Future<void> _loadFonts(WidgetTester tester) async {
  if (_fontsLoaded) return;
  if (!Platform.isLinux) {
    throw UnsupportedError('The manual screenshot test expects Linux Noto CJK');
  }
  const fontPath = 'test/manual/assets/NotoSansCJKSC-Acceptance.ttf';
  final bytes = await tester.runAsync(() => File(fontPath).readAsBytes());
  if (bytes == null) throw StateError('Could not read $fontPath');
  final loader = FontLoader('Noto Sans CJK SC')
    ..addFont(Future<ByteData>.value(ByteData.sublistView(bytes)));
  await tester.runAsync(loader.load);
  // The subset omits the em dash the home metrics use; Roboto fills it in.
  for (final name in ['Regular', 'Bold']) {
    final file = File(
      '${Platform.environment['HOME']}/flutter/bin/cache/artifacts/'
      'material_fonts/Roboto-$name.ttf',
    );
    final roboto = await tester.runAsync(file.readAsBytes);
    if (roboto == null) throw StateError('Could not read $file');
    final fallback = FontLoader('Acceptance fallback')
      ..addFont(Future<ByteData>.value(ByteData.sublistView(roboto)));
    await tester.runAsync(fallback.load);
  }
  _fontsLoaded = true;
}

Future<void> _precacheBrand(WidgetTester tester) async {
  final finder = find.byType(BusinessDashboardView).evaluate().isNotEmpty
      ? find.byType(BusinessDashboardView)
      : find.byType(BusinessDashboardEditPage);
  final context = tester.element(finder.first);
  final ratio = MediaQuery.devicePixelRatioOf(context);
  await tester.runAsync(() async {
    for (final size in const [28.0, 30.0, 34.0]) {
      final pixels = (size * ratio).round();
      await precacheImage(
        ResizeImage(
          const AssetImage('assets/images/icon.png'),
          width: pixels,
          height: pixels,
        ),
        context,
      );
    }
  });
  await tester.pump();
}
