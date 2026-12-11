import 'dart:convert';

import 'package:fl_clash/core/health/feedback.dart';
import 'package:flutter_test/flutter_test.dart';

class _FakeTransport implements FeedbackTransport {
  _FakeTransport(this.responses);

  final List<({int status, String body, String? retryAfter})> responses;
  final bodies = <Map<String, Object?>>[];
  final authorizations = <String>[];
  int calls = 0;

  @override
  Future<({int status, String body, String? retryAfter})> post({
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

class _ThrowingTransport implements FeedbackTransport {
  @override
  Future<({int status, String body, String? retryAfter})> post({
    required Uri endpoint,
    required String authorization,
    required List<int> body,
    required Duration timeout,
  }) async {
    throw const FormatException('unreachable');
  }
}

FeedbackRequest _request({
  FeedbackKind kind = FeedbackKind.issue,
  String text = 'The line keeps dropping',
  String? logCode,
}) {
  return FeedbackRequest(
    kind: kind,
    text: text,
    appVersion: '0.9.102 Beta',
    platform: 'windows',
    logCode: logCode,
  );
}

FeedbackTarget _target(List<Uri> invalidated) {
  return FeedbackTarget(
    endpoint: Uri.parse('https://sub1.tianjiyun.org/s/tianji-client/feedback'),
    authorization: (_) async => 'Bearer session',
    invalidate: invalidated.add,
  );
}

void main() {
  test('an issue sends every field the server expects', () async {
    final transport = _FakeTransport([
      (
        status: 200,
        body: '{"ok":true,"ticket_id":42,"ticket_url":"https://support/42"}',
        retryAfter: null,
      ),
    ]);
    final result = await submitClientFeedback(
      request: _request(logCode: 'TJ-7K3M2Q'),
      target: _target([]),
      transport: transport,
    );

    expect(result.isSuccess, isTrue);
    expect(result.ticketId, 42);
    expect(result.ticketUrl, 'https://support/42');
    expect(transport.bodies.single, {
      'kind': 'issue',
      'text': 'The line keeps dropping',
      'log_code': 'TJ-7K3M2Q',
      'app_version': '0.9.102 Beta',
      'platform': 'windows',
    });
  });

  test('an idea trims the text and leaves log_code out', () async {
    final transport = _FakeTransport([
      (
        status: 200,
        body: '{"ok":true,"ticket_id":7,"ticket_url":null}',
        retryAfter: null,
      ),
    ]);
    final result = await submitClientFeedback(
      request: _request(kind: FeedbackKind.idea, text: '  Dark mode  '),
      target: _target([]),
      transport: transport,
    );

    expect(result.ticketId, 7);
    expect(transport.bodies.single['kind'], 'idea');
    expect(transport.bodies.single['text'], 'Dark mode');
    expect(transport.bodies.single.containsKey('log_code'), isFalse);
  });

  test('empty or over-long text never reaches the server', () async {
    final transport = _FakeTransport([
      (status: 200, body: '{"ok":true,"ticket_id":1}', retryAfter: null),
    ]);
    expect(
      (await submitClientFeedback(
        request: _request(text: '   '),
        target: _target([]),
        transport: transport,
      )).failure,
      FeedbackFailureKind.invalidText,
    );
    expect(
      (await submitClientFeedback(
        request: _request(text: 'x' * 1001),
        target: _target([]),
        transport: transport,
      )).failure,
      FeedbackFailureKind.invalidText,
    );
    expect(transport.calls, 0);
  });

  test('404 is the unlaunched server, so the caller falls back', () async {
    final result = await submitClientFeedback(
      request: _request(),
      target: _target([]),
      transport: _FakeTransport([(status: 404, body: '', retryAfter: null)]),
    );
    expect(result.failure, FeedbackFailureKind.unavailable);
  });

  test('403 carries the message for the user and a fallback', () async {
    final result = await submitClientFeedback(
      request: _request(),
      target: _target([]),
      transport: _FakeTransport([
        (
          status: 403,
          body: '{"ok":false,"message":"仅有效实付或充值客户可提交工单"}',
          retryAfter: null,
        ),
      ]),
    );
    expect(result.failure, FeedbackFailureKind.forbidden);
    expect(result.message, '仅有效实付或充值客户可提交工单');
  });

  test('503 keeps the server message for a server fault', () async {
    final result = await submitClientFeedback(
      request: _request(),
      target: _target([]),
      transport: _FakeTransport([
        (status: 503, body: '{"ok":false,"message":"服务维护中"}', retryAfter: null),
      ]),
    );
    expect(result.failure, FeedbackFailureKind.serverError);
    expect(result.message, '服务维护中');
  });

  test('429 reads Retry-After in seconds', () async {
    final result = await submitClientFeedback(
      request: _request(),
      target: _target([]),
      transport: _FakeTransport([(status: 429, body: '', retryAfter: '120')]),
    );
    expect(result.failure, FeedbackFailureKind.tooManyRequests);
    expect(result.retryAfter, const Duration(seconds: 120));
  });

  test('400 and 413 mean the text is not acceptable', () async {
    for (final status in [400, 413]) {
      final result = await submitClientFeedback(
        request: _request(),
        target: _target([]),
        transport: _FakeTransport([
          (
            status: status,
            body: '{"ok":false,"message":"too long"}',
            retryAfter: null,
          ),
        ]),
      );
      expect(result.failure, FeedbackFailureKind.invalidText);
      expect(result.message, 'too long');
    }
  });

  test('401 invalidates the session and retries once', () async {
    final invalidated = <Uri>[];
    final result = await submitClientFeedback(
      request: _request(),
      target: _target(invalidated),
      transport: _FakeTransport([
        (status: 401, body: '', retryAfter: null),
        (status: 401, body: '', retryAfter: null),
      ]),
    );
    expect(result.failure, FeedbackFailureKind.unauthorized);
    expect(invalidated, hasLength(1));
  });

  test(
    'a network failure is unavailable so the caller can fall back',
    () async {
      final result = await submitClientFeedback(
        request: _request(),
        target: _target([]),
        transport: _ThrowingTransport(),
      );
      expect(result.failure, FeedbackFailureKind.unavailable);
    },
  );
}
