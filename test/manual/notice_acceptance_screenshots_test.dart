import 'dart:io';
import 'dart:ui' as ui;

import 'package:fl_clash/core/remote_config/notice_history.dart';
import 'package:fl_clash/core/remote_config/remote_config.dart';
import 'package:fl_clash/core/remote_config/remote_config_client.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/manager/theme_manager.dart';
import 'package:fl_clash/providers/providers.dart';
import 'package:fl_clash/state.dart';
import 'package:fl_clash/views/account/account_view.dart';
import 'package:fl_clash/views/dashboard/remote_notice_banner.dart';
import 'package:fl_clash/views/notice/notice_gate.dart';
import 'package:fl_clash/views/inbox/inbox_list_view.dart';
import 'package:fl_clash/views/notice/notice_presenter.dart';
import 'package:prism_ui/prism_ui.dart' show ThemeMode;
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../helpers/test_app.dart';
import '../helpers/test_profiles.dart';
import '../helpers/traffic_stats_store.dart';
import 'fidelity_shell.dart';

const _acceptanceDirectory = 'build/_tmp/accept';
const _screenKey = ValueKey('notice-acceptance-capture');
const _runAcceptanceScreenshots = bool.fromEnvironment(
  'RUN_NOTICE_ACCEPTANCE_SCREENSHOTS',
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

  _addCase(
    'phone light critical dialog',
    size: _phoneSize,
    mode: ViewMode.mobile,
    dark: false,
    macOS: false,
    filename: 'notice-phone-critical.png',
    config: _config(critical: true),
    history: _history(critical: true),
    page: (context) =>
        const InboxListView(initialSection: InboxSection.notices),
    overlay: _Overlay.critical,
  );
  _addCase(
    'phone light warning banner',
    size: _phoneSize,
    mode: ViewMode.mobile,
    dark: false,
    macOS: false,
    filename: 'notice-phone-warning-banner.png',
    config: _config(warning: true),
    history: _history(warning: true),
    page: (context) =>
        const InboxListView(initialSection: InboxSection.notices),
    overlay: _Overlay.banner,
  );
  _addCase(
    'phone light warning detail',
    size: _phoneSize,
    mode: ViewMode.mobile,
    dark: false,
    macOS: false,
    filename: 'notice-phone-warning-detail.png',
    config: _config(warning: true),
    history: _history(warning: true),
    page: (context) =>
        const InboxListView(initialSection: InboxSection.notices),
    overlay: _Overlay.detail,
  );
  _addCase(
    'phone light notice list',
    size: _phoneSize,
    mode: ViewMode.mobile,
    dark: false,
    macOS: false,
    filename: 'notice-phone-list.png',
    config: _config(warning: true),
    history: _history(warning: true),
    page: (context) =>
        const InboxListView(initialSection: InboxSection.notices),
  );
  _addCase(
    'phone light mine unread dot',
    size: _phoneSize,
    mode: ViewMode.mobile,
    dark: false,
    macOS: false,
    filename: 'notice-phone-mine-unread.png',
    config: _config(warning: true),
    history: _history(warning: true),
    page: (context) => const AccountView(),
  );
  _addCase(
    'windows light critical dialog',
    size: _desktopSize,
    mode: ViewMode.desktop,
    dark: false,
    macOS: false,
    filename: 'notice-win-critical.png',
    config: _config(critical: true),
    history: _history(critical: true),
    page: (context) =>
        const InboxListView(initialSection: InboxSection.notices),
    overlay: _Overlay.critical,
  );
  _addCase(
    'windows light warning banner',
    size: _desktopSize,
    mode: ViewMode.desktop,
    dark: false,
    macOS: false,
    filename: 'notice-win-warning-banner.png',
    config: _config(warning: true),
    history: _history(warning: true),
    page: (context) =>
        const InboxListView(initialSection: InboxSection.notices),
    overlay: _Overlay.banner,
  );
  _addCase(
    'windows light warning detail',
    size: _desktopSize,
    mode: ViewMode.desktop,
    dark: false,
    macOS: false,
    filename: 'notice-win-warning-detail.png',
    config: _config(warning: true),
    history: _history(warning: true),
    page: (context) =>
        const InboxListView(initialSection: InboxSection.notices),
    overlay: _Overlay.detail,
  );
  _addCase(
    'macos dark notice list',
    size: _desktopSize,
    mode: ViewMode.desktop,
    dark: true,
    macOS: true,
    filename: 'notice-mac-list.png',
    config: _config(warning: true),
    history: _history(warning: true),
    page: (context) =>
        const InboxListView(initialSection: InboxSection.notices),
  );
}

enum _Overlay { none, critical, banner, detail }

RemoteConfig _config({bool critical = false, bool warning = false}) {
  return RemoteConfig(
    notices: [
      if (critical)
        _notice(
          id: 'critical-1',
          level: 'critical',
          title: '今晚线路例行维护',
          body:
              '今晚 23:00 至次日 01:00 将对洛杉矶与东京节点做例行维护，'
              '期间连接可能短暂中断。维护完成后会自动恢复，无需重新订阅。',
          url: 'https://tianjiyun.org/status',
        ),
      if (warning)
        _notice(
          id: 'warning-1',
          level: 'warning',
          title: '部分线路正在维护',
          body: '洛杉矶节点正在维护，期间建议切换到其他线路使用，预计今晚 23:00 恢复。',
        ),
    ],
  );
}

List<NoticeRecord> _history({bool critical = false, bool warning = false}) {
  final now = DateTime.now();
  return [
    if (critical)
      NoticeRecord(
        id: 'critical-1',
        level: 'critical',
        title: '今晚线路例行维护',
        body:
            '今晚 23:00 至次日 01:00 将对洛杉矶与东京节点做例行维护，'
            '期间连接可能短暂中断。维护完成后会自动恢复，无需重新订阅。',
        url: 'https://tianjiyun.org/status',
        firstSeenAt: now.subtract(const Duration(minutes: 30)),
        startsAt:
            now.subtract(const Duration(hours: 2)).millisecondsSinceEpoch ~/
            1000,
        endsAt: now.add(const Duration(days: 1)).millisecondsSinceEpoch ~/ 1000,
      ),
    if (warning)
      NoticeRecord(
        id: 'warning-1',
        level: 'warning',
        title: '部分线路正在维护',
        body: '洛杉矶节点正在维护，期间建议切换到其他线路使用，预计今晚 23:00 恢复。',
        firstSeenAt: now.subtract(const Duration(hours: 3)),
        startsAt:
            now.subtract(const Duration(hours: 3)).millisecondsSinceEpoch ~/
            1000,
        endsAt:
            now.add(const Duration(hours: 8)).millisecondsSinceEpoch ~/ 1000,
      ),
    NoticeRecord(
      id: 'ended-1',
      level: 'info',
      title: '新版客户端已发布',
      body: '修复了部分设备启动较慢的问题，并优化了线路自动选择。',
      firstSeenAt: now.subtract(const Duration(days: 2)),
      endsAt:
          now.subtract(const Duration(days: 1)).millisecondsSinceEpoch ~/ 1000,
      read: true,
    ),
  ];
}

RemoteNotice _notice({
  required String id,
  required String level,
  required String title,
  required String body,
  String? url,
}) {
  final now = DateTime.now();
  return RemoteNotice(
    id: id,
    level: level,
    title: title,
    body: body,
    url: url,
    startsAt:
        now.subtract(const Duration(hours: 2)).millisecondsSinceEpoch ~/ 1000,
    endsAt: now.add(const Duration(days: 1)).millisecondsSinceEpoch ~/ 1000,
  );
}

class _ScreenStore implements RemoteConfigStore {
  _ScreenStore(this.history);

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
  required RemoteConfig config,
  required List<NoticeRecord> history,
  required Widget Function(BuildContext context) page,
  _Overlay overlay = _Overlay.none,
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
        config: config,
        history: history,
        page: page,
        overlay: overlay,
      );
    },
    skip: !_runAcceptanceScreenshots,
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
  required RemoteConfig config,
  required List<NoticeRecord> history,
  required Widget Function(BuildContext context) page,
  required _Overlay overlay,
}) async {
  await _loadChineseFont(tester);
  debugDisableShadows = false;
  await tester.runAsync(
    () => Directory(_acceptanceDirectory).create(recursive: true),
  );
  final container = ProviderContainer(
    overrides: [
      remoteConfigProvider.overrideWithBuild((_, _) => config),
      remoteConfigStoreProvider.overrideWithValue(_ScreenStore(history)),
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
                  _Overlay.critical => RemoteNoticeGate(child: child),
                  _Overlay.banner => Stack(
                    fit: StackFit.expand,
                    children: [child, const RemoteNoticeBanner()],
                  ),
                  _Overlay.detail => _ShowDetailTrigger(
                    notice: history.firstWhere(
                      (item) => item.level == 'warning',
                    ),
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
  if (overlay == _Overlay.critical) {
    expect(find.text('知道了'), findsWidgets);
  }
  if (overlay == _Overlay.banner) {
    expect(find.text('查看'), findsWidgets);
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
  const _ShowDetailTrigger({required this.notice, required this.child});

  final NoticeRecord notice;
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
      showNoticeDetail(context, ref, widget.notice, onOpenAll: () {});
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
