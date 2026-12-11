import 'dart:async';

import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/common/service_probe.dart';
import 'package:fl_clash/common/tianji_api.dart';
import 'package:fl_clash/common/window_drag_area.dart';
import 'package:fl_clash/core/residential.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/features/ip_quality/ippure_sheet.dart';
import 'package:fl_clash/models/models.dart';
import 'package:fl_clash/providers/dashboard_lines.dart';
import 'package:fl_clash/providers/outbound_ip.dart';
import 'package:fl_clash/providers/providers.dart';
import 'package:fl_clash/providers/selection_check.dart';
import 'package:fl_clash/providers/selection_verification.dart';
import 'package:fl_clash/ui/business_style.dart';
import 'package:fl_clash/ui/feedback/feedback.dart';
import 'package:fl_clash/ui/icons/icons.dart';
import 'package:fl_clash/ui/tj/tj.dart';
import 'package:fl_clash/views/config/providers.dart';
import 'package:fl_clash/views/proxies/card.dart';
import 'package:fl_clash/views/proxies/custom_routing/custom_routing_entry.dart';
import 'package:fl_clash/views/proxies/custom_routing/custom_routing_view.dart';
import 'package:fl_clash/widgets/widgets.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

const double _headerIconSize = 18;
const double _headerButtonSize = 36;
const double _panelRowHeight = 52;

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

  void _selectGroup(String name, {bool userInitiated = true}) {
    _pendingGroup = null;
    ref.read(proxiesActionProvider.notifier).updateCurrentGroupName(name);
    if (!userInitiated) return;
    final group = ref.read(groupsProvider).getGroup(name);
    if (group != null && group.type.isComputedSelected) {
      unawaited(
        ref.read(proxiesActionProvider.notifier).activateGroupInParent(name),
      );
    }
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
      _selectGroup(name, userInitiated: false);
    });
  }

  Widget _customRoutingCard() => CustomRoutingEntryCard(
    network: ref.watch(networkSettingProvider),
    onTap: () => BaseNavigator.push(context, const CustomRoutingView()),
  );

  @override
  Widget build(BuildContext context) {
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
    return LayoutBuilder(
      builder: (context, constraints) {
        final desktop = constraints.maxWidth > 760;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _LinesHeader(
              desktop: desktop,
              searchController: _searchController,
              searchFocusNode: _searchFocusNode,
              searchOpen: _searchOpen,
              onToggleSearch: _toggleSearch,
              onQueryChanged: _setQuery,
              groupName: selected?.name,
            ),
            Expanded(
              child: selected == null
                  ? _EmptyBody(
                      desktop: desktop,
                      customRoutingCard: _customRoutingCard(),
                    )
                  : desktop
                  ? _desktopBody(
                      context,
                      groups: allGroups,
                      filtered: filtered,
                      selected: selected,
                      proxies: proxies,
                      query: query,
                    )
                  : _mobileBody(
                      context,
                      groups: allGroups,
                      filtered: filtered,
                      selected: selected,
                      proxies: proxies,
                      query: query,
                    ),
            ),
          ],
        );
      },
    );
  }

  List<({Group group, Proxy proxy})> _searchHits(
    List<Group> groups,
    List<Group> filtered,
  ) {
    final matches = {for (final group in filtered) group.name: group};
    final seen = <String>{};
    final hits = <({Group group, Proxy proxy})>[];
    for (final group in groups) {
      final match = matches[group.name];
      if (match == null) continue;
      for (final proxy in match.all) {
        if (seen.add(proxy.name)) hits.add((group: group, proxy: proxy));
      }
    }
    return hits;
  }

  Widget _mobileBody(
    BuildContext context, {
    required List<Group> groups,
    required List<Group> filtered,
    required Group selected,
    required List<Proxy> proxies,
    required String query,
  }) {
    final l10n = context.appLocalizations;
    final hits = query.isEmpty
        ? const <({Group group, Proxy proxy})>[]
        : _searchHits(groups, filtered);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: _customRoutingCard(),
        ),
        _ExitNoticeBar(groupName: selected.name),
        if (_searchOpen)
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 0),
            child: CallbackShortcuts(
              bindings: {
                const SingleActivator(LogicalKeyboardKey.escape): _closeSearch,
              },
              child: _InlineSearchField(
                controller: _searchController,
                focusNode: _searchFocusNode,
                onChanged: _setQuery,
              ),
            ),
          ),
        if (query.isNotEmpty) ...[
          if (hits.isNotEmpty) _SearchResultCount(count: hits.length),
          Expanded(
            child: hits.isEmpty
                ? const _SearchNoMatch()
                : _SearchResultsView(hits: hits),
          ),
        ] else ...[
          const SizedBox(height: 10),
          SizedBox(
            height: 34,
            child: PrismListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              itemCount: groups.length,
              gap: 8,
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
          const SizedBox(height: 10),
          Expanded(
            child: CustomScrollView(
              key: ValueKey('business-lines:${selected.name}'),
              slivers: [
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: _GroupHeader(
                      group: selected,
                      groups: groups,
                      desktop: false,
                    ),
                  ),
                ),
                const SliverToBoxAdapter(child: SizedBox(height: 10)),
                if (proxies.isEmpty)
                  SliverFillRemaining(
                    hasScrollBody: false,
                    child: TjEmpty(
                      message: l10n.nullTip(l10n.proxies),
                      glyph: AppGlyphs.proxies,
                    ),
                  )
                else
                  _LineSliver(
                    group: selected,
                    proxies: proxies,
                    residential: selected.name == tianjiResidentialRootName,
                    columns: _columnsOf(context, desktop: false),
                    narrow: _columnsOf(context, desktop: false) >= 2,
                    gutter: 12,
                  ),
                SliverToBoxAdapter(
                  child: SizedBox(height: context.bottomInset + TjSpace.xxl),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  Widget _desktopBody(
    BuildContext context, {
    required List<Group> groups,
    required List<Group> filtered,
    required Group selected,
    required List<Proxy> proxies,
    required String query,
  }) {
    final l10n = context.appLocalizations;
    final columns = _columnsOf(context, desktop: true);
    final hits = query.isEmpty
        ? const <({Group group, Proxy proxy})>[]
        : _searchHits(groups, filtered);
    return Padding(
      padding: EdgeInsets.fromLTRB(32, 0, 32, context.bottomInset + TjSpace.xl),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: 220,
            child: _DesktopSidebar(
              groups: groups,
              selected: selected,
              onSelect: _selectGroup,
              customRoutingCard: _customRoutingCard(),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _ExitNoticeBar(groupName: selected.name, desktop: true),
                if (hits.isNotEmpty) _SearchResultCount(count: hits.length),
                if (query.isNotEmpty)
                  Expanded(
                    child: hits.isEmpty
                        ? const _SearchNoMatch()
                        : _SearchResultsView(
                            hits: hits,
                            columns: columns,
                            gutter: 0,
                          ),
                  )
                else ...[
                  _GroupHeader(group: selected, groups: groups, desktop: true),
                  const SizedBox(height: 10),
                  Expanded(
                    child: CustomScrollView(
                      key: ValueKey('business-lines:${selected.name}'),
                      slivers: [
                        if (proxies.isEmpty)
                          SliverFillRemaining(
                            hasScrollBody: false,
                            child: TjEmpty(
                              message: l10n.nullTip(l10n.proxies),
                              glyph: AppGlyphs.proxies,
                            ),
                          )
                        else
                          _LineSliver(
                            group: selected,
                            proxies: proxies,
                            residential:
                                selected.name == tianjiResidentialRootName,
                            columns: columns,
                            narrow: false,
                            gutter: 0,
                          ),
                        const SliverToBoxAdapter(child: SizedBox(height: 28)),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  int _columnsOf(BuildContext context, {required bool desktop}) {
    final maxColumns = desktop ? 3 : 2;
    final savedColumns = ref.watch(
      proxiesStyleSettingProvider.select((state) => state.businessLineColumns),
    );
    final autoColumns = desktop ? 2 : 1;
    return savedColumns == 0 ? autoColumns : savedColumns.clamp(1, maxColumns);
  }
}

class _InlineSearchField extends StatelessWidget {
  const _InlineSearchField({
    required this.controller,
    required this.focusNode,
    required this.onChanged,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;
    final shape = AppShape.all(14);
    return ListenableBuilder(
      listenable: focusNode,
      builder: (_, _) => DecoratedBox(
        decoration: ShapeDecoration(
          color: context.raisedSurfaceLevel.colorOf(scheme),
          shape: shape,
          shadows: TjElevation.card(context),
        ),
        child: SizedBox(
          height: 44,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            child: Row(
              children: [
                GlyphIcon(
                  AppGlyphs.search,
                  size: 17,
                  color: scheme.onSurfaceVariant,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TextField(
                    controller: controller,
                    focusNode: focusNode,
                    autofocus: true,
                    maxLines: 1,
                    textAlignVertical: TextAlignVertical.center,
                    style: AppTextStyle.custom(
                      context,
                      size: 15,
                      leading: 20,
                    ).copyWith(color: scheme.onSurface),
                    onChanged: onChanged,
                    decoration: InputDecoration.collapsed(
                      hintText: controller.text.isEmpty
                          ? context.appLocalizations.businessSearchHint
                          : null,
                      hintStyle: AppTextStyle.custom(
                        context,
                        size: 15,
                        leading: 20,
                      ).copyWith(color: scheme.onSurfaceVariant),
                    ),
                  ),
                ),
                if (!context.isMobileView && focusNode.hasFocus) ...[
                  const SizedBox(width: 8),
                  Text(
                    context.appLocalizations.businessSearchEscClose,
                    maxLines: 1,
                    style: AppTextStyle.custom(
                      context,
                      size: 12,
                      leading: 16,
                    ).copyWith(color: scheme.onSurfaceVariant),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SearchResultCount extends StatelessWidget {
  const _SearchResultCount({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
      child: Text(
        context.appLocalizations.businessSearchResultCount(count),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: AppTextStyle.custom(
          context,
          size: 12,
          leading: 16,
        ).copyWith(color: context.colorScheme.onSurfaceVariant),
      ),
    );
  }
}

class _SearchResultsView extends ConsumerWidget {
  const _SearchResultsView({
    required this.hits,
    this.columns = 1,
    this.gutter = 12,
  });

  final List<({Group group, Proxy proxy})> hits;
  final int columns;
  final double gutter;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cardType = ref.watch(
      proxiesStyleSettingProvider.select((state) => state.cardType),
    );
    final rowHeight = switch (cardType) {
      ProxyCardType.loose => 76.0,
      ProxyCardType.standard => 64.0,
      ProxyCardType.compact => 52.0,
    };
    final compact = cardType == ProxyCardType.compact;
    final narrow = columns >= 2;
    final rows = (hits.length + columns - 1) ~/ columns;
    return CustomScrollView(
      key: const ValueKey('business-lines-search-results'),
      slivers: [
        SliverPadding(
          padding: EdgeInsets.fromLTRB(gutter, 8, gutter, 0),
          sliver: SliverPrismList(
            itemCount: rows,
            estimatedItemExtent: rowHeight + 8,
            itemBuilder: (context, index) => Padding(
              padding: EdgeInsets.only(bottom: index == rows - 1 ? 0 : 8),
              child: SizedBox(
                height: rowHeight,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (var column = 0; column < columns; column++) ...[
                      if (column > 0) const SizedBox(width: 8),
                      Expanded(
                        child: _searchCell(
                          index * columns + column,
                          rowHeight,
                          compact,
                          narrow,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
        const SliverToBoxAdapter(child: _SearchFilterHint()),
        SliverToBoxAdapter(
          child: SizedBox(height: context.bottomInset + TjSpace.xxl),
        ),
      ],
    );
  }

  Widget _searchCell(int index, double rowHeight, bool compact, bool narrow) {
    if (index >= hits.length) return const SizedBox.shrink();
    final hit = hits[index];
    return _LineRow(
      group: hit.group,
      proxy: hit.proxy,
      residential: hit.group.name == tianjiResidentialRootName,
      rowHeight: rowHeight,
      compact: compact,
      narrow: narrow,
    );
  }
}

class _SearchNoMatch extends StatelessWidget {
  const _SearchNoMatch();

  @override
  Widget build(BuildContext context) {
    final l10n = context.appLocalizations;
    final scheme = context.colorScheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.only(bottom: 80),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox.square(
              dimension: 64,
              child: DecoratedBox(
                decoration: ShapeDecoration(
                  color: SurfaceLevel.inset.colorOf(scheme),
                  shape: AppShape.full,
                ),
                child: Center(
                  child: GlyphIcon(
                    AppGlyphs.search,
                    size: 28,
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 10),
            Text(
              l10n.noSearchResults,
              textAlign: TextAlign.center,
              style: AppTextStyle.custom(
                context,
                size: 16,
                leading: 22,
                weight: FontWeight.w600,
              ).copyWith(color: scheme.onSurface),
            ),
            const SizedBox(height: 10),
            Text(
              l10n.businessSearchNoMatchHint,
              textAlign: TextAlign.center,
              style: AppTextStyle.custom(
                context,
                size: 13,
                leading: 18,
              ).copyWith(color: scheme.onSurfaceVariant),
            ),
          ],
        ),
      ),
    );
  }
}

class _SearchFilterHint extends StatelessWidget {
  const _SearchFilterHint();

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 18, 12, 18),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          GlyphIcon(AppGlyphs.search, size: 26, color: scheme.onSurfaceVariant),
          const SizedBox(height: 6),
          Text(
            context.appLocalizations.businessSearchFilterHint,
            textAlign: TextAlign.center,
            style: AppTextStyle.custom(
              context,
              size: 13,
              leading: 18,
            ).copyWith(color: scheme.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}

class _LinesHeader extends StatelessWidget {
  const _LinesHeader({
    required this.desktop,
    required this.searchController,
    required this.searchFocusNode,
    required this.searchOpen,
    required this.onToggleSearch,
    required this.onQueryChanged,
    required this.groupName,
  });

  final bool desktop;
  final TextEditingController searchController;
  final FocusNode searchFocusNode;
  final bool searchOpen;
  final VoidCallback onToggleSearch;
  final ValueChanged<String> onQueryChanged;
  final String? groupName;

  @override
  Widget build(BuildContext context) {
    final l10n = context.appLocalizations;
    final canPop = Navigator.maybeOf(context)?.canPop() ?? false;
    final top = TjPageToolbar.topOf(context);
    final gutter = desktop ? 32.0 : 12.0;
    final titleStyle = AppTextStyle.custom(
      context,
      size: desktop ? 22 : 26,
      leading: desktop ? 28 : 32,
      weight: FontWeight.w700,
    ).copyWith(color: context.colorScheme.onSurface);
    return MacOSWindowDragArea(
      enabled: MacOSStyle.of(context),
      child: Padding(
        padding: EdgeInsets.fromLTRB(gutter, top, gutter, desktop ? 16 : 8),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 40),
          child: Row(
            children: [
              if (canPop) ...[
                TjBackButton(onPressed: () => context.safeNestedPop()),
                const SizedBox(width: TjSpace.xxs),
              ],
              Expanded(
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: desktop ? 0 : 4),
                  child: Text(
                    l10n.businessLines,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: titleStyle,
                  ),
                ),
              ),
              if (desktop)
                _DesktopSearchField(
                  controller: searchController,
                  focusNode: searchFocusNode,
                  onChanged: onQueryChanged,
                )
              else
                _HeaderIconButton(
                  tooltip: searchOpen ? l10n.close : l10n.search,
                  onPressed: onToggleSearch,
                  icon: GlyphIcon(
                    searchOpen ? AppGlyphs.close : AppGlyphs.search,
                    size: _headerIconSize,
                    color: context.colorScheme.onSurfaceVariant,
                  ),
                ),
              SizedBox(width: desktop ? 12 : 8),
              _DelayTestAction(desktop: desktop, groupName: groupName),
            ],
          ),
        ),
      ),
    );
  }
}

class _DesktopSearchField extends StatelessWidget {
  const _DesktopSearchField({
    required this.controller,
    required this.focusNode,
    required this.onChanged,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;
    final shape = AppShape.all(12);
    return SizedBox(
      width: 240,
      height: 36,
      child: DecoratedBox(
        decoration: ShapeDecoration(
          color: context.raisedSurfaceLevel.colorOf(scheme),
          shape: shape,
          shadows: TjElevation.card(context),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Row(
            children: [
              GlyphIcon(
                AppGlyphs.search,
                size: 16,
                color: scheme.onSurfaceVariant,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: TextField(
                  controller: controller,
                  focusNode: focusNode,
                  maxLines: 1,
                  textAlignVertical: TextAlignVertical.center,
                  style: AppTextStyle.custom(
                    context,
                    size: 13,
                    leading: 18,
                  ).copyWith(color: scheme.onSurface),
                  onChanged: onChanged,
                  decoration: InputDecoration.collapsed(
                    hintText: context.appLocalizations.businessSearchHint,
                    hintStyle: AppTextStyle.custom(
                      context,
                      size: 13,
                      leading: 18,
                    ).copyWith(color: scheme.onSurfaceVariant),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HeaderIconButton extends StatelessWidget {
  const _HeaderIconButton({
    required this.tooltip,
    required this.onPressed,
    required this.icon,
  });

  final String tooltip;
  final VoidCallback? onPressed;
  final Widget icon;

  @override
  Widget build(BuildContext context) {
    final shape = AppShape.all(12);
    return Tooltip(
      message: tooltip,
      child: Semantics(
        button: true,
        label: tooltip,
        child: DecoratedBox(
          decoration: ShapeDecoration(
            color: context.raisedSurfaceLevel.colorOf(context.colorScheme),
            shape: shape,
            shadows: TjElevation.card(context),
          ),
          child: PressSurface(
            fill: Colors.transparent,
            shape: shape,
            onPressed: onPressed,
            child: SizedBox.square(
              dimension: _headerButtonSize,
              child: Center(child: icon),
            ),
          ),
        ),
      ),
    );
  }
}

class _DelayTestAction extends ConsumerWidget {
  const _DelayTestAction({required this.desktop, required this.groupName});

  final bool desktop;
  final String? groupName;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.appLocalizations;
    final testing = ref.watch(currentGroupDelayTestingProvider);
    final name = groupName;
    final onPressed = name == null || testing
        ? null
        : () =>
              ref.read(proxiesActionProvider.notifier).delayTestPageGroup(name);
    final shape = AppShape.all(12);
    final button = DecoratedBox(
      decoration: ShapeDecoration(
        color: context.raisedSurfaceLevel.colorOf(context.colorScheme),
        shape: shape,
        shadows: TjElevation.card(context),
      ),
      child: PressSurface(
        fill: Colors.transparent,
        shape: shape,
        onPressed: onPressed,
        child: SizedBox(
          height: _headerButtonSize,
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: desktop ? 12 : 0),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                TestingBolt(
                  testing: testing,
                  size: desktop ? 16 : _headerIconSize,
                  color: context.colorScheme.onSurfaceVariant,
                ),
                if (desktop) ...[
                  const SizedBox(width: 6),
                  Text(
                    l10n.businessDelayTestShort,
                    style: AppTextStyle.custom(
                      context,
                      size: 13,
                      leading: 18,
                    ).copyWith(color: context.colorScheme.onSurface),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
    final sized = desktop
        ? button
        : SizedBox.square(dimension: _headerButtonSize, child: button);
    return Tooltip(
      message: l10n.delayTest,
      child: Semantics(button: true, label: l10n.delayTest, child: sized),
    );
  }
}

class _GroupHeader extends StatelessWidget {
  const _GroupHeader({
    required this.group,
    required this.groups,
    required this.desktop,
  });

  final Group group;
  final List<Group> groups;
  final bool desktop;

  @override
  Widget build(BuildContext context) {
    final countStyle = TjText.footnote(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 4, 0, 0),
      child: Row(
        children: [
          Expanded(
            child: Text.rich(
              TextSpan(
                text: _cleanGroupName(group.name),
                style: TjText.title2(context),
                children: [
                  TextSpan(text: '  ${group.all.length}', style: countStyle),
                ],
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(width: TjSpace.xs),
          const _SortButton(),
          const SizedBox(width: TjSpace.xs),
          _MoreButton(groups: groups, desktop: desktop),
        ],
      ),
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
    return _PanelPill(
      onPressed: () => ref
          .read(proxiesStyleSettingProvider.notifier)
          .update(
            (state) => state.copyWith(
              sortType: byDelay ? ProxiesSortType.none : ProxiesSortType.delay,
            ),
          ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          GlyphIcon(
            AppGlyphs.sort,
            size: 14,
            color: context.colorScheme.onSurfaceVariant,
          ),
          const SizedBox(width: 4),
          Text(
            byDelay
                ? context.appLocalizations.businessSortDelay
                : context.appLocalizations.businessSortDefault,
            style: AppTextStyle.custom(
              context,
              size: 12.5,
              leading: 18,
            ).copyWith(color: context.colorScheme.onSurface),
          ),
        ],
      ),
    );
  }
}

class _PanelPill extends StatelessWidget {
  const _PanelPill({
    required this.onPressed,
    required this.child,
    this.circle = false,
  });

  final VoidCallback onPressed;
  final Widget child;
  final bool circle;

  @override
  Widget build(BuildContext context) {
    const shape = AppShape.full;
    return PressSurface(
      fill: SurfaceLevel.block.colorOf(context.colorScheme),
      shape: shape,
      onPressed: onPressed,
      child: SizedBox(
        height: 30,
        child: circle
            ? SizedBox.square(dimension: 30, child: Center(child: child))
            : Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                child: Center(child: child),
              ),
      ),
    );
  }
}

class _MoreButton extends ConsumerWidget {
  const _MoreButton({required this.groups, required this.desktop});

  final List<Group> groups;
  final bool desktop;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.appLocalizations;
    final button = _PanelPill(
      circle: true,
      onPressed: desktop ? () {} : () => _showLineLayoutSheet(context),
      child: GlyphIcon(
        AppGlyphs.moreHorizontal,
        size: 16,
        color: context.colorScheme.onSurfaceVariant,
      ),
    );
    if (!desktop) {
      return Tooltip(message: l10n.more, child: button);
    }
    return PopupAnchor(
      targetBuilder: (open) => Tooltip(
        message: l10n.more,
        child: _PanelPill(
          circle: true,
          onPressed: open,
          child: GlyphIcon(
            AppGlyphs.moreHorizontal,
            size: 16,
            color: context.colorScheme.onSurfaceVariant,
          ),
        ),
      ),
      popupBuilder: (popupContext) => _LinesDesktopMenu(
        showGroupOrder: groups.length > 1,
        onLayout: () {
          Navigator.of(popupContext).maybePop();
          unawaited(_showLineLayoutSheet(context));
        },
        onGroupOrder: () {
          Navigator.of(popupContext).maybePop();
          unawaited(_showGroupOrderSheet(context));
        },
        onProviders: () {
          Navigator.of(popupContext).maybePop();
          BaseNavigator.push<void>(context, const ClashProvidersView());
        },
      ),
    );
  }
}

class _LinesDesktopMenu extends StatelessWidget {
  const _LinesDesktopMenu({
    required this.showGroupOrder,
    required this.onLayout,
    required this.onGroupOrder,
    required this.onProviders,
  });

  final bool showGroupOrder;
  final VoidCallback onLayout;
  final VoidCallback onGroupOrder;
  final VoidCallback onProviders;

  @override
  Widget build(BuildContext context) {
    final l10n = context.appLocalizations;
    final scheme = context.colorScheme;
    return SizedBox(
      key: const ValueKey('business-lines-desktop-menu'),
      width: 220,
      child: DecoratedBox(
        decoration: ShapeDecoration(
          color: context.raisedSurfaceLevel.colorOf(scheme),
          shape: AppShape.all(16),
          shadows: [
            ...TjElevation.edge(context),
            BoxShadow(
              color: scheme.brightness == Brightness.dark
                  ? const Color(0x66000000)
                  : const Color(0x2E0E1726),
              offset: const Offset(0, 12),
              blurRadius: 32,
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(6),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _LinesMenuItem(
                glyph: AppGlyphs.dashboard,
                label: l10n.businessLineLayoutTitle,
                onTap: onLayout,
              ),
              if (showGroupOrder)
                _LinesMenuItem(
                  glyph: AppGlyphs.dragHandle,
                  label: l10n.businessLineGroupOrder,
                  onTap: onGroupOrder,
                ),
              _LinesMenuItem(
                glyph: AppGlyphs.resources,
                label: l10n.businessProvidersTitle,
                onTap: onProviders,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LinesMenuItem extends StatelessWidget {
  const _LinesMenuItem({
    required this.glyph,
    required this.label,
    required this.onTap,
  });

  final Glyph glyph;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;
    return PressSurface(
      fill: Colors.transparent,
      shape: AppShape.all(10),
      onPressed: onTap,
      child: SizedBox(
        height: 38,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10),
          child: Row(
            children: [
              GlyphIcon(glyph, size: 16, color: scheme.onSurfaceVariant),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyle.custom(
                    context,
                    size: 13.5,
                    leading: 18,
                  ).copyWith(color: scheme.onSurface),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

Future<void> _showLineLayoutSheet(BuildContext context) {
  return showSheet<void>(
    context: context,
    builder: (_) => _LineLayoutSheet(pageContext: context),
  );
}

class _LineLayoutSheet extends ConsumerWidget {
  const _LineLayoutSheet({required this.pageContext});

  final BuildContext pageContext;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.appLocalizations;
    final style = ref.watch(proxiesStyleSettingProvider);
    final notifier = ref.read(proxiesStyleSettingProvider.notifier);
    final columnOptions = [
      (0, l10n.businessLineColumnsAuto),
      (1, l10n.businessLineColumnsOne),
      (2, l10n.businessLineColumnsTwo),
    ];
    return SizedBox(
      height: 430,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 14,
          children: [
            const Center(child: _PanelHandle()),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      l10n.businessLineLayoutTitle,
                      style: TjText.title2(context),
                    ),
                  ),
                  _PanelPill(
                    circle: true,
                    onPressed: () => Navigator.of(context).maybePop(),
                    child: GlyphIcon(
                      AppGlyphs.close,
                      size: 15,
                      color: context.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Text(
                l10n.businessProxyCardDensity,
                style: TjText.footnote(context),
              ),
            ),
            _SegmentedControl<ProxyCardType>(
              value: style.cardType,
              options: [
                for (final type in ProxyCardType.values) (type, type.label),
              ],
              onChanged: (type) =>
                  notifier.update((state) => state.copyWith(cardType: type)),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Text(
                l10n.businessLineColumnsTitle,
                style: TjText.footnote(context),
              ),
            ),
            _SegmentedControl<int>(
              value: style.businessLineColumns,
              options: columnOptions,
              onChanged: (value) => notifier.update(
                (state) => state.copyWith(businessLineColumns: value),
              ),
            ),
            _LinePanelList(
              onGroupOrder: () {
                Navigator.of(context).maybePop();
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  if (pageContext.mounted) {
                    unawaited(_showGroupOrderSheet(pageContext));
                  }
                });
              },
              onProviders: () {
                Navigator.of(context).maybePop();
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  if (pageContext.mounted) {
                    BaseNavigator.push<void>(
                      pageContext,
                      const ClashProvidersView(),
                    );
                  }
                });
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _PanelHandle extends StatelessWidget {
  const _PanelHandle();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 36,
      height: 5,
      child: DecoratedBox(
        decoration: ShapeDecoration(
          color: context.colorScheme.onSurfaceVariant.withValues(alpha: 0.35),
          shape: AppShape.full,
        ),
      ),
    );
  }
}

class _SegmentedControl<T> extends StatelessWidget {
  const _SegmentedControl({
    required this.value,
    required this.options,
    required this.onChanged,
  });

  final T value;
  final List<(T, String)> options;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;
    return DecoratedBox(
      decoration: ShapeDecoration(
        color: SurfaceLevel.block.colorOf(scheme),
        shape: AppShape.all(13),
      ),
      child: Padding(
        padding: const EdgeInsets.all(3),
        child: Row(
          children: [
            for (final (option, label) in options)
              Expanded(
                child: _Segment(
                  label: label,
                  selected: option == value,
                  onPressed: () => onChanged(option),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _Segment extends StatelessWidget {
  const _Segment({
    required this.label,
    required this.selected,
    required this.onPressed,
  });

  final String label;
  final bool selected;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;
    final shape = AppShape.all(10);
    return DecoratedBox(
      decoration: ShapeDecoration(
        color: selected
            ? context.raisedSurfaceLevel.colorOf(scheme)
            : Colors.transparent,
        shape: shape,
        shadows: selected ? TjElevation.control(context) : null,
      ),
      child: PressSurface(
        fill: Colors.transparent,
        shape: shape,
        onPressed: onPressed,
        child: SizedBox(
          height: 30,
          child: Center(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style:
                  AppTextStyle.custom(
                    context,
                    size: 13,
                    leading: 18,
                    weight: selected ? FontWeight.w600 : FontWeight.w400,
                  ).copyWith(
                    color: selected
                        ? scheme.onSurface
                        : scheme.onSurfaceVariant,
                  ),
            ),
          ),
        ),
      ),
    );
  }
}

class _LinePanelList extends StatelessWidget {
  const _LinePanelList({required this.onGroupOrder, required this.onProviders});

  final VoidCallback onGroupOrder;
  final VoidCallback onProviders;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;
    return DecoratedBox(
      decoration: ShapeDecoration(
        color: context.raisedSurfaceLevel.colorOf(scheme),
        shape: AppShape.lg,
        shadows: TjElevation.card(context),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _PanelNavRow(
            glyph: AppGlyphs.dragHandle,
            label: context.appLocalizations.businessLineGroupOrder,
            onTap: onGroupOrder,
          ),
          const TjSectionDivider(startInset: 0),
          _PanelNavRow(
            glyph: AppGlyphs.dashboard,
            label: context.appLocalizations.businessProvidersTitle,
            onTap: onProviders,
          ),
        ],
      ),
    );
  }
}

class _PanelNavRow extends StatelessWidget {
  const _PanelNavRow({
    required this.glyph,
    required this.label,
    required this.onTap,
  });

  final Glyph glyph;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;
    return PressSurface(
      fill: Colors.transparent,
      shape: AppShape.all(10),
      onPressed: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: _panelRowHeight),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          child: Row(
            children: [
              SizedBox.square(
                dimension: 30,
                child: DecoratedBox(
                  decoration: ShapeDecoration(
                    color: SurfaceLevel.inset.colorOf(scheme),
                    shape: AppShape.all(9),
                  ),
                  child: Center(
                    child: GlyphIcon(
                      glyph,
                      size: 17,
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: TjSpace.sm),
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyle.custom(
                    context,
                    size: 15,
                    leading: 20,
                  ).copyWith(color: scheme.onSurface),
                ),
              ),
              const SizedBox(width: 6),
              GlyphIcon(
                AppGlyphs.chevronForward,
                size: 16,
                color: scheme.onSurfaceVariant,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DesktopSidebar extends StatelessWidget {
  const _DesktopSidebar({
    required this.groups,
    required this.selected,
    required this.onSelect,
    required this.customRoutingCard,
  });

  final List<Group> groups;
  final Group selected;
  final ValueChanged<String> onSelect;
  final Widget customRoutingCard;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 10,
        children: [
          customRoutingCard,
          _DesktopGroupCard(
            groups: groups,
            selected: selected,
            onSelect: onSelect,
          ),
        ],
      ),
    );
  }
}

class _DesktopGroupCard extends StatelessWidget {
  const _DesktopGroupCard({
    required this.groups,
    required this.selected,
    required this.onSelect,
  });

  final List<Group> groups;
  final Group selected;
  final ValueChanged<String> onSelect;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;
    return DecoratedBox(
      decoration: ShapeDecoration(
        color: context.raisedSurfaceLevel.colorOf(scheme),
        shape: AppShape.lg,
        shadows: TjElevation.card(context),
      ),
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 2,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
              child: Text(
                context.appLocalizations.businessGroupHeader,
                style: AppTextStyle.custom(
                  context,
                  size: 12,
                  leading: 16,
                  weight: FontWeight.w500,
                ).copyWith(color: scheme.onSurfaceVariant),
              ),
            ),
            for (final group in groups)
              _DesktopGroupRow(
                key: ValueKey('business-group-row:${group.name}'),
                group: group,
                selected: group.name == selected.name,
                onTap: () => onSelect(group.name),
              ),
          ],
        ),
      ),
    );
  }
}

class _DesktopGroupRow extends StatelessWidget {
  const _DesktopGroupRow({
    super.key,
    required this.group,
    required this.selected,
    required this.onTap,
  });

  final Group group;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;
    final shape = AppShape.all(10);
    return PressSurface(
      fill: selected ? accentSoftOf(scheme) : Colors.transparent,
      shape: shape,
      onPressed: onTap,
      child: SizedBox(
        height: 38,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  _cleanGroupName(group.name),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyle.custom(
                    context,
                    size: 13.5,
                    leading: 18,
                    weight: selected ? FontWeight.w600 : FontWeight.w400,
                  ).copyWith(color: scheme.onSurface),
                ),
              ),
              const SizedBox(width: 10),
              Text(
                '${group.all.length}',
                style: AppTextStyle.custom(
                  context,
                  size: 12,
                  leading: 16,
                ).copyWith(color: scheme.onSurfaceVariant),
              ),
              const SizedBox(width: 6),
              SizedBox(
                width: 18,
                height: 18,
                child: selected
                    ? BusinessSelectionBadge(
                        size: 18,
                        outlineColor: scheme.primary,
                      )
                    : null,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EmptyBody extends StatelessWidget {
  const _EmptyBody({required this.desktop, required this.customRoutingCard});

  final bool desktop;
  final Widget customRoutingCard;

  @override
  Widget build(BuildContext context) {
    final l10n = context.appLocalizations;
    final empty = TjEmpty(
      message: l10n.nullTip(l10n.proxies),
      glyph: AppGlyphs.proxies,
    );
    if (!desktop) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: customRoutingCard,
          ),
          Expanded(child: empty),
        ],
      );
    }
    return Padding(
      padding: const EdgeInsets.fromLTRB(32, 0, 32, 28),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(width: 220, child: customRoutingCard),
          const SizedBox(width: 16),
          Expanded(child: empty),
        ],
      ),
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

class _ExitNoticeBar extends ConsumerWidget {
  const _ExitNoticeBar({required this.groupName, this.desktop = false});

  final String groupName;
  final bool desktop;

  ({String actual, String expected})? _mismatch(WidgetRef ref) {
    final recorded = ref
        .watch(selectionCheckProvider.notifier)
        .egressMismatchCountries;
    if (recorded != null) return recorded;
    final info = ref.watch(
      outboundIpProbeProvider.select(
        (state) => state.entryOf(routedOutbound).value,
      ),
    );
    final actual = info?.exit?.countryCode ?? info?.countryCode;
    if (actual == null || actual.isEmpty) return null;
    final group = ref.watch(groupsProvider).getGroup(groupName);
    if (group == null) return null;
    final selected = ref.watch(selectedProxyNameProvider(groupName)) ?? '';
    final pick = group.type.isComputedSelected
        ? (group.realNow.isNotEmpty ? group.realNow : selected)
        : selected;
    if (pick.isEmpty) return null;
    final expected = ref
        .watch(tianjiNodeProvider(pick))
        ?.expectedExit
        ?.countryCode;
    if (expected == null || expected.isEmpty) return null;
    if (expected == actual) return null;
    return (actual: actual, expected: expected);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final verdict = ref.watch(selectionCheckProvider);
    final abnormal =
        verdict != SelectionVerdict.untouched &&
        verdict != SelectionVerdict.consistent &&
        verdict != SelectionVerdict.confirming &&
        verdict != SelectionVerdict.egressPending &&
        verdict != SelectionVerdict.unknownPending &&
        verdict != SelectionVerdict.unknown;
    if (!abnormal) return const SizedBox.shrink();
    final l10n = context.appLocalizations;
    final mismatch = verdict == SelectionVerdict.egressMismatch
        ? _mismatch(ref)
        : null;
    final message =
        verdict == SelectionVerdict.egressMismatch && mismatch != null
        ? l10n.businessExitMismatchNotice(
            localizedRegion(l10n, mismatch.expected),
            localizedRegion(l10n, mismatch.actual),
          )
        : _verdictSummary(verdict, context);
    final scheme = context.colorScheme;
    final foreground = BusinessPalette.warningForegroundFor(scheme.brightness);
    return Padding(
      padding: EdgeInsets.fromLTRB(desktop ? 0 : 12, 10, desktop ? 0 : 12, 0),
      child: Semantics(
        button: true,
        label: l10n.selectionRecheck,
        child: PressSurface(
          fill: BusinessPalette.warningContainerFor(scheme.brightness),
          shape: AppShape.all(14),
          onPressed: () => ref
              .read(outboundIpProbeProvider.notifier)
              .recheck(routedOutbound),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            child: Row(
              children: [
                GlyphIcon(AppGlyphs.warningCircle, size: 17, color: foreground),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    message,
                    style: AppTextStyle.custom(
                      context,
                      size: 13,
                      leading: 18,
                    ).copyWith(color: foreground),
                  ),
                ),
                const SizedBox(width: 10),
                Text(
                  l10n.selectionRecheck,
                  maxLines: 1,
                  style: AppTextStyle.custom(
                    context,
                    size: 13,
                    leading: 18,
                    weight: FontWeight.w600,
                  ).copyWith(color: foreground),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _LineSliver extends ConsumerWidget {
  const _LineSliver({
    required this.group,
    required this.proxies,
    required this.residential,
    required this.columns,
    required this.narrow,
    required this.gutter,
  });

  final Group group;
  final List<Proxy> proxies;
  final bool residential;
  final int columns;
  final bool narrow;
  final double gutter;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cardType = ref.watch(
      proxiesStyleSettingProvider.select((state) => state.cardType),
    );
    final rowHeight = switch (cardType) {
      ProxyCardType.loose => 76.0,
      ProxyCardType.standard => 64.0,
      ProxyCardType.compact => 52.0,
    };
    final compact = cardType == ProxyCardType.compact;
    final rows = (proxies.length + columns - 1) ~/ columns;
    return SliverPadding(
      padding: EdgeInsets.symmetric(horizontal: gutter),
      sliver: SliverPrismList(
        itemCount: rows,
        estimatedItemExtent: rowHeight + 8,
        itemBuilder: (context, index) => Padding(
          padding: EdgeInsets.only(bottom: index == rows - 1 ? 0 : 8),
          child: SizedBox(
            height: rowHeight,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (var column = 0; column < columns; column++) ...[
                  if (column > 0) const SizedBox(width: 8),
                  Expanded(
                    child: _LineCell(
                      group: group,
                      proxy: _proxyAt(index, column),
                      residential: residential,
                      rowHeight: rowHeight,
                      compact: compact,
                      narrow: narrow,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Proxy? _proxyAt(int row, int column) {
    final index = row * columns + column;
    return index < proxies.length ? proxies[index] : null;
  }
}

class _LineCell extends StatelessWidget {
  const _LineCell({
    required this.group,
    required this.proxy,
    required this.residential,
    required this.rowHeight,
    required this.compact,
    required this.narrow,
  });

  final Group group;
  final Proxy? proxy;
  final bool residential;
  final double rowHeight;
  final bool compact;
  final bool narrow;

  @override
  Widget build(BuildContext context) {
    final proxy = this.proxy;
    if (proxy == null) return const SizedBox.shrink();
    return _LineRow(
      group: group,
      proxy: proxy,
      residential: residential,
      rowHeight: rowHeight,
      compact: compact,
      narrow: narrow,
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
    final selectedName = ref.watch(selectedProxyNameProvider(group.name));
    final currentPick = group.type.isComputedSelected
        ? (group.realNow.isNotEmpty ? group.realNow : selectedName)
        : selectedName;
    final selected = currentPick == proxy.name;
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
      onTap: () => selectGroupProxy(
        ref,
        groupName: group.name,
        groupType: group.type,
        proxyName: proxy.name,
      ),
    );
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
    context.appLocalizations.businessExitKindMismatch,
  SelectionVerdict.egressAnomaly =>
    context.appLocalizations.businessExitAnomaly,
};
