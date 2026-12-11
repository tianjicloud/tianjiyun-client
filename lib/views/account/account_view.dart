import 'dart:async';

import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/common/residential.dart';
import 'package:fl_clash/common/subscription_expiry.dart';
import 'package:fl_clash/models/models.dart';
import 'package:fl_clash/providers/providers.dart';
import 'package:fl_clash/state.dart';
import 'package:fl_clash/ui/business_style.dart';
import 'package:fl_clash/ui/feedback/feedback.dart';
import 'package:fl_clash/ui/icons/icons.dart';
import 'package:fl_clash/ui/tj/tj.dart';
import 'package:fl_clash/ui/ui.dart';
import 'package:fl_clash/views/diagnostics.dart';
import 'package:fl_clash/views/feedback.dart';
import 'package:fl_clash/views/log_records.dart';
import 'package:fl_clash/views/profiles/add.dart' show showBindCodeDialog;
import 'package:fl_clash/views/profiles/profiles.dart';
import 'package:fl_clash/views/tools.dart' show BusinessMobileSettingsView;
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:prism_ui/prism_ui.dart';

const _mobileGutter = 12.0;
const _desktopGutter = 32.0;
const _mobileHeaderGutter = 16.0;
const _contentTop = 8.0;
const _cardPadding = 18.0;
const _cardGap = 14.0;
const _mobileBlockGap = 10.0;
const _desktopBlockGap = 16.0;
const _columnGap = 16.0;
const _groupTitleIndent = 16.0;
const _groupTitleGap = 6.0;
const _wellSize = 30.0;
const _wellRadius = 9.0;
const _rowIconSize = 17.0;
const _chevronSize = 16.0;
const _rowGap = 12.0;
const _rowMinHeight = 52.0;
const _buttonHeight = 44.0;
const _buttonGap = 10.0;
const _buttonRadius = 14.0;
const _progressHeight = 6.0;

class AccountView extends ConsumerWidget {
  const AccountView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(currentProfileProvider);
    final mobile = context.isMobileView;
    final l10n = context.appLocalizations;
    final gutter = mobile ? _mobileGutter : _desktopGutter;
    final header = TjPageHeader(
      title: mobile ? l10n.businessMine : l10n.businessAccount,
      gutter: mobile ? _mobileHeaderGutter : _desktopGutter,
      titleStyle: AppTextStyle.custom(
        context,
        size: mobile ? 26 : 22,
        leading: mobile ? 32 : 28,
        weight: FontWeight.w700,
      ).copyWith(color: context.colorScheme.onSurface),
    );
    return Column(
      children: [
        header,
        Expanded(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final twoColumn = !mobile && constraints.maxWidth >= 880;
              return ListView(
                padding: EdgeInsets.fromLTRB(
                  gutter,
                  _contentTop,
                  gutter,
                  context.bottomInset + TjSpace.xxl,
                ),
                children: [
                  if (twoColumn)
                    _DesktopBody(profile: profile)
                  else
                    _SingleColumnBody(profile: profile, mobile: mobile),
                ],
              );
            },
          ),
        ),
      ],
    );
  }
}

void _openImport(BuildContext context, WidgetRef ref) {
  unawaited(showBindCodeDialog(context, ref));
}

class _SingleColumnBody extends ConsumerWidget {
  const _SingleColumnBody({required this.profile, required this.mobile});

  final Profile? profile;
  final bool mobile;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.appLocalizations;
    final hasProfiles = ref.watch(profilesProvider).isNotEmpty;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: _mobileBlockGap,
      children: [
        _SubscriptionCard(profile: profile),
        if (hasProfiles)
          _GroupSection(
            title: l10n.businessSubscriptions,
            children: [_ManageSubscriptionRow(profile: profile)],
          ),
        const _HelpSection(),
        if (mobile) const _SettingsSection(),
      ],
    );
  }
}

class _DesktopBody extends ConsumerWidget {
  const _DesktopBody({required this.profile});

  final Profile? profile;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.appLocalizations;
    final hasProfiles = ref.watch(profilesProvider).isNotEmpty;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          flex: 6,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: _desktopBlockGap,
            children: [
              _SubscriptionCard(profile: profile),
              if (hasProfiles)
                _GroupSection(
                  title: l10n.businessSubscriptions,
                  children: [_ManageSubscriptionRow(profile: profile)],
                ),
            ],
          ),
        ),
        const SizedBox(width: _columnGap),
        const Expanded(flex: 5, child: _HelpSection()),
      ],
    );
  }
}

class _SubscriptionCard extends ConsumerWidget {
  const _SubscriptionCard({required this.profile});

  final Profile? profile;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = this.profile;
    if (profile == null || !isTianjiSubscriptionProfile(profile)) {
      return const _EmptySubscriptionCard();
    }
    final info = profile.subscriptionInfo;
    final expiry = profileExpiryOf(profile);
    final (:expired, :daysLeft) = profileExpiryStatus(profile);
    final status = _statusOf(context, expired: expired, daysLeft: daysLeft);
    final updating = ref.watch(isUpdatingProvider(profile.updatingKey));
    final used = info == null ? null : (info.upload + info.download);
    final total = info == null || info.total <= 0 ? null : info.total;
    final usage = info?.usage;
    final usedShow = used?.traffic;
    final totalShow = total?.traffic;
    final l10n = context.appLocalizations;
    return _SurfaceCard(
      key: const ValueKey('account-subscription-card'),
      child: Padding(
        padding: const EdgeInsets.all(_cardPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: _cardGap,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    profile.realLabel,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: _planStyle(context),
                  ),
                ),
                const SizedBox(width: TjSpace.xs),
                _StatusChip(label: status.label, color: status.color),
              ],
            ),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: TjSpace.xs,
              children: [
                Expanded(
                  child: _Metric(
                    label: l10n.businessRemainingLabel,
                    value: RollingNumber(
                      value: daysLeft == null
                          ? '—'
                          : '$daysLeft ${l10n.daysUnit}',
                      style: _statValueStyle(context),
                    ),
                  ),
                ),
                Expanded(
                  child: _Metric(
                    label: l10n.currentUsage,
                    value: RollingNumber(
                      value: usedShow == null
                          ? '—'
                          : '${usedShow.value} ${usedShow.unit}',
                      style: _statValueStyle(context),
                    ),
                    footnote: totalShow == null
                        ? null
                        : l10n.businessTrafficTotal(
                            '${totalShow.value} ${totalShow.unit}',
                          ),
                  ),
                ),
                Expanded(
                  child: _Metric(
                    label: l10n.businessExpiryDateLabel,
                    value: Text(
                      expiry?.show ?? '—',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: _statValueStyle(context),
                    ),
                  ),
                ),
              ],
            ),
            if (usage != null)
              _UsageBar(fraction: usage, color: _usageColor(context, usage)),
            Row(
              spacing: _buttonGap,
              children: [
                Expanded(
                  child: _AccountButton.primary(
                    label: l10n.renewUpgrade,
                    onPressed: () => dialogs.openUrl(
                      ref.read(remoteSupportLinksProvider).renewUrl,
                    ),
                  ),
                ),
                Expanded(
                  child: BusyAction(
                    busy: updating,
                    action: () async {
                      final result = await globalState.safeRun<bool>(() async {
                        await ref
                            .read(profilesActionProvider.notifier)
                            .updateProfile(profile, showLoading: true);
                        return true;
                      }, title: l10n.immediateUpdate);
                      return result == true;
                    },
                    builder: (context, phase, onPressed) =>
                        _AccountButton.secondary(
                          label: l10n.immediateUpdate,
                          phase: phase,
                          onPressed: onPressed,
                        ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  ({String label, Color color}) _statusOf(
    BuildContext context, {
    required bool expired,
    required int? daysLeft,
  }) {
    final l10n = context.appLocalizations;
    final brightness = context.colorScheme.brightness;
    if (expired) {
      return (
        label: l10n.expiredStatus,
        color: BusinessPalette.errorForegroundFor(brightness),
      );
    }
    if (daysLeft == null) {
      return (label: '—', color: context.colorScheme.onSurfaceVariant);
    }
    if (daysLeft <= 7) {
      return (
        label: l10n.businessStatusExpiringSoon,
        color: BusinessPalette.warningForegroundFor(brightness),
      );
    }
    return (
      label: l10n.businessStatusActive,
      color: BusinessPalette.connectedForegroundFor(brightness),
    );
  }

  Color _usageColor(BuildContext context, double usage) {
    final brightness = context.colorScheme.brightness;
    if (usage >= 0.95) {
      return BusinessPalette.errorForegroundFor(brightness);
    }
    if (usage >= 0.8) {
      return BusinessPalette.warningForegroundFor(brightness);
    }
    return context.colorScheme.primary;
  }
}

class _EmptySubscriptionCard extends ConsumerWidget {
  const _EmptySubscriptionCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheme = context.colorScheme;
    final l10n = context.appLocalizations;
    return _SurfaceCard(
      key: const ValueKey('account-subscription-card'),
      child: Padding(
        padding: const EdgeInsets.all(_cardPadding),
        child: Column(
          children: [
            SizedBox.square(
              dimension: 72,
              child: DecoratedBox(
                decoration: ShapeDecoration(
                  color: SurfaceLevel.block.colorOf(scheme),
                  shape: TjRadius.cardShape,
                ),
                child: Center(
                  child: GlyphIcon(
                    AppGlyphs.profiles,
                    size: 40,
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ),
            ),
            const SizedBox(height: TjSpace.md),
            Text(
              l10n.businessNoSubscription,
              textAlign: TextAlign.center,
              style: TjText.body(
                context,
              ).copyWith(color: scheme.onSurfaceVariant),
            ),
            const SizedBox(height: TjSpace.md),
            _AccountButton.primary(
              label: l10n.importSubscription,
              onPressed: () => _openImport(context, ref),
            ),
          ],
        ),
      ),
    );
  }
}

class _Metric extends StatelessWidget {
  const _Metric({required this.label, required this.value, this.footnote});

  final String label;
  final Widget value;
  final String? footnote;

  @override
  Widget build(BuildContext context) {
    final footnote = this.footnote;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 2,
      children: [
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: _metricLabelStyle(context),
        ),
        value,
        if (footnote != null)
          Text(
            footnote,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: _metricFootnoteStyle(context),
          ),
      ],
    );
  }
}

class _UsageBar extends StatelessWidget {
  const _UsageBar({required this.fraction, required this.color});

  final double fraction;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: _progressHeight,
      child: DecoratedBox(
        decoration: ShapeDecoration(
          color: SurfaceLevel.block.colorOf(context.colorScheme),
          shape: AppShape.full,
        ),
        child: Align(
          alignment: AlignmentDirectional.centerStart,
          child: FractionallySizedBox(
            widthFactor: fraction.clamp(0.0, 1.0),
            heightFactor: 1,
            child: DecoratedBox(
              decoration: ShapeDecoration(color: color, shape: AppShape.full),
            ),
          ),
        ),
      ),
    );
  }
}

class _AccountButton extends StatelessWidget {
  const _AccountButton._({
    required this.label,
    required this.primary,
    required this.phase,
    this.onPressed,
  });

  const _AccountButton.primary({required String label, VoidCallback? onPressed})
    : this._(
        label: label,
        primary: true,
        phase: BusyPhase.idle,
        onPressed: onPressed,
      );

  const _AccountButton.secondary({
    required String label,
    VoidCallback? onPressed,
    BusyPhase phase = BusyPhase.idle,
  }) : this._(label: label, primary: false, phase: phase, onPressed: onPressed);

  final String label;
  final bool primary;
  final BusyPhase phase;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;
    final foreground = primary ? scheme.onPrimary : scheme.onSurface;
    final fill = primary ? scheme.primary : SurfaceLevel.block.colorOf(scheme);
    final style = _buttonStyle(context).copyWith(color: foreground);
    final busy = phase != BusyPhase.idle;
    final content = Stack(
      alignment: Alignment.center,
      children: [
        Visibility(
          visible: !busy,
          maintainSize: true,
          maintainAnimation: true,
          maintainState: true,
          child: Text(
            label,
            maxLines: 1,
            softWrap: false,
            overflow: TextOverflow.ellipsis,
            style: style,
          ),
        ),
        if (busy) BusyIcon(phase: phase, size: 16, color: foreground),
      ],
    );
    return SizedBox(
      height: _buttonHeight,
      child: DecoratedBox(
        decoration: ShapeDecoration(
          shape: AppShape.all(_buttonRadius),
          shadows: primary && onPressed != null
              ? TjElevation.accent(scheme.primary)
              : null,
        ),
        child: PressSurface(
          fill: fill,
          shape: AppShape.all(_buttonRadius),
          foreground: foreground,
          textStyle: style,
          padding: const EdgeInsets.symmetric(horizontal: TjSpace.lg),
          onPressed: busy ? null : onPressed,
          look: PressLook.tint,
          childFills: true,
          child: content,
        ),
      ),
    );
  }
}

class _StatusChip extends StatelessWidget {
  const _StatusChip({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;
    final alpha = scheme.brightness == Brightness.dark ? 0.16 : 0.08;
    return DecoratedBox(
      decoration: ShapeDecoration(
        color: scheme.primary.withValues(alpha: alpha),
        shape: AppShape.full,
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
        child: Text(
          label,
          maxLines: 1,
          style: _chipStyle(context).copyWith(color: color),
        ),
      ),
    );
  }
}

class _ManageSubscriptionRow extends ConsumerWidget {
  const _ManageSubscriptionRow({required this.profile});

  final Profile? profile;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.appLocalizations;
    final count = ref.watch(profilesProvider).length;
    final updated = profile?.lastUpdateDate;
    final summary = updated == null
        ? l10n.businessConfigCount(count)
        : '${l10n.businessConfigCount(count)} · '
              '${l10n.businessSubscriptionUpdatedAt(updated.getLastUpdateTimeDesc(context))}';
    return _NavRow(
      glyph: AppGlyphs.profiles,
      title: l10n.residentialManageSubscription,
      subtitle: summary,
      onTap: () => BaseNavigator.push(context, const ProfilesView()),
    );
  }
}

class _HelpSection extends ConsumerWidget {
  const _HelpSection();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.appLocalizations;
    final supportLinks = ref.watch(remoteSupportLinksProvider);
    return _GroupSection(
      key: const ValueKey('account-help-section'),
      title: l10n.businessHelp,
      children: [
        _NavRow(
          glyph: AppGlyphs.target,
          title: l10n.diagnosticsTitle,
          onTap: () => BaseNavigator.push(context, const DiagnosticsView()),
        ),
        _NavRow(
          glyph: AppGlyphs.send,
          title: l10n.businessContactSupport,
          onTap: () => dialogs.openUrl('mailto:${supportLinks.email}'),
        ),
        if (supportLinks.telegram case final telegram?)
          _NavRow(
            glyph: AppGlyphs.send,
            title: l10n.remoteTelegramSupport,
            onTap: () => dialogs.openUrl(telegram),
          ),
        _NavRow(
          glyph: AppGlyphs.status,
          title: l10n.serviceStatus,
          value: l10n.businessServiceStatusOk,
          onTap: () => dialogs.openUrl(statusPageUrl),
        ),
        _NavRow(
          glyph: AppGlyphs.upload,
          title: l10n.feedbackTitle,
          onTap: () => showFeedbackSheet(context: context),
        ),
        _NavRow(
          glyph: AppGlyphs.logs,
          title: l10n.logUploadRecords,
          onTap: () => BaseNavigator.push(context, const LogRecordsView()),
        ),
      ],
    );
  }
}

class _SettingsSection extends StatelessWidget {
  const _SettingsSection();

  @override
  Widget build(BuildContext context) {
    final l10n = context.appLocalizations;
    return _GroupSection(
      key: const ValueKey('account-settings-section'),
      children: [
        _NavRow(
          glyph: AppGlyphs.settings,
          title: l10n.settings,
          onTap: () =>
              BaseNavigator.push(context, const BusinessMobileSettingsView()),
        ),
      ],
    );
  }
}

class _GroupSection extends StatelessWidget {
  const _GroupSection({super.key, this.title, required this.children});

  final String? title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final title = this.title;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (title != null)
          Padding(
            padding: const EdgeInsetsDirectional.only(
              start: _groupTitleIndent,
              bottom: _groupTitleGap,
            ),
            child: Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: _groupTitleStyle(context),
            ),
          ),
        _SurfaceCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final (index, row) in children.indexed) ...[
                if (index > 0)
                  SizedBox(
                    height: 0.5 / MediaQuery.devicePixelRatioOf(context),
                    child: ColoredBox(color: _dividerColor(context)),
                  ),
                row,
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _SurfaceCard extends StatelessWidget {
  const _SurfaceCard({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final level = context.raisedSurfaceLevel;
    return DecoratedBox(
      decoration: ShapeDecoration(
        color: level.colorOf(context.colorScheme),
        shape: AppShape.lg,
        shadows: TjElevation.card(context),
      ),
      child: ClipRSuperellipse(
        borderRadius: AppRadius.lg,
        child: SurfaceScope(level: level, child: child),
      ),
    );
  }
}

class _NavRow extends StatelessWidget {
  const _NavRow({
    required this.glyph,
    required this.title,
    this.subtitle,
    this.value,
    this.onTap,
  });

  final Glyph glyph;
  final String title;
  final String? subtitle;
  final String? value;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;
    final subtitle = this.subtitle;
    final value = this.value;
    return PressSurface(
      fill: Colors.transparent,
      shape: AppShape.none,
      onPressed: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: _rowMinHeight),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: TjSpace.md,
            vertical: 10,
          ),
          child: Row(
            children: [
              _GlyphWell(glyph),
              const SizedBox(width: _rowGap),
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: _rowTitleStyle(context),
                    ),
                    if (subtitle != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 2),
                        child: Text(
                          subtitle,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: _rowSubtitleStyle(context),
                        ),
                      ),
                  ],
                ),
              ),
              if (value != null) ...[
                const SizedBox(width: _rowGap),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 160),
                  child: Text(
                    value,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.end,
                    style: _rowValueStyle(context),
                  ),
                ),
                const SizedBox(width: _groupTitleGap),
              ] else
                const SizedBox(width: _rowGap),
              GlyphIcon(
                AppGlyphs.chevronForward,
                size: _chevronSize,
                color: scheme.onSurfaceVariant,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _GlyphWell extends StatelessWidget {
  const _GlyphWell(this.glyph);

  final Glyph glyph;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;
    return SizedBox.square(
      dimension: _wellSize,
      child: DecoratedBox(
        decoration: ShapeDecoration(
          color: SurfaceLevel.block.colorOf(scheme),
          shape: AppShape.all(_wellRadius),
        ),
        child: Center(
          child: GlyphIcon(
            glyph,
            size: _rowIconSize,
            color: scheme.onSurfaceVariant,
          ),
        ),
      ),
    );
  }
}

Color _dividerColor(BuildContext context) {
  final scheme = context.colorScheme;
  final alpha = scheme.brightness == Brightness.dark ? 0.06 : 0.08;
  return scheme.onSurface.withValues(alpha: alpha);
}

TextStyle _planStyle(BuildContext context) => AppTextStyle.custom(
  context,
  size: 17,
  leading: 22,
  weight: FontWeight.w700,
).copyWith(color: context.colorScheme.onSurface);

TextStyle _metricLabelStyle(BuildContext context) => AppTextStyle.custom(
  context,
  size: 12,
  leading: 16,
).copyWith(color: context.colorScheme.onSurfaceVariant);

TextStyle _metricFootnoteStyle(BuildContext context) => AppTextStyle.custom(
  context,
  size: 11,
  leading: 13,
).copyWith(color: context.colorScheme.onSurfaceVariant);

TextStyle _statValueStyle(BuildContext context) => TjText.number(
  AppTextStyle.custom(
    context,
    size: 17,
    leading: 22,
    weight: FontWeight.w600,
  ).copyWith(color: context.colorScheme.onSurface),
);

TextStyle _chipStyle(BuildContext context) => AppTextStyle.custom(
  context,
  size: 12,
  leading: 16,
  weight: FontWeight.w600,
);

TextStyle _groupTitleStyle(BuildContext context) => AppTextStyle.custom(
  context,
  size: 12,
  leading: 16,
).copyWith(color: context.colorScheme.onSurfaceVariant);

TextStyle _rowTitleStyle(BuildContext context) => AppTextStyle.custom(
  context,
  size: 15,
  leading: 20,
).copyWith(color: context.colorScheme.onSurface);

TextStyle _rowSubtitleStyle(BuildContext context) => AppTextStyle.custom(
  context,
  size: 12,
  leading: 16,
).copyWith(color: context.colorScheme.onSurfaceVariant);

TextStyle _rowValueStyle(BuildContext context) => AppTextStyle.custom(
  context,
  size: 14,
  leading: 18,
).copyWith(color: context.colorScheme.onSurfaceVariant);

TextStyle _buttonStyle(BuildContext context) => AppTextStyle.custom(
  context,
  size: 15,
  leading: 20,
  weight: FontWeight.w600,
);
