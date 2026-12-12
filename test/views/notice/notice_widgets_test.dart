import 'package:fl_clash/core/remote_config/notice_history.dart';
import 'package:fl_clash/core/remote_config/remote_config.dart';
import 'package:fl_clash/core/remote_config/remote_config_client.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/providers/providers.dart';
import 'package:fl_clash/state.dart';
import 'package:fl_clash/views/account/account_view.dart';
import 'package:fl_clash/views/dashboard/remote_notice_banner.dart';
import 'package:fl_clash/views/notice/notice_gate.dart';
import 'package:fl_clash/views/notice/notice_list_view.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/test_app.dart';
import '../../helpers/test_profiles.dart';
import '../../helpers/traffic_stats_store.dart';

class _FakeStore implements RemoteConfigStore {
  _FakeStore({this.history = const []});

  List<NoticeRecord> history;
  Set<String> dismissed = {};

  @override
  Future<StoredRemoteConfigEnvelope?> readEnvelope() async => null;

  @override
  Future<void> saveEnvelope(StoredRemoteConfigEnvelope envelope) async {}

  @override
  Future<Set<String>> readDismissedNoticeIds() async => dismissed;

  @override
  Future<void> saveDismissedNoticeIds(Set<String> ids) async {
    dismissed = ids;
  }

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

DateTime _secondsAgo(int seconds) =>
    DateTime.now().subtract(Duration(seconds: seconds));

RemoteNotice _notice({
  required String id,
  required String level,
  String? title,
  String? body,
  String? url,
  bool? dismissible,
  DateTime? endsAt,
}) {
  return RemoteNotice(
    id: id,
    level: level,
    title: title,
    body: body,
    url: url,
    dismissible: dismissible,
    endsAt: endsAt == null ? null : endsAt.millisecondsSinceEpoch ~/ 1000,
  );
}

NoticeRecord _record({
  required String id,
  required String level,
  String? title,
  String? body,
  String? url,
  bool? dismissible,
  bool read = false,
  DateTime? endsAt,
}) {
  return NoticeRecord(
    id: id,
    level: level,
    title: title,
    body: body,
    url: url,
    dismissible: dismissible,
    read: read,
    firstSeenAt: _secondsAgo(60),
    endsAt: endsAt == null ? null : endsAt.millisecondsSinceEpoch ~/ 1000,
  );
}

Future<ProviderContainer> _pump(
  WidgetTester tester, {
  required Widget child,
  required RemoteConfig config,
  List<NoticeRecord> history = const [],
  ViewMode mode = ViewMode.mobile,
  Size size = const Size(390, 844),
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  final store = _FakeStore(history: history);
  final container = ProviderContainer(
    overrides: [
      remoteConfigProvider.overrideWithBuild((_, _) => config),
      remoteConfigStoreProvider.overrideWithValue(store),
      viewModeProvider.overrideWithValue(mode),
      idleTrafficStatsOverride(),
      profilesProvider.overrideWith(() => TestProfiles(const [])),
      currentProfileIdProvider.overrideWithBuild((_, _) => null),
    ],
  );
  addTearDown(container.dispose);
  globalState.container = container;
  container.read(viewSizeProvider.notifier).value = size;
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: TestApp(
        locale: const Locale('zh', 'CN'),
        debugShowCheckedModeBanner: false,
        child: child,
      ),
    ),
  );
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 500));
  return container;
}

void main() {
  testWidgets('a critical notice opens a dialog with its whole body', (
    tester,
  ) async {
    const body = '今晚 23:00 起对线路做例行维护，期间可能短暂断开，请提前做好准备。';
    final config = RemoteConfig(
      notices: [
        _notice(id: 'c1', level: 'critical', title: '线路维护', body: body),
      ],
    );
    await _pump(
      tester,
      child: const RemoteNoticeGate(child: SizedBox.expand()),
      config: config,
      history: [
        _record(id: 'c1', level: 'critical', title: '线路维护', body: body),
      ],
    );
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text('线路维护'), findsWidgets);
    expect(find.text(body), findsOneWidget);
    expect(find.text('知道了'), findsOneWidget);
    expect(find.text('查看详情'), findsNothing);
  });

  testWidgets('a critical notice with a link offers details', (tester) async {
    final config = RemoteConfig(
      notices: [
        _notice(
          id: 'c1',
          level: 'critical',
          title: '服务中断',
          body: '请查看详情。',
          url: 'https://example.com/status',
        ),
      ],
    );
    await _pump(
      tester,
      child: const RemoteNoticeGate(child: SizedBox.expand()),
      config: config,
      history: [
        _record(
          id: 'c1',
          level: 'critical',
          title: '服务中断',
          body: '请查看详情。',
          url: 'https://example.com/status',
        ),
      ],
    );
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text('知道了'), findsOneWidget);
    expect(find.text('查看详情'), findsOneWidget);
  });

  testWidgets('acknowledging a critical notice marks it read and closes it', (
    tester,
  ) async {
    final config = RemoteConfig(
      notices: [
        _notice(id: 'c1', level: 'critical', title: '线路维护', body: '正文'),
      ],
    );
    final container = await _pump(
      tester,
      child: const RemoteNoticeGate(child: SizedBox.expand()),
      config: config,
      history: [
        _record(id: 'c1', level: 'critical', title: '线路维护', body: '正文'),
      ],
    );
    await tester.pump(const Duration(milliseconds: 500));
    await tester.tap(find.text('知道了'));
    await tester.pumpAndSettle();

    expect(find.text('知道了'), findsNothing);
    expect(container.read(remoteNoticeHistoryProvider).single.read, isTrue);
  });

  testWidgets('a warning shows only its title and a way in', (tester) async {
    const body = '洛杉矶节点正在维护，期间建议切换到其他线路。';
    final config = RemoteConfig(
      notices: [
        _notice(
          id: 'w1',
          level: 'warning',
          title: '线路维护',
          body: body,
          dismissible: true,
        ),
      ],
    );
    final container = await _pump(
      tester,
      child: const RemoteNoticeBanner(),
      config: config,
      history: [
        _record(
          id: 'w1',
          level: 'warning',
          title: '线路维护',
          body: body,
          dismissible: true,
        ),
      ],
    );
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text('线路维护'), findsOneWidget);
    expect(find.text('查看'), findsOneWidget);
    expect(find.text(body), findsNothing);
    expect(container.read(remoteNoticeBannerProvider), isNull);
  });

  testWidgets('the warning banner opens the panel with the whole body', (
    tester,
  ) async {
    const body = '洛杉矶节点正在维护，期间建议切换到其他线路。';
    final config = RemoteConfig(
      notices: [_notice(id: 'w1', level: 'warning', title: '线路维护', body: body)],
    );
    await _pump(
      tester,
      child: const RemoteNoticeBanner(),
      config: config,
      history: [_record(id: 'w1', level: 'warning', title: '线路维护', body: body)],
    );
    await tester.pump(const Duration(milliseconds: 500));
    await tester.tap(find.text('线路维护'));
    await tester.pumpAndSettle();

    expect(find.text(body), findsOneWidget);
    expect(find.text('全部公告（1）'), findsOneWidget);
  });

  testWidgets('only the highest notice presents itself when several arrive', (
    tester,
  ) async {
    final config = RemoteConfig(
      notices: [
        _notice(id: 'w1', level: 'warning', title: '线路维护', body: '维护中'),
        _notice(id: 'c1', level: 'critical', title: '服务中断', body: '已中断'),
      ],
    );
    final container = await _pump(
      tester,
      child: const RemoteNoticeGate(child: RemoteNoticeBanner()),
      config: config,
      history: [
        _record(id: 'w1', level: 'warning', title: '线路维护', body: '维护中'),
        _record(id: 'c1', level: 'critical', title: '服务中断', body: '已中断'),
      ],
    );
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text('已中断'), findsOneWidget);
    expect(find.text('线路维护'), findsNothing);
    expect(container.read(remoteCriticalNoticeProvider)?.id, 'c1');
  });

  testWidgets('a non-dismissible warning stays available for the next visit', (
    tester,
  ) async {
    final config = RemoteConfig(
      notices: [
        _notice(
          id: 'w1',
          level: 'warning',
          title: '线路维护',
          body: '维护中',
          dismissible: false,
        ),
      ],
    );
    final container = await _pump(
      tester,
      child: const RemoteNoticeBanner(),
      config: config,
      history: [
        _record(
          id: 'w1',
          level: 'warning',
          title: '线路维护',
          body: '维护中',
          dismissible: false,
        ),
      ],
    );
    await tester.pump(const Duration(milliseconds: 500));

    expect(container.read(remoteNoticeBannerProvider)?.id, 'w1');
    expect(container.read(remoteNoticeStateProvider).dismissed, isEmpty);
  });

  testWidgets('a mandatory critical notice comes back after the foreground', (
    tester,
  ) async {
    final config = RemoteConfig(
      notices: [
        _notice(
          id: 'c1',
          level: 'critical',
          title: '线路维护',
          body: '正文',
          dismissible: false,
        ),
      ],
    );
    await _pump(
      tester,
      child: const RemoteNoticeGate(child: SizedBox.expand()),
      config: config,
      history: [
        _record(
          id: 'c1',
          level: 'critical',
          title: '线路维护',
          body: '正文',
          dismissible: false,
        ),
      ],
    );
    await tester.pump(const Duration(milliseconds: 500));
    await tester.tap(find.text('知道了'));
    await tester.pumpAndSettle();
    expect(find.text('知道了'), findsNothing);

    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    await tester.pump();
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text('知道了'), findsOneWidget);
  });

  testWidgets('the list groups the live and ended notices', (tester) async {
    final ended = DateTime.now().subtract(const Duration(hours: 1));
    final config = RemoteConfig(
      notices: [
        _notice(id: 'w1', level: 'warning', title: '线路维护', body: '维护中'),
      ],
    );
    final container = await _pump(
      tester,
      child: const NoticeListView(),
      config: config,
      history: [
        _record(id: 'w1', level: 'warning', title: '线路维护', body: '维护中'),
        _record(
          id: 'i1',
          level: 'info',
          title: '功能上线',
          body: '新功能已经上线。',
          endsAt: ended,
        ),
      ],
    );
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text('当前生效'), findsOneWidget);
    expect(find.text('已结束'), findsOneWidget);
    expect(find.text('线路维护'), findsOneWidget);
    expect(find.text('功能上线'), findsOneWidget);
    expect(container.read(remoteUnreadNoticeCountProvider), 1);
  });

  testWidgets('the help group message row dots while a notice is unread', (
    tester,
  ) async {
    final config = RemoteConfig(
      notices: [
        _notice(id: 'w1', level: 'warning', title: '线路维护', body: '维护中'),
      ],
    );
    await _pump(
      tester,
      child: const AccountView(),
      config: config,
      history: [
        _record(id: 'w1', level: 'warning', title: '线路维护', body: '维护中'),
      ],
      size: const Size(390, 2000),
    );
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text('消息'), findsOneWidget);
    expect(find.text('公告'), findsNothing);
    expect(find.byKey(const ValueKey('inbox-unread-dot')), findsOneWidget);
  });

  testWidgets('the help group message row hides its dot once read', (
    tester,
  ) async {
    final config = RemoteConfig(
      notices: [
        _notice(id: 'w1', level: 'warning', title: '线路维护', body: '维护中'),
      ],
    );
    await _pump(
      tester,
      child: const AccountView(),
      config: config,
      history: [
        _record(
          id: 'w1',
          level: 'warning',
          title: '线路维护',
          body: '维护中',
          read: true,
        ),
      ],
      size: const Size(390, 2000),
    );
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text('消息'), findsOneWidget);
    expect(find.byKey(const ValueKey('inbox-unread-dot')), findsNothing);
  });
}
