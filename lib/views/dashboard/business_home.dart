import 'dart:async';
import 'dart:math' as math;

import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/common/service_probe.dart' show routedOutbound;
import 'package:fl_clash/common/subscription_expiry.dart';
import 'package:fl_clash/common/tianji_api.dart' show localizedRegion;
import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/features/ip_quality/labels.dart';
import 'package:fl_clash/models/models.dart';
import 'package:fl_clash/providers/outbound_ip.dart';
import 'package:fl_clash/providers/providers.dart';
import 'package:fl_clash/providers/routed_probe.dart';
import 'package:fl_clash/ui/business_brand_mark.dart';
import 'package:fl_clash/ui/business_style.dart';
import 'package:fl_clash/ui/icons/icons.dart';
import 'package:fl_clash/providers/ip_quality.dart';
import 'package:fl_clash/ui/feedback/feedback.dart';
import 'package:fl_clash/ui/tj/tj.dart';
import 'package:fl_clash/views/dashboard/business_dashboard_edit_page.dart';
import 'package:fl_clash/views/dashboard/remote_notice_banner.dart';
import 'package:fl_clash/views/dashboard/business_theme.dart';
import 'package:fl_clash/views/dashboard/layout.dart';
import 'package:fl_clash/views/dashboard/line_data.dart';
import 'package:fl_clash/views/dashboard/style.dart';
import 'package:fl_clash/views/dashboard/widgets/card.dart';
import 'package:fl_clash/views/dashboard/widgets/connection_stats.dart';
import 'package:fl_clash/views/dashboard/widgets/service_status.dart';
import 'package:fl_clash/views/dashboard/widgets/tun_fallback_notice.dart';
import 'package:fl_clash/views/dashboard/widgets/update_status.dart';
import 'package:fl_clash/views/proxies/business_line_catalog.dart';
import 'package:fl_clash/widgets/widgets.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

const _mobileBreakpoint = 640.0;
const _mobileGutter = 12.0;
const _desktopGutter = 32.0;
const _mobileGap = 10.0;
const _desktopGap = 16.0;
const _quickGapMobile = 8.0;
const _quickGapDesktop = 10.0;

TextStyle _tabular(TextStyle style) =>
    style.copyWith(fontFeatures: const [FontFeature.tabularFigures()]);

Color _statusColor(BuildContext context) =>
    context.colorScheme.brightness == Brightness.dark
    ? const Color(0xFF5ADBB1)
    : BusinessPalette.connected;

Color _accentSoft(BuildContext context) => Color.alphaBlend(
  context.colorScheme.primary.withValues(
    alpha: context.colorScheme.brightness == Brightness.dark ? 0.16 : 0.08,
  ),
  DashboardColors.of(context).card,
);

class BusinessHomeView extends ConsumerWidget {
  const BusinessHomeView({super.key, required this.platform});

  final SupportPlatform platform;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mobile = MediaQuery.sizeOf(context).width < _mobileBreakpoint;
    final cards = ref.watch(
      appSettingProvider.select((state) => state.businessDashboardCards),
    );
    final scale = math.max(1.0, MediaQuery.textScalerOf(context).scale(1));
    return ColoredBox(
      color: DashboardColors.of(context).page,
      child: DashboardDensityScope(
        density: mobile ? DashboardDensity.mobile : DashboardDensity.standard,
        scale: scale,
        child: BusinessAppearance(
          child: mobile
              ? _MobileHome(platform: platform, cards: cards)
              : _DesktopHome(platform: platform, cards: cards),
        ),
      ),
    );
  }
}

class _MobileHome extends StatelessWidget {
  const _MobileHome({required this.platform, required this.cards});

  final SupportPlatform platform;
  final List<BusinessDashboardCard> cards;

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.paddingOf(context).top;
    final bottom = context.bottomInset;
    return Stack(
      children: [
        Positioned.fill(
          child: SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(
              _mobileGutter,
              top + 18,
              _mobileGutter,
              bottom + (bottom == 0 ? 108 : 0),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              // No Column spacing here: hidden notices would still take a gap.
              // Each visible block owns its bottom gap instead.
              children: [
                const _MobileHeader(),
                const RemoteNoticeBanner(),
                const _HomeExpiryNotice(gapBelow: _mobileGap),
                const _MobileTrafficNotice(gapBelow: _mobileGap),
                const Padding(
                  padding: EdgeInsets.only(bottom: _mobileGap),
                  child: _MainCard(desktop: false),
                ),
                _HomeCards(desktop: false, platform: platform, cards: cards),
              ],
            ),
          ),
        ),
        PositionedDirectional(
          end: 20,
          bottom: bottom == 0 ? 20 : bottom,
          child: const _PowerToggle(size: 68),
        ),
      ],
    );
  }
}

class _DesktopHome extends ConsumerWidget {
  const _DesktopHome({required this.platform, required this.cards});

  final SupportPlatform platform;
  final List<BusinessDashboardCard> cards;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final top = MacOSStyle.of(context) ? 20.0 : 10.0;
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(_desktopGutter, top, _desktopGutter, 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: _desktopGap,
        children: [
          const _DesktopHeader(),
          const RemoteNoticeBanner(),
          const _HomeExpiryNotice(),
          if (ref.watch(showTunFallbackNoticeProvider)) const _HomeTunNotice(),
          const _MainCard(desktop: true),
          _HomeCards(desktop: true, platform: platform, cards: cards),
        ],
      ),
    );
  }
}

class _MobileHeader extends ConsumerWidget {
  const _MobileHeader();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = context.appLocalizations;
    final profile = ref.watch(currentProfileProvider);
    final status = profileExpiryStatus(profile);
    final due = profileExpiryDue(profile) && !status.expired;
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(4, 0, 4, 8 + _mobileGap),
      child: Row(
        children: [
          const TjBetaLogo(
            stage: appReleaseStage,
            logo: BusinessBrandMark(size: 34),
          ),
          const SizedBox(width: 9),
          Expanded(
            child: Text(
              strings.brandName,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: BusinessText.homeBrand(context),
            ),
          ),
          if (status.expired)
            _ExpiryPill(
              label: '${strings.expiredStatus} · ${strings.renew}',
              error: true,
            )
          else if (due)
            _ExpiryPill(
              label:
                  '${strings.profileDaysLeft(status.daysLeft ?? 0)} · ${strings.renew}',
              error: false,
            ),
          const SizedBox(width: 8),
          const UpdateStatusButton(),
          const SizedBox(width: 8),
          const _EditCardsButton(mobile: true),
        ],
      ),
    );
  }
}

class _ExpiryPill extends ConsumerWidget {
  const _ExpiryPill({required this.label, required this.error});

  final String label;
  final bool error;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheme = context.colorScheme;
    final foreground = error
        ? BusinessPalette.errorForegroundFor(scheme.brightness)
        : BusinessPalette.warningForegroundFor(scheme.brightness);
    final background = error
        ? BusinessPalette.errorBackgroundFor(scheme.brightness)
        : BusinessPalette.warningContainerFor(scheme.brightness);
    return FocusRing(
      shape: AppShape.all(8),
      child: PressRegion(
        onTap: () => unawaited(
          dialogs.openUrl(ref.read(remoteSupportLinksProvider).renewUrl),
        ),
        shape: AppShape.all(8),
        overlay: PressRegion.hoverOverlay,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
          decoration: ShapeDecoration(
            color: background,
            shape: AppShape.all(8),
          ),
          child: Text(
            label,
            maxLines: 1,
            style: TjText.captionStrong(context).copyWith(color: foreground),
          ),
        ),
      ),
    );
  }
}

class _HomeExpiryNotice extends ConsumerWidget {
  const _HomeExpiryNotice({this.gapBelow = 0});

  final double gapBelow;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = context.appLocalizations;
    final profile = ref.watch(currentProfileProvider);
    final status = profileExpiryStatus(profile);
    if (status.expired) {
      return _withGap(
        gapBelow,
        _HomeNoticeBar(
          error: true,
          message: strings.homeExpiredNotice,
          actionLabel: strings.homeRenewNow,
          onAction: () => unawaited(
            dialogs.openUrl(ref.read(remoteSupportLinksProvider).renewUrl),
          ),
        ),
      );
    }
    if (profileExpiryDue(profile) && status.daysLeft != null) {
      return _withGap(
        gapBelow,
        _HomeNoticeBar(
          error: false,
          message: strings.homeSoonNotice(status.daysLeft!),
          actionLabel: strings.renew,
          onAction: () => unawaited(
            dialogs.openUrl(ref.read(remoteSupportLinksProvider).renewUrl),
          ),
        ),
      );
    }
    return const SizedBox.shrink();
  }
}

class _HomeNoticeBar extends ConsumerWidget {
  const _HomeNoticeBar({
    required this.error,
    required this.message,
    required this.actionLabel,
    required this.onAction,
  });

  final bool error;
  final String message;
  final String actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheme = context.colorScheme;
    final foreground = error
        ? BusinessPalette.errorForegroundFor(scheme.brightness)
        : BusinessPalette.warningForegroundFor(scheme.brightness);
    final background = error
        ? BusinessPalette.errorBackgroundFor(scheme.brightness)
        : BusinessPalette.warningContainerFor(scheme.brightness);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: ShapeDecoration(color: background, shape: AppShape.all(14)),
      child: Row(
        children: [
          GlyphIcon(AppGlyphs.warningCircle, size: 17, color: foreground),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TjText.footnote(context).copyWith(color: foreground),
            ),
          ),
          const SizedBox(width: 10),
          FocusRing(
            shape: AppShape.all(8),
            child: PressRegion(
              onTap: onAction,
              shape: AppShape.all(8),
              overlay: PressRegion.hoverOverlay,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 2),
                child: Text(
                  actionLabel,
                  maxLines: 1,
                  style: TjText.footnoteStrong(
                    context,
                  ).copyWith(color: foreground),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DesktopHeader extends StatelessWidget {
  const _DesktopHeader();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            context.appLocalizations.businessHome,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: BusinessText.pageTitle(context),
          ),
        ),
        const UpdateStatusButton(),
        const SizedBox(width: 12),
        const _EditCardsButton(mobile: false),
      ],
    );
  }
}

class _EditCardsButton extends StatelessWidget {
  const _EditCardsButton({required this.mobile});

  final bool mobile;

  @override
  Widget build(BuildContext context) {
    final strings = context.appLocalizations;
    final label = mobile ? strings.homeEditHomeCards : strings.homeEditCards;
    final colors = DashboardColors.of(context);
    final foreground = context.colorScheme.onSurface;
    final secondary = context.colorScheme.onSurfaceVariant;
    final content = Row(
      mainAxisSize: MainAxisSize.min,
      spacing: 6,
      children: [
        GlyphIcon(AppGlyphs.edit, size: mobile ? 18 : 16, color: secondary),
        if (!mobile)
          Text(
            label,
            maxLines: 1,
            style: TjText.footnote(context).copyWith(color: foreground),
          ),
      ],
    );
    return Tooltip(
      message: label,
      child: FocusRing(
        shape: AppShape.all(12),
        child: PressRegion(
          key: const ValueKey('home-edit-cards'),
          onTap: () =>
              BaseNavigator.push(context, const BusinessDashboardEditPage()),
          shape: AppShape.all(12),
          overlay: PressRegion.hoverOverlay,
          child: Container(
            height: 36,
            padding: EdgeInsets.symmetric(horizontal: mobile ? 0 : 12),
            decoration: ShapeDecoration(
              color: colors.card,
              shape: AppShape.all(12),
              shadows: TjElevation.card(context),
            ),
            width: mobile ? 36 : null,
            child: Center(child: content),
          ),
        ),
      ),
    );
  }
}

class _MainCard extends ConsumerWidget {
  const _MainCard({required this.desktop});

  final bool desktop;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = context.appLocalizations;
    final state = _ConnectionState.of(ref);
    final profile = ref.watch(currentProfileProvider);
    final expired = profileExpiryStatus(profile).expired;
    final line = currentDashboardLine(ref);
    final entry = ref.watch(
      outboundIpProbeProvider.select((state) => state.entryOf(routedOutbound)),
    );
    final info = entry.value;
    final presentation = _currentLinePresentation(
      ref,
      line,
      entry,
      strings.businessSmartRouting,
    );
    final code = presentation.code ?? info?.countryCode;
    final name = presentation.name;
    final delay = line?.delay;
    final traffics = ref.watch(
      trafficsProvider.select((state) => state.list.safeLast(const Traffic())),
    );
    final runTime = ref.watch(runTimeProvider);
    final active = state.active && !state.suspended;
    final metrics = <Widget>[
      _Metric(
        label: strings.delay,
        value: delay == null ? '—' : '$delay ms',
        desktop: desktop,
        active: active,
        color: businessDelayColor(context.colorScheme, delay),
      ),
      _Metric(
        label: strings.download,
        value: active
            ? '${traffics.down.traffic.value} ${traffics.down.traffic.unit}/s'
            : '—',
        desktop: desktop,
        active: active,
      ),
      _Metric(
        label: strings.upload,
        value: active
            ? '${traffics.up.traffic.value} ${traffics.up.traffic.unit}/s'
            : '—',
        desktop: desktop,
        active: active,
      ),
      if (desktop)
        _Metric(
          label: strings.homeSessionDuration,
          value: active ? getTimeText(runTime) : '—',
          desktop: true,
          active: active,
        ),
    ];
    final status = _StatusRow(state: state, desktop: desktop, expired: expired);
    final lineRow = _LineRow(code: code, name: name, desktop: desktop);
    final lineContent = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        lineRow,
        if (presentation.groupName != null)
          Padding(
            padding: const EdgeInsetsDirectional.only(start: 38),
            child: Text(
              presentation.groupName!,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TjText.captionRegular(
                context,
              ).copyWith(color: context.colorScheme.onSurfaceVariant),
            ),
          ),
      ],
    );
    final data = desktop
        ? LayoutBuilder(
            builder: (context, constraints) {
              final width = math.min(560.0, constraints.maxWidth);
              return SizedBox(
                width: width,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 12,
                  children: [
                    for (final metric in metrics) Expanded(child: metric),
                  ],
                ),
              );
            },
          )
        : Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 8,
            children: [for (final metric in metrics) Expanded(child: metric)],
          );
    if (!desktop) {
      return DashboardCard(
        key: const ValueKey('home-main-card'),
        radius: 20,
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 12,
          children: [status, lineContent, data],
        ),
      );
    }
    final captionStyle = TjText.captionRegular(
      context,
    ).copyWith(color: context.colorScheme.onSurfaceVariant);
    final hotkey = ref.watch(getHotKeyActionProvider(HotAction.start));
    final shortcut = hotkey.key == null
        ? null
        : ShortcutLabels.host().parts(hotkey.modifiers, hotkey.key!).join('+');
    final hint = switch (state.powerState(expired: expired)) {
      ConnectPowerState.connecting => strings.homeConnectHintBusy,
      ConnectPowerState.on => strings.homeConnectHintOn,
      ConnectPowerState.off =>
        expired ? strings.homeExpiredStatus : strings.businessClickToConnect,
    };
    final caption = [hint, ?shortcut].join('\n');
    return DashboardCard(
      key: const ValueKey('home-main-card'),
      radius: 20,
      padding: const EdgeInsets.all(22),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        spacing: 24,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 12,
              children: [status, lineContent, data],
            ),
          ),
          SizedBox(
            width: 120,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.center,
              spacing: 8,
              children: [
                _PowerToggle(size: 84, disabled: expired),
                Text(
                  caption,
                  maxLines: 2,
                  textAlign: TextAlign.center,
                  style: captionStyle,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

({String name, String? groupName, String? code}) _currentLinePresentation(
  WidgetRef ref,
  DashboardLine? line,
  ProbeEntry<IpInfo> entry,
  String fallback,
) {
  if (line != null) {
    final groups = ref.watch(groupsProvider);
    final selected = groups.getGroup(line.name);
    final leaf = selected == null
        ? line.name
        : computeRealSelectedProxyState(
            line.name,
            groups: groups,
            selectedMap: ref.watch(selectedMapProvider),
          ).proxyName;
    final region = businessLineRegionOf(
      leaf.isEmpty ? line.name : leaf,
      line.countryCode,
    );
    return (
      name: region.name,
      groupName: selected == null
          ? null
          : businessLineGroupLabel(selected.name),
      code: region.code,
    );
  }
  final resolved = (entry.stamp?.chains.firstOrNull ?? '').trim();
  if (resolved.isNotEmpty) {
    final region = businessLineRegionOf(resolved, null);
    return (name: region.name, groupName: null, code: region.code);
  }
  final saved = ref.watch(
    currentProfileProvider.select((profile) {
      final map = profile?.selectedMap;
      if (map == null || map.isEmpty) return null;
      final currentGroup = profile?.currentGroupName;
      final picked = currentGroup == null ? null : map[currentGroup];
      if (picked != null && picked.isNotEmpty) return picked;
      for (final value in map.values) {
        if (value.isNotEmpty) return value;
      }
      return null;
    }),
  );
  final region = businessLineRegionOf(
    saved?.trim().isNotEmpty == true ? saved!.trim() : fallback,
    null,
  );
  return (name: region.name, groupName: null, code: region.code);
}

class _ConnectionState {
  const _ConnectionState({
    required this.active,
    required this.connecting,
    required this.suspended,
    required this.verified,
  });

  factory _ConnectionState.of(WidgetRef ref) {
    final isStart = ref.watch(isStartProvider);
    final suspended = isStart && ref.watch(suspendProvider);
    final connecting = ref.watch(coreStatusProvider) == CoreStatus.connecting;
    final entry = ref.watch(
      outboundIpProbeProvider.select((state) => state.entryOf(routedOutbound)),
    );
    return _ConnectionState(
      active: isStart,
      connecting: connecting,
      suspended: suspended,
      verified:
          isStart &&
          !suspended &&
          entry.phase == ProbePhase.fresh &&
          entry.value != null,
    );
  }

  final bool active;
  final bool connecting;
  final bool suspended;
  final bool verified;

  ConnectPowerState powerState({required bool expired}) {
    if (expired) return ConnectPowerState.off;
    if (connecting) return ConnectPowerState.connecting;
    if (active && !suspended) return ConnectPowerState.on;
    return ConnectPowerState.off;
  }

  String label(BuildContext context, {required bool expired}) {
    final strings = context.appLocalizations;
    if (connecting) return strings.homeConnectHintBusy;
    if (expired) return strings.homeExpiredStatus;
    if (suspended) return strings.suspended;
    if (!active) return strings.businessNotConnected;
    return verified ? strings.businessExitVerified : strings.homeConnected;
  }
}

class _StatusRow extends StatelessWidget {
  const _StatusRow({
    required this.state,
    required this.desktop,
    required this.expired,
  });

  final _ConnectionState state;
  final bool desktop;
  final bool expired;

  @override
  Widget build(BuildContext context) {
    final color = state.active && !state.suspended && !expired
        ? _statusColor(context)
        : context.colorScheme.onSurfaceVariant;
    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: 8,
      children: [
        DecoratedBox(
          decoration: ShapeDecoration(color: color, shape: AppShape.circle),
          child: const SizedBox.square(dimension: 8),
        ),
        Flexible(
          child: Text(
            state.label(context, expired: expired),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TjText.footnote(context).copyWith(color: color),
          ),
        ),
      ],
    );
  }
}

class _CodePill extends StatelessWidget {
  const _CodePill({required this.code});

  final String code;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
    decoration: ShapeDecoration(
      color: DashboardColors.of(context).tone,
      shape: AppShape.all(8),
    ),
    child: Text(
      code.toUpperCase(),
      maxLines: 1,
      style: TjText.micro(
        context,
      ).copyWith(color: context.colorScheme.onSurfaceVariant),
    ),
  );
}

class _ChevronLabel extends StatelessWidget {
  const _ChevronLabel({
    required this.label,
    required this.color,
    required this.style,
    this.onTap,
  });

  final String label;
  final Color color;
  final TextStyle style;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final content = Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      spacing: 3,
      children: [
        Text(label, maxLines: 1, style: style.copyWith(color: color)),
        GlyphIcon(AppGlyphs.chevronForward, size: 16, color: color),
      ],
    );
    return onTap == null
        ? content
        : PressRegion(
            onTap: onTap,
            shape: AppShape.sm,
            overlay: PressRegion.hoverOverlay,
            child: content,
          );
  }
}

class _LineRow extends ConsumerWidget {
  const _LineRow({
    required this.code,
    required this.name,
    required this.desktop,
  });

  final String? code;
  final String name;
  final bool desktop;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = context.appLocalizations;
    final secondary = context.colorScheme.onSurfaceVariant;
    final linkColor = accentInkOf(context.colorScheme);
    return FocusRing(
      shape: AppShape.sm,
      child: PressRegion(
        onTap: () => ref
            .read(currentPageLabelProvider.notifier)
            .toPage(PageLabel.proxies),
        shape: AppShape.sm,
        overlay: PressRegion.hoverOverlay,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          spacing: 10,
          children: [
            if (code != null && code!.isNotEmpty) _CodePill(code: code!),
            Expanded(
              child: Text(
                name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: BusinessText.homeLineName(context, desktop: desktop),
              ),
            ),
            if (desktop) ...[
              const SizedBox(width: 6),
              _ChevronLabel(
                label: strings.homeSwitchLine,
                color: linkColor,
                style: TjText.footnote(context),
              ),
            ] else ...[
              Text(
                strings.toggle,
                maxLines: 1,
                style: TjText.captionRegular(
                  context,
                ).copyWith(color: secondary),
              ),
              GlyphIcon(AppGlyphs.chevronForward, size: 16, color: secondary),
            ],
          ],
        ),
      ),
    );
  }
}

class _Metric extends StatelessWidget {
  const _Metric({
    required this.label,
    required this.value,
    required this.desktop,
    required this.active,
    this.color,
  });

  final String label;
  final String value;
  final bool desktop;
  final bool active;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final valueStyle =
        _tabular(
          BusinessText.homeMetricValue(context, desktop: desktop),
        ).copyWith(
          color: active
              ? color ?? context.colorScheme.onSurface
              : context.colorScheme.onSurfaceVariant,
        );
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: desktop ? 2 : 1,
      children: [
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style:
              (desktop ? TjText.captionRegular(context) : TjText.micro(context))
                  .copyWith(color: context.colorScheme.onSurfaceVariant),
        ),
        RollingNumber(value: active ? value : '—', style: valueStyle),
      ],
    );
  }
}

class _PowerToggle extends ConsumerWidget {
  const _PowerToggle({required this.size, this.disabled = false});

  final double size;
  final bool disabled;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = _ConnectionState.of(ref);
    final expired =
        disabled ||
        profileExpiryStatus(ref.watch(currentProfileProvider)).expired;
    return ConnectPowerButton(
      key: const ValueKey('home-connect-toggle'),
      state: state.powerState(expired: expired),
      size: size,
      disabled: expired,
      semanticLabel: switch (state.powerState(expired: expired)) {
        ConnectPowerState.on => context.appLocalizations.homeConnectAriaOn,
        ConnectPowerState.connecting =>
          context.appLocalizations.homeConnectAriaBusy,
        ConnectPowerState.off => context.appLocalizations.homeConnectAriaOff,
      },
      onTap: () => ref.read(commonActionProvider.notifier).toggleRunning(),
    );
  }
}

/// Adds the gap under a notice only while it is visible.
Widget _withGap(double gap, Widget child) => gap == 0
    ? child
    : Padding(
        padding: EdgeInsets.only(bottom: gap),
        child: child,
      );

class _MobileTrafficNotice extends ConsumerStatefulWidget {
  const _MobileTrafficNotice({this.gapBelow = 0});

  final double gapBelow;

  @override
  ConsumerState<_MobileTrafficNotice> createState() =>
      _MobileTrafficNoticeState();
}

class _MobileTrafficNoticeState extends ConsumerState<_MobileTrafficNotice> {
  bool _busy = false;

  Future<void> _enable() async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      ref
          .read(vpnSettingProvider.notifier)
          .update((state) => state.copyWith(enable: true));
      if (ref.read(isStartProvider)) {
        await ref.read(setupActionProvider.notifier).restartVpn();
      }
    } catch (error) {
      dialogs.showBanner(error.toString(), level: BannerLevel.error);
    } finally {
      if (mounted) {
        setState(() => _busy = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final enabled = ref.watch(
      vpnSettingProvider.select((state) => state.enable),
    );
    if (enabled) return const SizedBox.shrink();
    final strings = context.appLocalizations;
    return _withGap(
      widget.gapBelow,
      TjNotice(
        level: TjNoticeLevel.warn,
        singleLine: true,
        title: strings.mobileTrafficNotProxiedTitle,
        message: strings.mobileTrafficNotProxiedDesc,
        actionLabel: strings.turnOn,
        actionBusy: _busy,
        onAction: () => unawaited(_enable()),
      ),
    );
  }
}

class _HomeTunNotice extends ConsumerWidget {
  const _HomeTunNotice();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = context.appLocalizations;
    final failed =
        !ref.watch(tunAwaitingAuthorizationProvider) &&
        ref.watch(tunStartFailedProvider);
    final pending =
        ref.watch(authorizedTunEnableProvider) ==
        TunAuthorizationState.unauthorized;
    return _HomeNoticeBar(
      error: false,
      message: failed
          ? strings.homeTunStartFailedNotice
          : strings.homeTunUnauthorizedNotice,
      actionLabel: failed ? strings.retry : strings.businessAuthorizeTun,
      onAction: pending
          ? null
          : () async {
              try {
                await ref.read(setupActionProvider.notifier).retryTun();
              } catch (error) {
                dialogs.showBanner(error.toString(), level: BannerLevel.error);
              }
            },
    );
  }
}

class _HomeCards extends ConsumerWidget {
  const _HomeCards({
    required this.desktop,
    required this.platform,
    required this.cards,
  });

  final bool desktop;
  final SupportPlatform platform;
  final List<BusinessDashboardCard> cards;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final visible = _visibleCards(cards, desktop: desktop, platform: platform);
    if (visible.isEmpty) return const SizedBox.shrink();
    final gap = desktop ? _desktopGap : _mobileGap;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: gap,
      children: _rows(visible, desktop: desktop, gap: gap),
    );
  }
}

List<BusinessDashboardCard> _visibleCards(
  List<BusinessDashboardCard> cards, {
  required bool desktop,
  required SupportPlatform platform,
}) {
  final result = <BusinessDashboardCard>[];
  for (final card in cards) {
    final mapped = _mappedCard(card);
    if (mapped == null) continue;
    if ((!desktop || platform == SupportPlatform.Android) &&
        _desktopOnlyCards.contains(mapped)) {
      continue;
    }
    if (!result.contains(mapped)) result.add(mapped);
  }
  if (result.isEmpty) {
    return desktop
        ? const [
            BusinessDashboardCard.outboundMode,
            BusinessDashboardCard.subscription,
            BusinessDashboardCard.networkTakeover,
            BusinessDashboardCard.residentialLines,
            BusinessDashboardCard.realtimeTraffic,
            BusinessDashboardCard.exitIp,
          ]
        : const [
            BusinessDashboardCard.outboundMode,
            BusinessDashboardCard.subscription,
            BusinessDashboardCard.residentialLines,
          ];
  }
  return result;
}

const _optionalHomeCards = {
  BusinessDashboardCard.aiAvailability,
  BusinessDashboardCard.connectionStats,
};

const _desktopOnlyCards = {
  BusinessDashboardCard.networkTakeover,
  BusinessDashboardCard.realtimeTraffic,
  BusinessDashboardCard.exitIp,
};

BusinessDashboardCard? _mappedCard(BusinessDashboardCard card) {
  return switch (card) {
    BusinessDashboardCard.outboundMode ||
    BusinessDashboardCard.subscription ||
    BusinessDashboardCard.networkTakeover ||
    BusinessDashboardCard.residentialLines ||
    BusinessDashboardCard.realtimeTraffic ||
    BusinessDashboardCard.exitIp => card,
    BusinessDashboardCard.monthlyTraffic => BusinessDashboardCard.subscription,
    BusinessDashboardCard.networkSpeed ||
    BusinessDashboardCard.trafficSavings =>
      BusinessDashboardCard.realtimeTraffic,
    BusinessDashboardCard.intranetIp => BusinessDashboardCard.exitIp,
    BusinessDashboardCard.aiAvailability ||
    BusinessDashboardCard.connectionStats => card,
  };
}

int _spanOf(BusinessDashboardCard card, {required bool desktop}) {
  if (!desktop) {
    return switch (card) {
      BusinessDashboardCard.outboundMode ||
      BusinessDashboardCard.subscription => 1,
      _ => 2,
    };
  }
  return switch (card) {
    BusinessDashboardCard.outboundMode ||
    BusinessDashboardCard.subscription ||
    BusinessDashboardCard.networkTakeover ||
    BusinessDashboardCard.exitIp ||
    BusinessDashboardCard.aiAvailability ||
    BusinessDashboardCard.connectionStats => 2,
    BusinessDashboardCard.realtimeTraffic => 4,
    _ => 6,
  };
}

List<Widget> _rows(
  List<BusinessDashboardCard> cards, {
  required bool desktop,
  required double gap,
}) {
  final columns = desktop ? 6 : 2;
  final rows = <Widget>[];
  var current = <BusinessDashboardCard>[];
  var used = 0;
  void flush() {
    if (current.isEmpty) return;
    final row = Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var index = 0; index < current.length; index++) ...[
          if (index > 0) SizedBox(width: gap),
          Expanded(
            flex: _spanOf(current[index], desktop: desktop),
            child: _cardWidget(current[index], desktop: desktop),
          ),
        ],
      ],
    );
    rows.add(
      current.any(_optionalHomeCards.contains)
          ? row
          : IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (var index = 0; index < current.length; index++) ...[
                    if (index > 0) SizedBox(width: gap),
                    Expanded(
                      flex: _spanOf(current[index], desktop: desktop),
                      child: _cardWidget(current[index], desktop: desktop),
                    ),
                  ],
                ],
              ),
            ),
    );
    current = <BusinessDashboardCard>[];
    used = 0;
  }

  for (final card in cards) {
    final span = _spanOf(card, desktop: desktop);
    if (used + span > columns) flush();
    current.add(card);
    used += span;
    if (used >= columns) flush();
  }
  flush();
  return rows;
}

Widget _cardWidget(BusinessDashboardCard card, {required bool desktop}) {
  return switch (card) {
    BusinessDashboardCard.outboundMode => _OutboundModeCard(desktop: desktop),
    BusinessDashboardCard.subscription => _SubscriptionCard(desktop: desktop),
    BusinessDashboardCard.networkTakeover => const _NetworkTakeoverCard(),
    BusinessDashboardCard.residentialLines => _QuickLinesCard(desktop: desktop),
    BusinessDashboardCard.realtimeTraffic => const _RealtimeTrafficCard(),
    BusinessDashboardCard.exitIp => const _ExitIpCard(),
    BusinessDashboardCard.aiAvailability => const KeyedSubtree(
      key: ValueKey('home-ai-card'),
      child: BusinessAIStatusCard(),
    ),
    BusinessDashboardCard.connectionStats => const ConnectionStatsCard(
      home: true,
    ),
    _ => const SizedBox.shrink(),
  };
}

class _OutboundModeCard extends ConsumerWidget {
  const _OutboundModeCard({required this.desktop});

  final bool desktop;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = context.appLocalizations;
    final mode = ref.watch(
      patchClashConfigProvider.select((state) => state.mode),
    );
    void select(Mode value) {
      if (mode == value) return;
      ref.read(setupActionProvider.notifier).changeMode(value);
    }

    return DashboardCard(
      key: const ValueKey('home-outbound-card'),
      radius: 20,
      padding: EdgeInsets.all(desktop ? 16 : 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 8,
        children: [
          Text(
            strings.outboundMode,
            maxLines: 1,
            style: TjText.captionRegular(
              context,
            ).copyWith(color: context.colorScheme.onSurfaceVariant),
          ),
          for (final item in Mode.values)
            _ModeOption(
              mode: item,
              selected: mode == item,
              desktop: desktop,
              onTap: () => select(item),
            ),
        ],
      ),
    );
  }
}

class _ModeOption extends StatelessWidget {
  const _ModeOption({
    required this.mode,
    required this.selected,
    required this.desktop,
    required this.onTap,
  });

  final Mode mode;
  final bool selected;
  final bool desktop;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final strings = context.appLocalizations;
    final hint = switch (mode) {
      Mode.rule => strings.homeOutboundRuleHint,
      Mode.global => strings.homeOutboundGlobalHint,
      Mode.direct => strings.homeOutboundDirectHint,
    };
    return FocusRing(
      shape: AppShape.sm,
      child: PressRegion(
        onTap: onTap,
        shape: AppShape.sm,
        overlay: PressRegion.hoverOverlay,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            spacing: 10,
            children: [
              _RadioDot(selected: selected),
              Text(
                mode.label,
                maxLines: 1,
                style: (selected
                    ? TjText.bodySmallStrong(context)
                    : TjText.bodySmall(context)),
              ),
              if (desktop) ...[
                const Spacer(),
                Flexible(
                  flex: 3,
                  child: Text(
                    hint,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.end,
                    style: TjText.captionRegular(
                      context,
                    ).copyWith(color: context.colorScheme.onSurfaceVariant),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _RadioDot extends StatelessWidget {
  const _RadioDot({required this.selected});

  final bool selected;

  @override
  Widget build(BuildContext context) {
    final accent = context.colorScheme.primary;
    final outline = selected ? accent : context.colorScheme.onSurfaceVariant;
    return Container(
      width: 18,
      height: 18,
      decoration: ShapeDecoration(
        shape: AppShape.circle.copyWith(
          side: BorderSide(color: outline, width: 2),
        ),
      ),
      child: Center(
        child: DecoratedBox(
          decoration: ShapeDecoration(
            color: selected ? accent : const Color(0x00000000),
            shape: AppShape.circle,
          ),
          child: const SizedBox.square(dimension: 8),
        ),
      ),
    );
  }
}

class _SubscriptionCard extends ConsumerWidget {
  const _SubscriptionCard({required this.desktop});

  final bool desktop;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = context.appLocalizations;
    final profile = ref.watch(currentProfileProvider);
    final info = profile?.subscriptionInfo;
    final used = (info?.upload ?? 0) + (info?.download ?? 0);
    final total = info?.total ?? 0;
    final share = total > 0 ? (used / total).clamp(0.0, 1.0).toDouble() : 0.0;
    final usage = used.traffic;
    final limit = total.traffic;
    final status = profileExpiryStatus(profile);
    final days = status.daysLeft;
    final left = days == null
        ? null
        : status.expired
        ? strings.expiredStatus
        : desktop
        ? strings.profileDaysLeft(days)
        : '$days ${strings.daysUnit}';
    final expiry = profileExpiryOf(profile);
    final secondary = context.colorScheme.onSurfaceVariant;
    final colors = DashboardColors.of(context);
    final linkColor = accentInkOf(context.colorScheme);
    return DashboardCard(
      key: const ValueKey('home-subscription-card'),
      radius: 20,
      padding: EdgeInsets.all(desktop ? 16 : 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 8,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Expanded(
                child: Text(
                  strings.homeSubscriptionTraffic,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TjText.captionRegular(
                    context,
                  ).copyWith(color: secondary),
                ),
              ),
              if (left != null)
                Text(
                  left,
                  maxLines: 1,
                  style: TjText.captionRegular(context).copyWith(
                    color: BusinessPalette.expiryTone(
                      context.colorScheme,
                      expired: status.expired,
                      due: profileExpiryDue(profile),
                      normal: secondary,
                    ),
                  ),
                ),
            ],
          ),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            spacing: 4,
            children: [
              Text(
                total > 0 ? usage.value : '—',
                maxLines: 1,
                style: _tabular(
                  BusinessText.homeUsageValue(context, desktop: desktop),
                ),
              ),
              Flexible(
                child: Text(
                  total > 0
                      ? '/ ${limit.value} ${limit.unit}'
                            '${desktop ? ' · ${strings.homeThisMonth}' : ''}'
                      : '/ —',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TjText.captionRegular(
                    context,
                  ).copyWith(color: secondary),
                ),
              ),
            ],
          ),
          Container(
            height: 6,
            decoration: ShapeDecoration(
              color: colors.tone,
              shape: AppShape.full,
            ),
            child: FractionallySizedBox(
              alignment: AlignmentDirectional.centerStart,
              widthFactor: share,
              child: DecoratedBox(
                decoration: ShapeDecoration(
                  color: context.colorScheme.primary,
                  shape: AppShape.full,
                ),
              ),
            ),
          ),
          if (desktop)
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(child: _ExpiryText(expiry: expiry, desktop: true)),
                const SizedBox(width: 8),
                _RenewLink(desktop: desktop, color: linkColor),
              ],
            )
          else ...[
            _ExpiryText(expiry: expiry, desktop: false),
            _RenewLink(desktop: desktop, color: linkColor),
          ],
        ],
      ),
    );
  }
}

class _ExpiryText extends StatelessWidget {
  const _ExpiryText({required this.expiry, required this.desktop});

  final DateTime? expiry;
  final bool desktop;

  @override
  Widget build(BuildContext context) {
    final strings = context.appLocalizations;
    return Text(
      expiry == null ? '—' : strings.businessExpiryDate(expiry!.show),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: (desktop ? TjText.captionRegular(context) : TjText.micro(context))
          .copyWith(color: context.colorScheme.onSurfaceVariant),
    );
  }
}

class _RenewLink extends ConsumerWidget {
  const _RenewLink({required this.desktop, required this.color});

  final bool desktop;
  final Color color;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final label = context.appLocalizations.renew;
    return FocusRing(
      shape: AppShape.sm,
      child: PressRegion(
        onTap: () => unawaited(
          dialogs.openUrl(ref.read(remoteSupportLinksProvider).renewUrl),
        ),
        shape: AppShape.sm,
        overlay: PressRegion.hoverOverlay,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 2),
          child: _ChevronLabel(
            label: label,
            color: color,
            style: TjText.footnoteStrong(context),
          ),
        ),
      ),
    );
  }
}

class _NetworkTakeoverCard extends ConsumerWidget {
  const _NetworkTakeoverCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = context.appLocalizations;
    final scheme = context.colorScheme;
    final colors = DashboardColors.of(context);
    final takeover = ref.watch(desktopTakeoverProvider);
    final tun = takeover == DesktopTakeover.tun;
    final awaiting = tun && ref.watch(tunAwaitingAuthorizationProvider);
    final failed = tun && !awaiting && ref.watch(tunStartFailedProvider);
    final (status, statusColor, statusFill) = failed
        ? (
            strings.initFailed,
            scheme.error,
            scheme.error.withValues(alpha: .12),
          )
        : awaiting
        ? (
            strings.homeTakeoverUnauthorized,
            scheme.warning,
            scheme.warning.withValues(alpha: .14),
          )
        : (strings.running, colors.ok, colors.ok.withValues(alpha: .12));
    final description = failed
        ? strings.homeTunStartFailedNotice
        : awaiting
        ? strings.homeTunUnauthorizedNotice
        : tun
        ? strings.homeTakeoverTunDesc
        : strings.homeTakeoverProxyDesc;
    void change() {
      ref.read(macOSSettingsSelectionProvider.notifier).select('network');
      ref.read(currentPageLabelProvider.notifier).toPage(PageLabel.tools);
    }

    return DashboardCard(
      key: const ValueKey('home-takeover-card'),
      radius: 20,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 8,
        children: [
          Text(
            strings.networkTakeover,
            maxLines: 1,
            style: TjText.captionRegular(
              context,
            ).copyWith(color: scheme.onSurfaceVariant),
          ),
          Row(
            spacing: 10,
            children: [
              GlyphIcon(
                tun ? AppGlyphs.businessNic : AppGlyphs.shuffle,
                size: 22,
                color: scheme.onSurface,
              ),
              Expanded(
                child: Text(
                  tun ? strings.tun : strings.systemProxy,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TjText.title3(context),
                ),
              ),
              Container(
                key: const ValueKey('home-takeover-status'),
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                decoration: ShapeDecoration(
                  color: statusFill,
                  shape: AppShape.all(8),
                ),
                child: Text(
                  status,
                  maxLines: 1,
                  style: TjText.captionStrong(
                    context,
                  ).copyWith(color: statusColor),
                ),
              ),
            ],
          ),
          Text(
            description,
            style: TjText.captionRegular(
              context,
            ).copyWith(color: scheme.onSurfaceVariant),
          ),
          const Spacer(),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: FocusRing(
              shape: AppShape.sm,
              child: PressRegion(
                key: const ValueKey('home-takeover-change'),
                onTap: change,
                shape: AppShape.sm,
                overlay: PressRegion.hoverOverlay,
                child: _ChevronLabel(
                  label: strings.homeTakeoverChange,
                  color: accentInkOf(scheme),
                  style: TjText.footnoteStrong(context),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _QuickLinesCard extends ConsumerWidget {
  const _QuickLinesCard({required this.desktop});

  final bool desktop;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = context.appLocalizations;
    final lines = dashboardLines(ref);
    final linkColor = accentInkOf(context.colorScheme);
    final gap = desktop ? _quickGapDesktop : _quickGapMobile;
    final tiles = [
      for (final line in lines)
        _QuickLineTile(
          line: line,
          desktop: desktop,
          onTap: () => unawaited(
            ref
                .read(proxiesActionProvider.notifier)
                .changeProxy(groupName: line.groupName, proxyName: line.name),
          ),
        ),
    ];
    return DashboardCard(
      key: const ValueKey('home-quick-lines-card'),
      radius: 20,
      padding: EdgeInsets.all(desktop ? 16 : 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 10,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: Text(
                  strings.quickLines,
                  maxLines: 1,
                  style: TjText.captionRegular(
                    context,
                  ).copyWith(color: context.colorScheme.onSurfaceVariant),
                ),
              ),
              FocusRing(
                shape: AppShape.sm,
                child: PressRegion(
                  onTap: () => ref
                      .read(currentPageLabelProvider.notifier)
                      .toPage(PageLabel.proxies),
                  shape: AppShape.sm,
                  overlay: PressRegion.hoverOverlay,
                  child: _ChevronLabel(
                    label: strings.businessAllLines,
                    color: linkColor,
                    style: TjText.captionRegular(context),
                  ),
                ),
              ),
            ],
          ),
          if (tiles.isEmpty)
            Text(
              strings.businessLinesEmpty,
              style: TjText.captionRegular(
                context,
              ).copyWith(color: context.colorScheme.onSurfaceVariant),
            )
          else if (desktop)
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: gap,
                children: [for (final tile in tiles) Expanded(child: tile)],
              ),
            )
          else
            Column(
              spacing: gap,
              children: [
                for (var index = 0; index < tiles.length; index += 2)
                  IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      spacing: gap,
                      children: [
                        Expanded(child: tiles[index]),
                        if (index + 1 < tiles.length)
                          Expanded(child: tiles[index + 1])
                        else
                          const Spacer(),
                      ],
                    ),
                  ),
              ],
            ),
        ],
      ),
    );
  }
}

class _QuickLineTile extends StatelessWidget {
  const _QuickLineTile({
    required this.line,
    required this.desktop,
    required this.onTap,
  });

  final DashboardLine line;
  final bool desktop;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final strings = context.appLocalizations;
    final colors = DashboardColors.of(context);
    final secondary = context.colorScheme.onSurfaceVariant;
    final region = _regionOf(line);
    final rate = line.rate;
    final delay = line.delay;
    final delayText = delay == null ? '—' : '$delay ms';
    final selected = line.current;
    final meta = [
      if (rate != null) '${strings.lineRate} ${rate.toStringAsFixed(2)}x',
      if (desktop && selected) strings.businessCurrent,
    ].join(' · ');
    return FocusRing(
      shape: AppShape.all(14),
      child: PressRegion(
        onTap: onTap,
        shape: AppShape.all(14),
        fill: selected ? _accentSoft(context) : colors.tone,
        overlay: PressRegion.hoverOverlay,
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            desktop ? 14 : 12,
            desktop ? 12 : 10,
            desktop ? 14 : 12,
            desktop ? 12 : 10,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: desktop ? 4 : 3,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                spacing: 8,
                children: [
                  if (desktop && region.code != null)
                    _QuickCodePill(code: region.code!),
                  Expanded(
                    child: Text(
                      region.name.isEmpty ? line.name : region.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TjText.bodySmallStrong(context),
                    ),
                  ),
                  Text(
                    delayText,
                    maxLines: 1,
                    style: _tabular(TjText.footnoteStrong(context)).copyWith(
                      color: businessDelayColor(context.colorScheme, delay),
                    ),
                  ),
                ],
              ),
              if (meta.isNotEmpty)
                Text(
                  meta,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TjText.micro(context).copyWith(color: secondary),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _QuickCodePill extends StatelessWidget {
  const _QuickCodePill({required this.code});

  final String code;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
    decoration: ShapeDecoration(
      color: SurfaceLevel.card.colorOf(context.colorScheme),
      shape: AppShape.all(6),
    ),
    child: Text(
      code.toUpperCase(),
      maxLines: 1,
      style: TjText.micro(
        context,
      ).copyWith(color: context.colorScheme.onSurfaceVariant),
    ),
  );
}

({String? code, String name}) _regionOf(DashboardLine line) {
  final code = line.countryCode;
  final name = line.displayName;
  final prefix = RegExp(r'^([A-Z]{2})\s*[·|—-]\s*(.+)$').firstMatch(name);
  if (prefix != null) {
    return (code: code ?? prefix.group(1), name: prefix.group(2)!);
  }
  final runes = name.runes.toList();
  var start = 0;
  while (start < runes.length &&
      (runes[start] == 0x20 || runes[start] == 0xA0)) {
    start++;
  }
  if (start + 1 >= runes.length ||
      runes[start] < 0x1F1E6 ||
      runes[start] > 0x1F1FF ||
      runes[start + 1] < 0x1F1E6 ||
      runes[start + 1] > 0x1F1FF) {
    return (code: code, name: name);
  }
  return (
    code:
        code ??
        String.fromCharCodes([
          65 + runes[start] - 0x1F1E6,
          65 + runes[start + 1] - 0x1F1E6,
        ]),
    name: String.fromCharCodes(runes.skip(start + 2)).trimLeft(),
  );
}

class _RealtimeTrafficCard extends ConsumerWidget {
  const _RealtimeTrafficCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = context.appLocalizations;
    final traffics = ref.watch(trafficsProvider);
    return DashboardCard(
      key: const ValueKey('home-traffic-card'),
      radius: 20,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 8,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  strings.homeRealtimeTraffic,
                  maxLines: 1,
                  style: TjText.captionRegular(
                    context,
                  ).copyWith(color: context.colorScheme.onSurfaceVariant),
                ),
              ),
              Text(
                strings.homeLast60Seconds,
                maxLines: 1,
                style: TjText.captionRegular(
                  context,
                ).copyWith(color: context.colorScheme.onSurfaceVariant),
              ),
            ],
          ),
          SizedBox(
            height: 80,
            child: LineChart(
              values: [
                for (final traffic in traffics.list)
                  traffic.up.toDouble() + traffic.down.toDouble(),
              ],
              revision: traffics.revision,
              capacity: math.max(2, traffics.maxLength),
              minScale: 8 * 1024,
              color: context.colorScheme.primary,
              baselineRatio: 1,
            ),
          ),
        ],
      ),
    );
  }
}

class _ExitIpCard extends ConsumerStatefulWidget {
  const _ExitIpCard();

  @override
  ConsumerState<_ExitIpCard> createState() => _ExitIpCardState();
}

class _ExitIpCardState extends ConsumerState<_ExitIpCard> {
  late final OutboundIpProbe _probe;

  @override
  void initState() {
    super.initState();
    _probe = ref.read(outboundIpProbeProvider.notifier)..watch(routedOutbound);
  }

  @override
  void dispose() {
    _probe.unwatch(routedOutbound);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final strings = context.appLocalizations;
    final entry = ref.watch(
      outboundIpProbeProvider.select((state) => state.entryOf(routedOutbound)),
    );
    final info = entry.value;
    final hideIp = ref.watch(
      appSettingProvider.select((state) => state.hideIp),
    );
    final quality = info == null
        ? null
        : ref.watch(ipQualityProvider(info.ip)).value;
    final country = localizedRegion(strings, info?.countryCode);
    final type = quality == null
        ? null
        : quality.type == IpType.residential
        ? strings.businessResidentialBroadband
        : quality.type.label(context);
    final verified = entry.phase == ProbePhase.fresh && info != null;
    final detail = [
      if (country.isNotEmpty) country,
      if (type != null && type.isNotEmpty) type,
      if (verified) strings.homeVerified,
    ].join(' · ');
    final running = ref.watch(isStartProvider);
    final primary = info != null
        ? _maskedIp(info.ip, hideIp)
        : entry.phase == ProbePhase.probing ||
              entry.phase == ProbePhase.empty && running
        ? strings.diagnosticsChecking
        : entry.phase == ProbePhase.failed
        ? strings.homeExitIpUnavailable
        : '—';
    return DashboardCard(
      key: const ValueKey('home-exit-ip-card'),
      radius: 20,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 6,
        children: [
          Text(
            strings.homeExitIp,
            maxLines: 1,
            style: TjText.captionRegular(
              context,
            ).copyWith(color: context.colorScheme.onSurfaceVariant),
          ),
          Text(
            primary,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: _tabular(TjText.title2(context)),
          ),
          if (entry.phase == ProbePhase.failed && info == null)
            _ChevronLabel(
              label: strings.retry,
              color: accentInkOf(context.colorScheme),
              style: TjText.captionRegular(context),
              onTap: () => _probe.recheck(routedOutbound),
            )
          else
            Text(
              detail.isEmpty ? '—' : detail,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TjText.captionRegular(
                context,
              ).copyWith(color: context.colorScheme.onSurfaceVariant),
            ),
        ],
      ),
    );
  }
}

String _maskedIp(String ip, bool hide) {
  if (hide) return '*****';
  if (ip.contains(':')) {
    final parts = ip.split(':').where((part) => part.isNotEmpty).toList();
    if (parts.length >= 3) {
      return '${parts[0]}:${parts[1]}:·:${parts.last}';
    }
    return ip;
  }
  final parts = ip.split('.');
  if (parts.length == 4) {
    return '${parts[0]}.${parts[1]}.·.${parts[3]}';
  }
  return ip;
}
