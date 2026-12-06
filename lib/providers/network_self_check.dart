import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/common/default_line.dart';
import 'package:fl_clash/common/residential.dart';
import 'package:fl_clash/common/service_probe.dart' show routedOutbound;
import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/models/models.dart';
import 'package:fl_clash/providers/action.dart';
import 'package:fl_clash/providers/app.dart';
import 'package:fl_clash/providers/config.dart';
import 'package:fl_clash/providers/outbound_ip.dart';
import 'package:fl_clash/providers/state.dart';
import 'package:fl_clash/ui/ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

const networkSelfCheckSettle = Duration(seconds: 5);
const networkSelfCheckDebounce = Duration(minutes: 1);
const networkSelfCheckResumeThreshold = Duration(minutes: 2);

typedef NetworkSelfCheckLineTest =
    Future<int?> Function(Proxy proxy, String? testUrl);
typedef NetworkSelfCheckGroupTest = Future<void> Function(Group group);
typedef NetworkSelfCheckNotice = void Function(String node);
typedef NetworkSelfCheckExitCheck = void Function();

final networkSelfCheckClockProvider = Provider<DateTime Function()>(
  (ref) => DateTime.now,
);

final networkSelfCheckLineTestProvider = Provider<NetworkSelfCheckLineTest>((
  ref,
) {
  return (proxy, testUrl) =>
      ref.read(proxiesActionProvider.notifier).probeDelay(proxy, testUrl);
});

final networkSelfCheckGroupTestProvider = Provider<NetworkSelfCheckGroupTest>((
  ref,
) {
  return (group) =>
      ref.read(proxiesActionProvider.notifier).delayTestGroups([group]);
});

final networkSelfCheckExitCheckProvider = Provider<NetworkSelfCheckExitCheck>((
  ref,
) {
  return () =>
      ref.read(outboundIpProbeProvider.notifier).recheck(routedOutbound);
});

final networkSelfCheckNoticeProvider = Provider<NetworkSelfCheckNotice>((ref) {
  return (node) {
    final l10n = currentAppLocalizations;
    dialogs.showBanner(
      '${l10n.lineUnavailableNotice(node)}\n${l10n.lineUnavailableAction}',
      level: BannerLevel.warning,
      onTap: () =>
          ref.read(currentPageLabelProvider.notifier).toPage(PageLabel.proxies),
    );
  };
});

class _SelfCheckLine {
  const _SelfCheckLine({
    required this.node,
    required this.proxy,
    required this.testUrl,
    required this.autoGroup,
  });

  final String node;
  final Proxy proxy;
  final String? testUrl;
  final Group? autoGroup;
}

class NetworkSelfCheck {
  NetworkSelfCheck(
    this._ref, {
    DateTime Function()? clock,
    this.settle = networkSelfCheckSettle,
    this.debounce = networkSelfCheckDebounce,
    this.resumeThreshold = networkSelfCheckResumeThreshold,
  }) : _clock = clock ?? DateTime.now;

  final Ref _ref;
  final DateTime Function() _clock;
  final Duration settle;
  final Duration debounce;
  final Duration resumeThreshold;

  Timer? _timer;
  DateTime? _lastCheckAt;
  DateTime? _pausedAt;

  bool get _inConnectGrace {
    final runTime = _ref.read(runTimeProvider);
    return runTime != null && runTime < 15000;
  }

  void onNetworkChanged(List<ConnectivityResult> results) {
    if (!results.any((result) => result != ConnectivityResult.none)) return;
    if (_inConnectGrace) return;
    _schedule();
  }

  void onPaused() => _pausedAt ??= _clock();

  void onResumed() {
    final pausedAt = _pausedAt;
    _pausedAt = null;
    if (pausedAt == null) return;
    if (_clock().difference(pausedAt) < resumeThreshold) return;
    _schedule();
  }

  void _schedule() {
    if (_timer != null) return;
    final now = _clock();
    final last = _lastCheckAt;
    if (last != null && now.difference(last) < debounce) return;
    _lastCheckAt = now;
    _timer = Timer(settle, () {
      _timer = null;
      unawaited(_run());
    });
  }

  bool get _eligible =>
      _ref.read(isStartProvider) &&
      _ref.read(coreStatusProvider) == CoreStatus.connected &&
      isTianjiSubscriptionProfile(_ref.read(currentProfileProvider));

  Future<void> _run() async {
    try {
      if (!_eligible) return;
      final line = _resolveLine();
      if (line == null) return;
      final value = await _ref.read(networkSelfCheckLineTestProvider)(
        line.proxy,
        line.testUrl,
      );
      _ref.read(networkSelfCheckExitCheckProvider)();
      if (value == null || value >= 0) return;
      final autoGroup = line.autoGroup;
      if (autoGroup != null) {
        await _ref.read(networkSelfCheckGroupTestProvider)(autoGroup);
      } else {
        final retry = await _ref.read(networkSelfCheckLineTestProvider)(
          line.proxy,
          line.testUrl,
        );
        if (retry == null || retry >= 0) return;
        _ref.read(networkSelfCheckNoticeProvider)(line.node);
      }
    } catch (error) {
      commonPrint.log(
        'network self check failed: ${compactError(error)}',
        logLevel: LogLevel.warning,
      );
    }
  }

  _SelfCheckLine? _resolveLine() {
    final profile = _ref.read(currentProfileProvider);
    final groups = _ref.read(groupsProvider);
    final picks = profile?.overrides.manualSelections ?? const {};
    final mode = _ref.read(patchClashConfigProvider).mode;
    final root = mode == Mode.global
        ? groups.getGroup('GLOBAL')
        : defaultLineRootOf(groups);
    if (root == null) return null;
    var name = root.name;
    final visited = <String>{};
    Group? autoGroup;
    while (name.isNotEmpty && visited.add(name)) {
      final group = groups.getGroup(name);
      if (group == null) {
        final proxy = _findProxy(groups, name);
        if (proxy == null) return null;
        return _SelfCheckLine(
          node: name,
          proxy: proxy,
          testUrl: autoGroup?.testUrl,
          autoGroup: autoGroup,
        );
      }
      if (group.type.isComputedSelected) autoGroup ??= group;
      final pick = picks[name];
      final next = pick != null && pick.node.isNotEmpty
          ? pick.node
          : group.realNow;
      if (next.isEmpty) return null;
      name = next;
    }
    return null;
  }

  Proxy? _findProxy(List<Group> groups, String name) {
    for (final group in groups) {
      for (final proxy in group.all) {
        if (proxy.name == name) return proxy;
      }
    }
    return null;
  }

  void dispose() {
    _timer?.cancel();
    _timer = null;
  }
}

final networkSelfCheckProvider = Provider<NetworkSelfCheck>((ref) {
  final selfCheck = NetworkSelfCheck(
    ref,
    clock: ref.watch(networkSelfCheckClockProvider),
  );
  ref.onDispose(selfCheck.dispose);
  return selfCheck;
});
