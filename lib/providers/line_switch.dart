import 'dart:async';

import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/common/line_switch.dart';
import 'package:fl_clash/common/residential.dart';
import 'package:fl_clash/core/traffic/auth.dart';
import 'package:fl_clash/providers/action.dart';
import 'package:fl_clash/providers/app.dart';
import 'package:fl_clash/providers/state.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Watches the delay results while a Tianji subscription runs from a domain
/// entry and, once two rounds at least a minute apart are almost entirely
/// failed, swaps the profile to its IP-node entry.
class TianjiLineMonitor extends Notifier<int> {
  Timer? _timer;
  final _rounds = <DelayRound>[];
  bool _switching = false;
  // A round is recorded only after new delay results have arrived; sampling
  // the same results twice would count one stale test as two rounds.
  int _lastBatch = -1;

  @override
  int build() {
    ref.onDispose(() => _timer?.cancel());
    // Keep the auto-disposed delay source (and its batch counter) alive for
    // as long as the monitor runs.
    ref.listen(delayDataSourceProvider, (_, _) {});
    _timer = Timer.periodic(ipNodesRoundInterval, (_) => unawaited(_sample()));
    unawaited(_sample());
    return 0;
  }

  Future<void> _sample() async {
    if (_switching) return;
    final profile = ref.read(currentProfileProvider);
    if (profile == null ||
        !isTianjiSubscriptionProfile(profile) ||
        !ref.read(isStartProvider) ||
        tianjiIpNodesEntries.isEmpty) {
      _rounds.clear();
      return;
    }
    final activeSince = await preferences.getSubscriptionIpNodesActiveSince(
      profile.id.toString(),
    );
    if (activeSince != null) {
      _rounds.clear();
      return;
    }
    final batch = ref.read(delayDataSourceProvider.notifier).resultBatches;
    if (batch == _lastBatch) return;
    _lastBatch = batch;
    _rounds.add(DelayRound(at: DateTime.now(), delays: _currentDelays()));
    while (_rounds.length > 4) {
      _rounds.removeAt(0);
    }
    if (!shouldSwitchToIpNodes(_rounds)) return;
    _switching = true;
    _rounds.clear();
    try {
      await ref
          .read(profilesActionProvider.notifier)
          .switchCurrentProfileToIpNodes();
    } finally {
      _switching = false;
    }
  }

  List<int?> _currentDelays() {
    final map = ref.read(delayDataSourceProvider);
    return [for (final entry in map.values) ...entry.values];
  }
}

final tianjiLineMonitorProvider = NotifierProvider<TianjiLineMonitor, int>(
  TianjiLineMonitor.new,
);

final tianjiIpNodesActiveSinceProvider = FutureProvider.autoDispose
    .family<DateTime?, int?>((ref, profileId) async {
      if (profileId == null) return null;
      final millis = await preferences.getSubscriptionIpNodesActiveSince(
        profileId.toString(),
      );
      return millis == null
          ? null
          : DateTime.fromMillisecondsSinceEpoch(millis);
    });
