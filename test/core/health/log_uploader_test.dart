import 'dart:convert';

import 'package:fl_clash/core/health/log_uploader.dart';
import 'package:flutter_test/flutter_test.dart';

class _FakeTransport implements LogUploadTransport {
  _FakeTransport(this.responses);

  final List<({int status, String body})> responses;
  final bodies = <Map<String, Object?>>[];
  final authorizations = <String>[];
  int calls = 0;

  @override
  Future<({int status, String body})> post({
    required Uri endpoint,
    required String authorization,
    required List<int> body,
    required Duration timeout,
  }) async {
    authorizations.add(authorization);
    bodies.add(json.decode(utf8.decode(body)) as Map<String, Object?>);
    final response = responses[calls.clamp(0, responses.length - 1)];
    calls++;
    return response;
  }
}

LogUploadRequest _request({
  LogUploadKind kind = LogUploadKind.user,
  String? requestId,
}) {
  return LogUploadRequest(
    kind: kind,
    createdAt: DateTime.utc(2026, 12, 1, 10),
    appVersion: '0.9.30',
    platform: 'android',
    osVersion: 'Android 15',
    contentGzipBase64: 'H4sIAAAA',
    requestId: requestId,
    note: 'help',
  );
}

LogUploadTarget _target(void Function(Uri) invalidate) {
  return LogUploadTarget(
    endpoint: Uri.parse('https://sub1.tianjiyun.org/s/tianji-client/logs'),
    authorization: (_) async => 'Bearer session',
    invalidate: invalidate,
  );
}

void main() {
  test('401 invalidates the session and retries once', () async {
    final transport = _FakeTransport([
      (status: 401, body: ''),
      (status: 200, body: '{"ok":true,"code":"TJ-7K3M2Q"}'),
    ]);
    final invalidated = <Uri>[];
    final result = await uploadLogBundle(
      request: _request(),
      target: _target(invalidated.add),
      transport: transport,
    );
    expect(result.isSuccess, isTrue);
    expect(result.code, 'TJ-7K3M2Q');
    expect(transport.calls, 2);
    expect(invalidated, hasLength(1));
  });

  test('reports the status after a second 401', () async {
    final transport = _FakeTransport([
      (status: 401, body: ''),
      (status: 401, body: ''),
    ]);
    final result = await uploadLogBundle(
      request: _request(),
      target: _target((_) {}),
      transport: transport,
    );
    expect(result.isSuccess, isFalse);
    expect(result.error, 'HTTP 401');
    expect(transport.calls, 2);
  });

  test('a requested upload carries the request id', () async {
    final transport = _FakeTransport([
      (status: 200, body: '{"ok":true,"code":"TJ-ABC123"}'),
    ]);
    await uploadLogBundle(
      request: _request(
        kind: LogUploadKind.requested,
        requestId: 'lr-20261201-0001',
      ),
      target: _target((_) {}),
      transport: transport,
    );
    expect(transport.bodies.single['kind'], 'requested');
    expect(transport.bodies.single['request_id'], 'lr-20261201-0001');
  });

  test('a crash upload has no request id', () {
    final json = _request(kind: LogUploadKind.crash).toJson();
    expect(json['kind'], 'crash');
    expect(json.containsKey('request_id'), isFalse);
    expect(json['content_gzip_base64'], 'H4sIAAAA');
  });

  test('the same log request is only asked once', () {
    final handled = HandledLogRequests();
    expect(handled.shouldAsk('lr-1'), isTrue);
    expect(handled.mark('lr-1'), isTrue);
    expect(handled.shouldAsk('lr-1'), isFalse);
    expect(handled.mark('lr-1'), isFalse);
    handled.restore(['lr-2']);
    expect(handled.shouldAsk('lr-1'), isTrue);
    expect(handled.shouldAsk('lr-2'), isFalse);
    expect(handled.shouldAsk(''), isFalse);
  });

  test('a failed POST returns the reason', () async {
    final transport = _FakeTransport([(status: 500, body: '')]);
    final result = await uploadLogBundle(
      request: _request(),
      target: _target((_) {}),
      transport: transport,
    );
    expect(result.isSuccess, isFalse);
    expect(result.error, 'HTTP 500');
  });
}
