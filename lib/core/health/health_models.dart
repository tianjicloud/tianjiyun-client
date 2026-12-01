import 'dart:convert';

import 'package:fl_clash/core/health/health_events.dart';

const maxHealthNodes = 200;
const maxHealthAutoSwitches = 50;
const maxHealthDelaySamples = 2048;
const maxHealthBodyBytes = 64 * 1024;

class NodeHealth {
  NodeHealth(this.name);

  final String name;
  int probes = 0;
  int failures = 0;
  int timeouts = 0;
  int selectedSeconds = 0;
  final List<int> samples = [];

  void addSample(int delayMs) {
    probes++;
    if (samples.length < maxHealthDelaySamples) {
      samples.add(delayMs);
    } else {
      samples[(probes - 1) % maxHealthDelaySamples] = delayMs;
    }
  }

  void addFailure({required bool timedOut}) {
    probes++;
    failures++;
    if (timedOut) timeouts++;
  }

  int get delayP50 => percentile(samples, 50);

  int get delayP90 => percentile(samples, 90);

  Map<String, Object?> toJson() => {
    'name': name,
    'probes': probes,
    'failures': failures,
    'timeouts': timeouts,
    'delay_p50_ms': delayP50,
    'delay_p90_ms': delayP90,
    'selected_seconds': selectedSeconds,
  };
}

int percentile(List<int> values, int percent) {
  if (values.isEmpty) return 0;
  final sorted = List<int>.of(values)..sort();
  final rank = ((percent / 100) * sorted.length).ceil();
  return sorted[(rank - 1).clamp(0, sorted.length - 1)];
}

class AutoSwitch {
  const AutoSwitch({
    required this.group,
    required this.from,
    required this.to,
    required this.at,
  });

  final String group;
  final String from;
  final String to;
  final int at;

  Map<String, Object?> toJson() => {
    'group': group,
    'from': from,
    'to': to,
    'at': at,
  };
}

class SubscriptionHealth {
  int attempts = 0;
  int successes = 0;
  int notModified = 0;
  int hostFallbacks = 0;
  final Map<ConnectFailure, int> failures = {};

  Map<String, Object?> toJson() => {
    'attempts': attempts,
    'successes': successes,
    'not_modified': notModified,
    'host_fallbacks': hostFallbacks,
    'failures': {
      for (final entry in failures.entries)
        if (entry.value > 0) entry.key.wire: entry.value,
    },
  };
}

class ExitHealth {
  int verified = 0;
  int mismatch = 0;
  int failed = 0;

  Map<String, Object?> toJson() => {
    'verified': verified,
    'mismatch': mismatch,
    'failed': failed,
  };
}

class HealthWindow {
  HealthWindow({required this.start, required this.end});

  final DateTime start;
  DateTime end;
  int connectAttempts = 0;
  int connectSuccesses = 0;
  final Map<ConnectFailure, int> connectFailures = {};
  final Map<String, NodeHealth> nodes = {};
  final List<AutoSwitch> autoSwitches = [];
  final SubscriptionHealth subscription = SubscriptionHealth();
  final ExitHealth exitChecks = ExitHealth();

  Map<String, Object?> toBody({
    required String appVersion,
    required String platform,
    required String osVersion,
    int schema = 1,
  }) => {
    'schema': schema,
    'app_version': appVersion,
    'platform': platform,
    'os_version': osVersion,
    'window_start': start.millisecondsSinceEpoch ~/ 1000,
    'window_end': end.millisecondsSinceEpoch ~/ 1000,
    'connect': {
      'attempts': connectAttempts,
      'successes': connectSuccesses,
      'failures': {
        for (final entry in connectFailures.entries)
          if (entry.value > 0) entry.key.wire: entry.value,
      },
    },
    'nodes': [for (final node in nodes.values) node.toJson()],
    'auto_switches': [for (final entry in autoSwitches) entry.toJson()],
    'subscription_updates': subscription.toJson(),
    'exit_checks': exitChecks.toJson(),
  };
}

class HealthCollector {
  HealthCollector({
    required DateTime now,
    Duration window = const Duration(minutes: 30),
  }) : _window = HealthWindow(start: now, end: now.add(window));

  HealthWindow _window;

  HealthWindow get window => _window;

  bool isDue(DateTime now) => !now.isBefore(_window.end);

  void setDuration(Duration duration) {
    final end = _window.start.add(duration);
    if (!end.isAtSameMomentAs(_window.end)) {
      _window.end = end;
    }
  }

  void reset({required DateTime now, required Duration duration}) {
    _window = HealthWindow(start: now, end: now.add(duration));
  }

  HealthWindow rotate({required DateTime now, required Duration duration}) {
    final finished = _window;
    _window = HealthWindow(start: now, end: now.add(duration));
    return finished;
  }

  NodeHealth _node(String name) {
    final existing = _window.nodes[name];
    if (existing != null) return existing;
    if (_window.nodes.length >= maxHealthNodes) {
      String? fewest;
      var fewestProbes = 1 << 62;
      for (final entry in _window.nodes.entries) {
        if (entry.value.probes < fewestProbes) {
          fewestProbes = entry.value.probes;
          fewest = entry.key;
        }
      }
      if (fewest != null) {
        _window.nodes.remove(fewest);
      }
    }
    final node = NodeHealth(name);
    _window.nodes[name] = node;
    return node;
  }

  void connectAttempt() => _window.connectAttempts++;

  void connectSuccess() => _window.connectSuccesses++;

  void connectFailure(ConnectFailure reason) {
    _window.connectFailures[reason] =
        (_window.connectFailures[reason] ?? 0) + 1;
  }

  void delaySample(String name, int delayMs) {
    if (name.isEmpty) return;
    _node(name).addSample(delayMs);
  }

  void delayFailure(String name, {required bool timedOut}) {
    if (name.isEmpty) return;
    _node(name).addFailure(timedOut: timedOut);
  }

  void selectedSeconds(String name, int seconds) {
    if (name.isEmpty || seconds <= 0) return;
    _node(name).selectedSeconds += seconds;
  }

  void autoSwitch({
    required String group,
    required String from,
    required String to,
    required int at,
  }) {
    if (group.isEmpty || to.isEmpty || from == to) return;
    if (_window.autoSwitches.length >= maxHealthAutoSwitches) {
      _window.autoSwitches.removeAt(0);
    }
    _window.autoSwitches.add(
      AutoSwitch(group: group, from: from, to: to, at: at),
    );
  }

  void subscriptionAttempt() => _window.subscription.attempts++;

  void subscriptionSuccess() => _window.subscription.successes++;

  void subscriptionNotModified() => _window.subscription.notModified++;

  void subscriptionHostFallback() => _window.subscription.hostFallbacks++;

  void subscriptionFailure(ConnectFailure reason) {
    _window.subscription.failures[reason] =
        (_window.subscription.failures[reason] ?? 0) + 1;
  }

  void exitCheck(ExitCheckResult result) {
    switch (result) {
      case ExitCheckResult.verified:
        _window.exitChecks.verified++;
      case ExitCheckResult.mismatch:
        _window.exitChecks.mismatch++;
      case ExitCheckResult.failed:
        _window.exitChecks.failed++;
    }
  }
}

List<int> encodeHealthBody(
  HealthWindow window, {
  required String appVersion,
  required String platform,
  required String osVersion,
  int maxBytes = maxHealthBodyBytes,
}) {
  final body = window.toBody(
    appVersion: appVersion,
    platform: platform,
    osVersion: osVersion,
  );
  final nodes = (body['nodes'] as List).cast<Map<String, Object?>>();
  nodes.sort((a, b) => (b['probes'] as int).compareTo(a['probes'] as int));
  return encodeHealthMap(body, maxBytes: maxBytes);
}

List<int> encodeHealthMap(
  Map<String, Object?> source, {
  int maxBytes = maxHealthBodyBytes,
}) {
  final body = Map<String, Object?>.of(source);
  final nodes =
      [
        for (final node in (body['nodes'] as List? ?? const []))
          if (node is Map<String, Object?>) node,
      ]..sort(
        (a, b) =>
            (b['probes'] as int? ?? 0).compareTo(a['probes'] as int? ?? 0),
      );
  final switches = [
    for (final entry in (body['auto_switches'] as List? ?? const []))
      if (entry is Map<String, Object?>) entry,
  ];
  body['nodes'] = nodes;
  body['auto_switches'] = switches;
  var encoded = utf8.encode(jsonEncode(body));
  while (encoded.length > maxBytes && nodes.isNotEmpty) {
    nodes.removeLast();
    encoded = utf8.encode(jsonEncode(body));
  }
  while (encoded.length > maxBytes && switches.isNotEmpty) {
    switches.removeAt(0);
    encoded = utf8.encode(jsonEncode(body));
  }
  return encoded;
}
