import 'dart:convert';

import 'package:fl_clash/core/health/health_events.dart';
import 'package:fl_clash/core/health/health_models.dart';
import 'package:fl_clash/core/health/health_reporter.dart';
import 'package:flutter_test/flutter_test.dart';

class _MemoryStore implements HealthBacklogStore {
  List<Map<String, Object?>> data = [];

  @override
  Future<List<Map<String, Object?>>> read() async => [
    for (final item in data) Map<String, Object?>.of(item),
  ];

  @override
  Future<void> write(List<Map<String, Object?>> reports) async {
    data = [for (final item in reports) Map<String, Object?>.of(item)];
  }
}

class _FakeTransport implements HealthReportTransport {
  final bodies = <List<int>>[];
  int status = 200;
  Object? error;

  @override
  Future<int> post({
    required Uri endpoint,
    required String authorization,
    required List<int> body,
    required Duration timeout,
  }) async {
    bodies.add(body);
    final failure = error;
    if (failure != null) {
      Error.throwWithStackTrace(failure, StackTrace.current);
    }
    return status;
  }
}

HealthReportTarget _target({void Function(Uri)? invalidate}) {
  return HealthReportTarget(
    endpoint: Uri.parse('https://sub1.tianjiyun.org/s/tianji-client/health'),
    authorization: (_) async => 'Bearer session',
    invalidate: invalidate ?? (_) {},
  );
}

Future<Map<String, Object?>> _decode(List<int> body) async {
  return json.decode(utf8.decode(body)) as Map<String, Object?>;
}

void main() {
  test('posts a finished window once', () async {
    var now = DateTime.utc(2026, 12, 1, 10);
    final collector = HealthCollector(
      now: now,
      window: const Duration(minutes: 1),
    );
    final store = _MemoryStore();
    final transport = _FakeTransport();
    final reporter = HealthReporter(
      collector: collector,
      store: store,
      transport: transport,
      clock: () => now,
    );
    collector.connectAttempt();

    await reporter.tick(
      enabled: true,
      target: _target(),
      windowDuration: const Duration(minutes: 1),
      appVersion: '0.9.30',
      platform: 'android',
      osVersion: 'Android 15',
    );
    expect(transport.bodies, isEmpty);

    now = now.add(const Duration(minutes: 1));
    await reporter.tick(
      enabled: true,
      target: _target(),
      windowDuration: const Duration(minutes: 1),
      appVersion: '0.9.30',
      platform: 'android',
      osVersion: 'Android 15',
    );

    expect(transport.bodies, hasLength(1));
    final body = await _decode(transport.bodies.single);
    expect(body['connect'], {
      'attempts': 1,
      'successes': 0,
      'failures': <String, Object?>{},
    });
    expect(reporter.pending, isEmpty);
    expect(store.data, isEmpty);
  });

  test('does not send when consent or remote telemetry is off', () async {
    var now = DateTime.utc(2026, 12, 1, 10);
    final collector = HealthCollector(
      now: now,
      window: const Duration(minutes: 1),
    );
    final transport = _FakeTransport();
    final reporter = HealthReporter(
      collector: collector,
      store: _MemoryStore(),
      transport: transport,
      clock: () => now,
    );
    expect(
      shouldSendHealthReport(
        consent: false,
        remoteEnabled: true,
        tianjiSubscription: true,
      ),
      isFalse,
    );
    expect(
      shouldSendHealthReport(
        consent: true,
        remoteEnabled: false,
        tianjiSubscription: true,
      ),
      isFalse,
    );
    expect(
      shouldSendHealthReport(
        consent: true,
        remoteEnabled: true,
        tianjiSubscription: false,
      ),
      isFalse,
    );

    collector.connectAttempt();
    now = now.add(const Duration(minutes: 1));
    await reporter.tick(
      enabled: false,
      target: _target(),
      windowDuration: const Duration(minutes: 1),
      appVersion: '0.9.30',
      platform: 'android',
      osVersion: 'Android 15',
    );
    await reporter.tick(
      enabled: true,
      target: null,
      windowDuration: const Duration(minutes: 1),
      appVersion: '0.9.30',
      platform: 'android',
      osVersion: 'Android 15',
    );
    expect(transport.bodies, isEmpty);
  });

  test('clears the cached session after a 401 and drops that window', () async {
    var now = DateTime.utc(2026, 12, 1, 10);
    final collector = HealthCollector(
      now: now,
      window: const Duration(minutes: 1),
    );
    final transport = _FakeTransport()..status = 401;
    final store = _MemoryStore();
    final invalidated = <Uri>[];
    final reporter = HealthReporter(
      collector: collector,
      store: store,
      transport: transport,
      clock: () => now,
    );
    collector.connectAttempt();
    now = now.add(const Duration(minutes: 1));
    await reporter.tick(
      enabled: true,
      target: _target(invalidate: invalidated.add),
      windowDuration: const Duration(minutes: 1),
      appVersion: '0.9.30',
      platform: 'android',
      osVersion: 'Android 15',
    );
    expect(invalidated, hasLength(1));
    expect(reporter.pending, isEmpty);
    expect(store.data, isEmpty);
  });

  test('keeps a failed window and sends it with the next one', () async {
    var now = DateTime.utc(2026, 12, 1, 10);
    final collector = HealthCollector(
      now: now,
      window: const Duration(minutes: 1),
    );
    final transport = _FakeTransport()..error = StateError('offline');
    final store = _MemoryStore();
    final reporter = HealthReporter(
      collector: collector,
      store: store,
      transport: transport,
      clock: () => now,
    );
    collector.connectAttempt();
    now = now.add(const Duration(minutes: 1));
    await reporter.tick(
      enabled: true,
      target: _target(),
      windowDuration: const Duration(minutes: 1),
      appVersion: '0.9.30',
      platform: 'android',
      osVersion: 'Android 15',
    );
    expect(reporter.pending, hasLength(1));
    expect(store.data, hasLength(1));

    transport.error = null;
    collector.connectAttempt();
    now = now.add(const Duration(minutes: 1));
    await reporter.tick(
      enabled: true,
      target: _target(),
      windowDuration: const Duration(minutes: 1),
      appVersion: '0.9.30',
      platform: 'android',
      osVersion: 'Android 15',
    );

    expect(transport.bodies, hasLength(3));
    expect(reporter.pending, isEmpty);
    expect(store.data, isEmpty);
  });

  test('keeps at most six backlogged windows, oldest dropped', () async {
    var now = DateTime.utc(2026, 12, 1, 10);
    final collector = HealthCollector(
      now: now,
      window: const Duration(minutes: 1),
    );
    final transport = _FakeTransport()..error = StateError('offline');
    final store = _MemoryStore();
    final reporter = HealthReporter(
      collector: collector,
      store: store,
      transport: transport,
      clock: () => now,
    );
    for (var index = 0; index < 8; index++) {
      collector.connectAttempt();
      now = now.add(const Duration(minutes: 1));
      await reporter.tick(
        enabled: true,
        target: _target(),
        windowDuration: const Duration(minutes: 1),
        appVersion: '0.9.30',
        platform: 'android',
        osVersion: 'Android 15',
      );
    }
    expect(reporter.pending.length, maxPendingHealthReports);
    expect(store.data.length, maxPendingHealthReports);
    final starts = [
      for (final report in store.data) report['window_start'] as int,
    ];
    expect(
      starts.first,
      greaterThan(DateTime.utc(2026, 12, 1, 10).millisecondsSinceEpoch ~/ 1000),
    );
    expect(starts, orderedEquals([...starts]..sort()));
  });

  test('body stays within 64 KB by dropping nodes, then switches', () async {
    var now = DateTime.utc(2026, 12, 1, 10);
    final collector = HealthCollector(
      now: now,
      window: const Duration(minutes: 1),
    );
    final longName = 'x' * 400;
    for (var index = 0; index < maxHealthNodes; index++) {
      collector.delaySample('$longName-$index', 10);
      collector.selectedSeconds('$longName-$index', index);
    }
    for (var index = 0; index < 100; index++) {
      collector.autoSwitch(
        group: 'g' * 100,
        from: 'a' * 100,
        to: 'b' * 100,
        at: index,
      );
    }
    final transport = _FakeTransport();
    final reporter = HealthReporter(
      collector: collector,
      store: _MemoryStore(),
      transport: transport,
      clock: () => now,
    );
    now = now.add(const Duration(minutes: 1));
    await reporter.tick(
      enabled: true,
      target: _target(),
      windowDuration: const Duration(minutes: 1),
      appVersion: '0.9.30',
      platform: 'android',
      osVersion: 'Android 15',
    );
    expect(transport.bodies, hasLength(1));
    expect(
      transport.bodies.single.length,
      lessThanOrEqualTo(maxHealthBodyBytes),
    );
    final body = await _decode(transport.bodies.single);
    expect(body.containsKey('auto_switches'), isTrue);
  });

  test('privacy: the body carries no token, URL, domain or IP', () async {
    var now = DateTime.utc(2026, 12, 1, 10);
    final collector = HealthCollector(
      now: now,
      window: const Duration(minutes: 1),
    );
    collector.connectFailure(ConnectFailure.timeout);
    collector.delaySample('香港 02', 48);
    collector.subscriptionAttempt();
    collector.subscriptionFailure(ConnectFailure.http4xx);
    collector.exitCheck(ExitCheckResult.verified);
    final transport = _FakeTransport();
    final reporter = HealthReporter(
      collector: collector,
      store: _MemoryStore(),
      transport: transport,
      clock: () => now,
    );
    now = now.add(const Duration(minutes: 1));
    await reporter.tick(
      enabled: true,
      target: _target(),
      windowDuration: const Duration(minutes: 1),
      appVersion: '0.9.30',
      platform: 'android',
      osVersion: 'Android 15',
    );
    final text = utf8.decode(transport.bodies.single);
    expect(text, isNot(contains('http://')));
    expect(text, isNot(contains('https://')));
    expect(text, isNot(contains('token')));
    expect(text, isNot(contains('sub1.tianjiyun.org')));
    expect(text, isNot(contains('192.168.')));
    expect(text, isNot(contains('2001:db8')));
  });
}
