import 'dart:async';
import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/common/residential.dart';
import 'package:fl_clash/common/service_probe.dart';
import 'package:fl_clash/core/residential.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/features/ip_quality/ippure_sheet.dart';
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
    final groupOrder = ref.watch(
      appSettingProvider.select((state) => state.businessLineGroupOrder),
    );
    final allGroups = _businessGroups(
      ref.watch(visibleGroupsStateProvider).value,
      groupOrder,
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
    final maxColumns = desktop ? 3 : 2;
    final autoColumns = MediaQuery.sizeOf(context).width >= 1100 ? 2 : 1;
    final savedColumns = ref.watch(
      proxiesStyleSettingProvider.select((state) => state.businessLineColumns),
    );
    final columns = savedColumns == 0
        ? autoColumns
        : savedColumns.clamp(1, maxColumns);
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
                SliverToBoxAdapter(
                  child: _ResidentialSection(
                    defaultExit: proxies.firstOrNull?.name,
                  ),
                ),
              SliverToBoxAdapter(
                child: TjSectionHeader(
                  title: _cleanGroupName(selected.name),
                  top: TjSpace.md,
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 120),
                        child: const _SortButton(),
                      ),
                      const SizedBox(width: TjSpace.xxs),
                      _MoreButton(groups: groups, desktop: desktop),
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
                  columns: columns,
                  narrow: !desktop && columns >= 2,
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

List<Group> _businessGroups(List<Group> groups, List<String> customOrder) {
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
  if (index >= 0) {
    final residential = lineGroups.removeAt(index);
    var after = lineGroups.length - 1;
    for (var i = 0; i < lineGroups.length; i++) {
      final name = lineGroups[i].name.toLowerCase();
      if (name.contains('ai')) after = i;
    }
    lineGroups.insert((after + 1).clamp(0, lineGroups.length), residential);
  }
  if (customOrder.isEmpty) return lineGroups;
  final byName = {for (final group in lineGroups) group.name: group};
  final ordered = <Group>[];
  for (final name in customOrder) {
    final group = byName.remove(name);
    if (group != null) ordered.add(group);
  }
  ordered.addAll(byName.values);
  return ordered;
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
  const _MoreButton({required this.groups, required this.desktop});

  final List<Group> groups;
  final bool desktop;

  @override
  Widget build(BuildContext context) {
    final l10n = context.appLocalizations;
    return PopupAnchor(
      targetBuilder: (open) => IconButton(
        tooltip: l10n.more,
        onPressed: open,
        icon: const GlyphIcon(AppGlyphs.more),
      ),
      popupBuilder: (_) => PopupMenu(
        items: [
          PopupMenuItem(
            glyph: AppGlyphs.sliders,
            label: l10n.businessLineLayoutTitle,
            onPressed: () =>
                unawaited(_showLineLayoutSheet(context, desktop: desktop)),
          ),
          if (groups.length > 1)
            PopupMenuItem(
              glyph: AppGlyphs.sort,
              label: l10n.businessLineGroupOrder,
              onPressed: () => unawaited(_showGroupOrderSheet(context)),
            ),
          PopupMenuItem(
            glyph: AppGlyphs.resources,
            label: l10n.businessProvidersTitle,
            onPressed: () =>
                BaseNavigator.push<void>(context, const ClashProvidersView()),
          ),
        ],
      ),
    );
  }
}

Future<void> _showLineLayoutSheet(
  BuildContext context, {
  required bool desktop,
}) {
  final l10n = context.appLocalizations;
  return showTjSheet<void>(
    context,
    title: l10n.businessLineLayoutTitle,
    primary: Builder(
      builder: (sheetContext) => TjButton.primary(
        label: l10n.done,
        onPressed: () => Navigator.of(sheetContext).pop(),
      ),
    ),
    child: _LineLayoutSheetBody(desktop: desktop),
  );
}

class _LineLayoutSheetBody extends ConsumerWidget {
  const _LineLayoutSheetBody({required this.desktop});

  final bool desktop;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.appLocalizations;
    final style = ref.watch(proxiesStyleSettingProvider);
    final notifier = ref.read(proxiesStyleSettingProvider.notifier);
    final columnOptions = [
      (0, l10n.businessLineColumnsAuto),
      (1, l10n.businessLineColumnsOne),
      (2, l10n.businessLineColumnsTwo),
      if (desktop) (3, l10n.businessLineColumnsThree),
    ];
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TjSection(
          first: true,
          gutter: 0,
          title: l10n.businessProxyCardDensity,
          children: [
            for (final type in ProxyCardType.values)
              TjRow.check(
                title: type.label,
                selected: style.cardType == type,
                onTap: () =>
                    notifier.update((state) => state.copyWith(cardType: type)),
              ),
          ],
        ),
        TjSection(
          gutter: 0,
          title: l10n.businessLineColumnsTitle,
          children: [
            for (final (value, label) in columnOptions)
              TjRow.check(
                title: label,
                selected: style.businessLineColumns == value,
                onTap: () => notifier.update(
                  (state) => state.copyWith(businessLineColumns: value),
                ),
              ),
          ],
        ),
      ],
    );
  }
}

Future<void> _showGroupOrderSheet(BuildContext context) {
  final l10n = context.appLocalizations;
  return showTjSheet<void>(
    context,
    title: l10n.businessLineGroupOrder,
    secondary: Consumer(
      builder: (_, ref, _) {
        final hasCustom = ref.watch(
          appSettingProvider.select(
            (state) => state.businessLineGroupOrder.isNotEmpty,
          ),
        );
        return TjButton.secondary(
          label: l10n.reset,
          onPressed: hasCustom
              ? () => ref
                    .read(appSettingProvider.notifier)
                    .update(
                      (state) => state.copyWith(businessLineGroupOrder: []),
                    )
              : null,
        );
      },
    ),
    primary: Builder(
      builder: (sheetContext) => TjButton.primary(
        label: l10n.done,
        onPressed: () => Navigator.of(sheetContext).pop(),
      ),
    ),
    child: const _GroupOrderSheetBody(),
  );
}

class _GroupOrderSheetBody extends ConsumerWidget {
  const _GroupOrderSheetBody();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.appLocalizations;
    final colorScheme = context.colorScheme;
    final order = ref.watch(
      appSettingProvider.select((state) => state.businessLineGroupOrder),
    );
    final groups = _businessGroups(
      ref.watch(visibleGroupsStateProvider).value,
      order,
    );
    void reorder(int oldIndex, int newIndex) {
      final names = [for (final group in groups) group.name];
      final moved = names.removeAt(oldIndex);
      names.insert(newIndex, moved);
      ref
          .read(appSettingProvider.notifier)
          .update((state) => state.copyWith(businessLineGroupOrder: names));
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: TjSpace.sm),
          child: Text(
            l10n.businessLineGroupOrderHint,
            style: TjText.footnote(context),
          ),
        ),
        CustomScrollView(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          slivers: [
            SliverPrismReorderableList(
              itemCount: groups.length,
              onReorderItem: reorder,
              proxyDecorator: (child, index, animation) =>
                  commonProxyDecorator(child, index, animation),
              itemBuilder: (context, index) {
                final group = groups[index];
                return Padding(
                  key: ValueKey('group-order:${group.name}'),
                  padding: const EdgeInsets.only(bottom: TjSpace.xs),
                  child: DecoratedBox(
                    decoration: ShapeDecoration(
                      color: SurfaceLevel.card.colorOf(colorScheme),
                      shape: TjRadius.cardShape,
                    ),
                    child: Padding(
                      padding: const EdgeInsetsDirectional.fromSTEB(
                        14,
                        12,
                        12,
                        12,
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              _cleanGroupName(group.name),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TjText.bodyStrong(context),
                            ),
                          ),
                          const SizedBox(width: TjSpace.xs),
                          Text(
                            '${group.all.length}',
                            style: TjText.footnote(context),
                          ),
                          const SizedBox(width: TjSpace.sm),
                          ReorderableDragStartListener(
                            index: index,
                            child: GlyphIcon(
                              AppGlyphs.dragHandle,
                              size: 16,
                              color: colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ],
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

class _NoticeBar extends ConsumerStatefulWidget {
  const _NoticeBar({required this.groupName});

  final String groupName;

  @override
  ConsumerState<_NoticeBar> createState() => _NoticeBarState();
}

class _NoticeBarState extends ConsumerState<_NoticeBar> {
  SelectionVerdict? _lastShown;

  void _maybeShow(bool running, SelectionVerdict verdict) {
    final abnormal =
        running &&
        verdict != SelectionVerdict.untouched &&
        verdict != SelectionVerdict.consistent &&
        verdict != SelectionVerdict.confirming &&
        verdict != SelectionVerdict.egressPending &&
        verdict != SelectionVerdict.unknownPending &&
        verdict != SelectionVerdict.unknown;
    if (!abnormal) {
      _lastShown = null;
      return;
    }
    if (verdict == _lastShown) return;
    _lastShown = verdict;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final text = _verdictSummary(verdict, context);
      void onTap() =>
          ref.read(outboundIpProbeProvider.notifier).recheck(routedOutbound);
      final host = BannerHost.maybeOf(context);
      if (host != null) {
        host.show(text, level: BannerLevel.warning, onTap: onTap);
      } else {
        dialogs.showBanner(text, level: BannerLevel.warning, onTap: onTap);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final running = ref.watch(isStartProvider);
    final verdict = ref.watch(selectionCheckProvider);
    _maybeShow(running, verdict);
    return const SizedBox.shrink();
  }
}

class _ResidentialSection extends ConsumerWidget {
  const _ResidentialSection({this.defaultExit});

  final String? defaultExit;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final policy = ref.watch(residentialPolicyProvider);
    final followExit = policy.configurationExit ?? defaultExit;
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

class _LineSliver extends ConsumerWidget {
  const _LineSliver({
    required this.group,
    required this.proxies,
    required this.residential,
    required this.columns,
    this.narrow = false,
  });

  final Group group;
  final List<Proxy> proxies;
  final bool residential;
  final int columns;
  final bool narrow;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cardType = ref.watch(
      proxiesStyleSettingProvider.select((state) => state.cardType),
    );
    final rowHeight = switch (cardType) {
      ProxyCardType.loose => 72.0,
      ProxyCardType.standard => 64.0,
      ProxyCardType.compact => 46.0,
    };
    final compact = cardType == ProxyCardType.compact;
    final rows = (proxies.length + columns - 1) ~/ columns;
    return SliverPadding(
      padding: EdgeInsets.symmetric(horizontal: TjSpace.pageGutter(context)),
      sliver: SliverPrismList(
        itemCount: rows,
        estimatedItemExtent: rowHeight,
        itemBuilder: (context, index) => Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (var column = 0; column < columns; column++) ...[
              if (column > 0) SizedBox(width: narrow ? TjSpace.xs : TjSpace.md),
              Expanded(
                child: _LineCell(
                  group: group,
                  proxy: _proxyAt(index, column),
                  residential: residential,
                  rowHeight: rowHeight,
                  compact: compact,
                  narrow: narrow,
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
    required this.rowHeight,
    required this.compact,
    required this.narrow,
    required this.first,
    required this.last,
  });

  final Group group;
  final Proxy? proxy;
  final bool residential;
  final double rowHeight;
  final bool compact;
  final bool narrow;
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
              _LineRow(
                group: group,
                proxy: proxy,
                residential: residential,
                rowHeight: rowHeight,
                compact: compact,
                narrow: narrow,
              ),
              if (!last)
                TjSectionDivider(
                  startInset: narrow
                      ? TjSpace.xs
                      : TjSpace.sm + 34 + TjSpace.sm,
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
    required this.rowHeight,
    required this.compact,
    required this.narrow,
  });

  final Group group;
  final Proxy proxy;
  final bool residential;
  final double rowHeight;
  final bool compact;
  final bool narrow;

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
    final running = ref.watch(isStartProvider);
    return TjLineRow(
      key: ValueKey('${group.name}:${proxy.name}'),
      height: rowHeight,
      compact: compact,
      narrow: narrow,
      regionCode: region.code ?? '--',
      name: region.name,
      tags: tags,
      delayMs: delay,
      timeout: delay != null && delay < 0,
      testing: phase != null,
      selected: selected,
      action: running && !narrow
          ? Tooltip(
              message: l10n.ipPureCheck,
              child: PressRegion(
                shape: AppShape.full,
                overlay: PressRegion.hoverOverlay,
                onTap: () => showNodeIpPureSheet(
                  context,
                  proxyName: proxy.name,
                  displayName: region.name,
                ),
                child: Padding(
                  padding: const EdgeInsets.all(6),
                  child: GlyphIcon(
                    AppGlyphs.verified,
                    size: 16,
                    color: context.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
            )
          : null,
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
  SelectionVerdict.untouched => '',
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
