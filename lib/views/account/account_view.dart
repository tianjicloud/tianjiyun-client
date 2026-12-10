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
import 'package:fl_clash/views/log_records.dart';
import 'package:fl_clash/views/log_upload.dart';
import 'package:fl_clash/views/profiles/add.dart' show showBindCodeDialog;
import 'package:fl_clash/views/profiles/profiles.dart';
import 'package:fl_clash/views/tools.dart' show BusinessMobileSettingsView;
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class AccountView extends ConsumerWidget {
  const AccountView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(currentProfileProvider);
    final mobile = context.isMobileView;
    final l10n = context.appLocalizations;
    return Column(
      children: [
        TjPageHeader(title: mobile ? l10n.businessMine : l10n.businessAccount),
        Expanded(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final twoColumn = !mobile && constraints.maxWidth >= 880;
              final pageGutter = TjSpace.pageGutter(context);
              return ListView(
                padding: EdgeInsets.only(
                  top: TjSpace.xs,
                  bottom: context.bottomInset + TjSpace.xxl,
                ),
                children: [
                  if (twoColumn)
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: pageGutter),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            flex: 11,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                _AccountCard(profile: profile, gutter: 0),
                                _SubscriptionSection(
                                  profile: profile,
                                  gutter: 0,
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: TjSpace.lg),
                          const Expanded(
                            flex: 10,
                            child: TjSectionColumn(
                              child: _HelpSection(first: true, gutter: 0),
                            ),
                          ),
                        ],
                      ),
                    )
                  else
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _AccountCard(profile: profile),
                        _SubscriptionSection(profile: profile),
                        const _HelpSection(),
                        if (mobile) const _SettingsSection(),
                      ],
                    ),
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

class _AccountCard extends ConsumerWidget {
  const _AccountCard({required this.profile, this.gutter});

  final Profile? profile;
  final double? gutter;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = this.profile;
    if (profile == null || !isTianjiSubscriptionProfile(profile)) {
      return TjSection(
        first: true,
        gutter: gutter,
        children: [
          Padding(
            padding: const EdgeInsets.all(TjSpace.md),
            child: TjEmpty(
              message: context.appLocalizations.businessNoSubscription,
              glyph: AppGlyphs.profiles,
              actionLabel: context.appLocalizations.importSubscription,
              onAction: () => _openImport(context, ref),
            ),
          ),
        ],
      );
    }
    final info = profile.subscriptionInfo;
    final expiry = profileExpiryOf(profile);
    final (:expired, :daysLeft) = profileExpiryStatus(profile);
    final status = _statusOf(context, expired: expired, daysLeft: daysLeft);
    final updating = ref.watch(isUpdatingProvider(profile.updatingKey));
    final used = info == null ? null : (info.upload + info.download);
    final total = info == null || info.total <= 0 ? null : info.total;
    final usage = info?.usage;
    return TjSection(
      first: true,
      gutter: gutter,
      children: [
        Padding(
          padding: const EdgeInsets.all(TjSpace.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      profile.realLabel,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TjText.bodyStrong(context),
                    ),
                  ),
                  const SizedBox(width: TjSpace.xs),
                  TjChip(label: status.label, tone: status.tone, dot: true),
                ],
              ),
              const SizedBox(height: TjSpace.md),
              LayoutBuilder(
                builder: (context, constraints) {
                  final remaining = TjStat(
                    roll: true,
                    label: context.appLocalizations.businessRemainingLabel,
                    value: daysLeft?.toString() ?? '—',
                    unit: daysLeft == null
                        ? null
                        : context.appLocalizations.daysUnit,
                  );
                  final usedShow = used?.traffic;
                  final totalShow = total?.traffic;
                  final usageStat = TjStat(
                    roll: true,
                    label: context.appLocalizations.currentUsage,
                    value: usedShow?.value ?? '—',
                    unit: usedShow?.unit,
                    footnote: totalShow == null
                        ? null
                        : context.appLocalizations.businessTrafficTotal(
                            '${totalShow.value} ${totalShow.unit}',
                          ),
                  );
                  final expiryStat = TjStat(
                    label: context.appLocalizations.businessExpiryDateLabel,
                    value: expiry?.show ?? '—',
                  );
                  if (constraints.maxWidth < 360) {
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      spacing: TjSpace.md,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(child: remaining),
                            Expanded(child: expiryStat),
                          ],
                        ),
                        usageStat,
                      ],
                    );
                  }
                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(child: remaining),
                      Expanded(child: usageStat),
                      Expanded(child: expiryStat),
                    ],
                  );
                },
              ),
              if (usage != null) ...[
                const SizedBox(height: TjSpace.md),
                _UsageBar(fraction: usage, color: _usageColor(context, usage)),
              ],
              const SizedBox(height: TjSpace.md),
              Row(
                spacing: TjSpace.xs,
                children: [
                  Expanded(
                    child: TjButton.primary(
                      label: context.appLocalizations.renewUpgrade,
                      onPressed: () => dialogs.openUrl(
                        ref.read(remoteSupportLinksProvider).renewUrl,
                      ),
                    ),
                  ),
                  Expanded(
                    child: BusyAction(
                      busy: updating,
                      action: () async {
                        final result = await globalState.safeRun<bool>(
                          () async {
                            await ref
                                .read(profilesActionProvider.notifier)
                                .updateProfile(profile, showLoading: true);
                            return true;
                          },
                          title: context.appLocalizations.immediateUpdate,
                        );
                        return result == true;
                      },
                      builder: (context, phase, onPressed) =>
                          TjButton.secondary(
                            label: context.appLocalizations.immediateUpdate,
                            phase: phase,
                            onPressed: onPressed,
                          ),
                    ),
                  ),
                ],
              ),
              if (profile.lastUpdateDate case final updatedAt?) ...[
                const SizedBox(height: TjSpace.xs),
                Text(
                  context.appLocalizations.businessSubscriptionUpdatedAt(
                    updatedAt.getLastUpdateTimeDesc(context),
                  ),
                  textAlign: TextAlign.center,
                  style: TjText.caption(context),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  ({String label, TjChipTone tone}) _statusOf(
    BuildContext context, {
    required bool expired,
    required int? daysLeft,
  }) {
    final l10n = context.appLocalizations;
    if (expired) {
      return (label: l10n.expiredStatus, tone: TjChipTone.danger);
    }
    if (daysLeft == null) {
      return (label: '—', tone: TjChipTone.neutral);
    }
    if (daysLeft <= 7) {
      return (label: l10n.businessStatusExpiringSoon, tone: TjChipTone.warn);
    }
    return (label: l10n.businessStatusActive, tone: TjChipTone.ok);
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

class _UsageBar extends StatelessWidget {
  const _UsageBar({required this.fraction, required this.color});

  final double fraction;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 6,
      child: DecoratedBox(
        decoration: ShapeDecoration(
          color: SurfaceLevel.inset.colorOf(context.colorScheme),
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

class _SubscriptionSection extends ConsumerWidget {
  const _SubscriptionSection({required this.profile, this.gutter});

  final Profile? profile;
  final double? gutter;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.appLocalizations;
    final count = ref.watch(profilesProvider).length;
    if (count == 0) return const SizedBox.shrink();
    final updated = profile?.lastUpdateDate;
    final summary = updated == null
        ? l10n.businessConfigCount(count)
        : '${l10n.businessConfigCount(count)} · '
              '${l10n.businessSubscriptionUpdatedAt(updated.getLastUpdateTimeDesc(context))}';
    return TjSection(
      title: l10n.businessSubscriptions,
      gutter: gutter,
      children: [
        TjRow.nav(
          leading: const GlyphIcon(AppGlyphs.profiles),
          title: l10n.residentialManageSubscription,
          subtitle: summary,
          onTap: () => BaseNavigator.push(context, const ProfilesView()),
        ),
      ],
    );
  }
}

class _HelpSection extends ConsumerWidget {
  const _HelpSection({this.first = false, this.gutter});

  final bool first;
  final double? gutter;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.appLocalizations;
    final supportLinks = ref.watch(remoteSupportLinksProvider);
    return TjSection(
      title: l10n.businessHelp,
      first: first,
      gutter: gutter,
      children: [
        TjRow.nav(
          leading: const GlyphIcon(AppGlyphs.target),
          title: l10n.diagnosticsTitle,
          onTap: () => BaseNavigator.push(context, const DiagnosticsView()),
        ),
        TjRow.nav(
          leading: const GlyphIcon(AppGlyphs.send),
          title: l10n.businessContactSupport,
          onTap: () => dialogs.openUrl('mailto:${supportLinks.email}'),
        ),
        if (supportLinks.telegram case final telegram?)
          TjRow.nav(
            leading: const GlyphIcon(AppGlyphs.send),
            title: l10n.remoteTelegramSupport,
            onTap: () => dialogs.openUrl(telegram),
          ),
        TjRow.nav(
          leading: const GlyphIcon(AppGlyphs.status),
          title: l10n.serviceStatus,
          onTap: () => dialogs.openUrl(statusPageUrl),
        ),
        TjRow.nav(
          leading: const GlyphIcon(AppGlyphs.upload),
          title: l10n.logUploadFeedbackTitle,
          onTap: () => showLogUploadSheet(context: context, ref: ref),
        ),
        TjRow.nav(
          leading: const GlyphIcon(AppGlyphs.logs),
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
    return TjSection(
      children: [
        TjRow.nav(
          leading: const GlyphIcon(AppGlyphs.settings),
          title: l10n.settings,
          onTap: () =>
              BaseNavigator.push(context, const BusinessMobileSettingsView()),
        ),
      ],
    );
  }
}
