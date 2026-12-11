import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/ui/tj/tj.dart';
import 'package:fl_clash/ui/ui.dart';
import 'package:fl_clash/views/config/dns.dart';
import 'package:fl_clash/views/config/filters.dart';
import 'package:fl_clash/views/config/icon_sets.dart';
import 'package:fl_clash/views/config/mitm.dart';
import 'package:fl_clash/views/config/network.dart';
import 'package:fl_clash/views/config/providers.dart';
import 'package:fl_clash/views/config/scripts.dart';
import 'package:fl_clash/views/profiles/custom/custom_proxies.dart';
import 'package:fl_clash/views/dashboard/widgets/outbound_mode.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'rules.dart';

class AdvancedConfigView extends StatelessWidget {
  const AdvancedConfigView({super.key, this.isAndroid});

  final bool? isAndroid;

  @override
  Widget build(BuildContext context) {
    final appLocalizations = context.appLocalizations;
    final isAndroid = this.isAndroid ?? system.isAndroid;
    final items = [
      if (isAndroid) const _OutboundModeItem(),
      ListItem.open(
        title: Text(appLocalizations.network),
        widget: BaseScaffold(
          title: appLocalizations.network,
          body: const NetworkListView(),
        ),
      ),
      ListItem.open(title: const Text('DNS'), widget: const DnsView()),
      ListItem.open(
        title: Text(appLocalizations.addedRules),
        widget: const AddedRulesView(),
      ),
      ListItem.open(
        title: Text(appLocalizations.script),
        widget: const ScriptsView(),
      ),
      if (mitmFeature)
        ListItem.open(
          title: Text(appLocalizations.mitm),
          widget: MitmView(isAndroid: system.isAndroid),
        ),
    ];
    final customItems = [
      ListItem.open(
        title: Text(appLocalizations.proxies),
        widget: const CustomProxiesView(),
      ),
      ListItem.open(
        title: Text(appLocalizations.ruleProviders),
        widget: const ClashProvidersView(),
      ),
      ListItem.open(
        title: Text(appLocalizations.filters),
        widget: const FiltersView(),
      ),
      ListItem.open(
        title: Text(appLocalizations.iconSets),
        widget: const IconSetsView(),
      ),
    ];
    final scheme = context.colorScheme;
    return ColoredBox(
      color: SurfaceLevel.page.colorOf(scheme),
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
              TjSubpageHeader(title: appLocalizations.advancedConfig),
              const SizedBox(height: 10),
              Expanded(
                child: ListView(
                  padding: EdgeInsets.only(bottom: 16 + context.bottomInset),
                  children: [
                    TjNotice(
                      dense: true,
                      level: TjNoticeLevel.warn,
                      title: appLocalizations.advancedConfigNotice,
                    ),
                    const SizedBox(height: 10),
                    _Group(
                      title: appLocalizations.advancedConfigGroup,
                      items: items,
                    ),
                    const SizedBox(height: 10),
                    _Group(
                      title: appLocalizations.resources,
                      items: customItems,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A small caption over one card of rows.
class _Group extends StatelessWidget {
  const _Group({required this.title, required this.items});

  final String title;
  final List<Widget> items;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(
          TjSpace.md,
          0,
          TjSpace.md,
          6,
        ),
        child: Text(title, style: TjText.caption(context)),
      ),
      generateGroup(items),
    ],
  );
}

class _OutboundModeItem extends ConsumerWidget {
  const _OutboundModeItem();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.appLocalizations;
    return ListItem(
      minVerticalPadding: 12,
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.outboundMode),
          Text(
            l10n.outboundModeDescription,
            style: TjText.rowSubtitle(context),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 8),
          const SizedBox(
            width: double.infinity,
            child: OutboundModeInline(height: 28),
          ),
        ],
      ),
    );
  }
}
