import 'dart:io';

import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/common/residential.dart';
import 'package:fl_clash/common/service_probe.dart';
import 'package:fl_clash/common/tianji_api.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/l10n/l10n.dart';
import 'package:fl_clash/models/models.dart';
import 'package:fl_clash/providers/outbound_ip.dart';
import 'package:fl_clash/providers/providers.dart';
import 'package:fl_clash/providers/routed_probe.dart';
import 'package:fl_clash/providers/selection_check.dart';
import 'package:fl_clash/providers/selection_verification.dart';
import 'package:fl_clash/providers/service_status.dart';
import 'package:fl_clash/ui/feedback/feedback.dart';
import 'package:fl_clash/ui/icons/icons.dart';
import 'package:fl_clash/ui/tj/tj.dart';
import 'package:fl_clash/views/log_upload.dart';
import 'package:fl_clash/widgets/widgets.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

const _diagnosticServices = [
  ServiceTarget.chatgpt,
  ServiceTarget.claude,
  ServiceTarget.gemini,
];

enum DiagnosticResult { passed, failed, unverified }

final globalIpv6Provider = FutureProvider<bool?>((ref) async {
  try {
    final interfaces = await NetworkInterface.list(
      includeLoopback: false,
      type: InternetAddressType.IPv6,
    );
    return interfaces.expand((interface) => interface.addresses).any((address) {
      final value = address.address.toLowerCase();
      return !address.isLoopback &&
          !address.isMulticast &&
          !value.startsWith('fe80:') &&
          !value.startsWith('fc') &&
          !value.startsWith('fd') &&
          value != '::';
    });
  } catch (_) {
    return null;
  }
});

DiagnosticResult ipv6DiagnosticResult({
  required bool? hasGlobalAddress,
  required bool tunActive,
}) {
  if (hasGlobalAddress == null) return DiagnosticResult.unverified;
  if (!hasGlobalAddress || tunActive) return DiagnosticResult.passed;
  return DiagnosticResult.failed;
}

class _DiagnosticCheck {
  const _DiagnosticCheck({
    required this.title,
    required this.result,
    this.detail,
    this.detailIsVerdict = false,
    this.suggestion,
    this.onAction,
  });

  final String title;
  final DiagnosticResult result;
  final String? detail;
  final bool detailIsVerdict;
  final String? suggestion;
  final VoidCallback? onAction;
}

void refreshDiagnostics(WidgetRef ref) {
  ref.read(serviceStatusProvider.notifier).refresh(_diagnosticServices);
  ref.read(outboundIpProbeProvider.notifier).refresh(const [routedOutbound]);
  ref.read(selectionCheckProvider);
}

class DiagnosticsView extends ConsumerWidget {
  const DiagnosticsView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = context.appLocalizations;
    final isLoading = _isLoading(ref);
    final hasResult = _hasDiagnosticResult(ref);
    return ColoredBox(
      color: SurfaceLevel.page.colorOf(context.colorScheme),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TjPageHeader(title: strings.diagnosticsTitle),
          Expanded(
            child: Center(
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: MacOSMetrics.narrowPageWidth(
                    context,
                    fallback: double.infinity,
                  ),
                ),
                child: SingleChildScrollView(
                  padding: const EdgeInsets.only(
                    top: TjSpace.xs,
                    bottom: TjSpace.md,
                  ),
                  child: DiagnosticsPanel(
                    onRun: () => refreshDiagnostics(ref),
                    isLoading: isLoading,
                    showRunButton: false,
                    mobileLayout: ViewScope.isMobileOf(context),
                  ),
                ),
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(
              TjSpace.pageGutter(context),
              TjSpace.xs,
              TjSpace.pageGutter(context),
              TjSpace.md + context.bottomInset,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: TjSpace.xs,
              children: [
                KeyedSubtree(
                  key: const ValueKey('diagnosticsRunButtonLabel'),
                  child: SizedBox(
                    width: double.infinity,
                    child: TjButton.primary(
                      key: const ValueKey('diagnosticsRunButton'),
                      label: hasResult
                          ? strings.diagnosticsRunAgain
                          : strings.diagnosticsStart,
                      busy: isLoading,
                      onPressed: isLoading
                          ? null
                          : () => refreshDiagnostics(ref),
                    ),
                  ),
                ),
                const LogUploadButton(),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class DiagnosticsPanel extends ConsumerStatefulWidget {
  const DiagnosticsPanel({
    super.key,
    required this.onRun,
    this.isLoading = false,
    this.showRunButton = true,
    this.mobileLayout = false,
  });

  final VoidCallback onRun;
  final bool isLoading;
  final bool showRunButton;
  final bool mobileLayout;

  @override
  ConsumerState<DiagnosticsPanel> createState() => _DiagnosticsPanelState();
}

class _DiagnosticsPanelState extends ConsumerState<DiagnosticsPanel> {
  late final _services = ref.read(serviceStatusProvider.notifier);
  late final _outbound = ref.read(outboundIpProbeProvider.notifier);

  @override
  void initState() {
    super.initState();
    for (final target in _diagnosticServices) {
      _services.watch(target);
    }
    _outbound.watch(routedOutbound);
  }

  @override
  void dispose() {
    for (final target in _diagnosticServices) {
      _services.unwatch(target);
    }
    _outbound.unwatch(routedOutbound);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ref = this.ref;
    final widget = this.widget;
    final strings = context.appLocalizations;
    final isLoading = widget.isLoading || _isLoading(ref);
    final hasResult = _hasDiagnosticResult(ref);
    final starting = ref.watch(isStartProvider);
    final active = starting && !ref.watch(suspendProvider);
    final coreStatus = ref.watch(coreStatusProvider);
    final profile = ref.watch(currentProfileProvider);
    final selection = ref.watch(selectionCheckProvider);
    final outbound = ref.watch(
      outboundIpProbeProvider.select((state) => state.entryOf(routedOutbound)),
    );
    final selectedNode = ref.watch(
      tianjiNodeProvider(outbound.stamp?.chains.firstOrNull ?? ''),
    );
    final services = ref.watch(serviceStatusProvider);
    final dns = ref.watch(patchClashConfigProvider).dns;
    final ipv6 = ref.watch(patchClashConfigProvider).ipv6;
    final globalIpv6 = ref.watch(globalIpv6Provider);
    final tunConfigured = ref.watch(patchClashConfigProvider).tun.enable;
    final running = ref.watch(runTimeProvider) != null;
    final safeMode = ref.watch(safeModeProvider);
    final systemProxy = system.isAndroid
        ? ref.watch(vpnSettingProvider).systemProxy
        : ref.watch(systemProxyActiveProvider);
    final tunActive =
        running &&
        tunConfigured &&
        !safeMode &&
        (system.isAndroid
            ? ref.watch(vpnSettingProvider).enable
            : ref.watch(authorizedTunEnableProvider) ==
                      TunAuthorizationState.authorized &&
                  !ref.watch(tunStartFailedProvider));
    final mainlandPolicy = dns.nameserverPolicy.entries.any((entry) {
      final key = entry.key.toLowerCase();
      final server = entry.value;
      return (key.contains('cn') || key.endsWith('.cn')) &&
          (server.contains('114.114.114.114') || server.contains('223.5.5.5'));
    });
    final dnsDetail = [
      if (dns.enhancedMode == DnsMode.fakeIp || dns.nameserver.isNotEmpty)
        strings.businessProxyDnsRemote,
      if (mainlandPolicy) strings.businessRegionLocalDns,
    ].join(' · ');
    final route = ref.watch(routeTrackerProvider);
    final outboundResult = outboundDiagnosticResult(
      active: active,
      entry: outbound,
      route: route,
    );
    final outboundFresh = outboundResult == DiagnosticResult.passed;
    final checks = <_DiagnosticCheck>[
      _DiagnosticCheck(
        title: strings.diagnosticsServiceCheck,
        result: active && coreStatus == CoreStatus.connected
            ? DiagnosticResult.passed
            : active && coreStatus == CoreStatus.disconnected
            ? DiagnosticResult.failed
            : DiagnosticResult.unverified,
        detail: switch ((active, coreStatus)) {
          (true, CoreStatus.connected) => strings.connected,
          (true, CoreStatus.disconnected) => strings.disconnected,
          _ => null,
        },
        suggestion: active && coreStatus == CoreStatus.disconnected
            ? strings.diagnosticsRestartService
            : null,
      ),
      _DiagnosticCheck(
        title: strings.diagnosticsSubscriptionCheck,
        result: profile == null
            ? DiagnosticResult.failed
            : DiagnosticResult.passed,
        detail: profile?.realLabel,
        suggestion: profile == null
            ? strings.diagnosticsImportSubscription
            : null,
      ),
      _DiagnosticCheck(
        title: strings.diagnosticsLineCheck,
        result: active
            ? _selectionResult(selection)
            : DiagnosticResult.unverified,
        detail: active
            ? _selectionDetail(
                strings,
                selection,
                actual: localizedRegion(
                  strings,
                  outbound.value?.exit?.countryCode,
                ),
                expected: localizedRegion(
                  strings,
                  selectedNode?.expectedExit?.countryCode,
                ),
              )
            : null,
        detailIsVerdict:
            selection == SelectionVerdict.egressMismatch ||
            selection == SelectionVerdict.egressAnomaly,
        suggestion:
            active && _selectionResult(selection) == DiagnosticResult.failed
            ? strings.diagnosticsCheckLine
            : null,
      ),
      _DiagnosticCheck(
        title: strings.diagnosticsWebsiteCheck,
        result: outboundResult,
        detail: outboundFresh
            ? outbound.value?.ip
            : outboundResult == DiagnosticResult.failed
            ? strings.serviceFailed
            : null,
        suggestion: outboundResult == DiagnosticResult.failed
            ? strings.diagnosticsCheckConnection
            : null,
      ),
      _DiagnosticCheck(
        title: strings.diagnosticsIpv6,
        result: ipv6DiagnosticResult(
          hasGlobalAddress: globalIpv6.asData?.value,
          tunActive: tunActive,
        ),
        detail:
            globalIpv6.hasError ||
                (globalIpv6.hasValue && globalIpv6.asData?.value == null)
            ? strings.diagnosticsIpv6Unavailable
            : !globalIpv6.hasValue
            ? strings.diagnosticsIpv6Checking
            : globalIpv6.asData?.value == false
            ? strings.diagnosticsIpv6NoNetwork
            : tunActive
            ? ipv6
                  ? strings.diagnosticsIpv6Routed
                  : strings.diagnosticsIpv6Blocked
            : systemProxy
            ? strings.diagnosticsIpv6ProxyOnly
            : strings.diagnosticsIpv6Direct,
        detailIsVerdict: true,
        onAction: globalIpv6.asData?.value == true && !tunActive
            ? () {
                final account =
                    isTianjiSubscriptionProfile(
                      ref.read(currentProfileProvider),
                    ) &&
                    ref.read(isMobileViewProvider);
                ref
                    .read(currentPageLabelProvider.notifier)
                    .toPage(account ? PageLabel.account : PageLabel.tools);
                Navigator.of(context).pop();
              }
            : null,
      ),
      for (final target in _diagnosticServices)
        _serviceCheck(
          strings,
          target,
          services.entryOf(target),
          active: active,
          route: route,
        ),
    ];
    final passed = checks
        .where((check) => check.result == DiagnosticResult.passed)
        .length;
    final failed = checks
        .where((check) => check.result == DiagnosticResult.failed)
        .length;
    final unverified = checks.length - passed - failed;
    final gutter = TjSpace.pageGutter(context);
    final summary = isLoading
        ? strings.loading
        : failed > 0
        ? '${strings.diagnosticsFailed} $failed · ${strings.diagnosticsPassed} $passed'
        : '${strings.diagnosticsPassed} $passed · ${strings.diagnosticsUnverified} $unverified';
    final notice = Padding(
      padding: EdgeInsets.symmetric(horizontal: gutter),
      child: TjNotice(
        compact: true,
        level: failed > 0 ? TjNoticeLevel.danger : TjNoticeLevel.info,
        title: summary,
      ),
    );
    final counts = Padding(
      padding: EdgeInsets.symmetric(horizontal: gutter),
      child: Wrap(
        spacing: TjSpace.xs,
        runSpacing: TjSpace.xs,
        children: [
          TjChip(
            label: '$passed ${strings.diagnosticsPassed}',
            tone: TjChipTone.ok,
            dot: true,
          ),
          TjChip(
            label: '$failed ${strings.diagnosticsFailed}',
            tone: TjChipTone.danger,
            dot: true,
          ),
          TjChip(
            label: '$unverified ${strings.diagnosticsUnverified}',
            tone: TjChipTone.neutral,
            dot: true,
          ),
        ],
      ),
    );
    final rows = TjSection(
      first: true,
      footer: dnsDetail.isEmpty ? null : dnsDetail,
      children: [
        for (final check in checks)
          _DiagnosticRow(
            key: ValueKey('diagnostic-row:${check.title}'),
            check: check,
          ),
      ],
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: TjSpace.sm,
      children: [
        notice,
        counts,
        rows,
        if (widget.showRunButton)
          Padding(
            padding: EdgeInsets.symmetric(horizontal: gutter),
            child: SizedBox(
              width: double.infinity,
              child: TjButton.primary(
                label: hasResult
                    ? strings.diagnosticsRunAgain
                    : strings.diagnosticsStart,
                busy: isLoading,
                onPressed: isLoading ? null : widget.onRun,
              ),
            ),
          ),
      ],
    );
  }
}

bool _isLoading(WidgetRef ref) {
  final services = ref.watch(serviceStatusProvider);
  return _diagnosticServices.any(services.isLoading) ||
      ref.watch(outboundIpProbeProvider).isLoading(routedOutbound);
}

bool _hasDiagnosticResult(WidgetRef ref) {
  final services = ref.watch(serviceStatusProvider);
  final outbound = ref.watch(outboundIpProbeProvider);
  return _diagnosticServices.any(
        (target) => services.entryOf(target).phase != ProbePhase.empty,
      ) ||
      outbound.entryOf(routedOutbound).phase != ProbePhase.empty;
}

_DiagnosticCheck _serviceCheck(
  AppLocalizations strings,
  ServiceTarget target,
  ProbeEntry<ServiceCheck> entry, {
  required bool active,
  required RouteState route,
}) {
  final result = serviceDiagnosticResult(
    active: active,
    entry: entry,
    route: route,
  );
  final fresh =
      result != DiagnosticResult.unverified && entry.phase == ProbePhase.fresh;
  final check = fresh ? entry.value : null;
  final detail = result == DiagnosticResult.failed && !fresh
      ? strings.serviceFailed
      : check == null
      ? null
      : _serviceStatusLabel(strings, check.status);
  final delay = check?.delay;
  return _DiagnosticCheck(
    title: target.label,
    result: result,
    detail: !fresh && result != DiagnosticResult.failed
        ? detail
        : delay == null
        ? detail
        : '$detail · $delay ms',
    suggestion: result == DiagnosticResult.failed
        ? strings.diagnosticsCheckLine
        : null,
  );
}

@visibleForTesting
DiagnosticResult serviceDiagnosticResult({
  required bool active,
  required ProbeEntry<ServiceCheck> entry,
  required RouteState route,
}) {
  if (!active) return DiagnosticResult.unverified;
  if (entry.phase == ProbePhase.failed) {
    final stamp = entry.stamp;
    return stamp == null || route.isFresh(stamp)
        ? DiagnosticResult.failed
        : DiagnosticResult.unverified;
  }
  final fresh =
      entry.phase == ProbePhase.fresh &&
      entry.stamp != null &&
      route.isFresh(entry.stamp!);
  if (!fresh) return DiagnosticResult.unverified;
  return entry.value?.status == ServiceProbeStatus.available
      ? DiagnosticResult.passed
      : DiagnosticResult.failed;
}

@visibleForTesting
DiagnosticResult outboundDiagnosticResult({
  required bool active,
  required ProbeEntry<IpInfo> entry,
  required RouteState route,
}) {
  if (!active) return DiagnosticResult.unverified;
  if (entry.phase == ProbePhase.failed) {
    final stamp = entry.stamp;
    return stamp == null || route.isFresh(stamp)
        ? DiagnosticResult.failed
        : DiagnosticResult.unverified;
  }
  final stamp = entry.stamp;
  if (entry.phase != ProbePhase.fresh ||
      stamp == null ||
      !route.isFresh(stamp) ||
      entry.value == null) {
    return DiagnosticResult.unverified;
  }
  return DiagnosticResult.passed;
}

String _serviceStatusLabel(
  AppLocalizations strings,
  ServiceProbeStatus status,
) => switch (status) {
  ServiceProbeStatus.available => strings.serviceAvailable,
  ServiceProbeStatus.restricted => strings.serviceRestricted,
  ServiceProbeStatus.unavailable => strings.serviceUnavailable,
  ServiceProbeStatus.disallowedIsp => strings.serviceDisallowedIsp,
  ServiceProbeStatus.blocked => strings.serviceBlocked,
  ServiceProbeStatus.unsupportedRegion => strings.serviceUnsupportedRegion,
  ServiceProbeStatus.originalsOnly => strings.serviceOriginalsOnly,
  ServiceProbeStatus.comingSoon => strings.serviceComingSoon,
  ServiceProbeStatus.timeout => strings.timeout,
  ServiceProbeStatus.failed => strings.serviceFailed,
};

DiagnosticResult _selectionResult(SelectionVerdict selection) =>
    switch (selection) {
      SelectionVerdict.consistent => DiagnosticResult.passed,
      SelectionVerdict.failed ||
      SelectionVerdict.notCaptured ||
      SelectionVerdict.residentialLocked ||
      SelectionVerdict.groupOverridden ||
      SelectionVerdict.trafficNotOnTianji ||
      SelectionVerdict.egressMismatch ||
      SelectionVerdict.egressAnomaly => DiagnosticResult.failed,
      SelectionVerdict.untouched ||
      SelectionVerdict.confirming ||
      SelectionVerdict.unknownPending ||
      SelectionVerdict.unknown => DiagnosticResult.unverified,
      SelectionVerdict.egressPending => DiagnosticResult.unverified,
    };

String _selectionDetail(
  AppLocalizations strings,
  SelectionVerdict selection, {
  required String actual,
  required String expected,
}) => switch (selection) {
  SelectionVerdict.untouched => strings.servicePending,
  SelectionVerdict.confirming => strings.selectionConfirming,
  SelectionVerdict.failed => strings.serviceFailed,
  SelectionVerdict.consistent => strings.connected,
  SelectionVerdict.notCaptured => strings.selectionNotCaptured,
  SelectionVerdict.residentialLocked => strings.selectionResidentialLocked,
  SelectionVerdict.groupOverridden => strings.selectionGroupOverridden,
  SelectionVerdict.unknownPending => strings.selectionUnknownPending,
  SelectionVerdict.unknown => strings.selectionUnknown,
  SelectionVerdict.egressPending => strings.selectionConfirming,
  SelectionVerdict.trafficNotOnTianji => strings.businessTrafficNotOnTianji,
  SelectionVerdict.egressMismatch =>
    actual == expected
        ? strings.businessExitKindMismatch
        : strings.businessExitCountryMismatch(actual, expected),
  SelectionVerdict.egressAnomaly => strings.businessExitAnomaly,
};

class _DiagnosticRow extends StatelessWidget {
  const _DiagnosticRow({super.key, required this.check});

  final _DiagnosticCheck check;

  @override
  Widget build(BuildContext context) {
    final strings = context.appLocalizations;
    final glyph = switch (check.result) {
      DiagnosticResult.passed => DrawnCheck(
        size: 18,
        color: FeedbackTokens.success(context),
      ),
      DiagnosticResult.failed => const GlyphIcon(AppGlyphs.close),
      DiagnosticResult.unverified => const GlyphIcon(AppGlyphs.remove),
    };
    final status = switch (check.result) {
      DiagnosticResult.passed => strings.diagnosticsPassed,
      DiagnosticResult.failed => strings.diagnosticsFailed,
      DiagnosticResult.unverified => strings.diagnosticsUnverified,
    };
    final tone = switch (check.result) {
      DiagnosticResult.passed => TjChipTone.ok,
      DiagnosticResult.failed => TjChipTone.danger,
      DiagnosticResult.unverified => TjChipTone.neutral,
    };
    final action = check.onAction;
    return TjRow(
      leading: glyph,
      title: check.title,
      subtitle: _rowDetail(check, status, strings),
      subtitleMaxLines: 1,
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          TjChip(label: status, tone: tone, dot: true),
          if (action != null) ...[
            const SizedBox(width: TjSpace.xs),
            TjButton.plain(
              label: strings.diagnosticsEnableTun,
              size: TjButtonSize.small,
              onPressed: action,
            ),
          ],
        ],
      ),
    );
  }
}

String _rowDetail(
  _DiagnosticCheck check,
  String status,
  AppLocalizations strings,
) {
  final suggestion = check.suggestion;
  if (check.result == DiagnosticResult.failed && suggestion != null) {
    return suggestion;
  }
  final detail = check.detail;
  if (detail != null && detail != status && detail != strings.servicePending) {
    return detail;
  }
  return suggestion ?? ' ';
}
