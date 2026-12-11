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
    child: Text(
      label,
      style: AppTextStyle.custom(
        context,
        size: 12,
        leading: 17,
      ).copyWith(color: context.colorScheme.onSurfaceVariant),
    ),
  );
}

class RulesGlobeIcon extends StatelessWidget {
  const RulesGlobeIcon({super.key});

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: 30,
    child: DecoratedBox(
      decoration: ShapeDecoration(
        color: SurfaceLevel.block.colorOf(context.colorScheme),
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
      minHeight: 46,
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

/// The route a rule takes, as the design's pill at the end of an app row.
class RulesCapsule extends StatelessWidget {
  const RulesCapsule({super.key, required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;
    return DecoratedBox(
      decoration: ShapeDecoration(
        color: SurfaceLevel.block.colorOf(scheme),
        shape: AppShape.full,
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        child: Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppTextStyle.custom(
            context,
            size: 12.5,
            leading: 18,
          ).copyWith(color: scheme.onSurface),
        ),
      ),
    );
  }
}

/// The shared switch at the design's 46 by 28 track; the stock one is 52 by
/// 32 inside a 60 by 48 tap target.
class RulesSwitch extends StatelessWidget {
  const RulesSwitch({super.key, required this.value, required this.onChanged});

  final bool value;
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 46,
    height: 28,
    child: OverflowBox(
      maxWidth: 60,
      maxHeight: 48,
      child: Transform.scale(
        scale: 46 / 52,
        child: TjSwitch(value: value, onChanged: onChanged),
      ),
    ),
  );
}

/// The panel's tabs as the design draws them: a rounded track holding equal
/// segments, the chosen one raised and bold.
class RulesTabs<T> extends StatelessWidget {
  const RulesTabs({
    super.key,
    required this.options,
    required this.selected,
    required this.onSelected,
  });

  final List<(T, String)> options;
  final T selected;
  final ValueChanged<T> onSelected;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;
    final shape = AppShape.all(10);
    return DecoratedBox(
      decoration: ShapeDecoration(
        color: SurfaceLevel.block.colorOf(scheme),
        shape: AppShape.all(13),
      ),
      child: Padding(
        padding: const EdgeInsets.all(3),
        child: Row(
          children: [
            for (final (value, label) in options)
              Expanded(
                child: DecoratedBox(
                  decoration: ShapeDecoration(
                    color: value == selected
                        ? context.raisedSurfaceLevel.colorOf(scheme)
                        : Colors.transparent,
                    shape: shape,
                    shadows: value == selected
                        ? TjElevation.control(context)
                        : null,
                  ),
                  child: PressSurface(
                    fill: Colors.transparent,
                    shape: shape,
                    onPressed: () => onSelected(value),
                    child: SizedBox(
                      height: 33,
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
                                weight: value == selected
                                    ? FontWeight.w600
                                    : FontWeight.w400,
                              ).copyWith(
                                color: value == selected
                                    ? scheme.onSurface
                                    : scheme.onSurfaceVariant,
                              ),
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
