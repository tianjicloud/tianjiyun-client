import 'package:fl_clash/core/remote_config/remote_config.dart';
import 'package:flutter/widgets.dart';

/// How long a notice stays available in local history after it was first seen,
/// for the ended group and the unread dot.
const noticeHistoryRetention = Duration(days: 30);

/// The number of characters of the body a notice without a title shows.
const noticeBodyExcerptLength = 16;

String? noticeBodyExcerpt(
  String? body, {
  int length = noticeBodyExcerptLength,
}) {
  final text = body?.trim() ?? '';
  if (text.isEmpty) return null;
  final excerpt = text.characters.take(length).toString();
  return excerpt == text ? text : '$excerpt…';
}

/// One notice as it was received, kept on the device so a notice the server no
/// longer sends still shows under the ended group for thirty days.
@immutable
class NoticeRecord {
  const NoticeRecord({
    required this.id,
    this.title,
    this.body,
    this.level,
    this.url,
    this.startsAt,
    this.endsAt,
    this.dismissible,
    required this.firstSeenAt,
    this.read = false,
  });

  final String id;
  final String? title;
  final String? body;
  final String? level;
  final String? url;
  final int? startsAt;
  final int? endsAt;
  final bool? dismissible;
  final DateTime firstSeenAt;
  final bool read;

  RemoteNoticeLevel get levelValue => remoteNoticeLevelOf(level);

  DateTime? get startsAtTime => _timeOf(startsAt);

  DateTime? get endsAtTime => _timeOf(endsAt);

  String get displayTitle {
    final title = this.title?.trim() ?? '';
    if (title.isNotEmpty) return title;
    return noticeBodyExcerpt(body) ?? '';
  }

  bool isLiveAt(DateTime now) {
    final startsAt = startsAtTime;
    if (startsAt != null && now.isBefore(startsAt)) return false;
    final endsAt = endsAtTime;
    if (endsAt != null && !now.isBefore(endsAt)) return false;
    return true;
  }

  NoticeRecord copyWith({
    String? title,
    String? body,
    String? level,
    String? url,
    int? startsAt,
    int? endsAt,
    bool? dismissible,
    DateTime? firstSeenAt,
    bool? read,
  }) {
    return NoticeRecord(
      id: id,
      title: title ?? this.title,
      body: body ?? this.body,
      level: level ?? this.level,
      url: url ?? this.url,
      startsAt: startsAt ?? this.startsAt,
      endsAt: endsAt ?? this.endsAt,
      dismissible: dismissible ?? this.dismissible,
      firstSeenAt: firstSeenAt ?? this.firstSeenAt,
      read: read ?? this.read,
    );
  }

  Map<String, Object?> toJson() => {
    'id': id,
    if (title != null) 'title': title,
    if (body != null) 'body': body,
    if (level != null) 'level': level,
    if (url != null) 'url': url,
    if (startsAt != null) 'starts_at': startsAt,
    if (endsAt != null) 'ends_at': endsAt,
    if (dismissible != null) 'dismissible': dismissible,
    'first_seen_at': firstSeenAt.millisecondsSinceEpoch,
    'read': read,
  };

  static NoticeRecord? fromJson(Object? json) {
    if (json is! Map) return null;
    final id = json['id'];
    final firstSeenAt = json['first_seen_at'];
    if (id is! String || id.isEmpty) return null;
    if (firstSeenAt is! int) return null;
    return NoticeRecord(
      id: id,
      title: _stringOf(json['title']),
      body: _stringOf(json['body']),
      level: _stringOf(json['level']),
      url: _stringOf(json['url']),
      startsAt: _intOf(json['starts_at']),
      endsAt: _intOf(json['ends_at']),
      dismissible: json['dismissible'] is bool
          ? json['dismissible'] as bool
          : null,
      firstSeenAt: DateTime.fromMillisecondsSinceEpoch(firstSeenAt),
      read: json['read'] is bool ? json['read'] as bool : false,
    );
  }
}

/// The notices the list page and the banner read: what is live now, and what
/// has ended but is still inside the thirty-day history.
@immutable
class NoticeFeed {
  const NoticeFeed({required this.active, required this.ended});

  final List<NoticeRecord> active;
  final List<NoticeRecord> ended;

  List<NoticeRecord> get all => [...active, ...ended];

  int get unreadCount => active.where((notice) => !notice.read).length;
}

/// Folds a fresh server payload into the history: keeps the first-seen time and
/// read mark of a notice already known, updates the rest, and drops anything
/// older than the retention window.
List<NoticeRecord> mergeNoticeHistory({
  required List<NoticeRecord> history,
  required List<RemoteNotice> notices,
  required DateTime now,
}) {
  final byId = {for (final record in history) record.id: record};
  for (final notice in notices) {
    final id = notice.id;
    if (id == null) continue;
    final previous = byId[id];
    byId[id] = NoticeRecord(
      id: id,
      title: notice.title ?? previous?.title,
      body: notice.body ?? previous?.body,
      level: notice.level ?? previous?.level,
      url: notice.url ?? previous?.url,
      startsAt: notice.startsAt ?? previous?.startsAt,
      endsAt: notice.endsAt ?? previous?.endsAt,
      dismissible: notice.dismissible ?? previous?.dismissible,
      firstSeenAt: previous?.firstSeenAt ?? now,
      read: previous?.read ?? false,
    );
  }
  return pruneNoticeHistory(byId.values, now);
}

List<NoticeRecord> pruneNoticeHistory(
  Iterable<NoticeRecord> history,
  DateTime now,
) {
  final cutoff = now.subtract(noticeHistoryRetention);
  return [
    for (final record in history)
      if (!record.firstSeenAt.isBefore(cutoff)) record,
  ];
}

/// Splits the history into what is live now and what has ended. A notice whose
/// id the server stopped sending is ended even while its own time window is
/// still open; when no payload has arrived yet the window alone decides.
NoticeFeed buildNoticeFeed({
  required List<NoticeRecord> history,
  required List<RemoteNotice>? serverNotices,
  required DateTime now,
}) {
  final serverIds = serverNotices
      ?.map((notice) => notice.id)
      .whereType<String>()
      .toSet();
  final active = <NoticeRecord>[];
  final ended = <NoticeRecord>[];
  for (final record in pruneNoticeHistory(history, now)) {
    final live = record.isLiveAt(now);
    final inServer = serverIds == null || serverIds.contains(record.id);
    (live && inServer ? active : ended).add(record);
  }
  active.sort(_byPriority);
  ended.sort(_byNewest);
  return NoticeFeed(active: active, ended: ended);
}

NoticeRecord? topNoticeRecord(Iterable<NoticeRecord> notices) {
  NoticeRecord? best;
  for (final notice in notices) {
    if (best == null || _byPriority(notice, best) < 0) best = notice;
  }
  return best;
}

int _byPriority(NoticeRecord a, NoticeRecord b) {
  final level = b.levelValue.index.compareTo(a.levelValue.index);
  if (level != 0) return level;
  return b.firstSeenAt.compareTo(a.firstSeenAt);
}

int _byNewest(NoticeRecord a, NoticeRecord b) {
  final aTime = a.endsAtTime ?? a.firstSeenAt;
  final bTime = b.endsAtTime ?? b.firstSeenAt;
  return bTime.compareTo(aTime);
}

DateTime? _timeOf(int? seconds) {
  if (seconds == null || seconds <= 0) return null;
  return DateTime.fromMillisecondsSinceEpoch(seconds * 1000, isUtc: true);
}

String? _stringOf(Object? value) {
  if (value is! String || value.isEmpty) return null;
  return value;
}

int? _intOf(Object? value) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  return null;
}
