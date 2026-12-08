import 'package:fl_clash/l10n/l10n.dart';
import 'package:fl_clash/core/app_proxy.dart';
import 'package:fl_clash/common/context.dart';
import 'package:fl_clash/models/models.dart';
import 'package:fl_clash/ui/icons/icons.dart';
import 'package:fl_clash/ui/tj/tj.dart';
import 'package:flutter/widgets.dart';

class CustomRoutingEntryCard extends StatelessWidget {
  const CustomRoutingEntryCard({
    super.key,
    required this.network,
    required this.onTap,
  });

  final NetworkProps network;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.appLocalizations;
    final names = <String>[
      for (final preset in appProxyPresetsForPlatform(currentAppProxyPlatform))
        if (network.appProxyPresetIds.contains(preset.id)) preset.name,
      ...network.appProxyCustomEntries.map((entry) => entry.label),
    ];
    return TjRow.nav(
      leading: const GlyphIcon(AppGlyphs.rules),
      title: l10n.customRoutingTitle,
      subtitle: customRoutingEntrySubtitle(l10n, names),
      subtitleMaxLines: 1,
      onTap: onTap,
    );
  }
}

String customRoutingEntrySubtitle(AppLocalizations l10n, List<String> names) =>
    names.isEmpty
    ? l10n.customRoutingEntryEmpty
    : l10n.customRoutingEntryCount(names.length, names.take(2).join('、'));
