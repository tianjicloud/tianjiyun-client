import 'dart:convert';

import 'package:fl_clash/core/inbox/inbox_message.dart';
import 'package:flutter_test/flutter_test.dart';

final _now = DateTime.utc(2026, 1, 1, 12);

int _seconds(DateTime time) => time.millisecondsSinceEpoch ~/ 1000;

void main() {
  test('parses a full item, keeps an https action and reads the fields', () {
    final messages = parseInboxMessages(
      jsonDecode('''
      {
        "ok": true,
        "unread": 1,
        "items": [
          {
            "id": "101",
            "kind": "giftcard.received",
            "title": "礼品卡已到账",
            "body": "¥50.00 已存入账户余额",
            "action": {"label": "查看余额", "url": "https://panel.tianjiyun.org/topup"},
            "created_at": ${_seconds(_now.subtract(const Duration(hours: 1)))},
            "expires_at": null,
            "read_at": null
          }
        ]
      }
      '''),
      now: _now,
    );

    expect(messages, hasLength(1));
    final message = messages!.single;
    expect(message.id, '101');
    expect(message.isGiftCard, isTrue);
    expect(message.displayTitle, '礼品卡已到账');
    expect(message.action?.label, '查看余额');
    expect(message.action?.url, 'https://panel.tianjiyun.org/topup');
    expect(message.read, isFalse);
    expect(message.createdAtTime, isNotNull);
  });

  test('keeps only an https action on a whitelisted panel host', () {
    final messages = parseInboxMessages({
      'items': [
        {
          'id': '1',
          'action': {'label': 'http', 'url': 'http://panel.tianjiyun.org/x'},
        },
        {
          'id': '2',
          'action': {'label': '坏链接', 'url': 'not a url'},
        },
        {
          'id': '3',
          'action': {'label': '无主机', 'url': 'https://'},
        },
        {
          'id': '4',
          'action': {'url': 'https://panel.tianjiyun.org/x'},
        },
        {
          'id': '5',
          'action': {'label': '其他域名', 'url': 'https://example.com/x'},
        },
        {
          'id': '6',
          'action': {
            'label': 'panel',
            'url': 'https://panel.tianjiyun.org/topup',
          },
        },
        {
          'id': '7',
          'action': {
            'label': 'cn panel',
            'url': 'https://cn-panel.tianjiyun.org/topup',
          },
        },
      ],
    }, now: _now);

    expect(messages, hasLength(7));
    for (final message in messages!.take(5)) {
      expect(message.action, isNull);
    }
    expect(messages[5].action?.label, 'panel');
    expect(messages[6].action?.label, 'cn panel');
  });

  test('filters expired items and keeps the newest first', () {
    final messages = parseInboxMessages({
      'items': [
        {'id': 'new', 'created_at': _seconds(_now)},
        {
          'id': 'old',
          'created_at': _seconds(_now.subtract(const Duration(hours: 2))),
        },
        {
          'id': 'expired',
          'created_at': _seconds(_now),
          'expires_at': _seconds(_now.subtract(const Duration(minutes: 1))),
        },
        {
          'id': 'live',
          'created_at': _seconds(_now.subtract(const Duration(hours: 1))),
          'expires_at': _seconds(_now.add(const Duration(days: 1))),
        },
      ],
    }, now: _now);

    expect(messages!.map((message) => message.id), ['new', 'live', 'old']);
  });

  test('every giftcard kind shows the gift glyph', () {
    final messages = parseInboxMessages({
      'items': [
        {'id': 'gifted', 'kind': 'giftcard.gifted'},
        {'id': 'received', 'kind': 'giftcard.received'},
        {'id': 'other', 'kind': 'account.security'},
      ],
    }, now: _now);

    expect(
      {for (final message in messages!) message.id: message.isGiftCard},
      {'gifted': true, 'received': true, 'other': false},
    );
  });

  test('tolerates missing fields and unknown kinds', () {
    final messages = parseInboxMessages({
      'items': [
        {'id': 'only-id', 'kind': 'something.new'},
        {'kind': 'giftcard.received'},
        null,
        'not-an-object',
      ],
    }, now: _now);

    expect(messages, hasLength(1));
    final message = messages!.single;
    expect(message.id, 'only-id');
    expect(message.isGiftCard, isFalse);
    expect(message.displayTitle, '');
    expect(message.createdAt, 0);
    expect(message.read, isFalse);
  });

  test('rejects a malformed envelope and accepts missing items', () {
    expect(parseInboxMessages('nope', now: _now), isNull);
    expect(parseInboxMessages(<Object?>[], now: _now), isNull);
    expect(parseInboxMessages({'ok': true}, now: _now), isEmpty);
    expect(parseInboxMessages({'items': 'nope'}, now: _now), isNull);
  });

  test('reads the boolean field and the older read_at field', () {
    expect(InboxMessage.fromJson({'id': '1', 'read': false})!.read, isFalse);
    expect(InboxMessage.fromJson({'id': '2', 'read': true})!.read, isTrue);
    expect(InboxMessage.fromJson({'id': '3', 'read_at': 0})!.read, isFalse);
    expect(
      InboxMessage.fromJson({'id': '4', 'read_at': 1765530000})!.read,
      isTrue,
    );
  });

  test('parses the cache and drops entries that expired since then', () {
    final raw = json.encode([
      {'id': 'kept', 'created_at': _seconds(_now)},
      {
        'id': 'gone',
        'created_at': _seconds(_now),
        'expires_at': _seconds(_now.subtract(const Duration(hours: 1))),
      },
    ]);
    final messages = parseCachedInboxMessages(raw, now: _now);
    expect(messages!.map((message) => message.id), ['kept']);
    expect(parseCachedInboxMessages('broken', now: _now), isEmpty);
    expect(parseCachedInboxMessages(null, now: _now), isEmpty);
  });
}
