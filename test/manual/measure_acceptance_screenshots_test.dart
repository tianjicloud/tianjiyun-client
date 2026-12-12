import 'dart:io';
import 'dart:ui' as ui;

import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/manager/theme_manager.dart';
import 'package:fl_clash/models/models.dart';
import 'package:fl_clash/providers/providers.dart';
import 'package:fl_clash/state.dart';
import 'package:fl_clash/views/connection/requests.dart';
import 'package:fl_clash/views/profiles/profiles.dart';
import 'package:fl_clash/views/proxies/proxies.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:prism_ui/prism_ui.dart';

import '../helpers/test_app.dart';
import '../helpers/test_profiles.dart';
import 'fidelity_fonts.dart';
import 'fidelity_shell.dart';

/// The pages whose row extents come from the TjText line measure, on a
/// third-party subscription: the proxy list and grid, the profile grid, and
/// the request and connection lists.
const _acceptanceDirectory = 'build/_tmp/accept';
const _screenKey = ValueKey('measure-acceptance-capture');
const _run = bool.fromEnvironment('RUN_MEASURE_ACCEPTANCE_SCREENSHOTS');
const _probeUrl = 'https://measure.invalid/ping';

enum _Page { linesList, linesGrid, subscriptions, requests, connections }

enum _Platform { phone, windows, macOS }

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  for (final platform in _Platform.values) {
    for (final page in _Page.values) {
      _case(platform, page);
    }
  }
  _case(_Platform.phone, _Page.linesList, textScale: 1.4, suffix: '-max');
  _case(_Platform.phone, _Page.linesGrid, textScale: 1.4, suffix: '-max');
}

void _case(
  _Platform platform,
  _Page page, {
  double textScale = 1.0,
  String suffix = '',
}) {
  final filename = 'measure-${page.name}-${platform.name}$suffix.png';
  testWidgets(
    filename,
    (tester) => _render(
      tester,
      platform: platform,
      page: page,
      textScale: textScale,
      filename: filename,
    ),
    skip: !_run,
    timeout: const Timeout(Duration(seconds: 300)),
  );
}

List<Proxy> _fill(String prefix, int count) => [
  for (var index = 0; index < count; index++)
    Proxy(
      name: index.isEven
          ? '$prefix 节点 ${index + 1}'
          : '$prefix 高速专线 ${index + 1} · 住宅原生 IP 流媒体解锁',
      type: index % 3 == 0 ? 'Shadowsocks' : 'Trojan',
    ),
];

final _groups = [
  Group(
    name: '节点选择',
    type: GroupType.Selector,
    testUrl: _probeUrl,
    now: '🇯🇵 日本 节点 1',
    all: _fill('🇯🇵 日本', 9),
  ),
  Group(
    name: '自动选择',
    type: GroupType.URLTest,
    testUrl: _probeUrl,
    all: _fill('🇭🇰 香港', 6),
  ),
  Group(
    name: '美国',
    type: GroupType.Selector,
    testUrl: _probeUrl,
    all: _fill('🇺🇸 美国', 5),
  ),
];

Map<String, int> get _delays {
  final delays = <String, int>{};
  for (final group in _groups) {
    for (final (index, proxy) in group.all.indexed) {
      if (index == 4) continue;
      delays[proxy.name] = index == 3 ? -1 : 40 + index * 37;
    }
  }
  return delays;
}

TrackerInfo _tracker(int index) {
  const hosts = [
    'api.openai.com',
    'www.google.com',
    'github.com',
    'static.cdn.example.org',
    'claude.ai',
    'cdn.jsdelivr.net',
  ];
  final host = hosts[index % hosts.length];
  return TrackerInfo(
    id: 'tracker-$index',
    upload: 1024 * (index + 3),
    download: 1024 * 1024 * (index + 1),
    uploadSpeed: 512 * index,
    downloadSpeed: 2048 * (index + 1),
    start: DateTime.now().subtract(Duration(minutes: index * 3 + 1)),
    metadata: Metadata(
      network: index.isEven ? 'tcp' : 'udp',
      host: host,
      destinationIP: '1.1.1.${index + 1}',
      destinationPort: '443',
      process: index.isEven ? 'Chrome' : 'Telegram',
    ),
    chains: [index.isEven ? '节点选择' : '自动选择', 'DIRECT'],
    rule: index.isEven ? 'DOMAIN-SUFFIX' : 'MATCH',
    rulePayload: index.isEven ? host : '',
  );
}

Future<void> _render(
  WidgetTester tester, {
  required _Platform platform,
  required _Page page,
  required double textScale,
  required String filename,
}) async {
  await loadFidelityFonts(tester);
  await tester.runAsync(
    () => Directory(_acceptanceDirectory).create(recursive: true),
  );
  final desktop = platform != _Platform.phone;
  final size = desktop ? const Size(1280, 800) : const Size(390, 844);
  final dark = platform == _Platform.macOS;
  final profiles = [
    Profile.normal(
      label: '机场订阅 · 第三方',
      url: 'https://example.com/sub/a',
    ).copyWith(
      currentGroupName: '节点选择',
      lastUpdateDate: DateTime.now().subtract(const Duration(hours: 2)),
      subscriptionInfo: SubscriptionInfo(
        upload: 12 * 1024 * 1024 * 1024,
        download: 30 * 1024 * 1024 * 1024,
        total: 200 * 1024 * 1024 * 1024,
        expire: DateTime(2027, 6, 30).millisecondsSinceEpoch ~/ 1000,
      ),
    ),
    Profile.normal(
      label: '家里的备用订阅（一个相当长的名字用来看截断）',
      url: 'https://example.com/sub/b',
    ).copyWith(
      lastUpdateDate: DateTime.now().subtract(const Duration(days: 3)),
    ),
    Profile.normal(label: '备用 B', url: 'https://example.com/sub/c'),
  ];
  final container = ProviderContainer(
    overrides: [
      tianjiApiEnabledProvider.overrideWithValue(false),
      viewModeProvider.overrideWithValue(
        desktop ? ViewMode.desktop : ViewMode.mobile,
      ),
      profilesProvider.overrideWith(() => TestProfiles(profiles)),
      currentProfileIdProvider.overrideWithBuild((_, _) => profiles.first.id),
      groupsProvider.overrideWithValue(_groups),
      currentGroupsStateProvider.overrideWithValue(GroupsState(value: _groups)),
      delayDataSourceProvider.overrideWithBuild((_, _) => {_probeUrl: _delays}),
      subscriptionUpdateIntervalProvider.overrideWith((ref, id) async => 6),
      unfoldSetProvider.overrideWithValue(const {'节点选择'}),
    ],
  );
  globalState.container = container;
  container.read(viewSizeProvider.notifier).value = size;
  container
      .read(proxiesStyleSettingProvider.notifier)
      .update(
        (state) => state.copyWith(
          type: page == _Page.linesList ? ProxiesType.list : ProxiesType.tab,
          cardType: ProxyCardType.standard,
        ),
      );
  if (page == _Page.requests) {
    final notifier = container.read(requestsProvider.notifier);
    notifier.value = FixedList<TrackerInfo>(500);
    for (var index = 0; index < 14; index++) {
      notifier.addRequest(_tracker(index));
    }
  }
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

  final Widget content = switch (page) {
    _Page.linesList || _Page.linesGrid => const ProxiesView(),
    _Page.subscriptions => const ProfilesView(),
    _Page.requests => const RequestsView(initialFeed: RequestFeed.recent),
    _Page.connections => RequestsView(
      initialFeed: RequestFeed.live,
      connectionsReader: () async => [
        for (var index = 0; index < 12; index++) _tracker(index),
      ],
    ),
  };

  await tester.pumpWidget(
    RepaintBoundary(
      key: _screenKey,
      child: UncontrolledProviderScope(
        container: container,
        child: Consumer(
          builder: (context, ref, _) {
            final target = platform == _Platform.macOS
                ? TargetPlatform.macOS
                : platform == _Platform.windows
                ? TargetPlatform.windows
                : TargetPlatform.android;
            return TestApp(
              locale: const Locale('zh', 'CN'),
              textScale: textScale,
              theme: watchAppTheme(
                ref,
                Brightness.light,
              ).copyWith(fontFamily: 'Noto Sans CJK SC', platform: target),
              darkTheme: watchAppTheme(
                ref,
                Brightness.dark,
              ).copyWith(fontFamily: 'Noto Sans CJK SC', platform: target),
              themeMode: dark ? ThemeMode.dark : ThemeMode.light,
              debugShowCheckedModeBanner: false,
              child: Builder(
                builder: (context) => Surface(
                  color: SurfaceLevel.page.colorOf(context.colorScheme),
                  child: desktop
                      ? fidelityDesktopShell(
                          macOS: platform == _Platform.macOS,
                          child: content,
                        )
                      : fidelityPhoneShell(child: content),
                ),
              ),
            );
          },
        ),
      ),
    ),
  );
  for (var frame = 0; frame < 10; frame++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
  expect(tester.takeException(), isNull);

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
  await tester.pump(const Duration(seconds: 2));
  container.dispose();
}
