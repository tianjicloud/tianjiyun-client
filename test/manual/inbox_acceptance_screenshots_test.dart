import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:fl_clash/common/residential.dart';
import 'package:fl_clash/common/service_probe.dart';
import 'package:fl_clash/common/system.dart';
import 'package:fl_clash/core/inbox/inbox_client.dart';
import 'package:fl_clash/core/inbox/inbox_message.dart';
import 'package:fl_clash/core/remote_config/notice_history.dart';
import 'package:fl_clash/core/remote_config/remote_config.dart';
import 'package:fl_clash/core/remote_config/remote_config_client.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/manager/theme_manager.dart';
import 'package:fl_clash/models/models.dart';
import 'package:fl_clash/providers/ip_quality.dart';
import 'package:fl_clash/providers/outbound_ip.dart';
import 'package:fl_clash/providers/providers.dart';
import 'package:fl_clash/providers/routed_probe.dart';
import 'package:fl_clash/state.dart';
import 'package:fl_clash/views/account/account_view.dart';
import 'package:fl_clash/views/dashboard/business.dart';
import 'package:fl_clash/views/dashboard/remote_notice_banner.dart';
import 'package:fl_clash/views/inbox/inbox_list_view.dart';
import 'package:fl_clash/views/inbox/inbox_presenter.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:prism_ui/prism_ui.dart' show ThemeMode;

import '../helpers/preferences.dart' as preferences;

import '../helpers/test_app.dart';
import '../helpers/test_profiles.dart';
import '../helpers/traffic_stats_store.dart';
import 'fidelity_shell.dart';

const _shotsDirectory = 'build/inbox-shots';
const _screenKey = ValueKey('inbox-acceptance-capture');
const _runScreenshots = bool.fromEnvironment(
  'RUN_INBOX_ACCEPTANCE_SCREENSHOTS',
);
const _phoneSize = Size(390, 844);
const _desktopSize = Size(1280, 800);
var _chineseFontLoaded = false;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() {
    globalState.packageInfo = PackageInfo(
      appName: 'TianjiCloud',
      packageName: 'org.tianjiyun.app',
      version: '0.9.105',
      buildNumber: '1',
    );
  });

  _addHomeCase(
    'phone light gift banner',
    filename: 'inbox-phone-home-banner.png',
  );
  _addHomeCase(
    'phone light warning banner compare',
    filename: 'notice-phone-home-banner-compare.png',
    config: _warningConfig(),
    history: _warningHistory(),
  );
  _addCase(
    'phone light message detail',
    size: _phoneSize,
    mode: ViewMode.mobile,
    dark: false,
    macOS: false,
    filename: 'inbox-phone-detail.png',
    page: (context) => const InboxListView(),
    overlay: _Overlay.detail,
  );
  _addCase(
    'phone light message list',
    size: _phoneSize,
    mode: ViewMode.mobile,
    dark: false,
    macOS: false,
    filename: 'inbox-phone-list.png',
    page: (context) => const InboxListView(),
  );
  _addCase(
    'phone light notices tab',
    size: _phoneSize,
    mode: ViewMode.mobile,
    dark: false,
    macOS: false,
    filename: 'inbox-phone-notices.png',
    config: _warningConfig(),
    history: _warningHistory(),
    page: (context) =>
        const InboxListView(initialSection: InboxSection.notices),
  );
  _addCase(
    'phone light mine unread',
    size: _phoneSize,
    mode: ViewMode.mobile,
    dark: false,
    macOS: false,
    filename: 'inbox-phone-mine-unread.png',
    page: (context) => const AccountView(),
  );
  _addCase(
    'windows light message list',
    size: _desktopSize,
    mode: ViewMode.desktop,
    dark: false,
    macOS: false,
    filename: 'inbox-win-list.png',
    page: (context) => const InboxListView(),
  );
  _addCase(
    'windows light notices tab',
    size: _desktopSize,
    mode: ViewMode.desktop,
    dark: false,
    macOS: false,
    filename: 'inbox-win-notices.png',
    config: _warningConfig(),
    history: _warningHistory(),
    page: (context) =>
        const InboxListView(initialSection: InboxSection.notices),
  );
  _addCase(
    'windows light message detail',
    size: _desktopSize,
    mode: ViewMode.desktop,
    dark: false,
    macOS: false,
    filename: 'inbox-win-detail.png',
    page: (context) => const InboxListView(),
    overlay: _Overlay.detail,
  );
  _addCase(
    'macos dark message list',
    size: _desktopSize,
    mode: ViewMode.desktop,
    dark: true,
    macOS: true,
    filename: 'inbox-mac-list.png',
    page: (context) => const InboxListView(),
  );
}

enum _Overlay { none, banner, detail }

List<InboxMessage> _messages() {
  final now = DateTime.now();
  int seconds(Duration ago) => now.subtract(ago).millisecondsSinceEpoch ~/ 1000;
  return [
    InboxMessage(
      id: 'gift-1',
      kind: 'giftcard.received',
      title: '礼品卡已到账',
      body: '¥50.00 已存入账户余额，可在续费或购买套餐时直接抵扣。',
      action: const InboxAction(
        label: '查看余额',
        url: 'https://panel.tianjiyun.org/topup',
      ),
      createdAt: seconds(const Duration(minutes: 40)),
    ),
    InboxMessage(
      id: 'gift-2',
      kind: 'giftcard.received',
      title: '礼品卡已到账',
      body: '¥20.00 已存入账户余额。',
      createdAt: seconds(const Duration(days: 1)),
      read: true,
    ),
    InboxMessage(
      id: 'notice-1',
      title: '账号安全提醒',
      body: '建议定期更换密码，并避免在多个设备间共用同一份订阅链接。',
      createdAt: seconds(const Duration(days: 2)),
      read: true,
    ),
    InboxMessage(
      id: 'notice-2',
      title: '客户端更新说明',
      body: '近期版本优化了线路自动选择与启动速度。',
      createdAt: seconds(const Duration(days: 3)),
      read: true,
    ),
  ];
}

InboxMessage get _activeMessage =>
    _messages().firstWhere((message) => message.action != null);

class _ScreenInboxStore implements InboxStore {
  _ScreenInboxStore(this.cache);

  String? cache;
  String? etag;

  @override
  Future<String?> readCache() async => cache;

  @override
  Future<void> saveCache(String? value) async {
    cache = value;
  }

  @override
  Future<String?> readEtag() async => etag;

  @override
  Future<void> saveEtag(String? value) async {
    etag = value;
  }
}

class _ScreenInboxTransport implements InboxTransport {
  @override
  Future<InboxHttpResponse> fetch({
    required Uri endpoint,
    required String authorization,
    String? etag,
    required Duration timeout,
  }) async {
    return const InboxHttpResponse(statusCode: 304);
  }

  @override
  Future<int> markRead({
    required Uri endpoint,
    required String authorization,
    required Map<String, Object?> body,
    required Duration timeout,
  }) async {
    return 200;
  }
}

class _ScreenConfigStore implements RemoteConfigStore {
  _ScreenConfigStore([this.history = const []]);

  List<NoticeRecord> history;

  @override
  Future<StoredRemoteConfigEnvelope?> readEnvelope() async => null;

  @override
  Future<void> saveEnvelope(StoredRemoteConfigEnvelope envelope) async {}

  @override
  Future<Set<String>> readDismissedNoticeIds() async => {};

  @override
  Future<void> saveDismissedNoticeIds(Set<String> ids) async {}

  @override
  Future<Set<String>> readSeenCriticalNoticeIds() async => {};

  @override
  Future<void> saveSeenCriticalNoticeIds(Set<String> ids) async {}

  @override
  Future<List<NoticeRecord>> readNoticeHistory() async => history;

  @override
  Future<void> saveNoticeHistory(List<NoticeRecord> records) async {
    history = records;
  }
}

void _addCase(
  String description, {
  required Size size,
  required ViewMode mode,
  required bool dark,
  required bool macOS,
  required String filename,
  required Widget Function(BuildContext context) page,
  _Overlay overlay = _Overlay.none,
  RemoteConfig config = const RemoteConfig(),
  List<NoticeRecord> history = const [],
}) {
  testWidgets(
    description,
    (tester) async {
      await _renderCase(
        tester,
        size: size,
        mode: mode,
        dark: dark,
        macOS: macOS,
        filename: filename,
        page: page,
        overlay: overlay,
        config: config,
        history: history,
      );
    },
    skip: !_runScreenshots,
    timeout: const Timeout(Duration(seconds: 300)),
  );
}

Future<void> _renderCase(
  WidgetTester tester, {
  required Size size,
  required ViewMode mode,
  required bool dark,
  required bool macOS,
  required String filename,
  required Widget Function(BuildContext context) page,
  required _Overlay overlay,
  required RemoteConfig config,
  required List<NoticeRecord> history,
}) async {
  await _loadChineseFont(tester);
  debugDisableShadows = false;
  await tester.runAsync(
    () => Directory(_shotsDirectory).create(recursive: true),
  );
  final messages = _messages();
  final container = ProviderContainer(
    overrides: [
      remoteConfigProvider.overrideWithBuild((_, _) => config),
      remoteConfigStoreProvider.overrideWithValue(_ScreenConfigStore(history)),
      inboxStoreProvider.overrideWithValue(
        _ScreenInboxStore(_cacheOf(messages)),
      ),
      inboxTransportProvider.overrideWithValue(_ScreenInboxTransport()),
      inboxSessionProvider.overrideWith(
        (ref) async => InboxSession(
          endpoint: Uri.parse(
            'https://sub1.tianjiyun.org/s/tianji-client/inbox',
          ),
          readEndpoint: Uri.parse(
            'https://sub1.tianjiyun.org/s/tianji-client/inbox/read',
          ),
          authorization: () async => 'Bearer token',
          invalidate: () {},
        ),
      ),
      viewModeProvider.overrideWithValue(mode),
      idleTrafficStatsOverride(),
      profilesProvider.overrideWith(() => TestProfiles(const [])),
      currentProfileIdProvider.overrideWithBuild((_, _) => null),
    ],
  );
  addTearDown(container.dispose);
  globalState.container = container;
  container.read(viewSizeProvider.notifier).value = size;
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
            child: Builder(
              builder: (context) {
                final child = _frame(
                  mode: mode,
                  macOS: macOS,
                  child: page(context),
                );
                return switch (overlay) {
                  _Overlay.none => child,
                  _Overlay.banner => Stack(
                    fit: StackFit.expand,
                    children: [child, const RemoteNoticeBanner()],
                  ),
                  _Overlay.detail => _ShowDetailTrigger(
                    message: _activeMessage,
                    child: child,
                  ),
                };
              },
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pump(const Duration(milliseconds: 700));
  await tester.pump(const Duration(milliseconds: 700));
  if (overlay != _Overlay.none) {
    await tester.pumpAndSettle();
  }
  if (overlay == _Overlay.banner) {
    expect(find.text('查看'), findsWidgets);
  }
  if (overlay == _Overlay.detail) {
    expect(find.text('查看余额'), findsWidgets);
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
      '$_shotsDirectory/$filename',
    ).writeAsBytes(png.buffer.asUint8List(), flush: true),
  );
  debugDisableShadows = true;
  await tester.pumpWidget(const SizedBox.shrink());
}

String _cacheOf(List<InboxMessage> messages) {
  return jsonEncode([for (final message in messages) message.toJson()]);
}

Widget _frame({
  required ViewMode mode,
  required bool macOS,
  required Widget child,
}) {
  if (mode == ViewMode.mobile) return fidelityPhoneShell(child: child);
  return fidelityDesktopShell(child: child, macOS: macOS);
}

class _ShowDetailTrigger extends ConsumerStatefulWidget {
  const _ShowDetailTrigger({required this.message, required this.child});

  final InboxMessage message;
  final Widget child;

  @override
  ConsumerState<_ShowDetailTrigger> createState() => _ShowDetailTriggerState();
}

class _ShowDetailTriggerState extends ConsumerState<_ShowDetailTrigger> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      showInboxDetail(context, ref, widget.message);
    });
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

Future<void> _loadChineseFont(WidgetTester tester) async {
  if (_chineseFontLoaded) return;
  const fontPath = 'test/manual/assets/NotoSansCJKSC-Acceptance.ttf';
  final font = await tester.runAsync(() => File(fontPath).readAsBytes());
  if (font == null) {
    throw StateError('The manual screenshot font fixture is missing');
  }
  final loader = FontLoader('Noto Sans CJK SC')
    ..addFont(Future<ByteData>.value(ByteData.sublistView(font)));
  await tester.runAsync(loader.load);
  _chineseFontLoaded = true;
}

const _probeUrl = 'https://home.invalid/ping';
const _lineGroup = '线路';
const _selectedGroup = '指定节点';
const _automaticGroup = '自动选择';
const _lineName = '🇯🇵 东京 · 10';
const _homeGroups = [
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

Profile _homeProfile() => Profile(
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
    expire: DateTime(2028, 1, 2).millisecondsSinceEpoch ~/ 1000,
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
  List<HotKeyAction> build() => [];
}

RemoteConfig _warningConfig() => RemoteConfig(
  notices: [
    RemoteNotice(
      id: 'warning-1',
      level: 'warning',
      title: '部分线路正在维护',
      body: '洛杉矶节点正在维护，期间建议切换到其他线路使用。',
      startsAt:
          DateTime.now()
              .subtract(const Duration(hours: 2))
              .millisecondsSinceEpoch ~/
          1000,
      endsAt:
          DateTime.now().add(const Duration(days: 1)).millisecondsSinceEpoch ~/
          1000,
    ),
  ],
);

List<NoticeRecord> _warningHistory() => [
  NoticeRecord(
    id: 'warning-1',
    level: 'warning',
    title: '部分线路正在维护',
    body: '洛杉矶节点正在维护，期间建议切换到其他线路使用。',
    firstSeenAt: DateTime.now().subtract(const Duration(hours: 2)),
  ),
];

void _addHomeCase(
  String description, {
  required String filename,
  RemoteConfig config = const RemoteConfig(),
  List<NoticeRecord> history = const [],
}) {
  testWidgets(
    description,
    (tester) async {
      await _renderHomeCase(
        tester,
        filename: filename,
        config: config,
        history: history,
      );
    },
    skip: !_runScreenshots,
    timeout: const Timeout(Duration(seconds: 300)),
  );
}

Future<void> _renderHomeCase(
  WidgetTester tester, {
  required String filename,
  required RemoteConfig config,
  required List<NoticeRecord> history,
}) async {
  await _loadChineseFont(tester);
  debugDisableShadows = false;
  await preferences.mockPreferences();
  await tester.runAsync(
    () => Directory(_shotsDirectory).create(recursive: true),
  );
  final messages = _messages();
  final container = ProviderContainer(
    overrides: [
      remoteConfigProvider.overrideWithBuild((_, _) => config),
      remoteConfigStoreProvider.overrideWithValue(_ScreenConfigStore(history)),
      inboxStoreProvider.overrideWithValue(
        _ScreenInboxStore(_cacheOf(messages)),
      ),
      inboxTransportProvider.overrideWithValue(_ScreenInboxTransport()),
      inboxSessionProvider.overrideWith(
        (ref) async => InboxSession(
          endpoint: Uri.parse(
            'https://sub1.tianjiyun.org/s/tianji-client/inbox',
          ),
          readEndpoint: Uri.parse(
            'https://sub1.tianjiyun.org/s/tianji-client/inbox/read',
          ),
          authorization: () async => 'Bearer token',
          invalidate: () {},
        ),
      ),
      viewModeProvider.overrideWithValue(ViewMode.mobile),
      currentProfileProvider.overrideWithValue(_homeProfile()),
      groupsProvider.overrideWithBuild((_, _) => _homeGroups),
      currentGroupsStateProvider.overrideWithValue(
        const GroupsState(value: _homeGroups),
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
      idleTrafficStatsOverride(),
      profilesProvider.overrideWith(() => TestProfiles(const [])),
    ],
  );
  addTearDown(container.dispose);
  globalState.container = container;
  container.read(viewSizeProvider.notifier).value = _phoneSize;
  container
      .read(trafficsProvider.notifier)
      .addTraffic(const Traffic(down: 2516582, up: 319488));
  container
      .read(appSettingProvider.notifier)
      .update((state) => state.copyWith(hideIp: false));
  system.isDesktopOverride = false;
  system.isAndroidOverride = true;
  addTearDown(() {
    system.isDesktopOverride = null;
    system.isAndroidOverride = null;
  });
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  tester.view
    ..physicalSize = _phoneSize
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
            debugShowCheckedModeBanner: false,
            child: fidelityPhoneShell(
              selected: PageLabel.dashboard,
              child: const BusinessDashboardView(
                platform: SupportPlatform.Android,
              ),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pump(const Duration(milliseconds: 700));
  await tester.pump(const Duration(milliseconds: 700));
  await tester.pump(const Duration(milliseconds: 700));
  expect(find.text('查看'), findsWidgets);

  await _capture(tester, filename);
}

Future<void> _capture(WidgetTester tester, String filename) async {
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
      '$_shotsDirectory/$filename',
    ).writeAsBytes(png.buffer.asUint8List(), flush: true),
  );
  debugDisableShadows = true;
  await tester.pumpWidget(const SizedBox.shrink());
}
