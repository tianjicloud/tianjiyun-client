import 'dart:convert';

import 'package:fl_clash/core/remote_config/notice_history.dart';
import 'package:flutter/foundation.dart';

const inboxMessageLimit = 50;

@immutable
class InboxAction {
  const InboxAction({required this.label, required this.url});

  static const hosts = {'panel.tianjiyun.org', 'cn-panel.tianjiyun.org'};

  final String label;
  final String url;

  Map<String, Object?> toJson() => {'label': label, 'url': url};

  static InboxAction? fromJson(Object? json) {
    if (json is! Map) return null;
    return fromValues(json['label'], json['url']);
  }

  static InboxAction? fromValues(Object? label, Object? url) {
    final text = _stringOf(label);
    final raw = _stringOf(url);
    if (text == null || raw == null) return null;
    final uri = Uri.tryParse(raw);
    if (uri == null || !uri.isScheme('https')) return null;
    if (!hosts.contains(uri.host.toLowerCase())) return null;
    return InboxAction(label: text, url: uri.toString());
  }
}

@immutable
class InboxMessage {
  const InboxMessage({
    required this.id,
    this.kind = '',
    this.title,
    this.body,
    this.action,
    this.createdAt = 0,
    this.expiresAt,
    this.read = false,
  });

  final String id;
  final String kind;
  final String? title;
  final String? body;
  final InboxAction? action;

  final int createdAt;
  final int? expiresAt;
  final bool read;

  bool get isGiftCard => kind.startsWith('giftcard.');

  DateTime? get createdAtTime => _timeOf(createdAt);

  DateTime? get expiresAtTime => _timeOf(expiresAt);

  String get displayTitle {
    final title = this.title?.trim() ?? '';
    if (title.isNotEmpty) return title;
    return noticeBodyExcerpt(body) ?? '';
  }

  bool isExpiredAt(DateTime now) {
    final expiresAt = this.expiresAt;
    if (expiresAt == null || expiresAt <= 0) return false;
    return expiresAt <= now.millisecondsSinceEpoch ~/ 1000;
  }

  InboxMessage copyWith({bool? read}) {
    return InboxMessage(
      id: id,
      kind: kind,
      title: title,
      body: body,
      action: action,
      createdAt: createdAt,
      expiresAt: expiresAt,
      read: read ?? this.read,
    );
  }

  Map<String, Object?> toJson() => {
    'id': id,
    'kind': kind,
    if (title != null) 'title': title,
    if (body != null) 'body': body,
    if (action != null) 'action': action!.toJson(),
    'created_at': createdAt,
    if (expiresAt != null) 'expires_at': expiresAt,
    'read': read,
  };

  static InboxMessage? fromJson(Object? json) {
    if (json is! Map) return null;
    final id = _stringOf(json['id']);
    if (id == null) return null;
    final action = json['action'] == null
        ? null
        : InboxAction.fromJson(json['action']);
    final flag = json['read'];
    final read = flag is bool ? flag : (_intOf(json['read_at']) ?? 0) > 0;
    return InboxMessage(
      id: id,
      kind: _stringOf(json['kind']) ?? '',
      title: _stringOf(json['title']),
      body: _stringOf(json['body']),
      action: action,
      createdAt: _intOf(json['created_at']) ?? 0,
      expiresAt: _intOf(json['expires_at']),
      read: read,
    );
  }
}

List<InboxMessage>? parseInboxMessages(Object? json, {required DateTime now}) {
  if (json is! Map) return null;
  final rawItems = json['items'];
  if (rawItems == null) return const [];
  if (rawItems is! List) return null;
  final messages = <InboxMessage>[];
  for (final item in rawItems) {
    final message = InboxMessage.fromJson(item);
    if (message == null) continue;
    if (message.isExpiredAt(now)) continue;
    messages.add(message);
  }
  messages.sort((a, b) => b.createdAt.compareTo(a.createdAt));
  return messages.take(inboxMessageLimit).toList(growable: false);
}

List<InboxMessage>? parseCachedInboxMessages(
  String? raw, {
  required DateTime now,
}) {
  if (raw == null || raw.isEmpty) return const [];
  final decoded = _tryDecodeList(raw);
  if (decoded == null) return const [];
  final messages = <InboxMessage>[];
  for (final item in decoded) {
    final message = InboxMessage.fromJson(item);
    if (message == null) continue;
    if (message.isExpiredAt(now)) continue;
    messages.add(message);
  }
  messages.sort((a, b) => b.createdAt.compareTo(a.createdAt));
  return messages;
}

List<Object?>? _tryDecodeList(String raw) {
  try {
    final decoded = json.decode(raw);
    return decoded is List ? decoded : null;
  } catch (_) {
    return null;
  }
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
