import 'dart:convert';

import 'package:fl_clash/core/inbox/inbox_client.dart';
import 'package:fl_clash/core/inbox/inbox_message.dart';
import 'package:fl_clash/core/remote_config/notice_history.dart';
import 'package:fl_clash/core/remote_config/remote_config.dart';
import 'package:fl_clash/core/remote_config/remote_config_client.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/providers/providers.dart';
import 'package:fl_clash/state.dart';
import 'package:fl_clash/views/account/account_view.dart';
import 'package:fl_clash/views/dashboard/remote_notice_banner.dart';
import 'package:fl_clash/views/inbox/inbox_list_view.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/test_app.dart';
import '../../helpers/test_profiles.dart';
import '../../helpers/traffic_stats_store.dart';

class _MemoryInboxStore implements InboxStore {
  _MemoryInboxStore({this.cache});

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

class _FakeInboxTransport implements InboxTransport {
  final reads = <Map<String, Object?>>[];
  int readStatus = 200;
  int fetchStatus = 304;
  String? fetchBody;

  @override
  Future<InboxHttpResponse> fetch({
    required Uri endpoint,
    required String authorization,
    String? etag,
    required Duration timeout,
  }) async {
    return InboxHttpResponse(statusCode: fetchStatus, body: fetchBody);
  }

  @override
  Future<int> markRead({
    required Uri endpoint,
    required String authorization,
    required Map<String, Object?> body,
    required Duration timeout,
  }) async {
    reads.add(body);
    return readStatus;
  }
}

class _FakeRemoteConfigStore implements RemoteConfigStore {
  _FakeRemoteConfigStore({this.history = const []});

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

DateTime _ago(Duration duration) => DateTime.now().subtract(duration);

int _secondsAgo(Duration duration) =>
    _ago(duration).millisecondsSinceEpoch ~/ 1000;

InboxMessage _message({
  required String id,
  String kind = 'notice',
  String? title,
  String? body,
  String? actionLabel,
  String? actionUrl,
  bool read = false,
}) {
  return InboxMessage(
    id: id,
    kind: kind,
    title: title,
    body: body,
    action: actionLabel == null || actionUrl == null
        ? null
        : InboxAction(label: actionLabel, url: actionUrl),
    createdAt: _secondsAgo(const Duration(minutes: 30)),
    read: read,
  );
}

RemoteNotice _notice({
  required String id,
  required String level,
  required String title,
  String? body,
}) {
  return RemoteNotice(id: id, level: level, title: title, body: body);
}

NoticeRecord _record({
  required String id,
  required String level,
  required String title,
  String? body,
  bool read = false,
}) {
  return NoticeRecord(
    id: id,
    level: level,
    title: title,
    body: body,
    firstSeenAt: _ago(const Duration(minutes: 30)),
    read: read,
  );
}

RemoteConfig _warningConfig() => RemoteConfig(
  notices: [_notice(id: 'w1', level: 'warning', title: '线路维护', body: '维护中')],
);

List<NoticeRecord> _warningHistory({bool read = false}) => [
  _record(id: 'w1', level: 'warning', title: '线路维护', body: '维护中', read: read),
];

ProviderContainer _container({
  List<InboxMessage> messages = const [],
  RemoteConfig config = const RemoteConfig(),
  List<NoticeRecord> history = const [],
  _FakeInboxTransport? transport,
}) {
  final store = _MemoryInboxStore(
    cache: messages.isEmpty
        ? null
        : json.encode([for (final message in messages) message.toJson()]),
  );
  return ProviderContainer(
    overrides: [
      remoteConfigProvider.overrideWithBuild((_, _) => config),
      remoteConfigStoreProvider.overrideWithValue(
        _FakeRemoteConfigStore(history: history),
      ),
      inboxStoreProvider.overrideWithValue(store),
      inboxTransportProvider.overrideWithValue(
        transport ?? _FakeInboxTransport(),
      ),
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
      idleTrafficStatsOverride(),
      profilesProvider.overrideWith(() => TestProfiles(const [])),
      currentProfileIdProvider.overrideWithBuild((_, _) => null),
    ],
  );
}

Future<ProviderContainer> _pump(
  WidgetTester tester, {
  required Widget child,
  List<InboxMessage> messages = const [],
  RemoteConfig config = const RemoteConfig(),
  List<NoticeRecord> history = const [],
  _FakeInboxTransport? transport,
  Size size = const Size(390, 844),
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  final container = _container(
    messages: messages,
    config: config,
    history: history,
    transport: transport,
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

Future<void> _letProvidersSettle() async {
  await Future<void>.delayed(const Duration(milliseconds: 20));
}

void main() {
  testWidgets('the list shows gift rows, unread dots and the read-all action', (
    tester,
  ) async {
    await _pump(
      tester,
      child: const InboxListView(),
      messages: [
        _message(
          id: 'g101',
          kind: 'giftcard.received',
          title: '礼品卡已到账',
          body: '¥50.00 已存入账户余额',
          actionLabel: '查看余额',
          actionUrl: 'https://panel.tianjiyun.org/topup',
        ),
        _message(id: 'n102', title: '账号安全提醒', body: '建议定期更换密码', read: true),
      ],
    );

    expect(find.text('消息'), findsOneWidget);
    expect(find.text('礼品卡已到账'), findsOneWidget);
    expect(find.text('账号安全提醒'), findsOneWidget);
    expect(find.byKey(const ValueKey('inbox-row-unread:g101')), findsOneWidget);
    expect(find.byKey(const ValueKey('inbox-row-unread:n102')), findsNothing);
    expect(find.text('全部已读'), findsOneWidget);
  });

  testWidgets('an empty inbox shows the empty state', (tester) async {
    await _pump(tester, child: const InboxListView());

    expect(find.text('暂无消息'), findsOneWidget);
    expect(find.text('全部已读'), findsNothing);
  });

  testWidgets('a 404 refresh is silent and leaves the inbox empty', (
    tester,
  ) async {
    final transport = _FakeInboxTransport()..fetchStatus = 404;
    final container = await _pump(
      tester,
      child: const InboxListView(),
      messages: [_message(id: 'g101', title: '礼品卡已到账')],
      transport: transport,
    );

    await container.read(inboxProvider.notifier).refresh();
    await tester.pump();

    expect(container.read(inboxProvider).messages, isEmpty);
    expect(container.read(inboxUnreadCountProvider), 0);
    expect(find.text('暂无消息'), findsOneWidget);
    expect(find.text('全部已读'), findsNothing);
  });

  testWidgets('mark all read clears the dots and sends the all request', (
    tester,
  ) async {
    final transport = _FakeInboxTransport();
    final container = await _pump(
      tester,
      child: const InboxListView(),
      messages: [
        _message(id: 'g101', title: '礼品卡已到账'),
        _message(id: 'n102', title: '账号安全提醒'),
      ],
      transport: transport,
    );

    await tester.tap(find.text('全部已读'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(container.read(inboxUnreadCountProvider), 0);
    expect(
      container.read(inboxProvider).messages.every((message) => message.read),
      isTrue,
    );
    expect(find.byKey(const ValueKey('inbox-row-unread:g101')), findsNothing);
    expect(find.text('全部已读'), findsNothing);
    expect(transport.reads.last, {'all': true});
  });

  testWidgets('a failed read request keeps the mark until the next fetch', (
    tester,
  ) async {
    final transport = _FakeInboxTransport()..readStatus = 500;
    final container = await _pump(
      tester,
      child: const InboxListView(),
      messages: [_message(id: 'g101', title: '礼品卡已到账')],
      transport: transport,
    );

    await container.read(inboxProvider.notifier).markAllRead();
    expect(container.read(inboxProvider).messages.single.read, isTrue);

    transport
      ..fetchStatus = 200
      ..fetchBody = json.encode({
        'items': [
          {
            'id': 'g101',
            'title': '礼品卡已到账',
            'created_at': _secondsAgo(const Duration(minutes: 30)),
            'read': false,
          },
        ],
      });
    await container.read(inboxProvider.notifier).refresh();
    await tester.pump();

    expect(container.read(inboxProvider).messages.single.read, isFalse);
    expect(container.read(inboxUnreadCountProvider), 1);
  });

  testWidgets('opening a message shows its action and marks it read', (
    tester,
  ) async {
    final transport = _FakeInboxTransport();
    final container = await _pump(
      tester,
      child: const InboxListView(),
      messages: [
        _message(
          id: 'g101',
          kind: 'giftcard.received',
          title: '礼品卡已到账',
          body: '¥50.00 已存入账户余额',
          actionLabel: '查看余额',
          actionUrl: 'https://panel.tianjiyun.org/topup',
        ),
      ],
      transport: transport,
    );

    await tester.tap(find.text('礼品卡已到账'));
    await tester.pumpAndSettle();

    expect(find.text('¥50.00 已存入账户余额'), findsWidgets);
    expect(find.text('查看余额'), findsOneWidget);
    expect(container.read(inboxProvider).messages.single.read, isTrue);
    expect(transport.reads.last, {
      'ids': ['g101'],
    });
  });

  testWidgets('my page shows one message row with a dot for unread messages', (
    tester,
  ) async {
    await _pump(
      tester,
      child: const AccountView(),
      messages: [_message(id: 'g101', title: '礼品卡已到账')],
      size: const Size(390, 2000),
    );

    expect(find.text('消息'), findsOneWidget);
    expect(find.text('公告'), findsNothing);
    expect(find.byKey(const ValueKey('inbox-unread-dot')), findsOneWidget);
  });

  testWidgets('the message row shows a dot for unread notices only', (
    tester,
  ) async {
    await _pump(
      tester,
      child: const AccountView(),
      config: _warningConfig(),
      history: _warningHistory(),
      size: const Size(390, 2000),
    );

    expect(find.text('消息'), findsOneWidget);
    expect(find.text('公告'), findsNothing);
    expect(find.byKey(const ValueKey('inbox-unread-dot')), findsOneWidget);
  });

  testWidgets('the message row hides its dot when nothing is unread', (
    tester,
  ) async {
    await _pump(
      tester,
      child: const AccountView(),
      messages: [_message(id: 'g101', title: '礼品卡已到账', read: true)],
      config: _warningConfig(),
      history: _warningHistory(read: true),
      size: const Size(390, 2000),
    );

    expect(find.text('消息'), findsOneWidget);
    expect(find.byKey(const ValueKey('inbox-unread-dot')), findsNothing);
  });

  testWidgets('opening messages lands on the unread notices tab', (
    tester,
  ) async {
    await _pump(
      tester,
      child: const AccountView(),
      config: _warningConfig(),
      history: _warningHistory(),
      size: const Size(390, 2000),
    );

    await tester.tap(find.text('消息'));
    await tester.pumpAndSettle();

    expect(find.text('当前生效'), findsOneWidget);
    expect(find.text('暂无消息'), findsNothing);
  });

  testWidgets('notifications are the default when messages are unread', (
    tester,
  ) async {
    await _pump(
      tester,
      child: const InboxListView(),
      messages: [_message(id: 'g101', title: '礼品卡已到账')],
      config: _warningConfig(),
      history: _warningHistory(),
    );

    expect(find.text('通知'), findsOneWidget);
    expect(find.text('公告'), findsOneWidget);
    expect(find.text('礼品卡已到账'), findsOneWidget);
    expect(find.text('当前生效'), findsNothing);
    expect(
      find.byKey(const ValueKey('inbox-tab-unread:notifications')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('inbox-tab-unread:notices')),
      findsOneWidget,
    );
  });

  testWidgets('notices are the default when only notices are unread', (
    tester,
  ) async {
    await _pump(
      tester,
      child: const InboxListView(),
      config: _warningConfig(),
      history: _warningHistory(),
    );

    expect(find.text('当前生效'), findsOneWidget);
    expect(find.text('线路维护'), findsOneWidget);
    expect(find.text('暂无消息'), findsNothing);
    expect(
      find.byKey(const ValueKey('inbox-tab-unread:notifications')),
      findsNothing,
    );
    expect(
      find.byKey(const ValueKey('inbox-tab-unread:notices')),
      findsOneWidget,
    );
  });

  testWidgets('notifications are the default when nothing is unread', (
    tester,
  ) async {
    await _pump(
      tester,
      child: const InboxListView(),
      config: _warningConfig(),
      history: _warningHistory(read: true),
    );

    expect(find.text('暂无消息'), findsOneWidget);
    expect(find.text('当前生效'), findsNothing);
    expect(
      find.byKey(const ValueKey('inbox-tab-unread:notifications')),
      findsNothing,
    );
    expect(
      find.byKey(const ValueKey('inbox-tab-unread:notices')),
      findsNothing,
    );
  });

  testWidgets('mark all as read acts on the tab in view', (tester) async {
    final transport = _FakeInboxTransport();
    final container = await _pump(
      tester,
      child: const InboxListView(),
      messages: [_message(id: 'g101', title: '礼品卡已到账')],
      config: _warningConfig(),
      history: _warningHistory(),
      transport: transport,
    );

    await tester.tap(find.text('全部已读'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(container.read(inboxUnreadCountProvider), 0);
    expect(container.read(remoteUnreadNoticeCountProvider), 1);
    expect(transport.reads.last, {'all': true});

    await tester.tap(find.text('公告'));
    await tester.pump();
    expect(find.text('当前生效'), findsOneWidget);
    expect(find.text('全部已读'), findsOneWidget);

    await tester.tap(find.text('全部已读'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(container.read(remoteUnreadNoticeCountProvider), 0);
    expect(container.read(inboxUnreadCountProvider), 0);
    expect(find.text('全部已读'), findsNothing);
  });

  testWidgets('all notices in a notice detail opens the notices tab', (
    tester,
  ) async {
    await _pump(
      tester,
      child: const RemoteNoticeBanner(),
      config: _warningConfig(),
      history: _warningHistory(),
    );
    await tester.pump(const Duration(milliseconds: 500));

    await tester.tap(find.text('线路维护'));
    await tester.pumpAndSettle();
    expect(find.text('全部公告（1）'), findsOneWidget);

    await tester.tap(find.text('全部公告（1）'));
    await tester.pumpAndSettle();

    expect(find.text('当前生效'), findsOneWidget);
    expect(find.text('暂无消息'), findsNothing);
  });

  testWidgets('the home banner shows a message when no warning notice exists', (
    tester,
  ) async {
    await _pump(
      tester,
      child: const RemoteNoticeBanner(),
      config: RemoteConfig(
        notices: [
          _notice(id: 'i1', level: 'info', title: '新版已发布', body: '优化了线路'),
        ],
      ),
      history: [
        _record(id: 'i1', level: 'info', title: '新版已发布', body: '优化了线路'),
      ],
      messages: [
        _message(
          id: 'g101',
          kind: 'giftcard.received',
          title: '礼品卡已到账',
          actionLabel: '查看余额',
          actionUrl: 'https://panel.tianjiyun.org/topup',
        ),
      ],
    );
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text('礼品卡已到账'), findsOneWidget);
    expect(find.text('新版已发布'), findsNothing);
    expect(find.text('查看'), findsOneWidget);
  });

  test('a warning notice outranks an unread message', () async {
    final config = RemoteConfig(
      notices: [
        _notice(id: 'w1', level: 'warning', title: '线路维护', body: '维护中'),
        _notice(id: 'i1', level: 'info', title: '新版已发布', body: '优化了线路'),
      ],
    );
    final container = _container(
      config: config,
      history: [
        _record(id: 'w1', level: 'warning', title: '线路维护', body: '维护中'),
        _record(id: 'i1', level: 'info', title: '新版已发布', body: '优化了线路'),
      ],
      messages: [
        _message(
          id: 'g101',
          kind: 'giftcard.received',
          title: '礼品卡已到账',
          actionLabel: '查看余额',
          actionUrl: 'https://panel.tianjiyun.org/topup',
        ),
      ],
    );
    addTearDown(container.dispose);
    await container
        .read(remoteNoticeHistoryProvider.notifier)
        .syncFromServer(config.notices!, DateTime.now());
    await container.read(inboxProvider.notifier).markRead('missing');

    expect(container.read(homeBannerIntentProvider)?.title, '线路维护');
    await _letProvidersSettle();
  });

  test('an unread message outranks an info notice', () async {
    final config = RemoteConfig(
      notices: [
        _notice(id: 'i1', level: 'info', title: '新版已发布', body: '优化了线路'),
      ],
    );
    final container = _container(
      config: config,
      history: [
        _record(id: 'i1', level: 'info', title: '新版已发布', body: '优化了线路'),
      ],
      messages: [
        _message(
          id: 'g101',
          kind: 'giftcard.received',
          title: '礼品卡已到账',
          actionLabel: '查看余额',
          actionUrl: 'https://panel.tianjiyun.org/topup',
        ),
      ],
    );
    addTearDown(container.dispose);
    await container
        .read(remoteNoticeHistoryProvider.notifier)
        .syncFromServer(config.notices!, DateTime.now());
    await container.read(inboxProvider.notifier).markRead('missing');

    expect(container.read(homeBannerIntentProvider)?.title, '礼品卡已到账');
    await _letProvidersSettle();
  });

  test('an info notice shows when no message needs attention', () async {
    final config = RemoteConfig(
      notices: [
        _notice(id: 'i1', level: 'info', title: '新版已发布', body: '优化了线路'),
      ],
    );
    final container = _container(
      config: config,
      history: [
        _record(id: 'i1', level: 'info', title: '新版已发布', body: '优化了线路'),
      ],
      messages: [_message(id: 'g101', title: '礼品卡已到账', read: true)],
    );
    addTearDown(container.dispose);
    await container
        .read(remoteNoticeHistoryProvider.notifier)
        .syncFromServer(config.notices!, DateTime.now());
    await container.read(inboxProvider.notifier).markRead('missing');

    expect(container.read(homeBannerIntentProvider)?.title, '新版已发布');
    await _letProvidersSettle();
  });
}
