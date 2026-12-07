import 'package:fl_clash/common/print.dart';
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
    OutboundIpResult? result;
    IpInfo? value;
    var source = 'public';
    if (business &&
        (_tianjiCooldownUntil == null ||
            DateTime.now().isAfter(_tianjiCooldownUntil!))) {
      final tianjiWatch = Stopwatch()..start();
      result = await lookupOutboundIp(
        core,
        proxyName,
        urls: [tianjiEgressUrl],
        timeout: const Duration(milliseconds: 500),
      );
      value = parseTianjiEgress(result.body);
      if (value == null || result.error != null) {
        commonPrint.log(
          '[PROBE] tianjiEgress miss (${tianjiWatch.elapsedMilliseconds}ms, '
          'err=${result.error ?? 'parse'})',
        );
        _tianjiCooldownUntil = DateTime.now().add(const Duration(seconds: 60));
        result = null;
      } else {
        source = 'tianji';
        _tianjiCooldownUntil = null;
      }
    }
    result ??= await lookupOutboundIp(
      core,
      proxyName,
      timeout: const Duration(milliseconds: 3500),
    );
    value ??= parseOutboundIp(result);
    final exit = result.chains.firstOrNull;
    var timedOut = result.error == probeErrorTimeout;
    commonPrint.log(
      '[PROBE] outboundIp done (${totalWatch.elapsedMilliseconds}ms, '
      'source=$source, ok=${value != null}, '
      'country=${value?.countryCode ?? ''}, '
      'err=${result.error ?? 'none'}, '
      'chains=${result.chains.join('>')})',
    );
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
      if (value != null && exit != null && exit != target)
        exit: ProbeAnswer(
          value: value,
          coreEpoch: result.coreEpoch,
          routeVersion: result.routeVersion,
          hits: result.nodeHits,
        ),
    };
  }
}
