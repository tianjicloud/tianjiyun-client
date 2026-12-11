import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/l10n/l10n.dart';
import 'package:fl_clash/models/models.dart';
import 'package:fl_clash/providers/providers.dart';
import 'package:fl_clash/state.dart';
import 'package:fl_clash/ui/icons/icons.dart';
import 'package:fl_clash/ui/tj/tj.dart';
import 'package:fl_clash/views/connection/requests.dart';
import 'package:fl_clash/views/dashboard/widgets/segmented.dart';
import 'package:fl_clash/views/dns_queries.dart';
import 'package:fl_clash/views/logs.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:prism_ui/prism_ui.dart';

class ActivityView extends ConsumerStatefulWidget {
  const ActivityView({super.key, @visibleForTesting this.connectionsReader});

  final Future<List<TrackerInfo>> Function()? connectionsReader;

  @override
  ConsumerState<ActivityView> createState() => _ActivityViewState();
}

class _ActivityViewState extends ConsumerState<ActivityView> {
  final _search = ValueNotifier('');
  final _exportSignal = ValueNotifier(0);
  var _searching = false;

  @override
  void dispose() {
    _search.dispose();
    _exportSignal.dispose();
    super.dispose();
  }

  Future<void> _closeAll() async {
    await globalState.safeRun(
      () => ref.read(coreHandlerProvider).closeConnections(),
      title: 'close connections',
    );
  }

  void _toggleSearch() {
    if (_searching) _search.value = '';
    setState(() => _searching = !_searching);
  }

  void _selectTab(ActivityTab tab) {
    _search.value = '';
    setState(() => _searching = false);
    ref.read(activityTabProvider.notifier).select(tab);
  }

  List<BusinessSegment<ActivityTab>> _segments(
    AppLocalizations l10n, {
    required bool mobile,
  }) {
    final logs = BusinessSegment(
      value: ActivityTab.logs,
      label: l10n.businessToolsRuntimeLogs,
    );
    final connections = BusinessSegment(
      value: ActivityTab.connections,
      label: l10n.connectionsAndRequests,
    );
    final dns = BusinessSegment(value: ActivityTab.dns, label: l10n.dnsQueries);
    return mobile ? [logs, connections, dns] : [connections, logs, dns];
  }

  Widget _content(ActivityTab selected, {required bool mobile}) {
    return TopInsetScope(
      inset: 0,
      child: FloatingBarScope(
        inset: 0,
        child: IndexedStack(
          index: selected.index,
          children: [
            TickerMode(
              enabled: selected == ActivityTab.connections,
              child: RequestsView(
                embedded: true,
                activityMode: true,
                externalSearch: _search,
                connectionsReader: widget.connectionsReader,
              ),
            ),
            TickerMode(
              enabled: selected == ActivityTab.logs,
              child: LogsView(
                embedded: true,
                externalSearch: _search,
                exportSignal: _exportSignal,
              ),
            ),
            TickerMode(
              enabled: selected == ActivityTab.dns,
              child: DnsQueriesView(embedded: true, externalSearch: _search),
            ),
          ],
        ),
      ),
    );
  }

  Widget _searchField(AppLocalizations l10n) => SearchField(
    autofocus: true,
    hintText: l10n.search,
    onChanged: (value) => _search.value = value,
  );

  Widget _buildMobile(BuildContext context, ActivityTab selected) {
    final l10n = context.appLocalizations;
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
              TjSubpageHeader(
                title: l10n.businessActivity,
                actions: [
                  TjHeaderAction(
                    glyph: AppGlyphs.search,
                    tooltip: l10n.search,
                    onPressed: _toggleSearch,
                  ),
                  if (selected == ActivityTab.logs)
                    TjHeaderAction(
                      glyph: AppGlyphs.export,
                      tooltip: l10n.exportShort,
                      onPressed: () => _exportSignal.value++,
                    )
                  else if (selected == ActivityTab.connections)
                    TjHeaderAction(
                      glyph: AppGlyphs.close,
                      tooltip: l10n.disconnectAll,
                      onPressed: _closeAll,
                    ),
                ],
              ),
              const SizedBox(height: TjDetailPage.groupGap),
              _PhoneSegments(
                items: _segments(l10n, mobile: true),
                selected: selected,
                onSelected: _selectTab,
              ),
              const SizedBox(height: TjDetailPage.groupGap),
              if (_searching) ...[
                _searchField(l10n),
                const SizedBox(height: TjDetailPage.groupGap),
              ],
              Expanded(
                child: BusinessPageStyle(
                  enabled: true,
                  child: _content(selected, mobile: true),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDesktop(BuildContext context, ActivityTab selected) {
    final l10n = context.appLocalizations;
    final gutter = TjSpace.pageGutter(context);
    final scheme = context.colorScheme;
    return ColoredBox(
      color: SurfaceLevel.page.colorOf(scheme),
      child: Column(
        children: [
          TjPageHeader(
            leading: Tooltip(
              message: UiLocalizations.of(context).back,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => context.safeNestedPop(),
                child: const SizedBox(
                  width: 20,
                  height: 28,
                  child: Center(child: GlyphIcon(AppGlyphs.chevronBack)),
                ),
              ),
            ),
            title: '${l10n.settings} / ${l10n.businessActivity}',
            titleStyle: AppTextStyle.custom(
              context,
              size: 22,
              leading: 28,
              weight: FontWeight.w700,
            ).copyWith(color: context.colorScheme.onSurface),
            actions: [
              TjHeaderAction(
                glyph: AppGlyphs.search,
                tooltip: l10n.search,
                onPressed: _toggleSearch,
              ),
              if (selected == ActivityTab.connections)
                TjButton.secondary(
                  label: l10n.disconnectAll,
                  size: TjButtonSize.small,
                  icon: const GlyphIcon(AppGlyphs.close),
                  onPressed: _closeAll,
                ),
              if (selected == ActivityTab.logs)
                TjHeaderAction(
                  glyph: AppGlyphs.export,
                  tooltip: l10n.exportShort,
                  onPressed: () => _exportSignal.value++,
                ),
            ],
          ),
          const SizedBox(height: TjSpace.xxs),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: gutter),
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: SizedBox(
                width: 420,
                child: BusinessSegmented<ActivityTab>(
                  items: _segments(l10n, mobile: false),
                  selected: selected,
                  height: 30,
                  expand: true,
                  onSelected: _selectTab,
                ),
              ),
            ),
          ),
          if (_searching)
            Padding(
              padding: EdgeInsets.fromLTRB(
                gutter,
                TjSpace.xs,
                gutter,
                TjSpace.xxs,
              ),
              child: _searchField(l10n),
            ),
          const SizedBox(height: TjSpace.xs),
          Expanded(child: _content(selected, mobile: false)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final selected = ref.watch(activityTabProvider);
    return context.isMobileView
        ? _buildMobile(context, selected)
        : _buildDesktop(context, selected);
  }
}

/// The phone's three-way switch: a rounded track with a raised card under the
/// chosen label.
class _PhoneSegments extends StatelessWidget {
  const _PhoneSegments({
    required this.items,
    required this.selected,
    required this.onSelected,
  });

  final List<BusinessSegment<ActivityTab>> items;
  final ActivityTab selected;
  final ValueChanged<ActivityTab> onSelected;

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
            for (final item in items)
              Expanded(
                child: PressRegion(
                  shape: AppShape.all(10),
                  overlay: PressRegion.hoverOverlay,
                  onTap: () => onSelected(item.value),
                  child: DecoratedBox(
                    decoration: ShapeDecoration(
                      color: item.value == selected
                          ? context.raisedSurfaceLevel.colorOf(scheme)
                          : null,
                      shape: AppShape.all(10),
                      shadows: item.value == selected
                          ? TjElevation.control(context)
                          : null,
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        vertical: 7,
                        horizontal: 10,
                      ),
                      child: Center(
                        child: Text(
                          item.label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: item.value == selected
                              ? TjText.footnoteStrong(context)
                              : TjText.footnote(context),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
