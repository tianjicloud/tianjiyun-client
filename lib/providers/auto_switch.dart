import 'dart:async';

import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/common/residential.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/models/models.dart';
import 'package:fl_clash/providers/app.dart';
import 'package:fl_clash/providers/config.dart';
import 'package:fl_clash/providers/remote_config.dart';
import 'package:fl_clash/providers/state.dart';
import 'package:fl_clash/ui/ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

const autoSwitchNoticeCooldown = Duration(minutes: 10);
const autoSwitchStartGrace = Duration(seconds: 15);

enum AutoSwitchReason { timeout, failed }

@immutable
class AutoSwitchEvent {
  const AutoSwitchEvent({
    required this.group,
    required this.from,
    required this.to,
    this.reason,
  });

  final String group;
  final String from;
  final String to;
  final AutoSwitchReason? reason;
}

class AutoSwitchTracker {
  final Map<String, String> _previousPicks = {};

  void reset() => _previousPicks.clear();

  void prime(List<Group> groups) {
    for (final group in groups) {
      if (!group.type.isComputedSelected || group.hidden == true) continue;
      final name = group.realNow;
      if (name.isNotEmpty) _previousPicks[group.name] = name;
    }
  }

  List<AutoSwitchEvent> update({
    required Profile? profile,
    required List<Group> groups,
    required AutoSwitchReason? Function(Group group, String node) reasonOf,
  }) {
    if (!isTianjiSubscriptionProfile(profile)) {
      _previousPicks.clear();
      return const [];
    }
    final picks = profile!.overrides.manualSelections;
    final events = <AutoSwitchEvent>[];
    for (final group in groups) {
      if (!group.type.isComputedSelected || group.hidden == true) continue;
      final current = group.realNow;
      if (current.isEmpty) continue;
      final previous = _previousPicks[group.name];
      _previousPicks[group.name] = current;
      if (previous == null || previous == current) continue;
      final manual = picks[group.name];
      if (manual != null && manual.node == current) continue;
      events.add(
        AutoSwitchEvent(
          group: group.name,
          from: previous,
          to: current,
          reason: reasonOf(group, previous),
        ),
      );
    }
    return events;
  }
}

final autoSwitchEventsProvider = Provider<Stream<AutoSwitchEvent>>((ref) {
  final controller = StreamController<AutoSwitchEvent>.broadcast();
  final tracker = AutoSwitchTracker()..prime(ref.read(groupsProvider));
  ref.listen(
    currentProfileProvider.select((profile) => (profile?.id, profile?.url)),
    (previous, next) {
      if (previous != next) tracker.reset();
    },
  );
  ref.listen(groupsProvider, (previous, next) {
    final delays = ref.read(delayDataSourceProvider);
    final events = tracker.update(
      profile: ref.read(currentProfileProvider),
      groups: next,
      reasonOf: (group, node) => _reasonOf(delays, group, node),
    );
    for (final event in events) {
      controller.add(event);
    }
  });
  ref.onDispose(() => controller.close());
  return controller.stream;
});

AutoSwitchReason? _reasonOf(DelayMap delays, Group group, String node) {
  final testUrl = group.testUrl;
  final value = testUrl == null
      ? _anyDelay(delays, node)
      : delays[testUrl]?[node] ?? _anyDelay(delays, node);
  if (value == delayTimedOutValue) return AutoSwitchReason.timeout;
  if (value != null && value < 0) return AutoSwitchReason.failed;
  return null;
}

int? _anyDelay(DelayMap delays, String node) {
  for (final byName in delays.values) {
    final value = byName[node];
    if (value != null) return value;
  }
  return null;
}

final autoSwitchClockProvider = Provider<DateTime Function()>(
  (ref) => DateTime.now,
);

typedef AutoSwitchBanner = void Function(String text, {VoidCallback? onTap});

final autoSwitchBannerProvider = Provider<AutoSwitchBanner>((ref) {
  return (text, {onTap}) =>
      dialogs.showBanner(text, level: BannerLevel.info, onTap: onTap);
});

class AutoSwitchNotice extends Notifier<int> {
  final Map<String, DateTime> _lastShown = {};
  StreamSubscription<AutoSwitchEvent>? _subscription;
  DateTime? _startedAt;

  @override
  int build() {
    unawaited(_subscription?.cancel());
    ref.listen(isStartProvider, (previous, next) {
      if (next && previous != true) {
        _startedAt = ref.read(autoSwitchClockProvider)();
      } else if (!next) {
        _startedAt = null;
      }
    });
    _subscription = ref.watch(autoSwitchEventsProvider).listen(_handle);
    ref.onDispose(() => unawaited(_subscription?.cancel()));
    return 0;
  }

  void _handle(AutoSwitchEvent event) {
    if (!_enabled) return;
    final now = ref.read(autoSwitchClockProvider)();
    final startedAt = _startedAt;
    if (startedAt != null && now.difference(startedAt) < autoSwitchStartGrace) {
      return;
    }
    final last = _lastShown[event.group];
    if (last != null && now.difference(last) < autoSwitchNoticeCooldown) {
      return;
    }
    _lastShown[event.group] = now;
    ref.read(autoSwitchBannerProvider)(_message(event));
  }

  bool get _enabled {
    if (!ref.read(appSettingProvider).autoSwitchNotice) return false;
    return ref.read(remoteConfigProvider)?.features?['auto_switch_notice'] !=
        false;
  }

  String _message(AutoSwitchEvent event) {
    final l10n = currentAppLocalizations;
    final body = switch (event.reason) {
      AutoSwitchReason.timeout => l10n.autoSwitchNoticeTimeoutBody(event.from),
      AutoSwitchReason.failed => l10n.autoSwitchNoticeFailedBody(event.from),
      null => l10n.autoSwitchNoticeBody(event.from),
    };
    return '${l10n.autoSwitchNoticeTitle(event.to)}\n$body';
  }
}

final autoSwitchNoticeProvider = NotifierProvider<AutoSwitchNotice, int>(
  AutoSwitchNotice.new,
);
