import 'dart:async';

import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/common/default_line.dart';
import 'package:fl_clash/common/service_probe.dart' show routedOutbound;
import 'package:fl_clash/core/core.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/l10n/l10n.dart';
import 'package:fl_clash/models/models.dart';
import 'package:fl_clash/providers/outbound_ip.dart';
import 'package:fl_clash/providers/providers.dart';
import 'package:fl_clash/ui/icons/icons.dart';
import 'package:fl_clash/ui/tj/tj.dart';
import 'package:fl_clash/views/dashboard/business_home.dart';
import 'package:fl_clash/views/dashboard/business_theme.dart';
import 'package:fl_clash/views/dashboard/layout.dart';
import 'package:fl_clash/views/dashboard/style.dart';
import 'package:fl_clash/views/dashboard/widgets/card.dart';
import 'package:fl_clash/views/dashboard/widgets/profile_detail.dart';
import 'package:fl_clash/views/dashboard/widgets/proxy_groups.dart';
import 'package:fl_clash/views/dashboard/widgets/widgets.dart';
import 'package:fl_clash/widgets/widgets.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class BusinessDashboardView extends StatelessWidget {
  const BusinessDashboardView({super.key, required this.platform});

  final SupportPlatform platform;

  @override
  Widget build(BuildContext context) => Stack(
    children: [
      BusinessHomeView(platform: platform),
      if (platform == SupportPlatform.Android)
        const BusinessOutboundModeWarning(),
    ],
  );
}

/// The outbound mode warning's banner tag: a newer mode's warning replaces
/// the shown one at once, and going back to rules takes it away.
const _outboundModeBannerTag = 'outbound-mode';

class BusinessOutboundModeWarning extends ConsumerStatefulWidget {
  const BusinessOutboundModeWarning({super.key});

  @override
  ConsumerState<BusinessOutboundModeWarning> createState() =>
      _BusinessOutboundModeWarningState();
}

class _BusinessOutboundModeWarningState
    extends ConsumerState<BusinessOutboundModeWarning> {
  Mode? _lastShown;

  void _maybeShow(Mode mode) {
    if (mode == Mode.rule) {
      if (_lastShown != null) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!mounted) return;
          BannerHost.maybeOf(context)?.dismissTag(_outboundModeBannerTag);
        });
      }
      _lastShown = null;
      return;
    }
    if (mode == _lastShown) return;
    _lastShown = mode;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final strings = context.appLocalizations;
      final title = mode == Mode.global
          ? strings.outboundModeGlobalWarning
          : strings.outboundModeDirectWarning;
      _showFloatingBanner(
        context,
        title,
        tag: _outboundModeBannerTag,
        onTap: () =>
            ref.read(setupActionProvider.notifier).changeMode(Mode.rule),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final mode = ref.watch(
      patchClashConfigProvider.select((state) => state.mode),
    );
    _maybeShow(mode);
    return const SizedBox.shrink();
  }
}

class BusinessLineCard extends ConsumerWidget {
  const BusinessLineCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final policy = ref.watch(residentialPolicyProvider);
    final strings = context.appLocalizations;
    final groups = policy.catalogReady
        ? ref.watch(groupsProvider)
        : const <Group>[];
    final catalog = DefaultLineCatalog(groups);
    final selections = ref.watch(selectedMapProvider);
    final selected = catalog.selected(selections);
    final node = catalog.currentNode(selections);
    final mode = ref.watch(
      patchClashConfigProvider.select((config) => config.mode),
    );
    return DashboardCard(
      semanticLabel: strings.businessLineTitle,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        spacing: 12,
        children: [
          DashboardCardHeader(
            glyph: AppGlyphs.shuffle,
            title: strings.businessLineTitle,
          ),
          if (!policy.catalogReady)
            switch (selections.values
                .where((value) => value.isNotEmpty)
                .firstOrNull) {
              final saved? => EmojiText(
                saved,
                style: DashboardText.figure(context, AppTextStyle.title2),
              ),
              null => Text(
                strings.businessLinesLoading,
                style: DashboardText.label(context),
              ),
            }
          else if (groups.isEmpty) ...[
            Text(
              strings.businessLinesEmpty,
              style: DashboardText.rowTitle(context),
            ),
            TjButton.secondary(
              label: strings.residentialManageSubscription,
              size: TjButtonSize.small,
              onPressed: () => showProfilesSheet(context),
            ),
          ] else ...[
            EmojiText(
              selected?.name ?? strings.businessSmartRouting,
              style: DashboardText.figure(context, AppTextStyle.title2),
            ),
            if (mode == Mode.rule &&
                node != null &&
                node != selected?.name) ...[
              Text(
                strings.businessCurrentNode,
                style: DashboardText.label(context),
              ),
              EmojiText(node, style: DashboardText.rowTitle(context)),
            ],
            Text(
              strings.businessRoutingDesc,
              style: DashboardText.label(context),
            ),
            if (mode != Mode.rule) ...[
              Text(
                '${strings.outboundMode}: ${mode.label}',
                style: DashboardText.rowTitle(context),
              ),
              Text(
                strings.businessRuleModeRequired,
                style: DashboardText.label(context),
              ),
              TjButton.secondary(
                label: strings.businessEnableRules,
                size: TjButtonSize.small,
                onPressed: () => ref
                    .read(patchClashConfigProvider.notifier)
                    .update((state) => state.copyWith(mode: Mode.rule)),
              ),
            ] else
              TjButton.secondary(
                label: strings.businessChooseLine,
                size: TjButtonSize.small,
                onPressed: catalog.root == null
                    ? () => showProxiesSheet(context)
                    : () => _showDefaultLineSheet(context),
              ),
          ],
        ],
      ),
    );
  }
}

Future<void> _showDefaultLineSheet(BuildContext context) {
  final profile = ProviderScope.containerOf(
    context,
    listen: false,
  ).read(currentProfileProvider);
  return showTjSheet<void>(
    context,
    title: context.appLocalizations.businessChooseLine,
    child: _DefaultLineSheet(profileId: profile?.id, url: profile?.url),
  );
}

class _DefaultLineSheet extends ConsumerStatefulWidget {
  const _DefaultLineSheet({required this.profileId, required this.url});

  final int? profileId;
  final String? url;

  @override
  ConsumerState<_DefaultLineSheet> createState() => _DefaultLineSheetState();
}

class _DefaultLineSheetState extends ConsumerState<_DefaultLineSheet> {
  bool _applying = false;
  bool _failed = false;

  bool _matches(Profile? profile) =>
      profile?.id == widget.profileId && profile?.url == widget.url;

  Future<void> _select(DefaultLineChoice choice) async {
    if (_applying || !_matches(ref.read(currentProfileProvider))) return;
    setState(() {
      _applying = true;
      _failed = false;
    });
    var applied = false;
    try {
      applied = await ref
          .read(proxiesActionProvider.notifier)
          .changeDefaultLine(choice);
      if (mounted && applied) Navigator.of(context).pop();
    } catch (error) {
      commonPrint.log(
        'default line selection failed: ${compactError(error)}',
        logLevel: coreFailureLogLevel(error),
      );
    } finally {
      if (mounted) {
        setState(() {
          _applying = false;
          _failed = !applied;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final strings = context.appLocalizations;
    final profile = ref.watch(currentProfileProvider);
    final valid =
        _matches(profile) &&
        ref
            .watch(groupsSourceProfileProvider)
            .matches(profile?.id, profile?.url) &&
        ref.watch(patchClashConfigProvider.select((config) => config.mode)) ==
            Mode.rule;
    final catalog = DefaultLineCatalog(
      valid ? ref.watch(groupsProvider) : const [],
    );
    final selected = catalog.selected(ref.watch(selectedMapProvider));
    final choices = catalog.choices;
    final Widget content;
    if (choices.isEmpty) {
      content = Padding(
        padding: const EdgeInsets.symmetric(vertical: TjSpace.lg),
        child: Text(
          valid ? strings.businessLinesEmpty : strings.businessSelectionStale,
          style: TjText.footnote(context),
        ),
      );
    } else {
      content = TjSection(
        first: true,
        gutter: 0,
        children: [
          for (final choice in choices)
            TjRow.check(
              title: choice.name,
              wrapTitle: true,
              selected: choice == selected,
              onTap: _applying ? null : () => unawaited(_select(choice)),
            ),
        ],
      );
    }
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (_failed) ...[
          TjNotice(
            level: TjNoticeLevel.danger,
            title: strings.businessLineFailed,
            compact: true,
          ),
          const SizedBox(height: TjSpace.sm),
        ],
        content,
      ],
    );
  }
}

class ResidentialExitCard extends ConsumerWidget {
  const ResidentialExitCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final appLocalizations = context.appLocalizations;
    final policy = ref.watch(residentialPolicyProvider);
    final selectedNode = policy.selectedExit == null
        ? null
        : ref.watch(tianjiNodeProvider(policy.selectedExit!));
    final categories = ref.watch(tianjiCategoriesProvider);
    final substituted = _substitutedCategoriesText(
      appLocalizations,
      selectedNode,
      categories,
    );
    final action = ref.watch(residentialActionProvider);
    final matches = action.matches(policy.profileId, policy.fingerprint);
    final applying = matches && action.applying;
    final failed = matches && action.failed;
    final resetFailed = matches && action.resetFailed;
    final catalogReady = policy.catalogReady;
    final missing = catalogReady && policy.missingExit;
    final noPlan = catalogReady && !policy.hasPlan && !policy.active;
    final warn = DashboardColors.of(context).warn;
    final label = DashboardText.label(context);
    return DashboardCard(
      semanticLabel: appLocalizations.residentialTitle,
      side: BorderSide.none,
      child: LayoutBuilder(
        builder: (context, constraints) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.max,
          mainAxisAlignment: BusinessTheme.of(context)
              ? MainAxisAlignment.start
              : MainAxisAlignment.spaceBetween,
          children: [
            DashboardCardHeader(
              glyph: BusinessTheme.of(context) ? null : AppGlyphs.vpn,
              title: appLocalizations.residentialTitle,
              trailing: BusinessTheme.of(context) && policy.active
                  ? [
                      TjChip(
                        label: appLocalizations.businessLockedExit,
                        tone: TjChipTone.brand,
                      ),
                    ]
                  : const [],
              leading: [
                if (applying)
                  TjChip(
                    label: appLocalizations.residentialApplying,
                    tone: TjChipTone.warn,
                  )
                else if (missing || failed)
                  TjChip(
                    label: appLocalizations.residentialUnavailable,
                    tone: TjChipTone.warn,
                  ),
              ],
            ),
            const SizedBox(height: 12),
            if (!catalogReady) ...[
              Text(
                appLocalizations.residentialLoadingCatalog,
                style: DashboardText.rowTitle(context),
              ),
              const SizedBox(height: 6),
              Text(
                appLocalizations.residentialLoadingCatalogDesc,
                style: label,
              ),
            ] else if (noPlan) ...[
              Text(
                appLocalizations.residentialNoPlan,
                style: DashboardText.rowTitle(context),
              ),
              const SizedBox(height: 6),
              Text(appLocalizations.residentialNoPlanDesc, style: label),
              const SizedBox(height: 14),
              TjButton.secondary(
                label: appLocalizations.residentialManageSubscription,
                size: TjButtonSize.small,
                onPressed: () => showProfilesSheet(context),
              ),
            ] else if (missing) ...[
              Text(
                policy.configuredExit ?? '',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: DashboardText.figure(
                  context,
                  AppTextStyle.title2,
                  color: warn,
                ),
              ),
              const SizedBox(height: 6),
              Text(appLocalizations.residentialMissing, style: label),
              const SizedBox(height: 6),
              Text(appLocalizations.residentialMissingDesc, style: label),
              const SizedBox(height: 14),
              _ExitActions(
                applying: applying,
                onChoose: () => showResidentialExitSheet(context),
                onClear: () => unawaited(
                  ref.read(residentialActionProvider.notifier).clear(),
                ),
              ),
            ] else if (policy.active) ...[
              if (BusinessTheme.of(context))
                Row(
                  spacing: 10,
                  children: [
                    if (ref.watch(
                          outboundIpProbeProvider.select(
                            (state) => state
                                .entryOf(routedOutbound)
                                .value
                                ?.countryCode,
                          ),
                        )
                        case final code? when code.isNotEmpty)
                      Container(
                        width: 34,
                        height: 24,
                        alignment: Alignment.center,
                        decoration: ShapeDecoration(
                          color: BusinessPalette.deep,
                          shape: AppShape.all(BusinessRadius.code),
                        ),
                        child: Text(
                          code,
                          style: BusinessText.countryCode(
                            context,
                          ).copyWith(color: Colors.white),
                        ),
                      ),
                    Expanded(
                      child: EmojiText(
                        policy.selectedExit ?? '',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: BusinessText.residentialExit(context),
                      ),
                    ),
                  ],
                )
              else
                EmojiText(
                  policy.selectedExit ?? '',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: BusinessText.residentialExit(
                    context,
                    mobile: !DashboardDensityScope.of(context).isDesktop,
                  ),
                ),
              if (substituted != null) ...[
                const SizedBox(height: 5),
                Text(substituted, style: label),
              ],
              if (failed) ...[
                const SizedBox(height: 6),
                Text(
                  appLocalizations.residentialApplyFailed,
                  style: label.copyWith(color: warn),
                ),
                const SizedBox(height: 10),
                TjButton.secondary(
                  label: appLocalizations.retry,
                  size: TjButtonSize.small,
                  onPressed: applying
                      ? null
                      : () => unawaited(
                          ref.read(residentialActionProvider.notifier).retry(),
                        ),
                ),
              ] else if (resetFailed) ...[
                const SizedBox(height: 6),
                Text(
                  appLocalizations.residentialResetFailed,
                  style: label.copyWith(color: warn),
                ),
                const SizedBox(height: 10),
                TjButton.secondary(
                  label: appLocalizations.retry,
                  size: TjButtonSize.small,
                  onPressed: applying
                      ? null
                      : () => unawaited(
                          ref.read(residentialActionProvider.notifier).retry(),
                        ),
                ),
              ] else if (applying) ...[
                const SizedBox(height: 6),
                Text(appLocalizations.residentialPending, style: label),
              ] else
                const SizedBox(height: 10),
            ] else ...[
              Text(
                appLocalizations.residentialSubscriptionPolicy,
                style: DashboardText.rowTitle(context),
              ),
              const SizedBox(height: 6),
              Text(appLocalizations.residentialUsingSubscription, style: label),
              if (applying) ...[
                const SizedBox(height: 6),
                Text(appLocalizations.residentialPending, style: label),
              ] else if (failed) ...[
                const SizedBox(height: 6),
                Text(
                  appLocalizations.residentialApplyFailed,
                  style: label.copyWith(color: warn),
                ),
                const SizedBox(height: 10),
                TjButton.secondary(
                  label: appLocalizations.retry,
                  size: TjButtonSize.small,
                  onPressed: () => unawaited(
                    ref.read(residentialActionProvider.notifier).retry(),
                  ),
                ),
              ],
              const SizedBox(height: 14),
              TjButton.secondary(
                label: appLocalizations.residentialChoose,
                size: TjButtonSize.small,
                onPressed: applying
                    ? null
                    : () => showResidentialExitSheet(context),
              ),
            ],
            if (policy.active && !missing) ...[
              SizedBox(height: BusinessTheme.of(context) ? 10 : 14),
              Text(
                policy.bulkBypass
                    ? appLocalizations.residentialBulkBypass
                    : appLocalizations.residentialBulkUnconfirmed,
                maxLines: BusinessTheme.of(context) ? 2 : null,
                overflow: BusinessTheme.of(context)
                    ? TextOverflow.ellipsis
                    : null,
                style: label,
              ),
            ],
            if (policy.active && !missing) ...[
              if (BusinessTheme.of(context) && constraints.hasBoundedHeight)
                const Spacer(),
              SizedBox(height: BusinessTheme.of(context) ? 4 : 14),
              _ExitActions(
                applying: applying,
                onChoose: () => showResidentialExitSheet(context),
                onClear: () => unawaited(
                  ref.read(residentialActionProvider.notifier).clear(),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _ExitActions extends StatelessWidget {
  const _ExitActions({
    required this.applying,
    required this.onChoose,
    required this.onClear,
  });

  final bool applying;
  final VoidCallback onChoose;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final appLocalizations = context.appLocalizations;
    return Wrap(
      spacing: 12,
      runSpacing: 8,
      children: [
        TjButton.secondary(
          label: appLocalizations.residentialChange,
          size: TjButtonSize.small,
          onPressed: applying ? null : onChoose,
        ),
        TjButton.plain(
          label: appLocalizations.residentialUseSubscription,
          size: TjButtonSize.small,
          onPressed: applying ? null : onClear,
        ),
      ],
    );
  }
}

Future<void> showResidentialExitSheet(BuildContext context) {
  final appLocalizations = context.appLocalizations;
  return showTjSheet<void>(
    context,
    title: appLocalizations.residentialExitSheetTitle,
    child: const _ResidentialExitSheetBody(),
    secondary: Consumer(
      builder: (sheetContext, ref, _) => TjButton.secondary(
        label: appLocalizations.residentialUseSubscription,
        onPressed: () {
          Navigator.of(sheetContext).pop();
          unawaited(ref.read(residentialActionProvider.notifier).clear());
        },
      ),
    ),
    primary: Consumer(
      builder: (sheetContext, ref, _) {
        final selectedName = ref.watch(residentialPolicyProvider).selectedExit;
        return TjButton.primary(
          label: selectedName == null
              ? appLocalizations.residentialChoose
              : appLocalizations.residentialUseExit(
                  _cleanResidentialName(selectedName),
                ),
          onPressed: selectedName == null
              ? null
              : () {
                  Navigator.of(sheetContext).pop();
                  unawaited(
                    ref
                        .read(residentialActionProvider.notifier)
                        .select(selectedName),
                  );
                },
        );
      },
    ),
  );
}

class _ResidentialExitSheetBody extends ConsumerWidget {
  const _ResidentialExitSheetBody();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final appLocalizations = context.appLocalizations;
    final policy = ref.watch(residentialPolicyProvider);
    final note = policy.active
        ? policy.bulkBypass
              ? appLocalizations.residentialBulkBypass
              : appLocalizations.residentialBulkUnconfirmed
        : appLocalizations.residentialSubscriptionPolicy;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          appLocalizations.residentialExitSheetSubtitle,
          style: TjText.footnote(context),
        ),
        const SizedBox(height: TjSpace.md),
        if (policy.choices.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: TjSpace.md),
            child: Text(
              appLocalizations.residentialNoPlan,
              style: TjText.body(context),
            ),
          )
        else
          TjSection(
            first: true,
            gutter: 0,
            children: [
              for (final item in policy.choices)
                _ResidentialExitChoice(
                  item: item,
                  selected: item == policy.selectedExit,
                ),
            ],
          ),
        const SizedBox(height: TjSpace.sm),
        TjNotice(level: TjNoticeLevel.info, title: note),
      ],
    );
  }
}

class _ResidentialExitChoice extends ConsumerWidget {
  const _ResidentialExitChoice({required this.item, required this.selected});

  final String item;
  final bool selected;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final appLocalizations = context.appLocalizations;
    final delay = ref.watch(
      delayProvider(proxyName: item, testUrl: ref.watch(realTestUrlProvider())),
    );
    final region = _residentialRegion(item);
    final node = ref.watch(tianjiNodeProvider(item));
    final categories = ref.watch(tianjiCategoriesProvider);
    final substituted = _substitutedCategoriesText(
      appLocalizations,
      node,
      categories,
    );
    final tag =
        substituted ??
        (node?.expectedExit?.kind == 'datacenter'
            ? appLocalizations.businessDatacenter
            : node != null && node.expectedExit == null
            ? appLocalizations.businessNoExitInfo
            : null);
    return TjRow.check(
      leading: region.code == null ? null : TjChip(label: region.code!),
      title: region.name,
      subtitle: tag,
      value: delay != null && delay > 0 ? '$delay ms' : '—',
      selected: selected,
      onTap: () {
        Navigator.of(context).pop();
        unawaited(ref.read(residentialActionProvider.notifier).select(item));
      },
    );
  }
}

String? _substitutedCategoriesText(
  AppLocalizations strings,
  TianjiNode? node,
  Map<String, String> categories,
) {
  if (node == null) return null;
  final names = node.substitutedCategories
      .map((key) => categories[key])
      .whereType<String>()
      .where((name) => name.isNotEmpty)
      .toList();
  return names.isEmpty
      ? null
      : strings.businessSubstitutedCategories(names.join('、'));
}

({String? code, String name}) _residentialRegion(String value) {
  final asciiCode = RegExp(r'^([A-Z]{2})\s*·\s*(.*)$').firstMatch(value);
  if (asciiCode != null) {
    return (
      code: asciiCode.group(1),
      name: _cleanResidentialName(asciiCode.group(2) ?? value),
    );
  }
  final runes = value.runes.toList();
  if (runes.length < 2 ||
      runes[0] < 0x1F1E6 ||
      runes[0] > 0x1F1FF ||
      runes[1] < 0x1F1E6 ||
      runes[1] > 0x1F1FF) {
    return (code: null, name: _cleanResidentialName(value));
  }
  return (
    code: String.fromCharCodes([
      runes[0] - 0x1F1E6 + 65,
      runes[1] - 0x1F1E6 + 65,
    ]),
    name: _cleanResidentialName(String.fromCharCodes(runes.skip(2))),
  );
}

String _cleanResidentialName(String value) => value
    .replaceAll(RegExp(r'\s*\d+(?:\.\d+)?x\b', caseSensitive: false), '')
    .trim();

void _showFloatingBanner(
  BuildContext context,
  String text, {
  BannerLevel level = BannerLevel.warning,
  VoidCallback? onTap,
  Object? tag,
}) {
  final host = BannerHost.maybeOf(context);
  if (host != null) {
    host.show(text, level: level, onTap: onTap, tag: tag);
    return;
  }
  dialogs.showBanner(text, level: level, onTap: onTap);
}
