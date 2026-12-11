import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/enum/enum.dart';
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
  var _searching = false;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _closeAll() async {
    await globalState.safeRun(
      () => ref.read(coreHandlerProvider).closeConnections(),
      title: 'close connections',
    );
  }

  @override
  Widget build(BuildContext context) {
    final selected = ref.watch(activityTabProvider);
    final l10n = context.appLocalizations;
    final gutter = TjSpace.pageGutter(context);
    return ColoredBox(
      color: SurfaceLevel.page.colorOf(context.colorScheme),
      child: Column(
        children: [
          TjPageHeader(
            title: '${l10n.settings} / ${l10n.businessActivity}',
            actions: [
              IconButton(
                tooltip: l10n.search,
                onPressed: () => setState(() => _searching = !_searching),
                icon: const GlyphIcon(AppGlyphs.search),
              ),
              if (selected == ActivityTab.connections)
                TjButton.secondary(
                  label: l10n.disconnectAll,
                  icon: const GlyphIcon(AppGlyphs.close),
                  onPressed: _closeAll,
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
                  items: [
                    BusinessSegment(
                      value: ActivityTab.connections,
                      label: l10n.connectionsAndRequests,
                    ),
                    BusinessSegment(
                      value: ActivityTab.logs,
                      label: l10n.businessToolsRuntimeLogs,
                    ),
                    BusinessSegment(
                      value: ActivityTab.dns,
                      label: l10n.dnsQueries,
                    ),
                  ],
                  selected: selected,
                  height: 30,
                  expand: true,
                  onSelected: (tab) =>
                      ref.read(activityTabProvider.notifier).select(tab),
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
              child: SearchField(
                autofocus: true,
                hintText: l10n.search,
                onChanged: (value) => _search.value = value,
              ),
            ),
          const SizedBox(height: TjSpace.xs),
          Expanded(
            child: TopInsetScope(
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
                      child: const LogsView(embedded: true),
                    ),
                    TickerMode(
                      enabled: selected == ActivityTab.dns,
                      child: const DnsQueriesView(embedded: true),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
