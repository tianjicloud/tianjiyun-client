import 'dart:async';

import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/common/residential.dart';
import 'package:fl_clash/core/app_proxy.dart';
import 'package:fl_clash/core/app_proxy_discovery.dart';
import 'package:fl_clash/core/custom_routing/site_rules.dart';
import 'package:fl_clash/l10n/l10n.dart';
import 'package:fl_clash/models/models.dart';
import 'package:fl_clash/providers/dashboard_lines.dart';
import 'package:fl_clash/providers/providers.dart';
import 'package:fl_clash/ui/business_style.dart';
import 'package:fl_clash/ui/feedback/feedback.dart';
import 'package:fl_clash/ui/icons/icons.dart';
import 'package:fl_clash/ui/tj/tj.dart';
import 'package:fl_clash/views/proxies/business_line_catalog.dart';
import 'package:fl_clash/views/proxies/business_line_search_field.dart';
import 'package:fl_clash/views/proxies/custom_routing/custom_routing_widgets.dart';
import 'package:fl_clash/views/proxies/custom_routing/helpers.dart';
import 'package:fl_clash/widgets/widgets.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

enum _ObjectKind { app, website, service }

enum _SyncState { synced, pending, local }

/// The add and exit panels open at the design's tall detent, 700, with their
/// action pinned to the foot rather than following the content.
Future<T?> _showRulesSheet<T>(
  BuildContext context, {
  required String title,
  required Widget child,
  Widget? primary,
  bool scrollable = false,
  bool fillBody = false,
}) => showSheet<T>(
  context: context,
  props: const SheetProps(detents: [0.83]),
  builder: (_) => TjSheet(
    title: title,
    primary: primary,
    mobileClose: true,
    fixedHeight: 700,
    scrollBody: scrollable,
    fillBody: fillBody,
    child: child,
  ),
);

class _AddOutcome {
  const _AddOutcome.apps(this.candidates) : site = null;

  const _AddOutcome.site(this.site) : candidates = const [];

  final List<AppProxyCandidate> candidates;
  final SiteRuleMatch? site;

  String objectName(AppLocalizations l10n) => candidates.length == 1
      ? candidates.single.label
      : l10n.customRoutingServiceTab;
}

/// What the sheet's primary action is while a tab owns the footer, as the
/// permission prompt replaces "next" with its authorize action.
class _AddFooter {
  const _AddFooter({required this.label, this.onPressed, this.caption});

  final String label;
  final VoidCallback? onPressed;
  final String? caption;
}

class _AddPrimaryAction extends StatelessWidget {
  const _AddPrimaryAction({
    required this.outcome,
    required this.footer,
    required this.mobile,
    required this.nextLabel,
    required this.countLabel,
  });

  final ValueNotifier<_AddOutcome?> outcome;
  final ValueNotifier<_AddFooter?> footer;
  final bool mobile;
  final String nextLabel;
  final String Function(int count) countLabel;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: Listenable.merge([outcome, footer]),
    builder: (context, _) {
      if (footer.value case final footer?) {
        final caption = footer.caption;
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TjButton.primary(label: footer.label, onPressed: footer.onPressed),
            if (caption != null)
              Padding(
                padding: const EdgeInsets.only(top: TjSpace.sm),
                child: Text(
                  caption,
                  textAlign: TextAlign.center,
                  style: TjText.footnote(context),
                ),
              ),
          ],
        );
      }
      final value = outcome.value;
      final count = value?.candidates.length ?? 0;
      final label = mobile && count > 0 ? countLabel(count) : nextLabel;
      return TjButton.primary(
        label: label,
        onPressed: value == null
            ? null
            : () => Navigator.of(context).pop(value),
      );
    },
  );
}

/// The desktop add form: a centered 440 form sheet with the title row, the
/// tab body and a right-aligned cancel and next pair.
class _AddRuleFormSheet extends StatelessWidget {
  const _AddRuleFormSheet({
    required this.title,
    required this.outcome,
    required this.child,
  });

  final String title;
  final ValueNotifier<_AddOutcome?> outcome;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final l10n = context.appLocalizations;
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 20, 24, 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TjText.title2(context),
                ),
              ),
              const SizedBox(width: TjSpace.xs),
              _AddFormCloseButton(
                onPressed: () => Navigator.of(context).maybePop(),
              ),
            ],
          ),
          const SizedBox(height: TjSpace.sm),
          Flexible(child: SingleChildScrollView(child: child)),
          const SizedBox(height: TjSpace.sm),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              TjButton.secondary(
                label: l10n.cancel,
                onPressed: () => Navigator.of(context).maybePop(),
              ),
              const SizedBox(width: 10),
              ValueListenableBuilder<_AddOutcome?>(
                valueListenable: outcome,
                builder: (context, value, _) => TjButton.primary(
                  label: l10n.customRoutingNextChooseExit,
                  onPressed: value == null
                      ? null
                      : () => Navigator.of(context).pop(value),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _AddFormCloseButton extends StatelessWidget {
  const _AddFormCloseButton({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;
    return Tooltip(
      message: UiLocalizations.of(context).close,
      child: SizedBox.square(
        dimension: 30,
        child: DecoratedBox(
          decoration: ShapeDecoration(
            color: SurfaceLevel.inset.colorOf(scheme),
            shape: AppShape.circle,
          ),
          child: PressSurface(
            fill: Colors.transparent,
            shape: AppShape.circle,
            onPressed: onPressed,
            child: Center(
              child: GlyphIcon(
                AppGlyphs.close,
                size: 15,
                color: scheme.onSurfaceVariant,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class CustomRoutingView extends ConsumerStatefulWidget {
  const CustomRoutingView({super.key});

  @override
  ConsumerState<CustomRoutingView> createState() => _CustomRoutingViewState();
}

class _CustomRoutingViewState extends ConsumerState<CustomRoutingView> {
  void _notifyChanged() {
    if (!mounted) return;
    setState(() {});
  }

  Future<void> _addRule() async {
    final l10n = context.appLocalizations;
    final siteState = ref
        .read(siteRulesProvider)
        .whenOrNull(data: (value) => value);
    final siteData = siteState is SiteRulesData ? siteState.value : null;
    final outcome = ValueNotifier<_AddOutcome?>(null);
    final footer = ValueNotifier<_AddFooter?>(null);
    try {
      final sheet = _AddRuleSheet(
        outcome: outcome,
        footer: footer,
        siteData: siteData,
      );
      final primary = Builder(
        builder: (_) => _AddPrimaryAction(
          outcome: outcome,
          footer: footer,
          mobile: context.isMobileView,
          nextLabel: l10n.customRoutingNextChooseExit,
          countLabel: l10n.customRoutingNextChooseExitCount,
        ),
      );
      final result = context.isMobileView
          ? await _showRulesSheet<_AddOutcome>(
              context,
              title: l10n.customRoutingAddTitle,
              child: sheet,
              primary: primary,
            )
          : await showFormSheet<_AddOutcome>(
              context: context,
              builder: (_) => _AddRuleFormSheet(
                title: l10n.customRoutingAddTitle,
                outcome: outcome,
                child: sheet,
              ),
            );
      if (result == null || !mounted) return;
      if (result.site case final match?) {
        if (siteData == null) return;
        await _editSiteRule(siteData, match: match);
      } else if (result.candidates.isNotEmpty) {
        await _openRoutePicker(
          context,
          ref,
          objectName: result.objectName(l10n),
          candidates: result.candidates,
        );
      }
    } finally {
      outcome.dispose();
      footer.dispose();
    }
  }

  Future<void> _deleteRoute(String key) async {
    ref.read(networkSettingProvider.notifier).update((state) {
      final presetId = key.startsWith('preset:') ? key.substring(7) : null;
      final nextTargets = Map<String, List<String>>.from(state.appProxyTargets)
        ..remove(key);
      final next = presetId == null
          ? state.copyWith(
              appProxyCustomEntries: state.appProxyCustomEntries
                  .where(
                    (entry) =>
                        appProxyCustomRouteKey(
                          entry.matchType,
                          entry.pattern,
                        ) !=
                        key,
                  )
                  .toList(),
              appProxyTargets: nextTargets,
            )
          : state.copyWith(
              appProxyPresetIds: state.appProxyPresetIds
                  .where((id) => id != presetId)
                  .toList(),
              appProxyTargets: nextTargets,
            );
      final hasRules =
          next.appProxyPresetIds.isNotEmpty ||
          next.appProxyCustomEntries.isNotEmpty;
      return next.copyWith(appProxyEnabled: hasRules);
    });
    await _syncAppRules(context, ref);
    _notifyChanged();
  }

  Future<void> _editRoute(String key, String label) async {
    await _openRoutePicker(context, ref, objectName: label, editKey: key);
  }

  Future<void> _editSiteRule(
    SiteRulesLoaded data, {
    required SiteRuleMatch match,
    SiteRoutingRule? existing,
  }) async {
    final l10n = context.appLocalizations;
    final label = match.type == 'preset'
        ? data.presets[match.value] ?? match.value
        : match.value;
    final draft = ValueNotifier<SiteRuleTarget>(
      existing?.target ?? const SiteRuleTarget(type: 'direct'),
    );
    try {
      final saved = await _showRulesSheet<bool>(
        context,
        title: l10n.customRoutingChooseExit(label),
        fillBody: true,
        child: CustomRoutingExitPicker.site(
          data: data,
          siteDraft: draft,
          objectName: label,
        ),
        primary: Builder(
          builder: (sheetContext) => ValueListenableBuilder<SiteRuleTarget>(
            valueListenable: draft,
            builder: (context, target, _) => _ExitSheetFooter(
              preview: l10n.customRoutingEffect(
                label,
                _siteDraftSummary(data, target, l10n),
              ),
              onSave: () => Navigator.of(sheetContext).pop(true),
            ),
          ),
        ),
      );
      if (saved != true || !mounted) return;
      final rules = List<SiteRoutingRule>.from(data.rules);
      if (draft.value.type == 'global') {
        rules.removeWhere((rule) => _sameMatch(rule.match, match));
      } else if (existing == null) {
        rules.add(
          SiteRoutingRule(
            id: 'r${DateTime.now().microsecondsSinceEpoch}',
            enabled: true,
            note: '',
            match: match,
            target: draft.value,
          ),
        );
      } else {
        final index = rules.indexWhere((rule) => rule.id == existing.id);
        if (index >= 0) {
          rules[index] = SiteRoutingRule(
            id: existing.id,
            enabled: existing.enabled,
            note: existing.note,
            match: match,
            target: draft.value,
          );
        }
      }
      await _saveSiteRules(rules);
    } finally {
      draft.dispose();
    }
  }

  Future<void> _saveSiteRules(List<SiteRoutingRule> rules) async {
    await _saveSharedSiteRules(context, ref, rules);
  }

  bool _sameMatch(SiteRuleMatch first, SiteRuleMatch second) =>
      first.type == second.type && first.value == second.value;

  bool _appRulesSynced(WidgetRef ref, SiteRulesState? state) =>
      isTianjiSubscriptionProfile(ref.read(currentProfileProvider)) &&
      state is SiteRulesData &&
      state.value.appRulesSupported;

  _SyncState _syncState(SiteRulesState? state, int pendingCount) {
    if (pendingCount > 0) return _SyncState.pending;
    if (_appRulesSynced(ref, state)) return _SyncState.synced;
    return _SyncState.local;
  }

  String _syncText(AppLocalizations l10n, _SyncState state, int pending) =>
      switch (state) {
        _SyncState.pending => l10n.zzzAppRulesPendingSync(pending),
        _SyncState.synced => l10n.appRulesSynced,
        _SyncState.local => l10n.appRulesLocalOnly,
      };

  @override
  Widget build(BuildContext context) {
    final l10n = context.appLocalizations;
    final mobile = context.isMobileView;
    final network = ref.watch(networkSettingProvider);
    final platform = currentAppProxyPlatform;
    final siteAsync = ref.watch(siteRulesProvider);
    final siteState = siteAsync.whenOrNull(data: (value) => value);
    final appRulesPendingCount = siteState is SiteRulesData
        ? siteState.value.appRulesPendingCount
        : 0;
    final syncState = _syncState(siteState, appRulesPendingCount);
    final routes = platform == null
        ? const <_RuleRow>[]
        : _ruleRows(
            network,
            platform,
            siteState is SiteRulesData ? siteState.value : null,
          );
    final desktop =
        platform == AppProxyPlatform.windows ||
        platform == AppProxyPlatform.macos ||
        platform == AppProxyPlatform.linux;
    final tunEnabled = ref.watch(
      patchClashConfigProvider.select((value) => value.tun.enable),
    );
    final showTunWarning = desktop && routes.isNotEmpty && !tunEnabled;
    final showEmpty =
        routes.isEmpty &&
        siteState is SiteRulesData &&
        siteState.value.rules.isEmpty;
    final groups = ref.watch(groupsProvider);
    final delays = ref.watch(delayDataSourceProvider);
    final testUrl = ref.watch(realTestUrlProvider());
    final gutter = mobile ? TjSpace.pageInset : TjSpace.pageGutter(context);
    final appGroup = _buildAppGroup(
      context,
      l10n,
      routes: routes,
      syncState: syncState,
      pendingCount: appRulesPendingCount,
      groups: groups,
      delays: delays[testUrl] ?? const {},
    );
    final siteGroup = SiteRulesSection(
      state: siteAsync,
      onRefresh: () => ref.read(siteRulesProvider.notifier).refresh(),
      onSubscriptionRefresh: () =>
          ref.read(siteRulesProvider.notifier).refreshSubscription(),
      onAdd: siteState is SiteRulesData ? _addRule : null,
      onRuleTap: siteState is SiteRulesData
          ? (rule) => _editSiteRule(
              siteState.value,
              match: rule.match,
              existing: rule,
            )
          : null,
      onRuleEnabled: siteState is SiteRulesData
          ? (rule, enabled) => _saveSiteRules([
              for (final item in siteState.value.rules)
                if (item.id == rule.id)
                  SiteRoutingRule(
                    id: item.id,
                    enabled: enabled,
                    note: item.note,
                    match: item.match,
                    target: item.target,
                  )
                else
                  item,
            ])
          : null,
      onDelete: siteState is SiteRulesData
          ? (rule) => _saveSiteRules(
              siteState.value.rules
                  .where((item) => item.id != rule.id)
                  .toList(),
            )
          : null,
    );
    return ColoredBox(
      color: SurfaceLevel.page.colorOf(context.colorScheme),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _RulesPageHeader(
            desktop: !mobile,
            title: l10n.customRoutingTitle,
            crumb: mobile ? null : l10n.businessLines,
            action: mobile
                ? null
                : _AddRuleButton(label: l10n.customRoutingAdd, onTap: _addRule),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(
                gutter,
                0,
                gutter,
                context.bottomInset + TjSpace.xxl,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: Text(
                      l10n.customRoutingDescription,
                      style: TjText.footnote(
                        context,
                      ).copyWith(color: context.colorScheme.onSurfaceVariant),
                    ),
                  ),
                  if (showTunWarning) ...[
                    const SizedBox(height: TjSpace.sm),
                    _TunNoticeBar(
                      onEnable: () => confirmAndEnableAppProxyTun(context, ref),
                    ),
                  ],
                  SizedBox(height: mobile ? 7 : TjSpace.md),
                  if (showEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: TjSpace.xxl),
                      child: TjEmpty(
                        glyph: AppGlyphs.appsList,
                        message: l10n.customRoutingEmptyDescription,
                        actionLabel: l10n.customRoutingAdd,
                        onAction: _addRule,
                      ),
                    )
                  else if (mobile) ...[
                    appGroup,
                    const SizedBox(height: 10),
                    siteGroup,
                  ] else
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(child: appGroup),
                        const SizedBox(width: TjSpace.md),
                        Expanded(child: siteGroup),
                      ],
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAppGroup(
    BuildContext context,
    AppLocalizations l10n, {
    required List<_RuleRow> routes,
    required _SyncState syncState,
    required int pendingCount,
    required List<Group> groups,
    required Map<String, int?> delays,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        RulesGroupLabel(label: l10n.customRoutingAppTab),
        TjSection(
          first: true,
          gutter: 0,

          children: [
            for (final route in routes)
              _wrapDeletable(
                context,
                key: route.key,
                onDelete: () => _deleteRoute(route.key),
                child: TjRowContent(
                  minHeight: 50,
                  leading: CustomRoutingAppIcon(
                    label: route.label,
                    seed: route.seed,
                    packageName: route.packageName,
                    size: 30,
                  ),
                  title: Text(
                    route.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TjText.rowTitle(
                      context,
                    ).copyWith(color: context.colorScheme.onSurface),
                  ),
                  subtitle: route.unavailable
                      ? Text(
                          l10n.appRulesExitUnavailable,
                          style: TjText.footnote(context),
                        )
                      : null,
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 190),
                        child: RulesCapsule(
                          label: _capsuleLabel(
                            l10n,
                            route.targets,
                            groups,
                            delays,
                          ),
                        ),
                      ),
                      const SizedBox(width: TjSpace.xs),
                      GlyphIcon(
                        AppGlyphs.chevronForward,
                        size: 16,
                        color: context.colorScheme.onSurfaceVariant,
                      ),
                    ],
                  ),
                  onTap: () => _editRoute(route.key, route.label),
                ),
              ),
            RulesAddRow(
              onTap: currentAppProxyPlatform == null ? null : _addRule,
            ),
          ],
        ),
        Padding(
          padding: EdgeInsetsDirectional.only(
            start: TjSpace.md,
            end: TjSpace.md,
            top: context.isMobileView ? 16 : 6,
          ),
          child: _SyncStatusRow(
            state: syncState,
            text: _syncText(l10n, syncState, pendingCount),
          ),
        ),
      ],
    );
  }

  Widget _wrapDeletable(
    BuildContext context, {
    required String key,
    required VoidCallback onDelete,
    required Widget child,
  }) {
    final l10n = context.appLocalizations;
    Widget row = child;
    if (context.isMobileView) {
      row = Dismissible(
        key: ValueKey(key),
        direction: DismissDirection.endToStart,
        confirmDismiss: (_) async => true,
        onDismissed: (_) => onDelete(),
        background: Align(
          alignment: AlignmentDirectional.centerEnd,
          child: Padding(
            padding: const EdgeInsetsDirectional.only(end: TjSpace.lg),
            child: TjChip(label: l10n.delete, tone: TjChipTone.danger),
          ),
        ),
        child: row,
      );
    }
    return ContextMenuRegion(
      menuItems: [
        PopupMenuItem(
          label: l10n.delete,
          glyph: AppGlyphs.delete,
          danger: true,
          onPressed: onDelete,
        ),
      ],
      child: row,
    );
  }
}

class _RulesPageHeader extends StatelessWidget {
  const _RulesPageHeader({
    required this.desktop,
    required this.title,
    this.crumb,
    this.action,
  });

  final bool desktop;
  final String title;
  final String? crumb;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final action = this.action;
    if (desktop) {
      return TjDesktopSubpageBar(
        title: title,
        crumb: crumb,
        actions: [?action],
      );
    }
    final gutter = desktop ? TjSpace.pageGutter(context) : TjSpace.pageInset;
    final navigator = Navigator.maybeOf(context);
    final canPop = navigator?.canPop() ?? false;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        gutter,
        desktop
            ? TjPageToolbar.topOf(context)
            : MediaQuery.paddingOf(context).top + 18,
        gutter,
        desktop ? TjSpace.xs : 16,
      ),
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: desktop ? 40 : 40),
        child: Row(
          children: [
            if (!desktop && canPop) ...[
              TjSubpageBackButton(onPressed: () => context.safeNestedPop()),
              const SizedBox(width: 10),
            ],
            Expanded(
              child: Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: desktop
                    ? TjText.desktopTitle(context)
                    : TjText.title2(context),
              ),
            ),
            if (action != null) ...[const SizedBox(width: TjSpace.sm), action],
          ],
        ),
      ),
    );
  }
}

class _AddRuleButton extends StatelessWidget {
  const _AddRuleButton({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;
    return SizedBox(
      height: 36,
      child: DecoratedBox(
        decoration: ShapeDecoration(
          shape: AppShape.all(12),
          shadows: TjElevation.card(context),
        ),
        child: PressSurface(
          fill: SurfaceLevel.card.colorOf(scheme),
          shape: AppShape.all(12),
          onPressed: onTap,
          padding: const EdgeInsets.symmetric(horizontal: TjSpace.sm),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              GlyphIcon(
                AppGlyphs.add,
                size: 16,
                color: scheme.onSurfaceVariant,
              ),
              const SizedBox(width: 6),
              Text(
                label,
                style: TjText.footnote(
                  context,
                ).copyWith(color: scheme.onSurface),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TunNoticeBar extends StatelessWidget {
  const _TunNoticeBar({required this.onEnable});

  final VoidCallback onEnable;

  @override
  Widget build(BuildContext context) {
    final l10n = context.appLocalizations;
    final brightness = context.colorScheme.brightness;
    final foreground = BusinessPalette.warningForegroundFor(brightness);
    return DecoratedBox(
      decoration: ShapeDecoration(
        color: BusinessPalette.warningContainerFor(brightness),
        shape: AppShape.all(14),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        child: Row(
          children: [
            GlyphIcon(AppGlyphs.info, size: 17, color: foreground),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                l10n.customRoutingTunNotice,
                style: TjText.footnote(context).copyWith(color: foreground),
              ),
            ),
            const SizedBox(width: TjSpace.xs),
            PressSurface(
              fill: Colors.transparent,
              shape: AppShape.all(6),
              onPressed: onEnable,
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
              child: Text(
                l10n.customRoutingTunEnable,
                style: TjText.footnoteStrong(
                  context,
                ).copyWith(color: foreground),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SyncStatusRow extends StatelessWidget {
  const _SyncStatusRow({required this.state, required this.text});

  final _SyncState state;
  final String text;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;
    final color = switch (state) {
      _SyncState.synced => BusinessPalette.connectedForegroundFor(
        scheme.brightness,
      ),
      _SyncState.pending => BusinessPalette.warningForegroundFor(
        scheme.brightness,
      ),
      _SyncState.local => scheme.onSurfaceVariant,
    };
    final style = TjText.captionRegular(context).copyWith(color: color);
    return Row(
      children: [
        if (state == _SyncState.synced) ...[
          DrawnCheck(size: 13, color: color),
          const SizedBox(width: TjSpace.xxs),
        ] else if (state == _SyncState.pending) ...[
          GlyphIcon(AppGlyphs.warning, size: 13, color: color),
          const SizedBox(width: TjSpace.xxs),
        ],
        Flexible(
          child: Text(
            text,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: style,
          ),
        ),
      ],
    );
  }
}

class _ExitSheetFooter extends StatelessWidget {
  const _ExitSheetFooter({required this.preview, required this.onSave});

  final String preview;
  final VoidCallback onSave;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text(
        preview,
        textAlign: TextAlign.center,
        style: TjText.captionRegular(
          context,
        ).copyWith(color: context.colorScheme.onSurfaceVariant),
      ),
      const SizedBox(height: TjSpace.xs),
      TjButton.primary(
        label: context.appLocalizations.customRoutingSave,
        onPressed: onSave,
      ),
    ],
  );
}

Future<void> _syncAppRules(BuildContext context, WidgetRef ref) async {
  if (!isTianjiSubscriptionProfile(ref.read(currentProfileProvider))) return;
  final state = ref.read(siteRulesProvider).hasValue
      ? ref.read(siteRulesProvider).requireValue
      : null;
  if (state is! SiteRulesData || !state.value.appRulesSupported) return;
  final network = ref.read(networkSettingProvider);
  final local = appRulesFromNetwork(
    network,
    currentAppProxyPlatform,
    state.value,
  );
  await _saveSharedSiteRules(
    context,
    ref,
    state.value.rules,
    mergeCurrentPlatformAppRules(
      state.value.appRules,
      local,
      currentAppProxyPlatform,
    ),
  );
}

Future<void> _saveSharedSiteRules(
  BuildContext context,
  WidgetRef ref,
  List<SiteRoutingRule> rules, [
  List<AppRoutingRule>? appRules,
]) async {
  try {
    await ref.read(siteRulesProvider.notifier).save(rules, appRules: appRules);
  } catch (error) {
    if (!context.mounted) return;
    final isConflict = error is SiteRulesException && error.statusCode == 409;
    final message = isConflict
        ? context.appLocalizations.siteRulesConflict
        : error.toString();
    final retry = await dialogs.showMessage(
      context: context,
      title: isConflict
          ? context.appLocalizations.siteRulesConflict
          : context.appLocalizations.siteRulesSaveFailed,
      message: TextSpan(text: message),
      confirmText: isConflict
          ? null
          : context.appLocalizations.siteRulesRefresh,
    );
    if (retry == true && context.mounted) {
      await _saveSharedSiteRules(context, ref, rules, appRules);
    }
  }
}

class _RuleRow {
  const _RuleRow({
    required this.key,
    required this.label,
    required this.targets,
    required this.seed,
    this.unavailable = false,
    this.packageName,
  });

  final String key;
  final String label;
  final List<String> targets;
  final String seed;
  final bool unavailable;
  final String? packageName;
}

List<_RuleRow> _ruleRows(
  NetworkProps network,
  AppProxyPlatform platform,
  SiteRulesLoaded? data,
) {
  bool unavailable(String key) {
    if (data == null || !data.appRulesSupported) return false;
    final rule = data.appRules.where((item) {
      if (key.startsWith('preset:')) return item.presetId == key.substring(7);
      return item.kind == 'custom' &&
          item.platform == platform.name &&
          item.pattern != null &&
          key.endsWith(item.pattern!.toLowerCase());
    }).firstOrNull;
    return rule != null && !appRuleTargetAvailable(rule, data);
  }

  final rows = <_RuleRow>[];
  for (final preset in appProxyPresetsForPlatform(platform)) {
    if (!network.appProxyPresetIds.contains(preset.id)) continue;
    final matcher = preset.matchersFor(platform).first;
    final key = appProxyPresetRouteKey(preset.id);
    rows.add(
      _RuleRow(
        key: key,
        label: preset.name,
        seed: preset.id,
        packageName: platform == AppProxyPlatform.android
            ? matcher.pattern
            : null,
        targets: network.appProxyTargets[key] ?? const [],
        unavailable: unavailable(key),
      ),
    );
  }
  for (final entry in network.appProxyCustomEntries) {
    final key = appProxyCustomRouteKey(entry.matchType, entry.pattern);
    rows.add(
      _RuleRow(
        key: key,
        label: entry.label,
        seed: entry.pattern,
        packageName: platform == AppProxyPlatform.android
            ? entry.pattern
            : null,
        targets: network.appProxyTargets[key] ?? const [],
        unavailable: unavailable(key),
      ),
    );
  }
  return rows;
}

String _capsuleLabel(
  AppLocalizations l10n,
  List<String> targets,
  List<Group> groups,
  Map<String, int?> delays,
) {
  if (targets.isEmpty) return l10n.customRoutingFollowGlobal;
  if (targets.length > 1) return l10n.appProxyRouteMultiCount(targets.length);
  final single = targets.single;
  if (single.toUpperCase() == appProxyDirectTarget) {
    return l10n.customRoutingDirect;
  }
  final region = _regionLabelOf(single);
  final group = groups.where((item) => item.name == single).firstOrNull;
  if (region != null && group != null) {
    final delay = _fastestDelay(group.all, delays);
    return delay == null
        ? l10n.customRoutingRegionCapsuleNoDelay(region)
        : l10n.customRoutingRegionCapsule(region, delay);
  }
  return single;
}

String _draftSummary(
  AppLocalizations l10n,
  List<String> targets,
  List<Group> groups,
) {
  if (targets.isEmpty) return l10n.customRoutingFollowGlobal;
  if (targets.length > 1) return l10n.appProxyRouteMultiCount(targets.length);
  final single = targets.single;
  if (single.toUpperCase() == appProxyDirectTarget) {
    return l10n.customRoutingDirect;
  }
  final region = _regionLabelOf(single);
  if (region != null && groups.any((item) => item.name == single)) {
    return l10n.customRoutingRegionAutoFastest(region);
  }
  return businessLineRegionOf(single, null).name;
}

String? _regionLabelOf(String name) {
  if (!_startsWithFlagEmoji(name)) return null;
  final label = String.fromCharCodes(
    name.runes.skipWhile((rune) => rune >= 0x1f1e6 && rune <= 0x1f1ff),
  ).trim();
  return label.isEmpty ? null : label;
}

class SiteRulesSection extends StatelessWidget {
  const SiteRulesSection({
    super.key,
    required this.state,
    required this.onRefresh,
    required this.onSubscriptionRefresh,
    required this.onAdd,
    required this.onRuleTap,
    required this.onRuleEnabled,
    required this.onDelete,
  });

  final AsyncValue<SiteRulesState> state;
  final Future<void> Function() onRefresh;
  final Future<void> Function() onSubscriptionRefresh;
  final VoidCallback? onAdd;
  final ValueChanged<SiteRoutingRule>? onRuleTap;
  final void Function(SiteRoutingRule, bool)? onRuleEnabled;
  final ValueChanged<SiteRoutingRule>? onDelete;

  @override
  Widget build(BuildContext context) {
    final l10n = context.appLocalizations;
    final current = state.whenOrNull(data: (value) => value);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        RulesGroupLabel(label: l10n.customRoutingWebsiteTab),
        TjSection(
          first: true,
          gutter: 0,

          children: _children(context, l10n, current),
        ),
      ],
    );
  }

  List<Widget> _children(
    BuildContext context,
    AppLocalizations l10n,
    SiteRulesState? current,
  ) {
    if (state.isLoading || current is SiteRulesData && current.saving) {
      return [
        TjRowContent(
          title: Text(
            state.isLoading ? l10n.loading : l10n.siteRulesSaving,
            style: TjText.body(context),
          ),
        ),
      ];
    }
    if (state.error case final error?) {
      return [
        TjRow.nav(
          title: l10n.siteRulesRequestFailed,
          subtitle: error is SiteRulesException ? error.message : null,
          onTap: onRefresh,
        ),
      ];
    }
    if (current is SiteRulesUnavailable) {
      final message = switch (current.reason) {
        SiteRulesUnavailableReason.notBound => l10n.siteRulesNotBound,
        SiteRulesUnavailableReason.notEligible => l10n.siteRulesNotEligible,
        SiteRulesUnavailableReason.offline => l10n.siteRulesOffline,
      };
      return [
        TjRowContent(
          title: Text(message, style: TjText.body(context)),
          subtitle: Text(
            l10n.customRoutingSitesDescription,
            style: TjText.footnote(context),
          ),
        ),
        TjRow.nav(title: l10n.siteRulesRefresh, onTap: onRefresh),
      ];
    }
    final loaded = current as SiteRulesData;
    final data = loaded.value;
    return [
      if (loaded.subscriptionUpdateFailed)
        TjRow.nav(
          title: l10n.siteRulesSubscriptionUpdateFailed,
          onTap: onSubscriptionRefresh,
        ),
      for (final rule in data.rules) _siteRuleRow(context, l10n, data, rule),
      RulesAddRow(onTap: onAdd),
    ];
  }

  Widget _siteRuleRow(
    BuildContext context,
    AppLocalizations l10n,
    SiteRulesLoaded data,
    SiteRoutingRule rule,
  ) {
    final title = rule.match.type == 'preset'
        ? data.presets[rule.match.value] ?? rule.match.value
        : rule.match.value;
    final onDelete = this.onDelete;
    Widget row = TjRowContent(
      minHeight: 56,
      leading: const RulesGlobeIcon(),
      title: Text(
        title,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TjText.rowTitle(
          context,
        ).copyWith(color: context.colorScheme.onSurface),
      ),
      subtitle: Text(
        _siteTargetName(data, rule.target, l10n),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TjText.captionRegular(
          context,
        ).copyWith(color: context.colorScheme.onSurfaceVariant),
      ),
      trailing: RulesSwitch(
        value: rule.enabled,
        onChanged: onRuleEnabled == null
            ? null
            : (enabled) => onRuleEnabled!(rule, enabled),
      ),
      onTap: onRuleTap == null ? null : () => onRuleTap!(rule),
    );
    if (context.isMobileView && onDelete != null) {
      row = Dismissible(
        key: ValueKey(rule.id),
        direction: DismissDirection.endToStart,
        confirmDismiss: (_) async => true,
        onDismissed: (_) => onDelete(rule),
        background: Align(
          alignment: AlignmentDirectional.centerEnd,
          child: Padding(
            padding: const EdgeInsetsDirectional.only(end: TjSpace.lg),
            child: TjChip(label: l10n.siteRulesDelete, tone: TjChipTone.danger),
          ),
        ),
        child: row,
      );
    }
    return ContextMenuRegion(
      menuItems: [
        if (onDelete != null)
          PopupMenuItem(
            label: l10n.siteRulesDelete,
            glyph: AppGlyphs.delete,
            danger: true,
            onPressed: () => onDelete(rule),
          ),
      ],
      child: row,
    );
  }
}

String _siteTargetName(
  SiteRulesLoaded data,
  SiteRuleTarget target,
  AppLocalizations l10n,
) {
  switch (target.type) {
    case 'direct':
      return l10n.customRoutingDirect;
    case 'group':
      final group = data.groups
          .where((group) => group.key == target.value)
          .firstOrNull;
      if (group == null) return target.value;
      if (group.key == 'home') return l10n.residentialTitle;
      return _regionLabelOf(group.name) ?? group.name;
    case 'node':
      final node = data.nodes
          .where((node) => node.id == target.value)
          .firstOrNull;
      return node == null
          ? target.value
          : businessLineRegionOf(node.name, null).name;
    case 'nodes':
      return l10n.appProxyRouteMultiCount(target.values.length);
    default:
      return l10n.customRoutingFollowGlobal;
  }
}

String _siteDraftSummary(
  SiteRulesLoaded data,
  SiteRuleTarget target,
  AppLocalizations l10n,
) {
  switch (target.type) {
    case 'direct':
      return l10n.customRoutingDirect;
    case 'group':
      final group = data.groups
          .where((group) => group.key == target.value)
          .firstOrNull;
      if (group == null) return target.value;
      if (group.key == 'home') return l10n.residentialTitle;
      final region = _regionLabelOf(group.name);
      if (region != null) return l10n.customRoutingRegionAutoFastest(region);
      return group.name;
    case 'node':
      final node = data.nodes
          .where((node) => node.id == target.value)
          .firstOrNull;
      return node == null
          ? target.value
          : businessLineRegionOf(node.name, null).name;
    case 'nodes':
      return l10n.appProxyRouteMultiCount(target.values.length);
    default:
      return l10n.customRoutingFollowGlobal;
  }
}

class _AddRuleSheet extends ConsumerStatefulWidget {
  const _AddRuleSheet({
    required this.outcome,
    required this.footer,
    required this.siteData,
  });

  final ValueNotifier<_AddOutcome?> outcome;
  final ValueNotifier<_AddFooter?> footer;
  final SiteRulesLoaded? siteData;

  @override
  ConsumerState<_AddRuleSheet> createState() => _AddRuleSheetState();
}

class _AddRuleSheetState extends ConsumerState<_AddRuleSheet> {
  _ObjectKind _kind = _ObjectKind.app;
  final _domainController = TextEditingController();
  final _manualController = TextEditingController();

  bool _loading = true;
  bool _permission = true;
  String _query = '';
  List<AppProxyCandidate> _candidates = const [];
  AppProxyCandidate? _selectedApp;
  SiteRuleMatch? _presetMatch;
  SiteRuleMatch? _siteMatch;
  String? _domainError;
  final Set<String> _selectedServices = {};

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  @override
  void dispose() {
    _domainController.dispose();
    _manualController.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final platform = currentAppProxyPlatform;
    if (platform == null) {
      if (mounted) setState(() => _loading = false);
      return;
    }
    var candidates = <AppProxyCandidate>[];
    var permission = true;
    if (platform == AppProxyPlatform.android) {
      final action = ref.read(systemActionProvider.notifier);
      if (ref.read(packagesProvider).isEmpty) await action.getPackages();
      permission = await action.isInstalledAppsPermissionGranted();
      candidates = [
        for (final pkg
            in ref
                .read(packagesProvider)
                .whereVisible(
                  isFilterSystemApp: true,
                  isFilterNonInternetApp: true,
                ))
          AppProxyCandidate(
            label: pkg.label,
            subtitle: pkg.packageName,
            pattern: pkg.packageName,
            matchType: AppProxyMatchType.processName,
            source: AppProxyCandidateSource.installed,
            packageName: pkg.packageName,
          ),
      ];
    } else {
      candidates = await discoverDesktopAppProxyCandidates(platform);
    }
    if (!mounted) return;
    setState(() {
      _candidates = deduplicateAppProxyCandidates(candidates);
      _permission = permission;
      _loading = false;
    });
    _syncFooter();
  }

  Future<void> _requestPermission() async {
    await ref
        .read(systemActionProvider.notifier)
        .requestInstalledAppsPermission();
    await _load();
  }

  void _syncFooter() {
    if (!mounted) return;
    final missing = _kind == _ObjectKind.app && !_permission && !_loading;
    widget.footer.value = missing
        ? _AddFooter(
            label: context.appLocalizations.authorize,
            onPressed: _requestPermission,
            caption: context.appLocalizations.customRoutingPermissionLater,
          )
        : null;
  }

  void _emit() {
    widget.outcome.value = switch (_kind) {
      _ObjectKind.service when _selectedServices.isNotEmpty => _AddOutcome.apps(
        [for (final id in _selectedServices) ?_serviceCandidate(id)],
      ),
      _ObjectKind.service => null,
      _ObjectKind.app =>
        _selectedApp == null ? null : _AddOutcome.apps([_selectedApp!]),
      _ObjectKind.website =>
        _siteMatch == null ? null : _AddOutcome.site(_siteMatch!),
    };
  }

  AppProxyCandidate? _serviceCandidate(String id) {
    final platform = currentAppProxyPlatform;
    if (platform == null) return null;
    final preset = appProxyPresets.where((item) => item.id == id).firstOrNull;
    if (preset == null) return null;
    final matcher = preset.matchersFor(platform).firstOrNull;
    if (matcher == null) return null;
    return AppProxyCandidate(
      label: preset.name,
      subtitle: preset.id,
      pattern: matcher.pattern,
      matchType: matcher.type,
      source: AppProxyCandidateSource.installed,
    );
  }

  Set<String> get _addedPresetIds {
    final presetIds = ref.read(networkSettingProvider).appProxyPresetIds;
    return presetIds.toSet();
  }

  void _onKindChanged(_ObjectKind kind) {
    setState(() => _kind = kind);
    _emit();
    _syncFooter();
  }

  void _selectApp(AppProxyCandidate candidate) {
    setState(() {
      _selectedApp = _selectedApp?.specKey == candidate.specKey
          ? null
          : candidate;
    });
    _emit();
  }

  void _selectPreset(SiteRuleMatch match) {
    setState(() {
      if (_presetMatch?.type == match.type &&
          _presetMatch?.value == match.value) {
        _presetMatch = null;
        _siteMatch = null;
      } else {
        _presetMatch = match;
        _siteMatch = match;
        _domainController.clear();
        _domainError = null;
      }
    });
    _emit();
  }

  void _onDomainChanged(String value) {
    final data = widget.siteData;
    if (data == null) return;
    final trimmed = value.trim();
    final domain = normalizeSiteRuleDomain(value);
    final protected =
        domain != null && isProtectedSiteRuleDomain(domain, data.protected);
    setState(() {
      _domainError = trimmed.isEmpty
          ? null
          : protected
          ? context.appLocalizations.siteRulesProtected
          : domain == null
          ? context.appLocalizations.siteRulesInvalidDomain
          : null;
      if (trimmed.isEmpty) {
        _siteMatch = _presetMatch;
      } else if (domain != null && !protected) {
        _presetMatch = null;
        _siteMatch = SiteRuleMatch(type: 'suffix', value: domain);
      } else {
        _siteMatch = null;
      }
    });
    _emit();
  }

  void _toggleService(String id) {
    setState(() {
      if (!_selectedServices.remove(id)) _selectedServices.add(id);
    });
    _emit();
  }

  Future<void> _addManualProgram() async {
    final platform = currentAppProxyPlatform;
    if (platform == null || platform == AppProxyPlatform.android) return;
    final path = await pickAppProxyPath(platform);
    if (!mounted || path == null) return;
    final candidate = candidateFromPickedPath(path, platform);
    if (candidate == null) return;
    _manualController.text = candidate.pattern;
    setState(() => _selectedApp = candidate);
    _emit();
  }

  void _onManualChanged(String value) {
    final platform = currentAppProxyPlatform;
    if (platform == null || platform == AppProxyPlatform.android) return;
    final pattern = sanitizeAppProxyPattern(value);
    if (pattern == null) {
      setState(() => _selectedApp = null);
      _emit();
      return;
    }
    final matchType = pattern.contains('/') || pattern.contains(r'\\')
        ? AppProxyMatchType.processPathWildcard
        : pattern.contains('*') || pattern.contains('?')
        ? AppProxyMatchType.processNameWildcard
        : AppProxyMatchType.processName;
    setState(
      () => _selectedApp = AppProxyCandidate(
        label: pattern.replaceAll('*', ''),
        subtitle: pattern,
        pattern: pattern,
        matchType: matchType,
        source: AppProxyCandidateSource.installed,
      ),
    );
    _emit();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.appLocalizations;
    final gap = context.isMobileView ? 14.0 : 12.0;
    return LayoutBuilder(
      builder: (context, constraints) {
        final fill = constraints.hasBoundedHeight;
        final missingPermission =
            _kind == _ObjectKind.app && !_permission && !_loading;
        final body = switch (_kind) {
          _ObjectKind.app => _buildAppTab(context, l10n),
          _ObjectKind.website => _buildWebsiteTab(context, l10n),
          _ObjectKind.service => _buildServiceTab(context, l10n),
        };
        return Column(
          mainAxisSize: fill ? MainAxisSize.max : MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            RulesTabs<_ObjectKind>(
              selected: _kind,
              options: [
                (_ObjectKind.app, l10n.customRoutingAppTab),
                (_ObjectKind.website, l10n.customRoutingWebsiteTab),
                (_ObjectKind.service, l10n.customRoutingServiceTab),
              ],
              onSelected: _onKindChanged,
            ),
            SizedBox(height: gap),
            if (missingPermission)
              if (fill)
                Expanded(
                  child: _PermissionPrompt(
                    title: l10n.customRoutingPermissionTitle,
                    description: l10n.customRoutingPermissionDesc,
                  ),
                )
              else
                SizedBox(
                  height: context.isMobileView ? 340 : null,
                  child: _PermissionPrompt(
                    title: l10n.customRoutingPermissionTitle,
                    description: l10n.customRoutingPermissionDesc,
                  ),
                )
            else if (fill)
              Expanded(child: SingleChildScrollView(child: body))
            else
              body,
          ],
        );
      },
    );
  }

  Widget _buildAppTab(BuildContext context, AppLocalizations l10n) {
    if (currentAppProxyPlatform != AppProxyPlatform.android) {
      return _buildDesktopAppTab(context, l10n);
    }
    if (_loading) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: TjSpace.xxl),
        child: Center(child: ActivityIndicator()),
      );
    }
    if (!_permission) return const SizedBox.shrink();
    final scheme = context.colorScheme;
    final total = _candidates.length;
    final selected = _selectedApp == null ? 0 : 1;
    final network = ref.watch(networkSettingProvider);
    final visible = _candidates
        .where(
          (item) => item.label.toLowerCase().contains(_query.toLowerCase()),
        )
        .toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _RulesInputField(
          key: const ValueKey('rules-app-search'),
          hintText: l10n.customRoutingSearchAppsHint,
          prefix: const GlyphIcon(AppGlyphs.search, size: 17),
          onChanged: (value) => setState(() => _query = value),
        ),
        const SizedBox(height: 14),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Text(
            l10n.customRoutingInstalledCount(total, selected),
            style: TjText.captionRegular(
              context,
            ).copyWith(color: scheme.onSurfaceVariant),
          ),
        ),
        if (visible.isNotEmpty) ...[
          const SizedBox(height: 14),
          _RulesPickCard(
            children: [
              for (final item in visible)
                _InstalledAppRow(
                  candidate: item,
                  selected: _selectedApp?.specKey == item.specKey,
                  added:
                      _existingKey(
                        item,
                        network,
                        currentAppProxyPlatform ?? AppProxyPlatform.android,
                      ) !=
                      null,
                  onTap: () => _selectApp(item),
                ),
            ],
          ),
        ],
      ],
    );
  }

  Widget _buildDesktopAppTab(BuildContext context, AppLocalizations l10n) {
    final platform = currentAppProxyPlatform;
    final fileLabel = platform == AppProxyPlatform.macos
        ? l10n.appProxyAddFromFileApp
        : l10n.appProxyAddFromFileExe;
    final network = ref.watch(networkSettingProvider);
    final visible = _candidates
        .where(
          (item) => item.label.toLowerCase().contains(_query.toLowerCase()),
        )
        .toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (visible.isNotEmpty) ...[
          _RulesPickCard(
            children: [
              for (final item in visible)
                _InstalledAppRow(
                  candidate: item,
                  selected: _selectedApp?.specKey == item.specKey,
                  added:
                      _existingKey(
                        item,
                        network,
                        platform ?? AppProxyPlatform.windows,
                      ) !=
                      null,
                  onTap: () => _selectApp(item),
                ),
            ],
          ),
          const SizedBox(height: 12),
        ],
        TjButton.secondary(label: fileLabel, onPressed: _addManualProgram),
        const SizedBox(height: 12),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Text(
            l10n.appProxyManualInlineLabel,
            style: TjText.captionRegular(
              context,
            ).copyWith(color: context.colorScheme.onSurfaceVariant),
          ),
        ),
        const SizedBox(height: 12),
        _RulesInputField(
          key: const ValueKey('rules-manual-field'),
          controller: _manualController,
          hintText: l10n.appProxyManualInlineHint,
          onChanged: _onManualChanged,
          showFocusBorder: false,
        ),
      ],
    );
  }

  Widget _buildWebsiteTab(BuildContext context, AppLocalizations l10n) {
    final data = widget.siteData;
    if (data == null) {
      return Text(l10n.siteRulesNotBound, style: TjText.footnote(context));
    }
    final scheme = context.colorScheme;
    final hasError = _domainError != null;
    final borderColor = hasError ? scheme.error : scheme.primary;
    final errorBorder = AppInputBorder(
      borderRadius: AppRadius.all(14),
      borderSide: BorderSide(color: borderColor, width: 1.5),
    );
    final plainBorder = AppInputBorder(
      borderRadius: AppRadius.all(14),
      borderSide: BorderSide.none,
    );
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 300),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _RulesInfoNotice(text: l10n.customRoutingSitesNotice),
          if (data.presets.isNotEmpty) ...[
            const SizedBox(height: 14),
            _RulesPickCard(
              children: [
                for (final entry in data.presets.entries)
                  _AddPickRow(
                    title: entry.value,
                    selected:
                        _siteMatch?.type == 'preset' &&
                        _siteMatch?.value == entry.key,
                    onTap: () => _selectPreset(
                      SiteRuleMatch(type: 'preset', value: entry.key),
                    ),
                  ),
              ],
            ),
          ],
          const SizedBox(height: 14),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Text(
              l10n.siteRulesDomainLabel,
              style: TjText.captionRegular(
                context,
              ).copyWith(color: scheme.onSurfaceVariant),
            ),
          ),
          const SizedBox(height: 6),
          SizedBox(
            height: 44,
            child: TextField(
              key: const ValueKey('rules-domain-field'),
              controller: _domainController,
              autocorrect: false,
              style: TjText.rowTitle(context),
              decoration: InputDecoration(
                filled: true,
                fillColor: SurfaceLevel.block.colorOf(scheme),
                constraints: const BoxConstraints.tightFor(height: 44),
                isDense: true,
                contentPadding: const EdgeInsets.symmetric(horizontal: 14),
                border: plainBorder,
                enabledBorder: hasError ? errorBorder : plainBorder,
                disabledBorder: plainBorder,
                focusedBorder: errorBorder,
                errorBorder: errorBorder,
                focusedErrorBorder: errorBorder,
              ),
              onChanged: _onDomainChanged,
            ),
          ),
          const SizedBox(height: 6),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Text(
              _domainError ?? l10n.customRoutingDomainHelper,
              style: TjText.captionRegular(context).copyWith(
                color: hasError ? scheme.error : scheme.onSurfaceVariant,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildServiceTab(BuildContext context, AppLocalizations l10n) {
    final platform = currentAppProxyPlatform;
    final presets = appProxyPresetsForPlatform(platform);
    final added = _addedPresetIds;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            mainAxisSpacing: 8,
            crossAxisSpacing: 8,
            mainAxisExtent: 52,
          ),
          itemCount: presets.length,
          itemBuilder: (context, index) {
            final preset = presets[index];
            final isAdded = added.contains(preset.id);
            return _ServiceTile(
              preset: preset,
              added: isAdded,
              selected: _selectedServices.contains(preset.id),
              onTap: isAdded ? null : () => _toggleService(preset.id),
            );
          },
        ),
        const SizedBox(height: TjSpace.sm),
        Text(
          l10n.customRoutingServicesHint,
          style: TjText.captionRegular(
            context,
          ).copyWith(color: context.colorScheme.onSurfaceVariant),
        ),
      ],
    );
  }
}

class _RulesInputField extends StatefulWidget {
  const _RulesInputField({
    super.key,
    this.controller,
    required this.hintText,
    this.prefix,
    this.onChanged,
    this.showFocusBorder = true,
  });

  final TextEditingController? controller;
  final String hintText;
  final Widget? prefix;
  final ValueChanged<String>? onChanged;
  final bool showFocusBorder;

  @override
  State<_RulesInputField> createState() => _RulesInputFieldState();
}

class _RulesInputFieldState extends State<_RulesInputField> {
  static final _plainBorder = AppInputBorder(
    borderRadius: AppRadius.all(14),
    borderSide: BorderSide.none,
  );

  final _focusNode = FocusNode();
  bool _focused = false;

  @override
  void initState() {
    super.initState();
    _focusNode.addListener(_onFocusChanged);
  }

  @override
  void dispose() {
    _focusNode.removeListener(_onFocusChanged);
    _focusNode.dispose();
    super.dispose();
  }

  void _onFocusChanged() {
    if (_focused == _focusNode.hasFocus) return;
    setState(() => _focused = _focusNode.hasFocus);
  }

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;
    final focusBorder = AppInputBorder(
      borderRadius: AppRadius.all(14),
      borderSide: BorderSide(color: scheme.primary, width: 1.5),
    );
    final prefix = widget.prefix;
    return SizedBox(
      height: 44,
      child: TextField(
        controller: widget.controller,
        focusNode: _focusNode,
        autocorrect: false,
        style: TjText.rowTitle(context),
        onChanged: widget.onChanged,
        decoration: InputDecoration(
          hintText: widget.hintText,
          hintStyle: TjText.rowTitle(
            context,
          ).copyWith(color: scheme.onSurfaceVariant),
          filled: true,
          fillColor: SurfaceLevel.block.colorOf(scheme),
          constraints: const BoxConstraints.tightFor(height: 44),
          isDense: true,
          contentPadding: const EdgeInsets.symmetric(horizontal: 14),
          border: _plainBorder,
          enabledBorder: _plainBorder,
          disabledBorder: _plainBorder,
          focusedBorder: widget.showFocusBorder && _focused
              ? focusBorder
              : _plainBorder,
          errorBorder: _plainBorder,
          focusedErrorBorder: _plainBorder,
          prefixIcon: prefix == null
              ? null
              : Padding(
                  padding: const EdgeInsetsDirectional.only(start: 14),
                  child: IconTheme.merge(
                    data: IconThemeData(color: scheme.onSurfaceVariant),
                    child: prefix,
                  ),
                ),
          prefixIconConstraints: prefix == null
              ? null
              : const BoxConstraints.tightFor(width: 35, height: 44),
        ),
      ),
    );
  }
}

class _RulesPickCard extends StatelessWidget {
  const _RulesPickCard({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;
    final level = context.raisedSurfaceLevel;
    final devicePixelRatio = MediaQuery.devicePixelRatioOf(context);
    return DecoratedBox(
      decoration: ShapeDecoration(
        color: level.colorOf(scheme),
        shape: TjRadius.cardShape,
        shadows: TjElevation.card(context),
      ),
      child: SurfaceScope(
        level: level,
        child: Column(
          children: [
            for (var index = 0; index < children.length; index++) ...[
              children[index],
              if (index < children.length - 1)
                SizedBox(
                  height: 0.5 / devicePixelRatio,
                  child: ColoredBox(color: Divider.colorOf(context)),
                ),
            ],
          ],
        ),
      ),
    );
  }
}

class _InstalledAppRow extends StatelessWidget {
  const _InstalledAppRow({
    required this.candidate,
    required this.selected,
    required this.added,
    required this.onTap,
  });

  final AppProxyCandidate candidate;
  final bool selected;
  final bool added;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;
    final content = Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
      child: Row(
        children: [
          CustomRoutingAppIcon(
            label: candidate.label,
            seed:
                matchPresetIdForCandidate(
                  candidate,
                  currentAppProxyPlatform ?? AppProxyPlatform.android,
                ) ??
                candidate.pattern,
            packageName: candidate.packageName,
            size: 32,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  candidate.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TjText.rowTitle(context),
                ),
                if (candidate.subtitle.isNotEmpty)
                  Text(
                    candidate.subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TjText.micro(
                      context,
                    ).toJetBrainsMono.copyWith(color: scheme.onSurfaceVariant),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          if (added)
            Text(
              context.appLocalizations.appProxyAddedBadge,
              style: TjText.captionRegular(
                context,
              ).copyWith(color: scheme.onSurfaceVariant),
            )
          else
            RulesSelectionMark(selected: selected, size: 22),
        ],
      ),
    );
    return PressSurface(
      fill: Colors.transparent,
      shape: AppShape.all(14),
      onPressed: onTap,
      child: added ? Opacity(opacity: 0.55, child: content) : content,
    );
  }
}

class _PermissionPrompt extends StatelessWidget {
  const _PermissionPrompt({required this.title, required this.description});

  final String title;
  final String description;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SizedBox.square(
            dimension: 64,
            child: DecoratedBox(
              decoration: ShapeDecoration(
                color: scheme.primary.withValues(
                  alpha: scheme.brightness == Brightness.dark ? 0.16 : 0.08,
                ),
                shape: AppShape.all(20),
              ),
              child: Center(
                child: GlyphIcon(
                  AppGlyphs.dashboard,
                  size: 30,
                  color: accentInkOf(scheme),
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            title,
            textAlign: TextAlign.center,
            style: TjText.sheetTitle(context),
          ),
          const SizedBox(height: 12),
          Text(
            description,
            textAlign: TextAlign.center,
            style: TjText.bodySmall(
              context,
            ).copyWith(color: scheme.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}

class _RulesInfoNotice extends StatelessWidget {
  const _RulesInfoNotice({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;
    final accent = accentInkOf(scheme);
    return DecoratedBox(
      decoration: ShapeDecoration(
        color: scheme.primary.withValues(
          alpha: scheme.brightness == Brightness.dark ? 0.16 : 0.08,
        ),
        shape: AppShape.all(14),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        child: Row(
          children: [
            GlyphIcon(AppGlyphs.info, size: 17, color: accent),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                text,
                style: TjText.footnote(context).copyWith(color: accent),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AddPickRow extends StatelessWidget {
  const _AddPickRow({
    required this.title,
    required this.selected,
    required this.onTap,
  });

  final String title;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return TjRowContent(
      title: Text(
        title,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TjText.rowTitle(context),
      ),
      trailing: RulesSelectionMark(selected: selected, size: 22),
      onTap: onTap,
    );
  }
}

class _ServiceTile extends StatelessWidget {
  const _ServiceTile({
    required this.preset,
    required this.added,
    required this.selected,
    required this.onTap,
  });

  final AppProxyPreset preset;
  final bool added;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;
    return PressSurface(
      fill: SurfaceLevel.inset.colorOf(scheme),
      shape: AppShape.all(16),
      onPressed: onTap,
      padding: const EdgeInsets.all(TjSpace.sm),
      child: Row(
        children: [
          CustomRoutingAppIcon(label: preset.name, seed: preset.id, size: 28),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              preset.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TjText.bodySmall(context),
            ),
          ),
          if (added)
            Text(
              context.appLocalizations.appProxyAddedBadge,
              style: TjText.micro(
                context,
              ).copyWith(color: scheme.onSurfaceVariant),
            )
          else
            RulesSelectionMark(selected: selected, size: 20),
        ],
      ),
    );
  }
}

class CustomRoutingExitPicker extends ConsumerStatefulWidget {
  const CustomRoutingExitPicker({
    required this.draft,
    required this.objectName,
    super.key,
  }) : siteData = null,
       siteDraft = null;

  const CustomRoutingExitPicker.site({
    required SiteRulesLoaded data,
    required this.siteDraft,
    required this.objectName,
    super.key,
  }) : siteData = data,
       draft = null;

  final ValueNotifier<List<String>>? draft;
  final SiteRulesLoaded? siteData;
  final ValueNotifier<SiteRuleTarget>? siteDraft;
  final String objectName;

  @override
  ConsumerState<CustomRoutingExitPicker> createState() => _ExitPickerState();
}

class _ExitPickerState extends ConsumerState<CustomRoutingExitPicker> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    if (widget.siteData case final data?) {
      return _SiteExitOptions(data: data, draft: widget.siteDraft!);
    }
    final groups = ref.watch(visibleGroupsStateProvider).value;
    final groupOrder = ref.watch(
      appSettingProvider.select((state) => state.businessLineGroupOrder),
    );
    final lineGroups = businessLineGroups(groups, groupOrder);
    final l10n = context.appLocalizations;
    final query = _query.trim().toLowerCase();
    return ValueListenableBuilder<List<String>>(
      valueListenable: widget.draft!,
      builder: (context, selected, _) {
        final isDirect =
            selected.length == 1 &&
            selected.single.toUpperCase() == appProxyDirectTarget;
        final selectedSet = selected.toSet();
        void choose(List<String> targets) => widget.draft!.value = targets;

        final entries = <_ExitPickerEntry>[];
        for (final group in lineGroups) {
          final label = businessLineGroupLabel(group.name);
          final groupMatches =
              query.isNotEmpty &&
              (label.toLowerCase().contains(query) ||
                  group.name.toLowerCase().contains(query));
          final nodes = query.isEmpty || groupMatches
              ? group.all
              : group.all
                    .where((proxy) => _pickerNodeMatches(proxy, query))
                    .toList();
          if (query.isNotEmpty && nodes.isEmpty) continue;
          entries.add(_ExitPickerEntry.group(group, nodes.length));
          for (final proxy in nodes) {
            entries.add(_ExitPickerEntry.node(group, proxy));
          }
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TjSection(
              first: true,
              gutter: 0,
              children: [
                RulesPickRow(
                  title: l10n.customRoutingFollowGlobal,
                  selected: selected.isEmpty,
                  onTap: () => choose(const []),
                ),
                RulesPickRow(
                  title: l10n.customRoutingDirect,
                  selected: isDirect,
                  onTap: () => choose(const [appProxyDirectTarget]),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.only(
                top: TjSpace.sm,
                bottom: TjSpace.xs,
              ),
              child: BusinessLineSearchField(
                desktop: !context.isMobileView,
                onChanged: (value) => setState(() => _query = value),
              ),
            ),
            Expanded(
              child: entries.isEmpty
                  ? TjEmpty(
                      message: query.isEmpty
                          ? l10n.nullTip(l10n.proxies)
                          : l10n.noSearchResults,
                      description: query.isEmpty
                          ? null
                          : l10n.businessSearchNoMatchHint,
                      glyph: query.isEmpty
                          ? AppGlyphs.proxies
                          : AppGlyphs.search,
                    )
                  : PrismListView(
                      padding: const EdgeInsets.only(bottom: TjSpace.md),
                      itemCount: entries.length,
                      itemBuilder: (context, index) {
                        final entry = entries[index];
                        final proxy = entry.proxy;
                        if (proxy == null) {
                          final group = entry.group;
                          return Padding(
                            padding: EdgeInsets.only(
                              top: index == 0 ? 0 : TjSpace.xxs,
                            ),
                            child: _PickerGroupHeader(
                              title: l10n.customRoutingRegionAutoFastest(
                                businessLineGroupLabel(group.name),
                              ),
                              count: l10n.customRoutingLineCount(
                                entry.nodeCount,
                              ),
                              selected:
                                  selected.length == 1 &&
                                  selected.single == group.name,
                              onTap: () => choose([group.name]),
                            ),
                          );
                        }
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: _ExitNodeRow(
                            group: entry.group,
                            proxy: proxy,
                            selected: selectedSet.contains(proxy.name),
                            onTap: () => choose([proxy.name]),
                          ),
                        );
                      },
                    ),
            ),
          ],
        );
      },
    );
  }
}

bool _pickerNodeMatches(Proxy proxy, String query) {
  final label = businessLineRegionOf(proxy.name, null).name;
  return proxy.name.toLowerCase().contains(query) ||
      label.toLowerCase().contains(query);
}

class _PickerGroupHeader extends StatelessWidget {
  const _PickerGroupHeader({
    required this.title,
    this.count,
    required this.selected,
    required this.onTap,
  });

  final String title;
  final String? count;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final count = this.count;
    return TjRowContent(
      minHeight: 40,
      highlighted: selected,
      onTap: onTap,
      title: Text.rich(
        TextSpan(
          text: title,
          children: [
            if (count != null)
              TextSpan(text: '  $count', style: TjText.footnote(context)),
          ],
        ),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TjText.bodyStrong(context),
      ),
      trailing: RulesSelectionMark(selected: selected, size: 22),
    );
  }
}

class _ExitPickerEntry {
  const _ExitPickerEntry.group(this.group, this.nodeCount) : proxy = null;

  const _ExitPickerEntry.node(this.group, this.proxy) : nodeCount = 0;

  final Group group;
  final Proxy? proxy;
  final int nodeCount;
}

class _ExitNodeRow extends ConsumerWidget {
  const _ExitNodeRow({
    required this.group,
    required this.proxy,
    required this.selected,
    required this.onTap,
  });

  final Group group;
  final Proxy proxy;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.appLocalizations;
    final node = ref.watch(tianjiNodeProvider(proxy.name));
    final delay = ref.watch(
      delayProvider(proxyName: proxy.name, testUrl: group.testUrl),
    );
    final phase = ref.watch(
      delayTestPhaseProvider(proxyName: proxy.name, testUrl: group.testUrl),
    );
    final region = businessLineRegionOf(proxy.name, node?.countryCode);
    final multiplier =
        node?.multiplier ?? businessMultiplierFromName(proxy.name);
    final kind = node?.expectedExit?.kind;
    final tags = [
      if (multiplier != null)
        l10n.businessMultiplier(businessLineRateLabel(multiplier)),
      if (kind == 'residential') l10n.businessResidential,
      if (kind == 'datacenter') l10n.businessDatacenter,
    ];
    return TjLineRow(
      key: ValueKey('exit-picker:${group.name}:${proxy.name}'),
      regionCode: region.code ?? '--',
      name: region.name,
      tags: tags,
      delayMs: delay,
      timeout: delay != null && delay < 0,
      testing: phase != null,
      selected: selected,
      onTap: onTap,
    );
  }
}

class _SiteExitOptions extends StatefulWidget {
  const _SiteExitOptions({required this.data, required this.draft});

  final SiteRulesLoaded data;
  final ValueNotifier<SiteRuleTarget> draft;

  @override
  State<_SiteExitOptions> createState() => _SiteExitOptionsState();
}

class _SiteExitOptionsState extends State<_SiteExitOptions> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final data = widget.data;
    final draft = widget.draft;
    final l10n = context.appLocalizations;
    final query = _query.trim().toLowerCase();
    return ValueListenableBuilder<SiteRuleTarget>(
      valueListenable: draft,
      builder: (context, selected, _) {
        final selectedNodes = selected.type == 'nodes'
            ? Set<String>.from(selected.values)
            : <String>{};
        final entries = <_SiteExitPickerEntry>[];
        for (final group in data.groups) {
          final label = businessLineGroupLabel(group.name);
          final groupMatches =
              query.isNotEmpty &&
              (label.toLowerCase().contains(query) ||
                  group.name.toLowerCase().contains(query));
          if (query.isNotEmpty && !groupMatches) continue;
          entries.add(_SiteExitPickerEntry.group(group));
        }
        for (final node in data.nodes) {
          if (query.isNotEmpty && !_siteNodeMatches(node, query)) continue;
          entries.add(_SiteExitPickerEntry.node(node));
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TjSection(
              first: true,
              gutter: 0,
              children: [
                RulesPickRow(
                  title: l10n.customRoutingFollowGlobal,
                  selected: selected.type == 'global',
                  onTap: () =>
                      draft.value = const SiteRuleTarget(type: 'global'),
                ),
                RulesPickRow(
                  title: l10n.customRoutingDirect,
                  selected: selected.type == 'direct',
                  onTap: () =>
                      draft.value = const SiteRuleTarget(type: 'direct'),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.only(
                top: TjSpace.sm,
                bottom: TjSpace.xs,
              ),
              child: BusinessLineSearchField(
                desktop: !context.isMobileView,
                onChanged: (value) => setState(() => _query = value),
              ),
            ),
            Expanded(
              child: entries.isEmpty
                  ? TjEmpty(
                      message: query.isEmpty
                          ? l10n.nullTip(l10n.proxies)
                          : l10n.noSearchResults,
                      description: query.isEmpty
                          ? null
                          : l10n.businessSearchNoMatchHint,
                      glyph: query.isEmpty
                          ? AppGlyphs.proxies
                          : AppGlyphs.search,
                    )
                  : PrismListView(
                      padding: const EdgeInsets.only(bottom: TjSpace.md),
                      itemCount: entries.length,
                      itemBuilder: (context, index) {
                        final entry = entries[index];
                        final node = entry.node;
                        if (node == null) {
                          final group = entry.group!;
                          return Padding(
                            padding: EdgeInsets.only(
                              top: index == 0 ? 0 : TjSpace.xxs,
                            ),
                            child: _PickerGroupHeader(
                              title: group.key == 'home'
                                  ? l10n.residentialTitle
                                  : l10n.customRoutingRegionAutoFastest(
                                      businessLineGroupLabel(group.name),
                                    ),
                              selected:
                                  selected.type == 'group' &&
                                  selected.value == group.key,
                              onTap: () => draft.value = SiteRuleTarget(
                                type: 'group',
                                value: group.key,
                              ),
                            ),
                          );
                        }
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: _SiteExitNodeRow(
                            node: node,
                            selected:
                                selected.type == 'node' &&
                                    selected.value == node.id ||
                                selectedNodes.contains(node.id),
                            onTap: () => draft.value = SiteRuleTarget(
                              type: 'node',
                              value: node.id,
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        );
      },
    );
  }
}

bool _siteNodeMatches(SiteRoutingNode node, String query) {
  final label = businessLineRegionOf(node.name, null).name;
  return node.name.toLowerCase().contains(query) ||
      label.toLowerCase().contains(query);
}

class _SiteExitPickerEntry {
  const _SiteExitPickerEntry.group(this.group) : node = null;

  const _SiteExitPickerEntry.node(this.node) : group = null;

  final SiteRoutingGroup? group;
  final SiteRoutingNode? node;
}

class _SiteExitNodeRow extends ConsumerWidget {
  const _SiteExitNodeRow({
    required this.node,
    required this.selected,
    required this.onTap,
  });

  final SiteRoutingNode node;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.appLocalizations;
    final tianjiNode = ref.watch(tianjiNodeProvider(node.name));
    final testUrl = ref.watch(realTestUrlProvider());
    final delay = ref.watch(
      delayProvider(proxyName: node.name, testUrl: testUrl),
    );
    final phase = ref.watch(
      delayTestPhaseProvider(proxyName: node.name, testUrl: testUrl),
    );
    final region = businessLineRegionOf(node.name, tianjiNode?.countryCode);
    final multiplier =
        tianjiNode?.multiplier ?? businessMultiplierFromName(node.name);
    final kind = tianjiNode?.expectedExit?.kind;
    final tags = [
      if (multiplier != null)
        l10n.businessMultiplier(businessLineRateLabel(multiplier)),
      if (kind == 'residential') l10n.businessResidential,
      if (kind == 'datacenter') l10n.businessDatacenter,
    ];
    return TjLineRow(
      key: ValueKey('site-exit-picker:${node.id}'),
      regionCode: region.code ?? '--',
      name: region.name,
      tags: tags,
      delayMs: delay,
      timeout: delay != null && delay < 0,
      testing: phase != null,
      selected: selected,
      onTap: onTap,
    );
  }
}

int? _fastestDelay(List<Proxy> proxies, Map<String, int?> delays) => proxies
    .map((proxy) => delays[proxy.name] ?? 0)
    .where((delay) => delay > 0)
    .fold<int?>(
      null,
      (best, delay) => best == null || delay < best ? delay : best,
    );

bool _startsWithFlagEmoji(String name) {
  final runes = name.runes.take(2).toList();
  return runes.length == 2 &&
      runes.every((rune) => rune >= 0x1f1e6 && rune <= 0x1f1ff);
}

String? _existingKey(
  AppProxyCandidate candidate,
  NetworkProps network,
  AppProxyPlatform platform,
) {
  final preset = matchPresetIdForCandidate(candidate, platform);
  if (preset != null && network.appProxyPresetIds.contains(preset)) {
    return appProxyPresetRouteKey(preset);
  }
  for (final entry in network.appProxyCustomEntries) {
    if (entry.matchType == candidate.matchType &&
        entry.pattern.toLowerCase() == candidate.pattern.toLowerCase()) {
      return appProxyCustomRouteKey(entry.matchType, entry.pattern);
    }
  }
  return null;
}

String _candidateKey(AppProxyCandidate candidate, AppProxyPlatform platform) {
  final preset = matchPresetIdForCandidate(candidate, platform);
  if (preset != null) return appProxyPresetRouteKey(preset);
  final pattern =
      sanitizeAppProxyPattern(candidate.pattern) ?? candidate.pattern;
  return appProxyCustomRouteKey(candidate.matchType, pattern);
}

NetworkProps _addCandidate(
  NetworkProps state,
  AppProxyCandidate candidate,
  AppProxyPlatform platform,
  String key,
) {
  final preset = matchPresetIdForCandidate(candidate, platform);
  if (preset != null) {
    return state.copyWith(
      appProxyPresetIds: {...state.appProxyPresetIds, preset}.toList(),
    );
  }
  final pattern = sanitizeAppProxyPattern(candidate.pattern);
  if (pattern == null) return state;
  if (state.appProxyCustomEntries.any(
    (entry) => appProxyCustomRouteKey(entry.matchType, entry.pattern) == key,
  )) {
    return state;
  }
  return state.copyWith(
    appProxyCustomEntries: [
      ...state.appProxyCustomEntries,
      AppProxyCustomEntry(
        id: key,
        label: candidate.label,
        pattern: pattern,
        matchType: candidate.matchType,
      ),
    ],
  );
}

Future<void> _openRoutePicker(
  BuildContext context,
  WidgetRef ref, {
  required String objectName,
  List<AppProxyCandidate> candidates = const [],
  String? editKey,
}) async {
  final platform = currentAppProxyPlatform;
  if (platform == null) return;
  final network = ref.read(networkSettingProvider);
  final initialKey =
      editKey ??
      (candidates.isEmpty ? null : _candidateKey(candidates.first, platform));
  final draft = ValueNotifier<List<String>>(
    List<String>.from(
      initialKey == null
          ? const []
          : network.appProxyTargets[initialKey] ?? const [],
    ),
  );
  try {
    final saved = await _showRulesSheet<bool>(
      context,
      title: context.appLocalizations.customRoutingChooseExit(objectName),
      fillBody: true,
      child: CustomRoutingExitPicker(draft: draft, objectName: objectName),
      primary: Builder(
        builder: (sheetContext) => ValueListenableBuilder<List<String>>(
          valueListenable: draft,
          builder: (context, selected, _) => _ExitSheetFooter(
            preview: context.appLocalizations.customRoutingEffect(
              objectName,
              _draftSummary(
                context.appLocalizations,
                selected,
                ref.read(groupsProvider),
              ),
            ),
            onSave: () => Navigator.of(sheetContext).pop(true),
          ),
        ),
      ),
    );
    if (saved != true || !context.mounted) return;
    ref.read(networkSettingProvider.notifier).update((state) {
      var next = state;
      final keys = <String>{};
      if (editKey != null) keys.add(editKey);
      for (final candidate in candidates) {
        final key = _candidateKey(candidate, platform);
        keys.add(key);
        next = _addCandidate(next, candidate, platform, key);
      }
      final targets = Map<String, List<String>>.from(next.appProxyTargets);
      for (final key in keys) {
        if (draft.value.isEmpty) {
          targets.remove(key);
        } else {
          targets[key] = List.unmodifiable(draft.value);
        }
      }
      return next.copyWith(appProxyTargets: targets, appProxyEnabled: true);
    });
    await _syncAppRules(context, ref);
  } finally {
    draft.dispose();
  }
}
