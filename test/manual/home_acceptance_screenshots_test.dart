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
const _fontDirectory = 'build/_tmp/fonts';
const _screenKey = ValueKey('home-acceptance-capture');
const _runAcceptanceScreenshots = bool.fromEnvironment(
  'RUN_HOME_ACCEPTANCE_SCREENSHOTS',
);
const _probeUrl = 'https://home.invalid/ping';
const _lineGroup = '线路';
const _lineName = 'JP · 东京家宽 · 04 · 0.50x';
const _groups = [
  Group(
    name: _lineGroup,
    type: GroupType.Selector,
    testUrl: _probeUrl,
    all: [
      Proxy(name: _lineName, type: 'anytls'),
      Proxy(name: 'HK · 香港家宽 · 1.50x', type: 'anytls'),
      Proxy(name: 'SG · 新加坡 01 · 1.00x', type: 'anytls'),
      Proxy(name: 'US · 洛杉矶住宅 · 1.50x', type: 'anytls'),
    ],
  ),
];

final _profile = Profile(
  id: 1,
  type: ProfileType.url,
  label: 'Tianji',
  url: 'https://sub1.tianjiyun.org/s/home',
  autoUpdateDuration: Duration.zero,
  currentGroupName: _lineGroup,
  selectedMap: const {_lineGroup: _lineName},
  subscriptionInfo: SubscriptionInfo(
    upload: 20 * 1024 * 1024 * 1024,
    download: (26.7 * 1024 * 1024 * 1024).round(),
    total: 200 * 1024 * 1024 * 1024,
    expire:
        DateTime(2028, 1, 2).millisecondsSinceEpoch ~/ 1000,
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

  _addCase(
    'phone light home',
    size: const Size(390, 844),
    desktop: false,
    dark: false,
    filename: 'home-phone-light.png',
  );
  _addCase(
    'phone dark home',
    size: const Size(390, 844),
    desktop: false,
    dark: true,
    filename: 'home-phone-dark.png',
  );
  _addCase(
    'windows light home',
    size: const Size(1280, 800),
    desktop: true,
    dark: false,
    filename: 'home-windows-light.png',
  );
  _addCase(
    'macos dark home',
    size: const Size(1280, 800),
    desktop: true,
    dark: true,
    filename: 'home-macos-dark.png',
  );
}

void _addCase(
  String description, {
  required Size size,
  required bool desktop,
  required bool dark,
  required String filename,
}) {
  testWidgets(description, (tester) async {
    await _render(
      tester,
      size: size,
      desktop: desktop,
      dark: dark,
      filename: filename,
    );
  }, skip: !_runAcceptanceScreenshots);
}

Future<void> _render(
  WidgetTester tester, {
  required Size size,
  required bool desktop,
  required bool dark,
  required String filename,
}) async {
  await _loadFonts(tester);
  await preferences.mockPreferences();
  await tester.runAsync(
    () => Directory(_acceptanceDirectory).create(recursive: true),
  );
  final container = ProviderContainer(
    overrides: [
      currentProfileProvider.overrideWithValue(_profile),
      groupsProvider.overrideWithBuild((_, _) => _groups),
      currentGroupsStateProvider.overrideWithValue(
        const GroupsState(value: _groups),
      ),
      selectedProxyNameProvider(_lineGroup).overrideWithValue(_lineName),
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
      coreStatusProvider.overrideWithValue(CoreStatus.connected),
      isStartProvider.overrideWithValue(true),
      runTimeProvider.overrideWithValue(8064000),
      suspendProvider.overrideWithValue(false),
      outboundIpProbeProvider.overrideWith(_ScreenshotProbe.new),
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
  container.read(trafficsProvider.notifier).addTraffic(
    const Traffic(down: 2516582, up: 319488),
  );
  container.read(appSettingProvider.notifier).update(
    (state) => state.copyWith(hideIp: false),
  );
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
            child: desktop
                ? const BusinessDashboardView(platform: SupportPlatform.Windows)
                : const _PhoneShell(
                    child: BusinessDashboardView(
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
  await _precacheBrand(tester);

  expect(find.text('东京家宽 · 04'), findsWidgets);
  expect(find.text('已连接 · 出口已校验'), findsOneWidget);
  if (desktop) {
    expect(find.text('首页'), findsOneWidget);
    expect(find.text('本次时长'), findsOneWidget);
    expect(find.text('出口 IP'), findsOneWidget);
  } else {
    expect(find.text('天机云'), findsOneWidget);
    expect(
      find.byKey(const ValueKey('home-connect-toggle')),
      findsOneWidget,
    );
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
  await tester.pumpWidget(const SizedBox.shrink());
  container.dispose();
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
    return Stack(
      children: [
        Positioned.fill(
          child: BottomInsetScope(inset: 72, child: child),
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
  for (final name in ['Regular', 'Bold']) {
    final file = File('$_fontDirectory/NotoSansCJK-$name.ttc');
    final bytes = await tester.runAsync(file.readAsBytes);
    if (bytes == null) {
      throw StateError('Could not read $file');
    }
    final loader = FontLoader('Noto Sans CJK SC')
      ..addFont(Future<ByteData>.value(ByteData.sublistView(bytes)));
    await tester.runAsync(loader.load);
  }
  _fontsLoaded = true;
}

Future<void> _precacheBrand(WidgetTester tester) async {
  final context = tester.element(find.byType(BusinessDashboardView).first);
  final ratio = MediaQuery.devicePixelRatioOf(context);
  await tester.runAsync(() async {
    for (final size in const [28.0, 34.0]) {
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
