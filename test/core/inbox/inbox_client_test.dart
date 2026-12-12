import 'dart:convert';
import 'dart:io';

import 'package:fl_clash/core/inbox/inbox_client.dart';
import 'package:flutter_test/flutter_test.dart';

class _FakeTransport implements InboxTransport {
  _FakeTransport(this.response);

  InboxHttpResponse response;
  Exception? error;
  final fetches = <({Uri endpoint, String authorization, String? etag})>[];
  final reads = <Map<String, Object?>>[];
  int readStatus = 200;

  @override
  Future<InboxHttpResponse> fetch({
    required Uri endpoint,
    required String authorization,
    String? etag,
    required Duration timeout,
  }) async {
    fetches.add((endpoint: endpoint, authorization: authorization, etag: etag));
    if (error != null) throw error!;
    return response;
  }

  @override
  Future<int> markRead({
    required Uri endpoint,
    required String authorization,
    required Map<String, Object?> body,
    required Duration timeout,
  }) async {
    reads.add(body);
    if (error != null) throw error!;
    return readStatus;
  }
}

class _FakeStore implements InboxStore {
  _FakeStore({this.cache, this.etag});

  String? cache;
  String? etag;
  var cacheSaves = 0;
  var etagSaves = 0;

  @override
  Future<String?> readCache() async => cache;

  @override
  Future<void> saveCache(String? value) async {
    cache = value;
    cacheSaves++;
  }

  @override
  Future<String?> readEtag() async => etag;

  @override
  Future<void> saveEtag(String? value) async {
    etag = value;
    etagSaves++;
  }
}

final _endpoint = Uri.parse('https://sub1.tianjiyun.org/s/tianji-client/inbox');
final _now = DateTime.now();

int _seconds(DateTime time) => time.millisecondsSinceEpoch ~/ 1000;

String _cacheWith(String id) => json.encode([
  {'id': id, 'created_at': _seconds(_now)},
]);

InboxClient _client(_FakeTransport transport, _FakeStore store) =>
    InboxClient(transport: transport, store: store);

void main() {
  test('200 stores the list and ETag and returns the items', () async {
    final transport = _FakeTransport(
      InboxHttpResponse(
        statusCode: 200,
        etag: 'abc',
        body: json.encode({
          'ok': true,
          'unread': 1,
          'items': [
            {
              'id': '101',
              'kind': 'giftcard.received',
              'title': '礼品卡已到账',
              'created_at': _seconds(_now),
            },
          ],
        }),
      ),
    );
    final store = _FakeStore();
    final result = await _client(transport, store).fetch(
      endpoint: _endpoint,
      authorization: () async => 'Bearer token',
      invalidate: () {},
    );

    expect(result.status, InboxFetchStatus.updated);
    expect(result.messages.single.id, '101');
    expect(store.etag, 'abc');
    expect(store.cache, isNotNull);
    expect(transport.fetches.single.authorization, 'Bearer token');
  });

  test('304 keeps the cache and touches no store', () async {
    final transport = _FakeTransport(
      const InboxHttpResponse(statusCode: 304, etag: 'abc'),
    );
    final store = _FakeStore(cache: _cacheWith('cached'), etag: 'abc');
    final result = await _client(transport, store).fetch(
      endpoint: _endpoint,
      authorization: () async => 'Bearer token',
      invalidate: () {},
    );

    expect(result.status, InboxFetchStatus.notModified);
    expect(result.messages.single.id, 'cached');
    expect(transport.fetches.single.etag, 'abc');
    expect(store.cacheSaves, 0);
    expect(store.etagSaves, 0);
  });

  test('404 is silent and clears the cache', () async {
    final transport = _FakeTransport(const InboxHttpResponse(statusCode: 404));
    final store = _FakeStore(cache: _cacheWith('cached'), etag: 'abc');
    final result = await _client(transport, store).fetch(
      endpoint: _endpoint,
      authorization: () async => 'Bearer token',
      invalidate: () {},
    );

    expect(result.status, InboxFetchStatus.disabled);
    expect(result.messages, isEmpty);
    expect(store.cache, isNull);
    expect(store.etag, isNull);
  });

  test('a server or network failure keeps the cache', () async {
    final store = _FakeStore(cache: _cacheWith('cached'), etag: 'abc');
    final failing = _FakeTransport(const InboxHttpResponse(statusCode: 500));
    final server = await _client(failing, store).fetch(
      endpoint: _endpoint,
      authorization: () async => 'Bearer token',
      invalidate: () {},
    );
    expect(server.status, InboxFetchStatus.failed);
    expect(server.messages.single.id, 'cached');

    final offline = _FakeTransport(const InboxHttpResponse(statusCode: 200))
      ..error = const SocketException('offline');
    final network = await _client(offline, store).fetch(
      endpoint: _endpoint,
      authorization: () async => 'Bearer token',
      invalidate: () {},
    );
    expect(network.status, InboxFetchStatus.failed);
    expect(network.messages.single.id, 'cached');
    expect(store.cache, isNotNull);
  });

  test('a malformed 200 body keeps the cache', () async {
    final transport = _FakeTransport(
      const InboxHttpResponse(statusCode: 200, body: 'not json'),
    );
    final store = _FakeStore(cache: _cacheWith('cached'));
    final result = await _client(transport, store).fetch(
      endpoint: _endpoint,
      authorization: () async => 'Bearer token',
      invalidate: () {},
    );

    expect(result.status, InboxFetchStatus.failed);
    expect(result.messages.single.id, 'cached');
  });

  test('401 invalidates the session and keeps the cache', () async {
    final transport = _FakeTransport(const InboxHttpResponse(statusCode: 401));
    final store = _FakeStore(cache: _cacheWith('cached'), etag: 'abc');
    var invalidated = false;
    final result = await _client(transport, store).fetch(
      endpoint: _endpoint,
      authorization: () async => 'Bearer token',
      invalidate: () => invalidated = true,
    );

    expect(result.status, InboxFetchStatus.failed);
    expect(result.messages.single.id, 'cached');
    expect(invalidated, isTrue);
  });

  test('no authorization leaves the cache alone', () async {
    final transport = _FakeTransport(const InboxHttpResponse(statusCode: 200));
    final store = _FakeStore(cache: _cacheWith('cached'));
    final result = await _client(transport, store).fetch(
      endpoint: _endpoint,
      authorization: () async => null,
      invalidate: () {},
    );

    expect(result.status, InboxFetchStatus.failed);
    expect(transport.fetches, isEmpty);
    expect(result.messages.single.id, 'cached');
  });

  test('markRead sends ids or all and reports the status', () async {
    final transport = _FakeTransport(const InboxHttpResponse(statusCode: 200));
    final store = _FakeStore();
    final client = _client(transport, store);
    final endpoint = _endpoint.replace(path: inboxReadPath);

    expect(
      await client.markRead(
        endpoint: endpoint,
        authorization: () async => 'Bearer token',
        ids: ['101', '102'],
      ),
      isTrue,
    );
    expect(transport.reads.last, {
      'ids': ['101', '102'],
    });

    expect(
      await client.markRead(
        endpoint: endpoint,
        authorization: () async => 'Bearer token',
        all: true,
      ),
      isTrue,
    );
    expect(transport.reads.last, {'all': true});

    transport.readStatus = 500;
    expect(
      await client.markRead(
        endpoint: endpoint,
        authorization: () async => 'Bearer token',
        all: true,
      ),
      isFalse,
    );
  });
}
