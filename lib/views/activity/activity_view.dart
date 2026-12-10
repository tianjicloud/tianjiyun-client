import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/providers/providers.dart';
import 'package:fl_clash/ui/tj/tj.dart';
import 'package:fl_clash/views/connection/requests.dart';
import 'package:fl_clash/views/dashboard/widgets/segmented.dart';
import 'package:fl_clash/views/dns_queries.dart';
import 'package:fl_clash/views/logs.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:prism_ui/prism_ui.dart';

class ActivityView extends ConsumerWidget {
  const ActivityView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selected = ref.watch(activityTabProvider);
    final l10n = context.appLocalizations;
    final gutter = TjSpace.pageGutter(context);
    return ColoredBox(
      color: SurfaceLevel.page.colorOf(context.colorScheme),
      child: Column(
        children: [
          TjPageHeader(title: l10n.businessActivity),
          const SizedBox(height: TjSpace.xxs),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: gutter),
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: BusinessSegmented<ActivityTab>(
                items: [
                  BusinessSegment(
                    value: ActivityTab.connections,
                    label: l10n.connections,
                  ),
                  BusinessSegment(value: ActivityTab.logs, label: l10n.logs),
                  BusinessSegment(
                    value: ActivityTab.dns,
                    label: l10n.dnsQueries,
                  ),
                ],
                selected: selected,
                height: 30,
                segmentPadding: 16,
                onSelected: (tab) =>
                    ref.read(activityTabProvider.notifier).select(tab),
              ),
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
                      child: const RequestsView(embedded: true),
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
