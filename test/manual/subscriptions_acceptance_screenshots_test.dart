import 'dart:io';
import 'dart:ui' as ui;

import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/common/residential.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/manager/theme_manager.dart';
import 'package:fl_clash/models/models.dart';
import 'package:fl_clash/providers/providers.dart';
import 'package:fl_clash/state.dart';
import 'package:fl_clash/ui/icons/icons.dart';
import 'package:fl_clash/views/account/account_view.dart';
import 'package:fl_clash/views/profiles/profiles.dart';
import 'package:fl_clash/widgets/business_navigation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:prism_ui/prism_ui.dart';

import '../helpers/test_app.dart';
import '../helpers/test_profiles.dart';
import '../helpers/traffic_stats_store.dart';

const _acceptanceDirectory = 'build/_tmp/accept';
const _screenKey = ValueKey('subscriptions-acceptance-capture');
const _runAcceptanceScreenshots = bool.fromEnvironment(
  'RUN_SUBSCRIPTIONS_ACCEPTANCE_SCREENSHOTS',
);
const _runAcceptanceTimeout = Timeout(Duration(seconds: 300));
const _subscriptionUrl = 'https://sub1.tianjiyun.org/s/acceptance_subscription';
const _gigabyte = 1024 * 1024 * 1024;
const _supportLinks = RemoteSupportLinks(
  telegram: 'https://t.me/tianjiyun_support',
  email: 'support@tianjiyun.org',
  renewUrl: 'https://tianjiyun.org/renew',
);
var _chineseFontLoaded = false;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() {
    globalState.appEnv = 'dev';
    globalState.packageInfo = PackageInfo(
      appName: 'TianjiCloud',
      packageName: 'org.tianjiyun.app',
      version: '0.9.104',
      buildNumber: '1',
    );
  });

  _addScreenshotCase(
    'subscriptions phone light',
    size: const Size(390, 844),
    mode: ViewMode.mobile,
    dark: false,
    page: _Page.subscriptions,
    filename: 'subscriptions-phone.png',
  );
  _addScreenshotCase(
    'subscriptions menu dark',
    size: const Size(390, 844),
    mode: ViewMode.mobile,
    dark: true,
    page: _Page.subscriptions,
    openMenu: true,
    filename: 'subscriptions-menu.png',
  );
  _addScreenshotCase(
    'subscriptions windows light',
    size: const Size(1280, 800),
    mode: ViewMode.desktop,
    dark: false,
    page: _Page.subscriptions,
    filename: 'subscriptions-win.png',
  );
  _addScreenshotCase(
    'mine unbound light',
    size: const Size(390, 844),
    mode: ViewMode.mobile,
    dark: false,
    page: _Page.account,
    profile: _ProfileKind.unbound,
    dock: true,
    filename: 'mine-unbound.png',
  );
  _addScreenshotCase(
    'mine expired dark',
    size: const Size(390, 844),
    mode: ViewMode.mobile,
    dark: true,
    page: _Page.account,
    profile: _ProfileKind.expired,
    dock: true,
    filename: 'mine-expired.png',
  );
  _addScreenshotCase(
    'floating navigation phone',
    size: const Size(390, 844),
    mode: ViewMode.mobile,
    dark: false,
    page: _Page.account,
    dock: true,
    safeBottom: 34,
    filename: 'nav-floating.png',
  );
}

enum _Page { subscriptions, account }

enum _ProfileKind { active, expired, unbound }

void _addScreenshotCase(
  String description, {
  required Size size,
  required ViewMode mode,
  required bool dark,
  required _Page page,
  required String filename,
  _ProfileKind profile = _ProfileKind.active,
  bool openMenu = false,
  bool dock = false,
  double safeBottom = 0,
}) {
  testWidgets(
    description,
    (tester) async {
      await _renderCase(
        tester,
        size: size,
        mode: mode,
        dark: dark,
        page: page,
        profile: profile,
        openMenu: openMenu,
        dock: dock,
        safeBottom: safeBottom,
        filename: filename,
      );
    },
    skip: !_runAcceptanceScreenshots,
    timeout: _runAcceptanceTimeout,
  );
}

Future<void> _renderCase(
  WidgetTester tester, {
  required Size size,
  required ViewMode mode,
  required bool dark,
  required _Page page,
  required _ProfileKind profile,
  required bool openMenu,
  required bool dock,
  required double safeBottom,
  required String filename,
}) async {
  await _loadChineseFont(tester);
  await tester.runAsync(
    () => Directory(_acceptanceDirectory).create(recursive: true),
  );
  final now = DateTime.now();
  final current = switch (profile) {
    _ProfileKind.unbound => null,
    _ProfileKind.active => _tianjiProfile(
      lastUpdate: now.subtract(const Duration(minutes: 10)),
      expire: DateTime(2028, 1, 2),
      used: (46.7 * _gigabyte).round(),
    ),
    _ProfileKind.expired => _tianjiProfile(
      lastUpdate: now.subtract(const Duration(minutes: 10)),
      expire: now.subtract(const Duration(days: 1)),
      used: 200 * _gigabyte,
    ),
  };
  final others = page == _Page.subscriptions && current != null
      ? [
          Profile.normal(
            label: '天机云 · 月付（旧）',
            url: 'https://sub1.tianjiyun.org/s/legacy_subscription',
          ).copyWith(
            subscriptionInfo: SubscriptionInfo(
              total: 100 * _gigabyte,
              expire: DateTime(2026, 11, 30).millisecondsSinceEpoch ~/ 1000,
            ),
          ),
          Profile.normal(
            label: '家里的备用订阅',
            url: 'https://sub1.tianjiyun.org/s/home_subscription',
          ).copyWith(lastUpdateDate: now.subtract(const Duration(days: 3))),
        ]
      : const <Profile>[];
  final container = ProviderContainer(
    overrides: [
      idleTrafficStatsOverride(),
      remoteSupportLinksProvider.overrideWithValue(_supportLinks),
      viewModeProvider.overrideWithValue(mode),
      subscriptionUpdateIntervalProvider.overrideWith((ref, id) async => 6),
      profilesProvider.overrideWith(() => TestProfiles([?current, ...others])),
      currentProfileIdProvider.overrideWithBuild((_, _) => current?.id),
    ],
  );
  addTearDown(container.dispose);
  globalState.container = container;
  container.read(viewSizeProvider.notifier).value = size;

  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  addTearDown(tester.view.resetPadding);
  tester.view
    ..physicalSize = size
    ..devicePixelRatio = 1
    ..padding = FakeViewPadding(bottom: safeBottom);

  final content = switch (page) {
    _Page.subscriptions =>
      mode == ViewMode.mobile
          ? _pushed(const ProfilesView())
          : const ProfilesView(),
    _Page.account => const AccountView(),
  };
  final body = dock
      ? Stack(
          children: [
            Positioned.fill(child: content),
            const Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: _AcceptanceDock(),
            ),
          ],
        )
      : content;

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
            child: Builder(
              builder: (innerContext) => ColoredBox(
                color: SurfaceLevel.page.colorOf(innerContext.colorScheme),
                child: mode == ViewMode.desktop
                    ? _DesktopShell(child: body)
                    : body,
              ),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pump(const Duration(milliseconds: 700));
  await tester.pump();

  if (openMenu) {
    final l10n = tester.element(find.byType(ProfilesView)).appLocalizations;
    await tester.tap(find.byTooltip(l10n.more));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text(l10n.delete), findsOneWidget);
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
}

Profile _tianjiProfile({
  required DateTime lastUpdate,
  required DateTime expire,
  required int used,
}) {
  final base = Profile.normal(label: 'AI 住宅原生 IP · 年付', url: _subscriptionUrl);
  final fingerprint = resolveTianjiProfile(base)!.fingerprint;
  return base.copyWith(
    lastUpdateDate: lastUpdate,
    overrides: ProfileOverrides(
      residentialExit: 'Tokyo',
      residentialSubscriptionFingerprint: fingerprint,
    ),
    subscriptionInfo: SubscriptionInfo(
      upload: (used * 0.4).round(),
      download: (used * 0.6).round(),
      total: 200 * _gigabyte,
      expire: expire.millisecondsSinceEpoch ~/ 1000,
    ),
  );
}

Widget _pushed(Widget page) {
  return Navigator(
    onGenerateInitialRoutes: (navigator, initialRoute) => [
      PageRouteBuilder<void>(
        pageBuilder: (context, animation, secondaryAnimation) =>
            const SizedBox.shrink(),
      ),
      PageRouteBuilder<void>(
        pageBuilder: (context, animation, secondaryAnimation) => page,
      ),
    ],
  );
}

class _AcceptanceDock extends StatelessWidget {
  const _AcceptanceDock();

  static Widget _builder(BuildContext context) => const SizedBox.shrink();

  @override
  Widget build(BuildContext context) {
    return BusinessNavigationDock(
      items: const [
        NavigationItem(
          glyph: AppGlyphs.dashboard,
          label: PageLabel.dashboard,
          builder: _builder,
        ),
        NavigationItem(
          glyph: AppGlyphs.proxies,
          label: PageLabel.proxies,
          builder: _builder,
        ),
        NavigationItem(
          glyph: AppGlyphs.account,
          label: PageLabel.account,
          builder: _builder,
        ),
      ],
      selectedIndex: 2,
      onSelected: (_) {},
    );
  }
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
  final font = await tester.runAsync(() => File(fontPath).readAsBytes());
  if (font == null) throw StateError('Could not load Noto Sans CJK SC');
  final loader = FontLoader('Noto Sans CJK SC')
    ..addFont(Future<ByteData>.value(ByteData.sublistView(font)));
  await tester.runAsync(loader.load);
  const monoPath = 'assets/fonts/JetBrainsMono-Regular.ttf';
  final mono = await tester.runAsync(() => File(monoPath).readAsBytes());
  if (mono == null) throw StateError('Could not load JetBrains Mono');
  final monoLoader = FontLoader('JetBrainsMono')
    ..addFont(Future<ByteData>.value(ByteData.sublistView(mono)));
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
  Widget build(BuildContext context) {
    return Row(
      children: [
        const BusinessNavigationSidebar(
          items: _items,
          currentIndex: 2,
          expanded: true,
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
