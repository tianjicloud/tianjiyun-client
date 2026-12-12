import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/common/service_probe.dart';
import 'package:fl_clash/common/tianji_api.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/models/models.dart';
import 'package:fl_clash/providers/app.dart';
import 'package:fl_clash/providers/config.dart';
import 'package:fl_clash/providers/residential.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'core.dart';
import 'route_state.dart';
import 'state.dart';
import 'routed_probe.dart';
import 'tianji_nodes.dart';

part 'generated/outbound_ip.g.dart';

/// Keyed by the outbound a lookup pins: a node name, `DIRECT`, or
/// [routedOutbound] for whatever the rules pick right now.
@Riverpod(keepAlive: true)
class OutboundIpProbe extends _$OutboundIpProbe
    with RoutedProbe<String, IpInfo> {
  DateTime? _tianjiCooldownUntil;
  bool _allowConnectRetry = false;

  @override
  Duration get settleDuration => const Duration(milliseconds: 150);

  @override
  Duration get moveSettleDuration => const Duration(milliseconds: 100);

  @override
  bool get showUnverifiedFresh => true;

  @override
  int get maxAutomaticRetries => 1;

  @override
  bool get retryTimedOutFailures => true;

  @override
  bool get recheckOnPick => true;

  @override
  RoutedProbeState<String, IpInfo> build() {
    ref.listen(routeTrackerProvider, (previous, next) {
      if (previous != null && !previous.proxied && next.proxied) {
        _allowConnectRetry = true;
      } else if (!next.proxied) {
        _allowConnectRetry = false;
      }
    });
    return buildProbe();
  }

  @override
  bool get allowBackgroundProbe =>
      ref.read(appSettingProvider).backgroundResidentialCheck &&
      ref.read(residentialPolicyProvider).active &&
      ref.read(coreStatusProvider) == CoreStatus.connected &&
      !ref.read(suspendProvider);

  @override
  bool canProbeInBackground(String target) =>
      target == routedOutbound && allowBackgroundProbe;

  @override
  Future<Map<String, ProbeAnswer<IpInfo>>> probe(
    String target,
    RouteState route,
  ) async {
    final totalWatch = Stopwatch()..start();
    final proxyName = target == routedOutbound && !route.proxied
        ? directOutbound
        : target;
    final core = ref.read(coreHandlerProvider);
    final business =
        proxyName != directOutbound && ref.read(tianjiApiEnabledProvider);
    commonPrint.log(
      '[PROBE] outboundIp start target=$target proxy=$proxyName '
      'business=$business proxied=${route.proxied} ver=${route.routeVersion}',
    );
    final tryTianji =
        business &&
        (_tianjiCooldownUntil == null ||
            DateTime.now().isAfter(_tianjiCooldownUntil!));
    final publicUrls = outboundIpSourceUrls();
    var result = await lookupOutboundIp(
      core,
      proxyName,
      urls: tryTianji ? [tianjiEgressUrl, ...publicUrls] : publicUrls,
      timeout: const Duration(milliseconds: 3500),
    );
    IpInfo? value;
    var source = 'public';
    if (result.url == tianjiEgressUrl) {
      value = parseTianjiEgress(result.body);
      if (value != null && result.error == null) {
        source = 'tianji';
        _tianjiCooldownUntil = null;
      } else {
        commonPrint.log(
          '[PROBE] tianjiEgress invalid (${totalWatch.elapsedMilliseconds}ms, '
          'err=${result.error ?? 'parse'})',
        );
        _tianjiCooldownUntil = DateTime.now().add(const Duration(seconds: 60));
        result = await lookupOutboundIp(
          core,
          proxyName,
          urls: publicUrls,
          timeout: const Duration(milliseconds: 3500),
        );
        value = parseOutboundIp(result);
      }
    } else {
      value = parseOutboundIp(result);
    }
    var timedOut = result.error == probeErrorTimeout;
    final hitSummary = result.hits
        .map((hit) => '${hit.host}->${hit.exit}')
        .join(',');
    final failureDetail = result.error != null ? result.body : '';
    commonPrint.log(
      '[PROBE] outboundIp done (${totalWatch.elapsedMilliseconds}ms, '
      'source=$source, ok=${value != null}, '
      'country=${value?.countryCode ?? ''}, '
      'err=${result.error ?? 'none'}, '
      'chains=${result.chains.join('>')}, '
      'hits=$hitSummary'
      '${failureDetail.isNotEmpty ? ', detail=$failureDetail' : ''})',
    );
    if (value == null && target == routedOutbound && route.proxied) {
      final fallbackNode = _activeProxyName();
      final alreadyTriedNode =
          fallbackNode != null &&
          result.hits.any((hit) => _hitMatchesNode(hit.exit, fallbackNode));
      if (fallbackNode != null && !alreadyTriedNode) {
        final fallbackWatch = Stopwatch()..start();
        final fallbackResult = await lookupOutboundIp(
          core,
          fallbackNode,
          timeout: const Duration(milliseconds: 2500),
        );
        final fallbackValue = parseOutboundIp(fallbackResult);
        commonPrint.log(
          '[PROBE] outboundIp fallbackNode=$fallbackNode '
          '(${fallbackWatch.elapsedMilliseconds}ms, '
          'ok=${fallbackValue != null}, '
          'country=${fallbackValue?.countryCode ?? ''}, '
          'err=${fallbackResult.error ?? 'none'}'
          '${fallbackResult.error != null && fallbackResult.body.isNotEmpty ? ', detail=${fallbackResult.body}' : ''})',
        );
        if (fallbackValue != null) {
          result = fallbackResult;
          value = fallbackValue;
          timedOut = false;
        }
      }
    }
    final resolvedExit = result.chains.firstOrNull;
    if (target == routedOutbound) {
      if (value != null) {
        _allowConnectRetry = false;
      } else if (timedOut && route.proxied && _allowConnectRetry) {
        // First probe right after connect can race tunnel/DNS warmup; let
        // RoutedProbe confirm once after confirmDelay instead of failing cold.
        _allowConnectRetry = false;
        timedOut = false;
      }
    }
    return {
      target: ProbeAnswer(
        value: value,
        coreEpoch: result.coreEpoch,
        routeVersion: result.routeVersion,
        hits: result.hits,
        chains: result.chains,
        timedOut: timedOut,
      ),
      // A node leaves through the same address whatever it is asked for.
      if (value != null && resolvedExit != null && resolvedExit != target)
        resolvedExit: ProbeAnswer(
          value: value,
          coreEpoch: result.coreEpoch,
          routeVersion: result.routeVersion,
          hits: result.nodeHits,
        ),
    };
  }

  String? _activeProxyName() {
    final groups = ref.read(groupsProvider);
    if (groups.isEmpty) return null;
    final selectedMap =
        ref.read(currentProfileProvider)?.selectedMap ?? const {};
    final root = groups
        .where(
          (group) =>
              group.type == GroupType.Selector &&
              group.name != GroupName.GLOBAL.name,
        )
        .firstOrNull;
    if (root == null) return null;
    final selected = root.getCurrentSelectedName(selectedMap[root.name] ?? '');
    if (selected.isEmpty) return null;
    final resolved = computeRealSelectedProxyState(
      selected,
      groups: groups,
      selectedMap: selectedMap,
    );
    if (resolved.proxyName.isEmpty || resolved.proxyName == directOutbound) {
      return null;
    }
    return resolved.proxyName;
  }

  static bool _hitMatchesNode(String exit, String node) =>
      exit == node || exit.startsWith('"$node" ');
}
