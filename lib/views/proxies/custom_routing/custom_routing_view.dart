import 'dart:async';

import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/common/residential.dart';
import 'package:fl_clash/core/app_proxy.dart';
import 'package:fl_clash/core/app_proxy_discovery.dart';
import 'package:fl_clash/core/custom_routing/site_rules.dart';
import 'package:fl_clash/core/residential.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/models/models.dart';
import 'package:fl_clash/l10n/l10n.dart';
import 'package:fl_clash/providers/providers.dart';
import 'package:fl_clash/providers/dashboard_lines.dart';
import 'package:fl_clash/ui/icons/icons.dart';
import 'package:fl_clash/ui/tj/tj.dart';
import 'package:fl_clash/views/proxies/custom_routing/helpers.dart';
import 'package:fl_clash/views/dashboard/widgets/segmented.dart';
import 'package:fl_clash/widgets/widgets.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

enum _ObjectKind { app, website, service }

class CustomRoutingView extends ConsumerStatefulWidget {
  const CustomRoutingView({super.key});

  @override
  ConsumerState<CustomRoutingView> createState() => _CustomRoutingViewState();
}

class _CustomRoutingViewState extends ConsumerState<CustomRoutingView> {
  Future<void> _addRule() async {
    final selected = await showTjSheet<AppProxyCandidate>(
      context,
      title: context.appLocalizations.customRoutingAddTitle,
      child: _ObjectPicker(
        onSelect: (candidate) => Navigator.of(context).pop(candidate),
      ),
    );
    if (selected == null || !mounted) return;
    await _selectCandidate(selected, context, ref);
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
  }

  Future<void> _editRoute(String key, String label) async {
    await _openRoutePicker(context, ref, key: key, label: label);
  }

  Future<void> _addSiteRule(SiteRulesLoaded data) async {
    final selected = await showTjSheet<SiteRuleMatch>(
      context,
      title: context.appLocalizations.siteRulesAddDomain,
      child: _SiteObjectPicker(data: data),
    );
    if (selected == null || !mounted) return;
    await _editSiteRule(data, match: selected);
  }

  Future<void> _editSiteRule(
    SiteRulesLoaded data, {
    required SiteRuleMatch match,
    SiteRoutingRule? existing,
  }) async {
    final label = match.type == 'preset'
        ? data.presets[match.value] ?? match.value
        : match.value;
    final draft = ValueNotifier<SiteRuleTarget>(
      existing?.target ?? const SiteRuleTarget(type: 'direct'),
    );
    try {
      final saved = await showTjSheet<bool>(
        context,
        title: context.appLocalizations.customRoutingChooseExit(label),
        child: CustomRoutingExitPicker.site(
          data: data,
          siteDraft: draft,
          objectName: label,
        ),
        primary: Builder(
          builder: (sheetContext) => TjButton.primary(
            label: context.appLocalizations.customRoutingSave,
            onPressed: () => Navigator.of(sheetContext).pop(true),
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

  @override
  Widget build(BuildContext context) {
    final l10n = context.appLocalizations;
    final network = ref.watch(networkSettingProvider);
    final platform = currentAppProxyPlatform;
    final siteAsync = ref.watch(siteRulesProvider);
    final siteState = siteAsync.whenOrNull(data: (value) => value);
    final appRulesPendingCount = siteState is SiteRulesData
        ? siteState.value.appRulesPendingCount
        : 0;
    final appRulesStatus = appRulesPendingCount > 0
        ? l10n.zzzAppRulesPendingSync(appRulesPendingCount)
        : _appRulesSynced(ref, siteState)
        ? l10n.appRulesSynced
        : l10n.appRulesLocalOnly;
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
    return Column(
      children: [
        TjPageHeader(title: l10n.customRoutingTitle),
        Expanded(
          child: ListView(
            padding: EdgeInsets.only(bottom: context.bottomInset + TjSpace.xxl),
            children: [
              Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 960),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: TjSpace.pageGutter(context),
                        ),
                        child: Text(
                          l10n.customRoutingDescription,
                          style: TjText.footnote(context),
                        ),
                      ),
                      TjNoticeSlot(
                        height: 160,
                        child: showTunWarning
                            ? Padding(
                                padding: EdgeInsets.symmetric(
                                  horizontal: TjSpace.pageGutter(context),
                                ),
                                child: TjNotice(
                                  level: TjNoticeLevel.warn,
                                  title: l10n.customRoutingTunNotice,
                                  actionLabel: l10n.customRoutingTunEnable,
                                  onAction: () =>
                                      confirmAndEnableAppProxyTun(context, ref),
                                ),
                              )
                            : null,
                      ),
                      if (routes.isEmpty)
                        SizedBox(
                          height: 300,
                          child: TjEmpty(
                            glyph: AppGlyphs.appsList,
                            message: l10n.customRoutingEmptyDescription,
                            actionLabel: l10n.customRoutingAdd,
                            onAction: _addRule,
                          ),
                        )
                      else
                        TjSection(
                          title: l10n.customRoutingAppsLocal,
                          children: [
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: TjSpace.lg,
                              ),
                              child: Text(
                                appRulesStatus,
                                style: TjText.footnote(context),
                              ),
                            ),
                            for (final route in routes)
                              Dismissible(
                                key: ValueKey(route.key),
                                direction: DismissDirection.endToStart,
                                confirmDismiss: (_) async => true,
                                onDismissed: (_) =>
                                    unawaited(_deleteRoute(route.key)),
                                background: Align(
                                  alignment: AlignmentDirectional.centerEnd,
                                  child: Padding(
                                    padding: const EdgeInsetsDirectional.only(
                                      end: TjSpace.lg,
                                    ),
                                    child: TjChip(
                                      label: l10n.delete,
                                      tone: TjChipTone.danger,
                                    ),
                                  ),
                                ),
                                child: TjRow(
                                  leading: CustomRoutingAppIcon(
                                    label: route.label,
                                    seed: route.seed,
                                    packageName: route.packageName,
                                  ),
                                  title: route.label,
                                  subtitle: route.unavailable
                                      ? l10n.appRulesExitUnavailable
                                      : null,
                                  trailing: _RouteCapsule(
                                    label: _routeLabel(l10n, route.targets),
                                  ),
                                  onTap: () =>
                                      _editRoute(route.key, route.label),
                                ),
                              ),
                          ],
                        ),
                      if (routes.isEmpty)
                        Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: TjSpace.pageGutter(context),
                          ),
                          child: Text(
                            appRulesStatus,
                            style: TjText.footnote(context),
                          ),
                        ),
                      SiteRulesSection(
                        state: siteAsync,
                        onRefresh: () =>
                            ref.read(siteRulesProvider.notifier).refresh(),
                        onSubscriptionRefresh: () => ref
                            .read(siteRulesProvider.notifier)
                            .refreshSubscription(),
                        onAdd: siteState is SiteRulesData
                            ? () => _addSiteRule(siteState.value)
                            : null,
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
                      ),
                      if (routes.isNotEmpty)
                        Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: TjSpace.pageGutter(context),
                          ),
                          child: TjButton.primary(
                            label: l10n.customRoutingAdd,
                            onPressed: _addRule,
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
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
        seed: matcher.pattern,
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

String _routeLabel(AppLocalizations l10n, List<String> targets) {
  if (targets.isEmpty) return l10n.customRoutingFollowGlobal;
  if (targets.length > 1) return l10n.appProxyRouteMultiCount(targets.length);
  if (targets.single.toUpperCase() == appProxyDirectTarget) {
    return l10n.customRoutingDirect;
  }
  return targets.single;
}

String _draftSummary(AppLocalizations l10n, List<String> targets) {
  if (targets.isEmpty) return l10n.customRoutingFollowGlobal;
  if (targets.length > 1) return l10n.appProxyRouteMultiCount(targets.length);
  if (targets.single.toUpperCase() == appProxyDirectTarget) {
    return l10n.customRoutingDirect;
  }
  return targets.single;
}

class _RouteCapsule extends StatelessWidget {
  const _RouteCapsule({required this.label});
  final String label;

  @override
  Widget build(BuildContext context) => TjChip(label: label);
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
    if (state.isLoading || current is SiteRulesData && current.saving) {
      return TjSection(
        title: l10n.customRoutingSitesAccount,
        children: [
          TjRow(title: state.isLoading ? l10n.loading : l10n.siteRulesSaving),
        ],
      );
    }
    if (state.error case final error?) {
      return TjSection(
        title: l10n.customRoutingSitesAccount,
        children: [
          TjRow.nav(
            title: l10n.siteRulesRequestFailed,
            subtitle: error is SiteRulesException ? error.message : null,
            onTap: onRefresh,
          ),
        ],
      );
    }
    if (current is SiteRulesUnavailable) {
      final message = switch (current.reason) {
        SiteRulesUnavailableReason.notBound => l10n.siteRulesNotBound,
        SiteRulesUnavailableReason.notEligible => l10n.siteRulesNotEligible,
        SiteRulesUnavailableReason.offline => l10n.siteRulesOffline,
      };
      return TjSection(
        title: l10n.customRoutingSitesAccount,
        children: [
          TjRow(title: message, subtitle: l10n.customRoutingSitesDescription),
          TjRow.nav(title: l10n.siteRulesRefresh, onTap: onRefresh),
        ],
      );
    }
    final loaded = current as SiteRulesData;
    final data = loaded.value;
    return TjSection(
      title: l10n.customRoutingSitesAccount,
      children: [
        if (loaded.subscriptionUpdateFailed)
          TjRow.nav(
            title: l10n.siteRulesSubscriptionUpdateFailed,
            onTap: onSubscriptionRefresh,
          ),
        for (final rule in data.rules)
          Dismissible(
            key: ValueKey(rule.id),
            direction: DismissDirection.endToStart,
            confirmDismiss: (_) async => true,
            onDismissed: (_) => onDelete?.call(rule),
            background: Align(
              alignment: AlignmentDirectional.centerEnd,
              child: Padding(
                padding: const EdgeInsetsDirectional.only(end: TjSpace.lg),
                child: TjChip(
                  label: l10n.siteRulesDelete,
                  tone: TjChipTone.danger,
                ),
              ),
            ),
            child: TjRow(
              title: rule.match.type == 'preset'
                  ? data.presets[rule.match.value] ?? rule.match.value
                  : rule.match.value,
              subtitle: _siteTargetName(data, rule.target, l10n),
              trailing: TjSwitch(
                value: rule.enabled,
                onChanged: onRuleEnabled == null
                    ? null
                    : (enabled) => onRuleEnabled!(rule, enabled),
              ),
              onTap: onRuleTap == null ? null : () => onRuleTap!(rule),
            ),
          ),
        TjRow.nav(title: l10n.customRoutingAdd, onTap: onAdd),
        TjRow.nav(title: l10n.siteRulesRefresh, onTap: onRefresh),
      ],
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
      return data.groups
              .where((group) => group.key == target.value)
              .firstOrNull
              ?.name ??
          target.value;
    case 'node':
      return data.nodes
              .where((node) => node.id == target.value)
              .firstOrNull
              ?.name ??
          target.value;
    case 'nodes':
      return [
        for (final id in target.values)
          data.nodes.where((node) => node.id == id).firstOrNull?.name ?? id,
      ].join(', ');
    default:
      return l10n.customRoutingFollowGlobal;
  }
}

class _SiteObjectPicker extends StatefulWidget {
  const _SiteObjectPicker({required this.data});

  final SiteRulesLoaded data;

  @override
  State<_SiteObjectPicker> createState() => _SiteObjectPickerState();
}

class _SiteObjectPickerState extends State<_SiteObjectPicker> {
  final _domainController = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _domainController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.appLocalizations;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final entry in widget.data.presets.entries)
          TjRow.nav(
            title: entry.value,
            onTap: () => Navigator.of(
              context,
            ).pop(SiteRuleMatch(type: 'preset', value: entry.key)),
          ),
        TextField(
          controller: _domainController,
          autocorrect: false,
          decoration: InputDecoration(
            hintText: l10n.siteRulesDomainLabel,
            errorText: _error,
          ),
          onSubmitted: (_) => _submit(),
        ),
        TjButton.primary(label: l10n.siteRulesAddDomain, onPressed: _submit),
      ],
    );
  }

  void _submit() {
    final domain = normalizeSiteRuleDomain(_domainController.text);
    final protected =
        domain != null &&
        isProtectedSiteRuleDomain(domain, widget.data.protected);
    if (domain == null || protected) {
      setState(
        () => _error = protected
            ? context.appLocalizations.siteRulesProtected
            : context.appLocalizations.siteRulesInvalidDomain,
      );
      return;
    }
    Navigator.of(context).pop(SiteRuleMatch(type: 'suffix', value: domain));
  }
}

Future<void> _selectCandidate(
  AppProxyCandidate candidate,
  BuildContext context,
  WidgetRef ref,
) async {
  final platform = currentAppProxyPlatform;
  if (platform == null) return;
  final preset = matchPresetIdForCandidate(candidate, platform);
  final pattern = sanitizeAppProxyPattern(candidate.pattern);
  final key = preset != null
      ? appProxyPresetRouteKey(preset)
      : appProxyCustomRouteKey(
          candidate.matchType,
          pattern ?? candidate.pattern,
        );
  if (preset == null && pattern == null) return;
  await _openRoutePicker(
    context,
    ref,
    key: key,
    label: candidate.label,
    candidate: candidate,
  );
}

Future<void> _openRoutePicker(
  BuildContext context,
  WidgetRef ref, {
  required String key,
  required String label,
  AppProxyCandidate? candidate,
}) async {
  final draft = ValueNotifier<List<String>>(
    List<String>.from(
      ref.read(networkSettingProvider).appProxyTargets[key] ?? const [],
    ),
  );
  try {
    final saved = await showTjSheet<bool>(
      context,
      title: context.appLocalizations.customRoutingChooseExit(label),
      child: CustomRoutingExitPicker(draft: draft, objectName: label),
      primary: Builder(
        builder: (sheetContext) => TjButton.primary(
          label: context.appLocalizations.customRoutingSave,
          onPressed: () => Navigator.of(sheetContext).pop(true),
        ),
      ),
    );
    if (saved != true || !context.mounted) return;
    ref.read(networkSettingProvider.notifier).update((state) {
      var next = state;
      if (candidate != null) {
        final platform = currentAppProxyPlatform!;
        final preset = matchPresetIdForCandidate(candidate, platform);
        final pattern = sanitizeAppProxyPattern(candidate.pattern);
        if (preset != null) {
          next = next.copyWith(
            appProxyPresetIds: {...next.appProxyPresetIds, preset}.toList(),
          );
        } else if (pattern != null &&
            !next.appProxyCustomEntries.any(
              (entry) =>
                  appProxyCustomRouteKey(entry.matchType, entry.pattern) == key,
            )) {
          next = next.copyWith(
            appProxyCustomEntries: [
              ...next.appProxyCustomEntries,
              AppProxyCustomEntry(
                id: key,
                label: candidate.label,
                pattern: pattern,
                matchType: candidate.matchType,
              ),
            ],
          );
        }
      }
      final targets = Map<String, List<String>>.from(next.appProxyTargets);
      if (draft.value.isEmpty) {
        targets.remove(key);
      } else {
        targets[key] = List.unmodifiable(draft.value);
      }
      return next.copyWith(appProxyTargets: targets, appProxyEnabled: true);
    });
    await _syncAppRules(context, ref);
  } finally {
    draft.dispose();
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
  bool _more = false;

  @override
  Widget build(BuildContext context) {
    final l10n = context.appLocalizations;
    if (widget.siteData case final data?) {
      return _buildSiteExitOptions(context, data, widget.siteDraft!);
    }
    final groups = ref.watch(groupsProvider);
    final delays = ref.watch(delayDataSourceProvider);
    final testUrl = ref.watch(realTestUrlProvider());
    final residential = groups.getGroup(tianjiResidentialRootName);
    final residentialGraph = residentialGraphOfGroups(groups);
    final regions = <String, List<Proxy>>{};
    final otherGroups = <Group>[];
    final proxies = <String>[];
    for (final group in groups) {
      if (group.name == tianjiResidentialRootName) continue;
      if (group.hidden == true || isInternalLineGroup(group)) continue;
      if (residentialGraph.choices.contains(group.name)) continue;
      final children = group.all;
      if (_startsWithFlagEmoji(group.name)) {
        regions[group.name] = children;
      } else if (group.type == GroupType.Selector ||
          group.type == GroupType.URLTest ||
          group.type == GroupType.Fallback) {
        otherGroups.add(group);
      }
      for (final proxy in children) {
        if (!proxies.contains(proxy.name)) proxies.add(proxy.name);
      }
    }
    return ValueListenableBuilder<List<String>>(
      valueListenable: widget.draft!,
      builder: (context, selected, _) {
        final isDirect =
            selected.length == 1 &&
            selected.single.toUpperCase() == appProxyDirectTarget;
        final selectedSet = selected.toSet();
        void choose(List<String> targets) => widget.draft!.value = targets;
        void toggle(String target) {
          final values = isDirect ? <String>[] : List<String>.from(selected);
          values.contains(target) ? values.remove(target) : values.add(target);
          widget.draft!.value = values;
        }

        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: TjRow.check(
                    title: l10n.customRoutingFollowGlobal,
                    selected: selected.isEmpty,
                    onTap: () => choose(const []),
                  ),
                ),
                Expanded(
                  child: TjRow.check(
                    title: l10n.customRoutingDirect,
                    selected: isDirect,
                    onTap: () => choose(const [appProxyDirectTarget]),
                  ),
                ),
              ],
            ),
            if (regions.isNotEmpty) ...[
              TjSectionHeader(title: l10n.customRoutingByRegion),
              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                childAspectRatio: 2.8,
                children: [
                  for (final entry in regions.entries)
                    Builder(
                      builder: (context) {
                        final fastest = _fastestDelay(
                          entry.value,
                          delays[testUrl] ?? const {},
                        );
                        return TjRow.check(
                          title: entry.key,
                          subtitle: fastest == null
                              ? null
                              : l10n.customRoutingFastestDelay(fastest),
                          selected: selectedSet.contains(entry.key),
                          onTap: () => choose([entry.key]),
                        );
                      },
                    ),
                ],
              ),
            ],
            if (residential != null && residential.all.isNotEmpty)
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TjSection(
                    title: l10n.residentialTitle,
                    children: [
                      TjRow.check(
                        title: l10n.residentialTitle,
                        selected: selectedSet.contains(
                          tianjiResidentialRootName,
                        ),
                        onTap: () => choose([tianjiResidentialRootName]),
                      ),
                    ],
                  ),
                ],
              ),
            TjRow.nav(
              title: l10n.customRoutingMore,
              onTap: () => setState(() => _more = !_more),
            ),
            Padding(
              padding: const EdgeInsets.only(top: TjSpace.sm),
              child: Text(
                l10n.customRoutingEffect(
                  widget.objectName,
                  _draftSummary(l10n, selected),
                ),
                style: TjText.footnote(context),
              ),
            ),
            if (_more) ...[
              for (final group in otherGroups)
                TjRow.check(
                  title: group.name,
                  selected: selectedSet.contains(group.name),
                  onTap: () => toggle(group.name),
                ),
              for (final name in proxies)
                TjRow.check(
                  title: name,
                  selected: selectedSet.contains(name),
                  onTap: () => toggle(name),
                ),
            ],
          ],
        );
      },
    );
  }
}

Widget _buildSiteExitOptions(
  BuildContext context,
  SiteRulesLoaded data,
  ValueNotifier<SiteRuleTarget> draft,
) => ValueListenableBuilder<SiteRuleTarget>(
  valueListenable: draft,
  builder: (context, selected, _) {
    final l10n = context.appLocalizations;
    final choosingMany = selected.type == 'nodes';
    final selectedNodes = selected.type == 'nodes'
        ? Set<String>.from(selected.values)
        : <String>{};
    final home = data.groups.where((group) => group.key == 'home').firstOrNull;
    final regions = data.groups
        .where(
          (group) => group.type == 'line' && _startsWithFlagEmoji(group.name),
        )
        .toList();
    final regionKeys = regions.map((group) => group.key).toSet();
    final otherGroups = data.groups
        .where(
          (group) => group.key != 'home' && !regionKeys.contains(group.key),
        )
        .toList();
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        TjRow.check(
          title: l10n.customRoutingFollowGlobal,
          selected: selected.type == 'global',
          onTap: () => draft.value = const SiteRuleTarget(type: 'global'),
        ),
        TjRow.check(
          title: l10n.customRoutingDirect,
          selected: selected.type == 'direct',
          onTap: () => draft.value = const SiteRuleTarget(type: 'direct'),
        ),
        TjRow.toggle(
          title: l10n.appProxyRouteMultiCount(data.nodes.length),
          value: choosingMany,
          onChanged: (enabled) => draft.value = enabled
              ? const SiteRuleTarget(type: 'nodes')
              : const SiteRuleTarget(type: 'global'),
        ),
        if (regions.isNotEmpty)
          TjSection(
            title: l10n.customRoutingByRegion,
            children: [
              for (final group in regions)
                TjRow.check(
                  title: group.name,
                  selected:
                      selected.type == 'group' && selected.value == group.key,
                  onTap: () => draft.value = SiteRuleTarget(
                    type: 'group',
                    value: group.key,
                  ),
                ),
            ],
          ),
        if (home != null)
          TjSection(
            title: l10n.residentialTitle,
            children: [
              TjRow.check(
                title: home.name,
                selected:
                    selected.type == 'group' && selected.value == home.key,
                onTap: () => draft.value = SiteRuleTarget(
                  type: 'group',
                  value: home.key,
                ),
              ),
            ],
          ),
        if (otherGroups.isNotEmpty)
          TjSection(
            title: l10n.customRoutingMore,
            children: [
              for (final group in otherGroups)
                TjRow.check(
                  title: group.name,
                  selected:
                      selected.type == 'group' && selected.value == group.key,
                  onTap: () => draft.value = SiteRuleTarget(
                    type: 'group',
                    value: group.key,
                  ),
                ),
            ],
          ),
        if (data.nodes.isNotEmpty)
          TjSection(
            title: l10n.customRoutingMore,
            children: [
              for (final node in data.nodes)
                TjRow.check(
                  title: node.name,
                  selected:
                      selected.type == 'node' && selected.value == node.id ||
                      selectedNodes.contains(node.id),
                  onTap: () {
                    final values = selected.type == 'nodes'
                        ? selectedNodes
                        : <String>{};
                    if (values.contains(node.id)) {
                      values.remove(node.id);
                    } else if (selected.type == 'nodes') {
                      values.add(node.id);
                    } else {
                      draft.value = SiteRuleTarget(
                        type: 'node',
                        value: node.id,
                      );
                      return;
                    }
                    draft.value = values.isEmpty
                        ? const SiteRuleTarget(type: 'global')
                        : SiteRuleTarget(
                            type: 'nodes',
                            values: values.toList(),
                          );
                  },
                ),
            ],
          ),
        Text(
          l10n.customRoutingEffect('', _siteTargetName(data, selected, l10n)),
        ),
      ],
    );
  },
);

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

class _ObjectPicker extends ConsumerStatefulWidget {
  const _ObjectPicker({required this.onSelect});
  final ValueChanged<AppProxyCandidate> onSelect;
  @override
  ConsumerState<_ObjectPicker> createState() => _ObjectPickerState();
}

class _ObjectPickerState extends ConsumerState<_ObjectPicker> {
  _ObjectKind _kind = _ObjectKind.app;
  bool _loading = true;
  bool _permission = true;
  String _query = '';
  List<AppProxyCandidate> _candidates = const [];

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  Future<void> _load() async {
    final platform = currentAppProxyPlatform;
    if (platform == null) return;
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
  }

  Future<void> _select(AppProxyCandidate candidate) async {
    final platform = currentAppProxyPlatform;
    if (platform == null) return;
    final preset = matchPresetIdForCandidate(candidate, platform);
    final pattern = sanitizeAppProxyPattern(candidate.pattern);
    if (preset == null && pattern == null) return;
    widget.onSelect(candidate);
  }

  Future<void> _addManualProgram() async {
    final platform = currentAppProxyPlatform;
    if (platform == null || platform == AppProxyPlatform.android) return;
    final path = await pickAppProxyPath(platform);
    if (!mounted || path == null) return;
    final candidate = candidateFromPickedPath(path, platform);
    if (candidate != null) await _select(candidate);
  }

  Future<void> _addManualProcess() async {
    final l10n = context.appLocalizations;
    final raw = await dialogs.showCommonDialog<String>(
      context: context,
      child: InputDialog(
        title: l10n.appProxyAddManual,
        value: '',
        labelText: l10n.appProxyPatternLabel,
        hintText: l10n.appProxyManualHint,
      ),
    );
    final platform = currentAppProxyPlatform;
    if (!mounted || raw == null || platform == null) return;
    final pattern = sanitizeAppProxyPattern(raw);
    if (pattern == null) return;
    final matchType = pattern.contains('/') || pattern.contains(r'\\')
        ? AppProxyMatchType.processPathWildcard
        : pattern.contains('*') || pattern.contains('?')
        ? AppProxyMatchType.processNameWildcard
        : AppProxyMatchType.processName;
    await _select(
      AppProxyCandidate(
        label: pattern.replaceAll('*', ''),
        subtitle: pattern,
        pattern: pattern,
        matchType: matchType,
        source: AppProxyCandidateSource.installed,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.appLocalizations;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        BusinessSegmented<_ObjectKind>(
          selected: _kind,
          expand: true,
          items: [
            BusinessSegment(
              value: _ObjectKind.app,
              label: l10n.customRoutingAppTab,
            ),
            BusinessSegment(
              value: _ObjectKind.website,
              label: l10n.customRoutingWebsiteTab,
            ),
            BusinessSegment(
              value: _ObjectKind.service,
              label: l10n.customRoutingServiceTab,
            ),
          ],
          onSelected: (value) => setState(() => _kind = value),
        ),
        if (_kind == _ObjectKind.app && _permission && !_loading)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: TjSpace.xs),
            child: SearchField(
              hintText: l10n.search,
              onChanged: (value) => setState(() => _query = value),
            ),
          ),
        if (_kind == _ObjectKind.website)
          TjNotice(
            level: TjNoticeLevel.info,
            title: l10n.customRoutingSitesAccount,
            message: l10n.customRoutingSitesDescription,
          )
        else if (_kind == _ObjectKind.service)
          for (final preset in appProxyPresetsForPlatform(
            currentAppProxyPlatform,
          ))
            TjRow.nav(
              title: preset.name,
              onTap: () => _select(
                AppProxyCandidate(
                  label: preset.name,
                  subtitle: preset.id,
                  pattern: preset
                      .matchersFor(currentAppProxyPlatform!)
                      .first
                      .pattern,
                  matchType: preset
                      .matchersFor(currentAppProxyPlatform!)
                      .first
                      .type,
                  source: AppProxyCandidateSource.installed,
                ),
              ),
            )
        else if (_loading)
          const Center(child: ActivityIndicator())
        else if (!_permission)
          NullStatus(
            illustration: NullStatusIllustration.permission,
            label: l10n.installedAppsPermissionRequired,
            description: l10n.installedAppsPermissionDesc,
            action: TonalButton(
              size: TonalButtonSize.bar,
              glyph: AppGlyphs.lockOpen,
              label: l10n.authorize,
              onPressed: () async {
                await ref
                    .read(systemActionProvider.notifier)
                    .requestInstalledAppsPermission();
                await _load();
              },
            ),
          )
        else
          ..._candidates
              .where(
                (item) =>
                    item.label.toLowerCase().contains(_query.toLowerCase()),
              )
              .map(
                (item) => TjRow.nav(
                  title: item.label,
                  subtitle: item.subtitle,
                  value:
                      _existingKey(
                            item,
                            ref.watch(networkSettingProvider),
                            currentAppProxyPlatform!,
                          ) !=
                          null
                      ? l10n.appProxyAddedBadge
                      : null,
                  onTap: () => _select(item),
                ),
              ),
        if (currentAppProxyPlatform != AppProxyPlatform.android)
          TjRow.nav(title: l10n.appProxyAddFromFile, onTap: _addManualProgram),
        if (currentAppProxyPlatform != AppProxyPlatform.android)
          TjRow.nav(title: l10n.appProxyAddManual, onTap: _addManualProcess),
      ],
    );
  }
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
