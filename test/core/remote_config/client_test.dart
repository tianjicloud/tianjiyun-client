import 'dart:convert';
import 'dart:io';

import 'package:fl_clash/core/remote_config/notice_history.dart';
import 'package:fl_clash/core/remote_config/remote_config_client.dart';
import 'package:fl_clash/core/remote_config/remote_config_verifier.dart';
import 'package:flutter_test/flutter_test.dart';

const _installationId = '0123456789abcdef0123456789abcdef';
const _issuedAt = 1764547200;
const _endpoint =
    'https://sub1.tianjiyun.org/s/tianji-client/config'
    '?platform=android&version=0.9.29';

DateTime _inWindow() =>
    DateTime.fromMillisecondsSinceEpoch((_issuedAt + 60) * 1000, isUtc: true);

Map<String, String> _fixture() {
  final raw = File(
    'test/fixtures/remote_config/signed_v1.json',
  ).readAsStringSync();
  final map = Map<String, Object?>.from(json.decode(raw) as Map);
  return {
    'kid': map['kid'] as String,
    'payload': map['payload'] as String,
    'sig': map['sig'] as String,
  };
}

String _envelopeBody(Map<String, String> envelope) => json.encode(envelope);

class _FakeTransport implements RemoteConfigTransport {
  _FakeTransport(this.response);

  RemoteConfigHttpResponse response;
  final calls = <({Uri endpoint, String authorization, String? etag})>[];

  @override
  Future<RemoteConfigHttpResponse> fetch({
    required Uri endpoint,
    required String authorization,
    String? etag,
    required Duration timeout,
  }) async {
    calls.add((endpoint: endpoint, authorization: authorization, etag: etag));
    return response;
  }
}

class _FakeStore implements RemoteConfigStore {
  _FakeStore({this.envelope, Set<String>? dismissed, Set<String>? seenCritical})
    : dismissed = dismissed ?? <String>{},
      seenCritical = seenCritical ?? <String>{};

  StoredRemoteConfigEnvelope? envelope;
  Set<String> dismissed;
  Set<String> seenCritical;
  List<NoticeRecord> history = const [];
  var saves = 0;

  @override
  Future<StoredRemoteConfigEnvelope?> readEnvelope() async => envelope;

  @override
  Future<void> saveEnvelope(StoredRemoteConfigEnvelope value) async {
    envelope = value;
    saves++;
  }

  @override
  Future<Set<String>> readDismissedNoticeIds() async => dismissed;

  @override
  Future<void> saveDismissedNoticeIds(Set<String> ids) async {
    dismissed = ids;
  }

  @override
  Future<Set<String>> readSeenCriticalNoticeIds() async => seenCritical;

  @override
  Future<void> saveSeenCriticalNoticeIds(Set<String> ids) async {
    seenCritical = ids;
  }

  @override
  Future<List<NoticeRecord>> readNoticeHistory() async => history;

  @override
  Future<void> saveNoticeHistory(List<NoticeRecord> records) async {
    history = records;
  }
}

StoredRemoteConfigEnvelope _stored(
  Map<String, String> fixture, {
  String? etag,
}) {
  return StoredRemoteConfigEnvelope(
    kid: fixture['kid']!,
    payload: fixture['payload']!,
    sig: fixture['sig']!,
    etag: etag,
  );
}

RemoteConfigClient _client(_FakeTransport transport, _FakeStore store) {
  return RemoteConfigClient(
    transport: transport,
    verifier: RemoteConfigVerifier(clock: _inWindow),
    store: store,
  );
}

void main() {
  final fixture = _fixture();

  test('200 stores the envelope and ETag', () async {
    final transport = _FakeTransport(
      RemoteConfigHttpResponse(
        statusCode: 200,
        etag: 'etag-1',
        body: _envelopeBody(fixture),
      ),
    );
    final store = _FakeStore();
    final config = await _client(transport, store).fetch(
      endpoint: Uri.parse(_endpoint),
      installationId: _installationId,
      authorization: (_) async => 'Bearer token',
      invalidate: (_) {},
    );
    expect(config, isNotNull);
    expect(config!.profileUpdateHours, 3);
    expect(store.saves, 1);
    expect(store.envelope?.etag, 'etag-1');
    expect(store.envelope?.payload, fixture['payload']);
    expect(transport.calls.single.etag, isNull);
    expect(transport.calls.single.authorization, 'Bearer token');
  });

  test('304 returns the cached config and sends the stored ETag', () async {
    final transport = _FakeTransport(
      const RemoteConfigHttpResponse(statusCode: 304),
    );
    final store = _FakeStore(envelope: _stored(fixture, etag: 'etag-1'));
    final config = await _client(transport, store).fetch(
      endpoint: Uri.parse(_endpoint),
      installationId: _installationId,
      authorization: (_) async => 'Bearer token',
      invalidate: (_) {},
    );
    expect(config, isNotNull);
    expect(transport.calls.single.etag, 'etag-1');
    expect(store.saves, 0);
  });

  test('401 invalidates the cached session and keeps the old config', () async {
    final transport = _FakeTransport(
      const RemoteConfigHttpResponse(statusCode: 401),
    );
    final store = _FakeStore(envelope: _stored(fixture, etag: 'etag-1'));
    Uri? invalidated;
    final config = await _client(transport, store).fetch(
      endpoint: Uri.parse(_endpoint),
      installationId: _installationId,
      authorization: (_) async => 'Bearer stale',
      invalidate: (endpoint) => invalidated = endpoint,
    );
    expect(config, isNotNull);
    expect(invalidated, Uri.parse(_endpoint));
    expect(store.envelope?.etag, 'etag-1');
  });

  test('404 is silent and keeps the old config', () async {
    final transport = _FakeTransport(
      const RemoteConfigHttpResponse(statusCode: 404),
    );
    final store = _FakeStore(envelope: _stored(fixture, etag: 'etag-1'));
    final config = await _client(transport, store).fetch(
      endpoint: Uri.parse(_endpoint),
      installationId: _installationId,
      authorization: (_) async => 'Bearer token',
      invalidate: (_) {},
    );
    expect(config, isNotNull);
    expect(store.saves, 0);
    expect(store.envelope?.etag, 'etag-1');
  });

  test('a rejected 200 does not overwrite the last valid config', () async {
    final tampered = Map<String, String>.from(fixture);
    final bytes = base64Url.decode(base64.normalize(fixture['payload']!));
    bytes[0] ^= 0x01;
    tampered['payload'] = base64Url.encode(bytes).replaceAll('=', '');
    final transport = _FakeTransport(
      RemoteConfigHttpResponse(
        statusCode: 200,
        etag: 'etag-2',
        body: _envelopeBody(tampered),
      ),
    );
    final store = _FakeStore(envelope: _stored(fixture, etag: 'etag-1'));
    final config = await _client(transport, store).fetch(
      endpoint: Uri.parse(_endpoint),
      installationId: _installationId,
      authorization: (_) async => 'Bearer token',
      invalidate: (_) {},
    );
    expect(config, isNotNull);
    expect(store.saves, 0);
    expect(store.envelope?.etag, 'etag-1');
  });

  test('formatRemoteConfigIfNoneMatch preserves strong and weak ETags', () {
    expect(formatRemoteConfigIfNoneMatch(null), isNull);
    expect(formatRemoteConfigIfNoneMatch('  '), isNull);
    expect(formatRemoteConfigIfNoneMatch('abc123'), '"abc123"');
    expect(formatRemoteConfigIfNoneMatch('"abc123"'), '"abc123"');
    expect(formatRemoteConfigIfNoneMatch('W/"abc123"'), 'W/"abc123"');
    expect(formatRemoteConfigIfNoneMatch('*'), '*');
  });
}
