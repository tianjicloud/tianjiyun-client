class AutoUpdateBackoff {
  final _failures = <int, int>{};
  final _failedAt = <int, DateTime>{};

  int failureCount(int profileId) => _failures[profileId] ?? 0;

  /// The earliest the next automatic attempt may run, or null before any
  /// failure.
  DateTime? nextAttemptAt(int profileId, Duration interval) {
    final failures = _failures[profileId];
    final failedAt = _failedAt[profileId];
    if (failures == null || failedAt == null) return null;
    return failedAt.add(retryDelay(failures: failures, interval: interval));
  }

  void recordFailure(int profileId, DateTime at) {
    _failures[profileId] = failureCount(profileId) + 1;
    _failedAt[profileId] = at;
  }

  void recordSuccess(int profileId) {
    _failures.remove(profileId);
    _failedAt.remove(profileId);
  }

  static Duration retryDelay({
    required int failures,
    required Duration interval,
  }) {
    if (failures <= 0) return Duration.zero;
    final exponent = (failures - 1).clamp(0, 20);
    final delay = Duration(minutes: 15 * (1 << exponent));
    return delay < interval ? delay : interval;
  }
}
