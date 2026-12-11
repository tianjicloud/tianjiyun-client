import 'dart:io';

import 'package:fl_clash/common/common.dart';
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
import 'package:fl_clash/ui/business_style.dart';
import 'package:fl_clash/ui/feedback/feedback.dart';
import 'package:fl_clash/ui/icons/icons.dart';
import 'package:fl_clash/ui/tj/tj.dart';
import 'package:fl_clash/views/log_upload.dart';
import 'package:fl_clash/widgets/widgets.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:prism_ui/prism_ui.dart';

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

/// Android never sets tun.enable, so its VPN state decides instead.
bool ipv6TakenOver({
  required bool android,
  required bool running,
  required bool safeMode,
  required bool vpnEnabled,
  required bool vpnIpv6,
  required bool tunConfigured,
  required bool tunAuthorized,
  required bool tunStartFailed,
}) {
  if (android) return running && !safeMode && vpnEnabled && vpnIpv6;
  return running &&
      tunConfigured &&
      !safeMode &&
      tunAuthorized &&
      !tunStartFailed;
}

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
    final bottomInset = MediaQuery.paddingOf(context).bottom;
    return ColoredBox(
      color: SurfaceLevel.page.colorOf(context.colorScheme),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(
            TjSpace.sm,
            18,
            TjSpace.sm,
            0,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TjSubpageHeader(title: strings.diagnosticsTitle),
              const SizedBox(height: 10),
              Expanded(
                child: Align(
                  alignment: Alignment.topCenter,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 560),
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.only(bottom: TjSpace.xs),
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
                  0,
                  TjSpace.xs,
                  0,
                  TjSpace.xxl - TjSpace.xs + bottomInset,
                ),
                child: isLoading
                    ? const _FooterButton(isPrimary: false, enabled: false)
                    : Row(
                        spacing: 10,
                        children: [
                          Expanded(
                            child: _FooterButton(
                              label: strings.logUploadAction,
                              isPrimary: false,
                              onPressed: () => showLogUploadSheet(
                                context: context,
                                ref: ref,
                              ),
                            ),
                          ),
                          Expanded(
                            child: KeyedSubtree(
                              key: const ValueKey('diagnosticsRunButtonLabel'),
                              child: _FooterButton(
                                label: hasResult
                                    ? strings.diagnosticsRunAgain
                                    : strings.diagnosticsStart,
                                isPrimary: true,
                                onPressed: () => refreshDiagnostics(ref),
                              ),
                            ),
                          ),
                        ],
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FooterButton extends StatelessWidget {
  const _FooterButton({
    this.label,
    required this.isPrimary,
    this.enabled = true,
    this.onPressed,
  });

  final String? label;
  final bool isPrimary;
  final bool enabled;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;
    final strings = context.appLocalizations;
    final text = label ?? strings.diagnosticsRunningAction;
    // On the bare page the quiet button is a flat well, not a raised card.
    final fill = isPrimary
        ? scheme.primary
        : SurfaceLevel.inset.colorOf(scheme);
    final foreground = isPrimary ? scheme.onPrimary : scheme.onSurface;
    final style = TjText.subheadlineStrong(context).copyWith(color: foreground);
    return SizedBox(
      height: 48,
      child: DecoratedBox(
        decoration: ShapeDecoration(
          shape: AppShape.all(TjRadius.button),
          shadows: isPrimary && enabled
              ? TjElevation.accent(scheme.primary)
              : null,
        ),
        child: PressSurface(
          fill: enabled ? fill : SurfaceLevel.inset.colorOf(scheme),
          shape: AppShape.all(TjRadius.button),
          foreground: enabled ? foreground : scheme.onSurface,
          textStyle: style,
          look: PressLook.tint,
          padding: const EdgeInsets.symmetric(horizontal: TjSpace.sm),
          onPressed: enabled ? onPressed : null,
          childFills: true,
          child: Center(
            child: Text(
              text,
              maxLines: 1,
              softWrap: false,
              overflow: TextOverflow.ellipsis,
              style: enabled ? style : style.copyWith(color: scheme.onSurface),
            ),
          ),
        ),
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
    final ipv6 = ref.watch(patchClashConfigProvider).ipv6;
    final globalIpv6 = ref.watch(globalIpv6Provider);
    final tunConfigured = ref.watch(patchClashConfigProvider).tun.enable;
    final running = ref.watch(runTimeProvider) != null;
    final safeMode = ref.watch(safeModeProvider);
    final systemProxy = system.isAndroid
        ? ref.watch(vpnSettingProvider).systemProxy
        : ref.watch(systemProxyActiveProvider);
    final vpnEnabled = ref.watch(vpnSettingProvider.select((s) => s.enable));
    final vpnIpv6 =
        ref.watch(vpnSettingProvider.select((s) => s.ipv6)) &&
        !ref.watch(networkSettingProvider.select((s) => s.antiLeakMode));
    final ipv6Captured = ipv6TakenOver(
      android: system.isAndroid,
      running: running,
      safeMode: safeMode,
      vpnEnabled: vpnEnabled,
      vpnIpv6: vpnIpv6,
      tunConfigured: tunConfigured,
      tunAuthorized:
          ref.watch(authorizedTunEnableProvider) ==
          TunAuthorizationState.authorized,
      tunStartFailed: ref.watch(tunStartFailedProvider),
    );
    final androidVpnRunning = running && !safeMode && vpnEnabled;
    final ipv6Enabled = system.isAndroid ? vpnIpv6 : ipv6;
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
          tunActive: ipv6Captured,
        ),
        detail:
            globalIpv6.hasError ||
                (globalIpv6.hasValue && globalIpv6.asData?.value == null)
            ? strings.diagnosticsIpv6Unavailable
            : !globalIpv6.hasValue
            ? strings.diagnosticsIpv6Checking
            : globalIpv6.asData?.value == false
            ? strings.diagnosticsIpv6NoNetwork
            : ipv6Captured
            ? ipv6Enabled
                  ? strings.diagnosticsIpv6Routed
                  : strings.diagnosticsIpv6Blocked
            : system.isAndroid
            ? androidVpnRunning
                  ? strings.diagnosticsIpv6VpnNotRouted
                  : strings.diagnosticsIpv6VpnOff
            : systemProxy
            ? strings.diagnosticsIpv6ProxyOnly
            : strings.diagnosticsIpv6Direct,
        detailIsVerdict: true,
        onAction:
            system.isDesktop &&
                globalIpv6.asData?.value == true &&
                !ipv6Captured
            ? () {
                ref
                    .read(systemActionProvider.notifier)
                    .setTakeover(DesktopTakeover.tun);
                ref.invalidate(globalIpv6Provider);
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
    final summary = strings.diagnosticsSummary(failed, passed, unverified);
    final footnote = strings.diagnosticsDnsFootnote;
    final level = context.raisedSurfaceLevel;
    final scheme = context.colorScheme;
    final runLabel = hasResult
        ? strings.diagnosticsRunAgain
        : strings.diagnosticsStart;
    final list = SurfaceScope(
      level: level,
      child: DecoratedBox(
        decoration: ShapeDecoration(
          color: level.colorOf(scheme),
          shape: TjRadius.cardShape,
          shadows: TjElevation.card(context),
        ),
        child: Column(
          children: [
            for (var index = 0; index < checks.length; index++) ...[
              if (index > 0) const _FullWidthDivider(),
              _DiagnosticRow(
                key: ValueKey('diagnostic-row:${checks[index].title}'),
                check: checks[index],
                running: isLoading,
                runIndex: isLoading ? index : -1,
                currentIndex: isLoading ? _currentIndex(checks) : -1,
              ),
            ],
          ],
        ),
      ),
    );
    final body = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (isLoading) ...[
          Padding(
            padding: const EdgeInsetsDirectional.only(start: TjSpace.xxs),
            child: Text(
              strings.diagnosticsRunning,
              style: TjText.footnote(context),
            ),
          ),
          const SizedBox(height: 10),
          list,
        ] else ...[
          _SummaryBanner(failed: failed, summary: summary),
          const SizedBox(height: 10),
          list,
          const SizedBox(height: TjSpace.xs),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: TjSpace.md),
            child: Text(footnote, style: TjText.caption(context)),
          ),
        ],
        if (widget.showRunButton) ...[
          const SizedBox(height: TjSpace.sm),
          SizedBox(
            width: double.infinity,
            child: _FooterButton(
              label: runLabel,
              isPrimary: true,
              enabled: !isLoading,
              onPressed: widget.onRun,
            ),
          ),
        ],
      ],
    );
    return body;
  }
}

int _currentIndex(List<_DiagnosticCheck> checks) {
  final index = checks.indexWhere(
    (check) => check.result == DiagnosticResult.unverified,
  );
  return index;
}

class _SummaryBanner extends StatelessWidget {
  const _SummaryBanner({required this.failed, required this.summary});

  final int failed;
  final String summary;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;
    final dangerous = failed > 0;
    final accent = dangerous
        ? BusinessPalette.errorForegroundFor(scheme.brightness)
        : accentInkOf(scheme);
    return DecoratedBox(
      decoration: ShapeDecoration(
        color: accent.withValues(alpha: 0.12),
        shape: AppShape.all(TjRadius.highlight),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        child: Row(
          spacing: 10,
          children: [
            IconTheme(
              data: IconThemeData(size: 17, color: accent),
              child: GlyphIcon(dangerous ? AppGlyphs.error : AppGlyphs.info),
            ),
            Expanded(
              child: Text(
                summary,
                style: TjText.footnote(
                  context,
                ).copyWith(color: accent, height: 18 / 13),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DiagnosticRow extends StatelessWidget {
  const _DiagnosticRow({
    super.key,
    required this.check,
    required this.running,
    required this.currentIndex,
    required this.runIndex,
  });

  final _DiagnosticCheck check;
  final bool running;
  final int currentIndex;
  final int runIndex;

  bool get _pending =>
      running &&
      check.result == DiagnosticResult.unverified &&
      runIndex > currentIndex;
  bool get _current =>
      running &&
      check.result == DiagnosticResult.unverified &&
      runIndex == currentIndex;

  @override
  Widget build(BuildContext context) {
    final strings = context.appLocalizations;
    final scheme = context.colorScheme;
    final level = context.surfaceLevel;
    final detail = _rowDetail(check, strings);
    final action = check.onAction;
    final subtitle = detail == null && action == null
        ? null
        : Row(
            spacing: TjSpace.xs,
            children: [
              if (detail != null)
                Flexible(
                  child: Text(
                    detail,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TjText.caption(
                      context,
                    ).copyWith(height: 16 / 12, color: scheme.onSurfaceVariant),
                  ),
                ),
              if (action != null)
                Flexible(
                  child: PressSurface(
                    fill: const Color(0x00000000),
                    shape: AppShape.sm,
                    look: PressLook.tint,
                    onPressed: action,
                    padding: const EdgeInsets.symmetric(horizontal: 2),
                    child: Text(
                      strings.diagnosticsEnableTun,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TjText.captionStrong(
                        context,
                      ).copyWith(color: accentInkOf(scheme)),
                    ),
                  ),
                ),
            ],
          );
    final trailing = running
        ? (check.result != DiagnosticResult.unverified
              ? Text(
                  check.result == DiagnosticResult.passed
                      ? strings.diagnosticsPassed
                      : strings.diagnosticsFailed,
                  style: TjText.caption(context),
                )
              : _current
              ? Text(
                  strings.diagnosticsChecking,
                  style: TjText.caption(context),
                )
              : null)
        : _statusPill(context, check.result);
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: TjSpace.md,
        vertical: running ? 13 : 11,
      ),
      child: Row(
        spacing: TjSpace.sm,
        children: [
          _rowLeading(context, level),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 2,
              children: [
                Text(
                  check.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TjText.subheadline(context).copyWith(
                    color: _pending
                        ? scheme.onSurfaceVariant
                        : scheme.onSurface,
                  ),
                ),
                if (!running && subtitle != null) subtitle,
              ],
            ),
          ),
          if (trailing != null) ...[
            const SizedBox(width: TjSpace.xxs),
            trailing,
          ],
        ],
      ),
    );
  }

  Widget _rowLeading(BuildContext context, SurfaceLevel level) {
    final scheme = context.colorScheme;
    if (_pending) {
      return SizedBox.square(
        dimension: 22,
        child: DecoratedBox(
          decoration: ShapeDecoration(
            shape: AppShape.circle.copyWith(
              side: BorderSide(
                color: scheme.onSurfaceVariant.withValues(alpha: 0.4),
                width: 2,
              ),
            ),
          ),
        ),
      );
    }
    if (_current) {
      return SizedBox.square(
        dimension: 22,
        child: ActivityIndicator(size: 22, color: scheme.primary),
      );
    }
    return switch (check.result) {
      DiagnosticResult.passed => BusinessSelectionBadge(
        size: 22,
        outlineColor: level.colorOf(scheme),
      ),
      DiagnosticResult.failed => SizedBox.square(
        dimension: 22,
        child: DecoratedBox(
          decoration: ShapeDecoration(
            color: BusinessPalette.errorForegroundFor(scheme.brightness),
            shape: AppShape.circle,
          ),
          child: const Center(
            child: IconTheme(
              data: IconThemeData(size: 12, color: Color(0xFFFFFFFF)),
              child: GlyphIcon(AppGlyphs.close),
            ),
          ),
        ),
      ),
      DiagnosticResult.unverified => SizedBox.square(
        dimension: 22,
        child: DecoratedBox(
          decoration: ShapeDecoration(
            color: SurfaceLevel.inset.colorOf(scheme),
            shape: AppShape.circle,
          ),
          child: Center(
            child: Text(
              '–',
              style: TjText.captionStrong(
                context,
              ).copyWith(color: scheme.onSurfaceVariant),
            ),
          ),
        ),
      ),
    };
  }
}

Widget _statusPill(BuildContext context, DiagnosticResult result) {
  final strings = context.appLocalizations;
  final scheme = context.colorScheme;
  final (label, foreground) = switch (result) {
    DiagnosticResult.passed => (
      strings.diagnosticsPassed,
      BusinessPalette.okForegroundFor(scheme.brightness),
    ),
    DiagnosticResult.failed => (
      strings.diagnosticsFailed,
      BusinessPalette.errorForegroundFor(scheme.brightness),
    ),
    DiagnosticResult.unverified => (
      strings.diagnosticsUnverified,
      scheme.onSurfaceVariant,
    ),
  };
  final fill = result == DiagnosticResult.unverified
      ? context.raisedSurfaceLevel.colorOf(scheme)
      : foreground.withValues(alpha: 0.12);
  return DecoratedBox(
    decoration: ShapeDecoration(color: fill, shape: AppShape.sm),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
      child: Text(
        label,
        maxLines: 1,
        softWrap: false,
        style: TjText.captionStrong(context).copyWith(color: foreground),
      ),
    ),
  );
}

String? _rowDetail(_DiagnosticCheck check, AppLocalizations strings) {
  if (check.result == DiagnosticResult.passed) return null;
  final status = switch (check.result) {
    DiagnosticResult.passed => strings.diagnosticsPassed,
    DiagnosticResult.failed => strings.diagnosticsFailed,
    DiagnosticResult.unverified => strings.diagnosticsUnverified,
  };
  final suggestion = check.suggestion;
  if (check.result == DiagnosticResult.failed && suggestion != null) {
    return suggestion;
  }
  final detail = check.detail;
  if (detail != null && detail != status && detail != strings.servicePending) {
    return detail;
  }
  return suggestion;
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

/// A hairline across the whole card, edge to edge.
class _FullWidthDivider extends StatelessWidget {
  const _FullWidthDivider();

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 0.5 / MediaQuery.devicePixelRatioOf(context),
    width: double.infinity,
    child: ColoredBox(color: Divider.colorOf(context)),
  );
}
