import 'package:fl_clash/common/auto_update_backoff.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const interval = Duration(hours: 2);
  final failedAt = DateTime(2026, 1, 1, 12);

  test('backs off by the smaller of the interval and the growing delay', () {
    final backoff = AutoUpdateBackoff();

    backoff.recordFailure(1, failedAt);
    expect(
      backoff.nextAttemptAt(1, interval),
      failedAt.add(const Duration(minutes: 15)),
    );

    backoff.recordFailure(1, failedAt);
    expect(
      backoff.nextAttemptAt(1, interval),
      failedAt.add(const Duration(minutes: 30)),
    );

    backoff.recordFailure(1, failedAt);
    expect(
      backoff.nextAttemptAt(1, interval),
      failedAt.add(const Duration(minutes: 60)),
    );
  });

  test('never waits longer than the effective interval', () {
    const shortInterval = Duration(minutes: 5);
    final backoff = AutoUpdateBackoff();

    backoff.recordFailure(1, failedAt);

    expect(
      backoff.nextAttemptAt(1, shortInterval),
      failedAt.add(shortInterval),
    );
  });

  test('a success clears the failure history', () {
    final backoff = AutoUpdateBackoff();
    backoff
      ..recordFailure(1, failedAt)
      ..recordFailure(1, failedAt);

    expect(backoff.failureCount(1), 2);
    expect(backoff.nextAttemptAt(1, interval), isNotNull);

    backoff.recordSuccess(1);

    expect(backoff.failureCount(1), 0);
    expect(backoff.nextAttemptAt(1, interval), isNull);
  });
}
