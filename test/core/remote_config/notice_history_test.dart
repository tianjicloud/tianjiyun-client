import 'package:fl_clash/core/remote_config/notice_history.dart';
import 'package:fl_clash/core/remote_config/remote_config.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final now = DateTime.utc(2026, 12, 12, 9, 30);

  RemoteNotice notice(
    String id, {
    String level = 'info',
    String? title,
    String? body,
    String? url,
    DateTime? startsAt,
    DateTime? endsAt,
    bool? dismissible,
  }) {
    int? seconds(DateTime? value) =>
        value == null ? null : value.millisecondsSinceEpoch ~/ 1000;
    return RemoteNotice(
      id: id,
      level: level,
      title: title,
      body: body,
      url: url,
      startsAt: seconds(startsAt),
      endsAt: seconds(endsAt),
      dismissible: dismissible,
    );
  }

  NoticeRecord record(
    String id, {
    required DateTime firstSeenAt,
    bool read = false,
    String level = 'info',
    String? body,
    DateTime? endsAt,
  }) {
    return NoticeRecord(
      id: id,
      level: level,
      body: body,
      firstSeenAt: firstSeenAt,
      read: read,
      endsAt: endsAt == null ? null : endsAt.millisecondsSinceEpoch ~/ 1000,
    );
  }

  group('mergeNoticeHistory', () {
    test('keeps the first-seen time and read mark of a known notice', () {
      final firstSeen = now.subtract(const Duration(days: 2));
      final history = [
        record('a', firstSeenAt: firstSeen, read: true, body: 'old'),
      ];
      final merged = mergeNoticeHistory(
        history: history,
        notices: [notice('a', body: 'new', title: 'Fresh')],
        now: now,
      );
      expect(merged, hasLength(1));
      expect(merged.single.firstSeenAt, firstSeen);
      expect(merged.single.read, isTrue);
      expect(merged.single.body, 'new');
      expect(merged.single.title, 'Fresh');
    });

    test('drops records outside the thirty-day window', () {
      final merged = mergeNoticeHistory(
        history: [
          record('old', firstSeenAt: now.subtract(const Duration(days: 31))),
          record('fresh', firstSeenAt: now.subtract(const Duration(days: 29))),
        ],
        notices: const [],
        now: now,
      );
      expect(merged.map((item) => item.id), ['fresh']);
    });
  });

  group('buildNoticeFeed', () {
    test('a dropped or expired notice moves to the ended group', () {
      final history = [
        record('live', firstSeenAt: now, body: 'live'),
        record(
          'dropped',
          firstSeenAt: now,
          endsAt: now.add(const Duration(days: 1)),
        ),
        record(
          'expired',
          firstSeenAt: now,
          endsAt: now.subtract(const Duration(hours: 1)),
        ),
      ];
      final feed = buildNoticeFeed(
        history: history,
        serverNotices: [notice('live', body: 'live')],
        now: now,
      );
      expect(feed.active.map((item) => item.id), ['live']);
      expect(
        feed.ended.map((item) => item.id),
        containsAll(['dropped', 'expired']),
      );
    });

    test('without a payload the time window alone classifies a notice', () {
      final feed = buildNoticeFeed(
        history: [
          record('live', firstSeenAt: now),
          record(
            'ended',
            firstSeenAt: now,
            endsAt: now.subtract(const Duration(minutes: 1)),
          ),
        ],
        serverNotices: null,
        now: now,
      );
      expect(feed.active.map((item) => item.id), ['live']);
      expect(feed.ended.map((item) => item.id), ['ended']);
    });

    test('unread counts only the notices that are still live', () {
      final feed = buildNoticeFeed(
        history: [
          record('unread', firstSeenAt: now),
          record('read', firstSeenAt: now, read: true),
          record(
            'ended',
            firstSeenAt: now,
            endsAt: now.subtract(const Duration(minutes: 1)),
          ),
        ],
        serverNotices: null,
        now: now,
      );
      expect(feed.unreadCount, 1);
    });

    test('highest level comes first', () {
      final feed = buildNoticeFeed(
        history: [
          record('info', firstSeenAt: now, read: true),
          record('warning', firstSeenAt: now, read: true, level: 'warning'),
          record('critical', firstSeenAt: now, read: true, level: 'critical'),
        ],
        serverNotices: null,
        now: now,
      );
      expect(feed.active.map((item) => item.id), [
        'critical',
        'warning',
        'info',
      ]);
      expect(topNoticeRecord(feed.active)?.id, 'critical');
    });
  });

  test('a record survives a JSON round trip', () {
    final original = NoticeRecord(
      id: 'a',
      title: 'Title',
      body: 'Body',
      level: 'warning',
      url: 'https://example.com',
      startsAt: 100,
      endsAt: 200,
      dismissible: false,
      firstSeenAt: now,
      read: true,
    );
    final restored = NoticeRecord.fromJson(original.toJson());
    expect(restored, isNotNull);
    expect(restored!.id, original.id);
    expect(restored.title, original.title);
    expect(restored.level, original.level);
    expect(restored.url, original.url);
    expect(restored.startsAt, original.startsAt);
    expect(restored.endsAt, original.endsAt);
    expect(restored.dismissible, isFalse);
    expect(restored.firstSeenAt.isAtSameMomentAs(original.firstSeenAt), isTrue);
    expect(restored.read, isTrue);
  });

  test('a notice without a title falls back to the body excerpt', () {
    expect(noticeBodyExcerpt('一二三四五六七八九十一二三四五六七八'), '一二三四五六七八九十一二三四五六…');
    final record = NoticeRecord(
      id: 'a',
      body: '一二三四五六七八九十一二三四五六七八',
      firstSeenAt: now,
    );
    expect(record.displayTitle, '一二三四五六七八九十一二三四五六…');
  });
}
