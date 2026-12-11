import 'package:fl_clash/core/app_proxy.dart';
import 'package:fl_clash/common/context.dart';
import 'package:fl_clash/l10n/l10n.dart';
import 'package:fl_clash/models/models.dart';
import 'package:fl_clash/ui/business_style.dart';
import 'package:fl_clash/ui/icons/icons.dart';
import 'package:fl_clash/ui/tj/tj.dart';
import 'package:flutter/widgets.dart';
import 'package:prism_ui/prism_ui.dart';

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
    final scheme = context.colorScheme;
    final names = <String>[
      for (final preset in appProxyPresetsForPlatform(currentAppProxyPlatform))
        if (network.appProxyPresetIds.contains(preset.id)) preset.name,
      ...network.appProxyCustomEntries.map((entry) => entry.label),
    ];
    final shape = AppShape.all(16);
    return DecoratedBox(
      decoration: ShapeDecoration(
        shape: shape,
        shadows: TjElevation.card(context),
      ),
      child: PressSurface(
        fill: context.raisedSurfaceLevel.colorOf(scheme),
        shape: shape,
        onPressed: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(
            children: [
              SizedBox.square(
                dimension: 30,
                child: DecoratedBox(
                  decoration: ShapeDecoration(
                    color: accentSoftOf(scheme),
                    shape: AppShape.all(9),
                  ),
                  child: Center(
                    child: GlyphIcon(
                      AppGlyphs.route,
                      size: 17,
                      color: accentInkOf(scheme),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: TjSpace.sm),
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.customRoutingTitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyle.custom(
                        context,
                        size: 15,
                        leading: 21,
                        weight: FontWeight.w600,
                      ).copyWith(color: scheme.onSurface),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      customRoutingEntrySubtitle(l10n, names),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyle.custom(
                        context,
                        size: 12,
                        leading: 17,
                      ).copyWith(color: scheme.onSurfaceVariant),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: TjSpace.sm),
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

String customRoutingEntrySubtitle(AppLocalizations l10n, List<String> names) =>
    names.isEmpty
    ? l10n.customRoutingEntryEmpty
    : l10n.customRoutingEntryCount(names.length, names.take(2).join('、'));
