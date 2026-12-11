import 'package:fl_clash/common/context.dart';
import 'package:fl_clash/ui/business_style.dart';
import 'package:fl_clash/ui/feedback/business_selection_badge.dart';
import 'package:fl_clash/ui/icons/icons.dart';
import 'package:fl_clash/ui/tj/tj.dart';
import 'package:flutter/widgets.dart';
import 'package:prism_ui/prism_ui.dart';

/// The one selection mark of the app: a filled badge when selected, an empty
/// ring of the same size when not, so nothing moves as a choice changes.
class RulesSelectionMark extends StatelessWidget {
  const RulesSelectionMark({
    super.key,
    required this.selected,
    this.size = 22,
    this.outlineColor,
  });

  final bool selected;
  final double size;
  final Color? outlineColor;

  @override
  Widget build(BuildContext context) {
    if (selected) {
      return BusinessSelectionBadge(size: size, outlineColor: outlineColor);
    }
    return SizedBox.square(
      dimension: size,
      child: DecoratedBox(
        decoration: ShapeDecoration(
          shape: AppShape.circle.copyWith(
            side: BorderSide(
              color: context.colorScheme.onSurfaceVariant.withValues(
                alpha: 0.55,
              ),
              width: 2,
            ),
          ),
        ),
      ),
    );
  }
}

class RulesGroupLabel extends StatelessWidget {
  const RulesGroupLabel({super.key, required this.label});

  final String label;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsetsDirectional.only(
      start: TjSpace.md,
      end: TjSpace.md,
      bottom: 6,
    ),
    child: Text(label, style: TjText.caption(context)),
  );
}

class RulesGlobeIcon extends StatelessWidget {
  const RulesGlobeIcon({super.key});

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: 30,
    child: DecoratedBox(
      decoration: ShapeDecoration(
        color: SurfaceLevel.inset.colorOf(context.colorScheme),
        shape: AppShape.all(9),
      ),
      child: Center(
        child: GlyphIcon(
          AppGlyphs.proxies,
          size: 17,
          color: context.colorScheme.onSurfaceVariant,
        ),
      ),
    ),
  );
}

class RulesPickRow extends StatelessWidget {
  const RulesPickRow({
    super.key,
    required this.title,
    this.subtitle,
    required this.selected,
    this.onTap,
    this.trailing,
    this.badgeSize = 22,
  });

  final String title;
  final String? subtitle;
  final bool selected;
  final VoidCallback? onTap;
  final Widget? trailing;
  final double badgeSize;

  @override
  Widget build(BuildContext context) {
    final subtitle = this.subtitle;
    return TjRowContent(
      title: Text(title, style: TjText.body(context)),
      subtitle: subtitle == null
          ? null
          : Text(subtitle, style: TjText.footnote(context)),
      trailing:
          trailing ?? RulesSelectionMark(selected: selected, size: badgeSize),
      onTap: onTap,
    );
  }
}

class RulesRegionTile extends StatelessWidget {
  const RulesRegionTile({
    super.key,
    required this.name,
    required this.delay,
    required this.selected,
    required this.onTap,
  });

  final String name;
  final int? delay;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.appLocalizations;
    final scheme = context.colorScheme;
    final delay = this.delay;
    final delayColor = delay == null
        ? scheme.onSurfaceVariant
        : businessDelayColor(scheme, delay);
    final delayStyle = AppTextStyle.custom(
      context,
      size: 11,
      leading: 14,
    ).copyWith(color: scheme.onSurfaceVariant);
    return PressSurface(
      fill: selected
          ? scheme.primary.withValues(alpha: 0.16)
          : SurfaceLevel.block.colorOf(scheme),
      shape: AppShape.all(14),
      onPressed: onTap,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyle.custom(
                    context,
                    size: 14,
                    leading: 20,
                    weight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text.rich(
                  TextSpan(
                    style: delayStyle,
                    children: [
                      TextSpan(text: l10n.customRoutingFastestPrefix),
                      TextSpan(
                        text: delay == null ? '—' : '$delay ms',
                        style: delayStyle.copyWith(color: delayColor),
                      ),
                    ],
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          const SizedBox(width: TjSpace.xs),
          RulesSelectionMark(selected: selected, size: 20),
        ],
      ),
    );
  }
}

class RulesAddRow extends StatelessWidget {
  const RulesAddRow({super.key, required this.onTap});

  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final accent = accentInkOf(context.colorScheme);
    return TjRowContent(
      leading: GlyphIcon(AppGlyphs.add, size: 18, color: accent),
      title: Text(
        context.appLocalizations.customRoutingAdd,
        style: AppTextStyle.custom(
          context,
          size: 15,
          leading: 20,
        ).copyWith(color: accent),
      ),
      onTap: onTap,
    );
  }
}
