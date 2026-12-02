import 'dart:async';
import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/common/residential.dart';
import 'package:fl_clash/common/service_probe.dart';
import 'package:fl_clash/core/residential.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/models/models.dart';
import 'package:fl_clash/providers/dashboard_lines.dart';
import 'package:fl_clash/providers/outbound_ip.dart';
import 'package:fl_clash/providers/providers.dart';
import 'package:fl_clash/providers/selection_check.dart';
import 'package:fl_clash/providers/selection_verification.dart';
import 'package:fl_clash/ui/icons/icons.dart';
import 'package:fl_clash/ui/tj/tj.dart';
import 'package:fl_clash/views/config/providers.dart';
import 'package:fl_clash/views/proxies/card.dart';
import 'package:fl_clash/widgets/widgets.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:prism_ui/prism_ui.dart';

ButtonStyle _headerActionStyle(BuildContext context) {
  final size = context.isMobileView ? 40.0 : 32.0;
  return ButtonStyle.from(
    fixedSize: Size.square(size),
    minimumSize: Size.square(size),
    maximumSize: Size.square(size),
    padding: EdgeInsets.zero,
    tapTargetSize: TapTargetSize.shrinkWrap,
  );
}

class BusinessLinesPage extends ConsumerStatefulWidget {
  const BusinessLinesPage({super.key});

  @override
  ConsumerState<BusinessLinesPage> createState() => _BusinessLinesPageState();
}

class _BusinessLinesPageState extends ConsumerState<BusinessLinesPage> {
  final _searchController = TextEditingController();
  final _searchFocusNode = FocusNode();
  bool _searchOpen = false;
  String? _pendingGroup;

  @override
  void initState() {
    super.initState();
    final initialQuery = ref.read(queryProvider(QueryTag.proxies));
    if (initialQuery.isNotEmpty) {
      _searchOpen = true;
      _searchController.text = initialQuery;
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocusNode.dispose();
    super.dispose();
  }

  void _setQuery(String value) {
    if (ref.read(queryProvider(QueryTag.proxies)) == value) return;
    ref.read(queryProvider(QueryTag.proxies).notifier).value = value;
  }

  void _toggleSearch() {
    setState(() {
      _searchOpen = !_searchOpen;
    });
    if (_searchOpen) {
      _searchController.text = ref.read(queryProvider(QueryTag.proxies));
      _searchFocusNode.requestFocus();
    } else {
      _searchController.clear();
      _setQuery('');
    }
  }

  void _closeSearch() {
    if (!_searchOpen) return;
    _toggleSearch();
  }

  void _selectGroup(String name) {
    _pendingGroup = null;
    ref.read(proxiesActionProvider.notifier).updateCurrentGroupName(name);
  }

  void _synchronizeGroup(String name) {
    if (_pendingGroup == name) return;
    _pendingGroup = name;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || _pendingGroup != name) return;
      _pendingGroup = null;
      final groups = ref.read(visibleGroupsStateProvider).value;
      if (!groups.any((group) => group.name == name)) return;
      if (ref.read(proxiesTabStateProvider).currentGroupName == name) return;
      _selectGroup(name);
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.appLocalizations;
    final query = ref.watch(queryProvider(QueryTag.proxies));
    final allGroups = _businessGroups(
      ref.watch(visibleGroupsStateProvider).value,
    );
    final filtered = ref.watch(filterGroupsStateProvider(query)).value;
    final currentName = ref.watch(
      proxiesTabStateProvider.select((state) => state.currentGroupName),
    );
    final selected =
        allGroups.getGroup(currentName ?? '') ??
        (allGroups.isEmpty ? null : allGroups.first);
    if (selected != null && selected.name != currentName) {
      _synchronizeGroup(selected.name);
    }
    final visible = selected == null ? null : filtered.getGroup(selected.name);
    final proxies = visible?.all ?? const <Proxy>[];
    final actionStyle = _headerActionStyle(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TjPageHeader(
          title: l10n.businessLines,
          actions: [
            IconButton(
              tooltip: _searchOpen ? l10n.close : l10n.search,
              onPressed: _toggleSearch,
              style: actionStyle,
              icon: GlyphIcon(_searchOpen ? AppGlyphs.close : AppGlyphs.search),
            ),
            _DelayTestButton(groupName: selected?.name, style: actionStyle),
          ],
        ),
        AnimatedSize(
          duration: TjMotion.stateOf(context),
          curve: TjMotion.curve,
          alignment: Alignment.topCenter,
          child: _searchOpen
              ? Padding(
                  padding: EdgeInsetsDirectional.fromSTEB(
                    TjSpace.pageGutter(context),
                    TjSpace.xxs,
                    TjSpace.pageGutter(context),
                    TjSpace.xxs,
                  ),
                  child: CallbackShortcuts(
                    bindings: {
                      const SingleActivator(LogicalKeyboardKey.escape):
                          _closeSearch,
                    },
                    child: SizedBox(
                      height: 40,
                      child: SearchField(
                        controller: _searchController,
                        focusNode: _searchFocusNode,
                        autofocus: true,
                        hintText: l10n.businessSearchHint,
                        onChanged: _setQuery,
                      ),
                    ),
                  ),
                )
              : const SizedBox.shrink(),
        ),
        if (allGroups.isEmpty)
          Expanded(
            child: TjEmpty(
              message: l10n.nullTip(l10n.proxies),
              glyph: AppGlyphs.proxies,
            ),
          )
        else
          Expanded(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final desktop = constraints.maxWidth > 760;
                final content = _content(
                  context,
                  groups: allGroups,
                  selected: selected!,
                  proxies: proxies,
                  query: query,
                  desktop: desktop,
                );
                if (!desktop) return content;
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SizedBox(
                      width: 248,
                      child: _GroupPanel(
                        groups: allGroups,
                        selected: selected,
                        onSelect: _selectGroup,
                      ),
                    ),
                    const SizedBox(width: TjSpace.md),
                    Expanded(child: content),
                  ],
                );
              },
            ),
          ),
      ],
    );
  }

  Widget _content(
    BuildContext context, {
    required List<Group> groups,
    required Group selected,
    required List<Proxy> proxies,
    required String query,
    required bool desktop,
  }) {
    final l10n = context.appLocalizations;
    final residential = selected.name == tianjiResidentialRootName;
    final showNotice = ref.watch(isStartProvider);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (!desktop)
          SizedBox(
            height: 44,
            child: PrismListView(
              scrollDirection: Axis.horizontal,
              padding: EdgeInsets.symmetric(
                horizontal: TjSpace.pageGutter(context),
              ),
              itemCount: groups.length,
              gap: TjSpace.xs,
              itemBuilder: (_, index) {
                final group = groups[index];
                return Center(
                  child: TjChoiceChip(
                    label: _cleanGroupName(group.name),
                    count: group.all.length,
                    selected: group.name == selected.name,
                    onTap: () => _selectGroup(group.name),
                  ),
                );
              },
            ),
          ),
        _NoticeBar(groupName: selected.name),
        Expanded(
          child: CustomScrollView(
            key: ValueKey('business-lines:${selected.name}'),
            slivers: [
              if (residential)
                const SliverToBoxAdapter(child: _ResidentialSection()),
              SliverToBoxAdapter(
                child: TjSectionHeader(
                  title: _cleanGroupName(selected.name),
                  top: showNotice ? TjSpace.sm : TjSpace.xl,
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 120),
                        child: const _SortButton(),
                      ),
                      const SizedBox(width: TjSpace.xxs),
                      const _MoreButton(),
                    ],
                  ),
                ),
              ),
              if (proxies.isEmpty)
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: TjEmpty(
                    message: query.isEmpty
                        ? l10n.nullTip(l10n.proxies)
                        : l10n.noSearchResults,
                    glyph: query.isEmpty ? AppGlyphs.proxies : AppGlyphs.search,
                  ),
                )
              else
                _LineSliver(
                  group: selected,
                  proxies: proxies,
                  residential: residential,
                  columns: MediaQuery.sizeOf(context).width >= 1100 ? 2 : 1,
                ),
              SliverToBoxAdapter(
                child: SizedBox(height: context.bottomInset + TjSpace.xxl),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

List<Group> _businessGroups(List<Group> groups) {
  final lineGroups = [
    for (final group in groups)
      if ((group.type == GroupType.Selector ||
              group.type == GroupType.URLTest) &&
          !isInternalLineGroup(group))
        group,
  ];
  final index = lineGroups.indexWhere(
    (group) => group.name == tianjiResidentialRootName,
  );
  if (index < 0) return lineGroups;
  final residential = lineGroups.removeAt(index);
  var after = lineGroups.length - 1;
  for (var i = 0; i < lineGroups.length; i++) {
    final name = lineGroups[i].name.toLowerCase();
    if (name.contains('ai')) after = i;
  }
  lineGroups.insert((after + 1).clamp(0, lineGroups.length), residential);
  return lineGroups;
}

class _DelayTestButton extends ConsumerWidget {
  const _DelayTestButton({required this.groupName, required this.style});

  final String? groupName;
  final ButtonStyle style;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final testing = ref.watch(currentGroupDelayTestingProvider);
    final groupName = this.groupName;
    return IconButton(
      tooltip: context.appLocalizations.delayTest,
      onPressed: groupName == null || testing
          ? null
          : () => ref
                .read(proxiesActionProvider.notifier)
                .delayTestPageGroup(groupName),
      style: style,
      icon: testing
          ? ActivityIndicator(size: 12, color: context.colorScheme.primary)
          : const GlyphIcon(AppGlyphs.bolt),
    );
  }
}

class _SortButton extends ConsumerWidget {
  const _SortButton();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sortType = ref.watch(
      proxiesStyleSettingProvider.select((state) => state.sortType),
    );
    final byDelay = sortType == ProxiesSortType.delay;
    return TjButton.plain(
      label: byDelay
          ? context.appLocalizations.businessSortDelay
          : context.appLocalizations.businessSortDefault,
      size: TjButtonSize.small,
      onPressed: () => ref
          .read(proxiesStyleSettingProvider.notifier)
          .update(
            (state) => state.copyWith(
              sortType: byDelay ? ProxiesSortType.none : ProxiesSortType.delay,
            ),
          ),
    );
  }
}

class _MoreButton extends StatelessWidget {
  const _MoreButton();

  @override
  Widget build(BuildContext context) {
    return PopupAnchor(
      targetBuilder: (open) => IconButton(
        tooltip: context.appLocalizations.more,
        onPressed: open,
        icon: const GlyphIcon(AppGlyphs.more),
      ),
      popupBuilder: (_) => PopupMenu(
        items: [
          PopupMenuItem(
            glyph: AppGlyphs.resources,
            label: context.appLocalizations.businessProvidersTitle,
            onPressed: () =>
                BaseNavigator.push<void>(context, const ClashProvidersView()),
          ),
        ],
      ),
    );
  }
}

class _GroupPanel extends StatelessWidget {
  const _GroupPanel({
    required this.groups,
    required this.selected,
    required this.onSelect,
  });

  final List<Group> groups;
  final Group selected;
  final ValueChanged<String> onSelect;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: EdgeInsets.only(
        top: TjSpace.xs,
        bottom: context.bottomInset + TjSpace.xxl,
      ),
      child: TjSection(
        first: true,
        title: context.appLocalizations.businessGroupHeader,
        gutter: TjSpace.sm,
        children: [
          for (final group in groups)
            TjRow.check(
              title: _cleanGroupName(group.name),
              value: '${group.all.length}',
              selected: group.name == selected.name,
              onTap: () => onSelect(group.name),
              titleMaxLines: 1,
              titleTooltip: true,
            ),
        ],
      ),
    );
  }
}

class _NoticeBar extends ConsumerWidget {
  const _NoticeBar({required this.groupName});

  final String groupName;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final running = ref.watch(isStartProvider);
    if (!running) return const SizedBox.shrink();
    final verdict = ref.watch(selectionCheckProvider);
    final l10n = context.appLocalizations;
    final child = switch (verdict) {
      SelectionVerdict.consistent => TjNotice(
        key: const ValueKey('notice-consistent'),
        compact: true,
        level: TjNoticeLevel.info,
        title: _verifiedTitle(context, ref),
      ),
      SelectionVerdict.confirming ||
      SelectionVerdict.egressPending ||
      SelectionVerdict.unknownPending => TjNotice(
        key: const ValueKey('notice-pending'),
        compact: true,
        level: TjNoticeLevel.info,
        title: l10n.selectionConfirming,
      ),
      _ => TjNotice(
        key: const ValueKey('notice-warn'),
        compact: true,
        level: TjNoticeLevel.warn,
        title: _verdictSummary(verdict, context),
        actionLabel: l10n.businessRecheck,
        onAction: () =>
            ref.read(outboundIpProbeProvider.notifier).recheck(routedOutbound),
      ),
    };
    return Padding(
      padding: EdgeInsetsDirectional.fromSTEB(
        TjSpace.pageGutter(context),
        TjSpace.xs,
        TjSpace.pageGutter(context),
        0,
      ),
      child: TjNoticeSlot(
        height: context.isMobileView ? 52 : 44,
        alignment: Alignment.topLeft,
        child: child,
      ),
    );
  }
}

String _verifiedTitle(BuildContext context, WidgetRef ref) {
  final l10n = context.appLocalizations;
  final completedAt = ref.watch(
    outboundIpProbeProvider.select(
      (state) => state.entryOf(routedOutbound).completedAt,
    ),
  );
  if (completedAt == null) return l10n.businessExitVerifiedShort;
  final time =
      '${completedAt.hour.toString().padLeft(2, '0')}:${completedAt.minute.toString().padLeft(2, '0')}';
  return '${l10n.businessExitVerifiedShort} · $time';
}

class _ResidentialSection extends ConsumerWidget {
  const _ResidentialSection();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final policy = ref.watch(residentialPolicyProvider);
    final followExit = policy.configurationExit;
    return TjSection(
      first: true,
      title: context.appLocalizations.businessResidentialModeTitle,
      footer: context.appLocalizations.residentialExitSheetSubtitle,
      children: [
        TjRow.check(
          title: context.appLocalizations.residentialFollowSelected,
          selected: policy.active,
          onTap: policy.active || followExit == null
              ? null
              : () => unawaited(
                  ref
                      .read(residentialActionProvider.notifier)
                      .select(followExit),
                ),
        ),
        TjRow.check(
          title: context.appLocalizations.residentialSubscriptionPolicy,
          selected: !policy.active,
          onTap: policy.active
              ? () => unawaited(
                  ref.read(residentialActionProvider.notifier).clear(),
                )
              : null,
        ),
      ],
    );
  }
}

extension on ResidentialPolicy {
  String? get configurationExit => selectedExit ?? configuredExit;
}

class _LineSliver extends StatelessWidget {
  const _LineSliver({
    required this.group,
    required this.proxies,
    required this.residential,
    required this.columns,
  });

  final Group group;
  final List<Proxy> proxies;
  final bool residential;
  final int columns;

  @override
  Widget build(BuildContext context) {
    final rows = (proxies.length + columns - 1) ~/ columns;
    return SliverPadding(
      padding: EdgeInsets.symmetric(horizontal: TjSpace.pageGutter(context)),
      sliver: SliverPrismList(
        itemCount: rows,
        estimatedItemExtent: 64,
        itemBuilder: (context, index) => Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (var column = 0; column < columns; column++) ...[
              if (column > 0) const SizedBox(width: TjSpace.md),
              Expanded(
                child: _LineCell(
                  group: group,
                  proxy: _proxyAt(index, column),
                  residential: residential,
                  first: index == 0,
                  last: index == _lastRowOf(column),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Proxy? _proxyAt(int row, int column) {
    final index = row * columns + column;
    return index < proxies.length ? proxies[index] : null;
  }

  int _lastRowOf(int column) => (proxies.length - 1 - column) ~/ columns;
}

class _LineCell extends StatelessWidget {
  const _LineCell({
    required this.group,
    required this.proxy,
    required this.residential,
    required this.first,
    required this.last,
  });

  final Group group;
  final Proxy? proxy;
  final bool residential;
  final bool first;
  final bool last;

  ItemPosition get _position {
    if (first && last) return ItemPosition.startAndEnd;
    if (first) return ItemPosition.start;
    if (last) return ItemPosition.end;
    return ItemPosition.middle;
  }

  @override
  Widget build(BuildContext context) {
    final proxy = this.proxy;
    if (proxy == null) return const SizedBox.shrink();
    final level = context.raisedSurfaceLevel;
    final scheme = context.colorScheme;
    return DecoratedBox(
      decoration: ShapeDecoration(
        color: level.colorOf(scheme),
        shape: AppShape.vertical(
          top: first ? TjRadius.card : AppCorner.none,
          bottom: last ? TjRadius.card : AppCorner.none,
        ),
      ),
      child: SurfaceScope(
        level: level,
        child: ItemPositionProvider(
          position: _position,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _LineRow(group: group, proxy: proxy, residential: residential),
              if (!last)
                const TjSectionDivider(
                  startInset: TjSpace.sm + 34 + TjSpace.sm,
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LineRow extends ConsumerWidget {
  const _LineRow({
    required this.group,
    required this.proxy,
    required this.residential,
  });

  final Group group;
  final Proxy proxy;
  final bool residential;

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
    final policy = residential ? ref.watch(residentialPolicyProvider) : null;
    final selected = policy != null
        ? policy.active && policy.selectedExit == proxy.name
        : ref.watch(selectedProxyNameProvider(group.name)) == proxy.name;
    final region = _regionOf(proxy.name, node?.countryCode);
    final multiplier =
        node?.multiplier ?? businessMultiplierFromName(proxy.name);
    final kind = node?.expectedExit?.kind;
    final tags = [
      if (multiplier != null) l10n.businessMultiplier(_rateLabel(multiplier)),
      if (kind == 'residential') l10n.businessResidential,
      if (kind == 'datacenter') l10n.businessDatacenter,
    ];
    return TjLineRow(
      key: ValueKey('${group.name}:${proxy.name}'),
      regionCode: region.code ?? '--',
      name: region.name,
      tags: tags,
      delayMs: delay,
      timeout: delay != null && delay < 0,
      testing: phase != null,
      selected: selected,
      onTap: selected && residential
          ? null
          : () => _select(context, ref, policy),
    );
  }

  void _select(BuildContext context, WidgetRef ref, ResidentialPolicy? policy) {
    if (policy == null) {
      selectGroupProxy(
        ref,
        groupName: group.name,
        groupType: group.type,
        proxyName: proxy.name,
      );
      return;
    }
    unawaited(_confirmResidential(context, ref, proxy));
  }
}

Future<void> _confirmResidential(
  BuildContext context,
  WidgetRef ref,
  Proxy proxy,
) async {
  final l10n = context.appLocalizations;
  final name = _regionOf(proxy.name, null).name;
  final confirmed = await showTjSheet<bool>(
    context,
    title: l10n.businessSwitchConfirmTitle(name),
    child: Text(l10n.businessSwitchConfirmBody, style: TjText.body(context)),
    secondary: Builder(
      builder: (sheetContext) => TjButton.secondary(
        label: l10n.cancel,
        onPressed: () => Navigator.of(sheetContext).pop(false),
      ),
    ),
    primary: Builder(
      builder: (sheetContext) => TjButton.primary(
        label: l10n.switchProfileShort,
        onPressed: () => Navigator.of(sheetContext).pop(true),
      ),
    ),
  );
  if (confirmed == true && context.mounted) {
    unawaited(ref.read(residentialActionProvider.notifier).select(proxy.name));
  }
}

({String? code, String name}) _regionOf(String raw, String? fallbackCode) {
  final coded = RegExp(r'^([A-Z]{2})\s*[·|—-]\s*(.+)$').firstMatch(raw);
  if (coded != null) {
    return (
      code: coded.group(1),
      name: stripBusinessMultiplierSuffix(coded.group(2)!.trim()),
    );
  }
  final runes = raw.runes.toList();
  var start = 0;
  while (start < runes.length &&
      (runes[start] == 0x20 || runes[start] == 0xA0)) {
    start++;
  }
  if (start + 1 < runes.length &&
      runes[start] >= 0x1F1E6 &&
      runes[start] <= 0x1F1FF &&
      runes[start + 1] >= 0x1F1E6 &&
      runes[start + 1] <= 0x1F1FF) {
    final code = String.fromCharCodes([
      runes[start] - 0x1F1E6 + 65,
      runes[start + 1] - 0x1F1E6 + 65,
    ]);
    return (
      code: code,
      name: stripBusinessMultiplierSuffix(
        String.fromCharCodes(runes.skip(start + 2)).trim(),
      ),
    );
  }
  return (code: fallbackCode, name: stripBusinessMultiplierSuffix(raw.trim()));
}

String _rateLabel(double rate) =>
    rate == rate.roundToDouble() ? rate.toStringAsFixed(0) : '$rate';

String _cleanGroupName(String name) {
  final runes = name.runes.toList();
  var start = 0;
  while (start < runes.length &&
      (runes[start] == 0x20 ||
          runes[start] == 0xA0 ||
          runes[start] == 0x00B7 ||
          (runes[start] >= 0x1F000 && runes[start] <= 0x1FAFF))) {
    start++;
  }
  return stripBusinessMultiplierSuffix(
    String.fromCharCodes(runes.skip(start)).trim(),
  );
}

String _verdictSummary(
  SelectionVerdict verdict,
  BuildContext context,
) => switch (verdict) {
  SelectionVerdict.consistent =>
    context.appLocalizations.businessExitVerifiedShort,
  SelectionVerdict.untouched => context.appLocalizations.selectionUnknown,
  SelectionVerdict.confirming => context.appLocalizations.selectionConfirming,
  SelectionVerdict.failed => context.appLocalizations.serviceFailed,
  SelectionVerdict.notCaptured => context.appLocalizations.selectionNotCaptured,
  SelectionVerdict.residentialLocked =>
    context.appLocalizations.selectionResidentialLocked,
  SelectionVerdict.groupOverridden =>
    context.appLocalizations.selectionGroupOverridden,
  SelectionVerdict.unknownPending =>
    context.appLocalizations.selectionUnknownPending,
  SelectionVerdict.unknown => context.appLocalizations.selectionUnknown,
  SelectionVerdict.egressPending =>
    context.appLocalizations.selectionConfirming,
  SelectionVerdict.trafficNotOnTianji =>
    context.appLocalizations.businessTrafficNotOnTianji,
  SelectionVerdict.egressMismatch =>
    context.appLocalizations.businessExitCountryMismatch('', ''),
  SelectionVerdict.egressAnomaly =>
    context.appLocalizations.businessExitAnomaly,
};
