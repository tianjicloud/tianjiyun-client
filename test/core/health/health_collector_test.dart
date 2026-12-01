import 'package:fl_clash/core/health/health_events.dart';
import 'package:fl_clash/core/health/health_models.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('collects every event into the current window', () {
    final now = DateTime.utc(2026, 12, 1, 10);
    final collector = HealthCollector(now: now);

    collector.connectAttempt();
    collector.connectAttempt();
    collector.connectSuccess();
    collector.connectFailure(ConnectFailure.timeout);
    collector.delaySample('香港 02', 48);
    collector.delaySample('香港 02', 120);
    collector.delayFailure('香港 03', timedOut: true);
    collector.selectedSeconds('香港 02', 1500);
    collector.autoSwitch(
      group: '自动选择',
      from: '香港 02',
      to: '香港 03',
      at: 1764565000,
    );
    collector.subscriptionAttempt();
    collector.subscriptionNotModified();
    collector.subscriptionHostFallback();
    collector.subscriptionFailure(ConnectFailure.http5xx);
    collector.exitCheck(ExitCheckResult.verified);
    collector.exitCheck(ExitCheckResult.failed);

    final body = collector.window.toBody(
      appVersion: '0.9.30',
      platform: 'android',
      osVersion: 'Android 15',
    );

    expect(body['schema'], 1);
    expect(body['connect'], {
      'attempts': 2,
      'successes': 1,
      'failures': {'timeout': 1},
    });
    expect(body['nodes'], hasLength(2));
    final hongKong = (body['nodes'] as List).first as Map;
    expect(hongKong['probes'], 2);
    expect(hongKong['selected_seconds'], 1500);
    expect(hongKong['delay_p50_ms'], 48);
    expect(hongKong['delay_p90_ms'], 120);
    expect(body['auto_switches'], hasLength(1));
    expect(body['subscription_updates'], {
      'attempts': 1,
      'successes': 0,
      'not_modified': 1,
      'host_fallbacks': 1,
      'failures': {'http_5xx': 1},
    });
    expect(body['exit_checks'], {'verified': 1, 'mismatch': 0, 'failed': 1});
  });

  test('p50 and p90 use the nearest rank', () {
    expect(percentile([10, 20, 30, 40], 50), 20);
    expect(percentile([10, 20, 30, 40], 90), 40);
    expect(percentile([10, 20, 30, 40, 50], 50), 30);
    expect(percentile([10, 20, 30, 40, 50], 90), 50);
    expect(percentile(const [], 90), 0);
  });

  test('keeps at most 200 nodes, dropping the fewest samples', () {
    final collector = HealthCollector(now: DateTime.utc(2026, 12, 1));
    for (var index = 0; index < 205; index++) {
      for (var probe = 0; probe <= index; probe++) {
        collector.delaySample('node-$index', 10);
      }
    }
    expect(collector.window.nodes.length, maxHealthNodes);
    expect(collector.window.nodes.containsKey('node-0'), isFalse);
    expect(collector.window.nodes.containsKey('node-204'), isTrue);
  });

  test('keeps at most 50 auto switches', () {
    final collector = HealthCollector(now: DateTime.utc(2026, 12, 1));
    for (var index = 0; index < 60; index++) {
      collector.autoSwitch(
        group: 'g',
        from: 'a$index',
        to: 'b$index',
        at: index,
      );
    }
    expect(collector.window.autoSwitches.length, maxHealthAutoSwitches);
    expect(collector.window.autoSwitches.first.to, 'b10');
    expect(collector.window.autoSwitches.last.to, 'b59');
  });

  test('rotates on the window boundary and starts a fresh window', () {
    final start = DateTime.utc(2026, 12, 1, 10);
    final collector = HealthCollector(
      now: start,
      window: const Duration(minutes: 30),
    );
    collector.connectAttempt();
    expect(collector.isDue(start.add(const Duration(minutes: 29))), isFalse);
    expect(collector.isDue(start.add(const Duration(minutes: 30))), isTrue);

    final finished = collector.rotate(
      now: start.add(const Duration(minutes: 30)),
      duration: const Duration(minutes: 30),
    );
    expect(finished.connectAttempts, 1);
    expect(collector.window.connectAttempts, 0);
  });
}
