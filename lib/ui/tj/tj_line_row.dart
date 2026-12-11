import 'package:fl_clash/ui/business_style.dart';
import 'package:fl_clash/ui/feedback/feedback.dart';
import 'package:flutter/widgets.dart';
import 'package:prism_ui/prism_ui.dart';

import 'tj_strings.dart';
import 'tokens.dart';

/// A line's card. The row keeps the design's fixed delay column and selection
/// badge, and only its fill and name weight change with the selection.
class TjLineRow extends StatelessWidget {
  const TjLineRow({
    super.key,
    required this.regionCode,
    required this.name,
    this.tags = const [],
    this.delayMs,
    this.timeout = false,
    this.testing = false,
    this.selected = false,
    this.height = 64,
    this.compact = false,
    this.narrow = false,
    this.action,
    this.onTap,
  });

  static const _radius = 16.0;
  static const _delayWidth = 56.0;
  static const _badgeSize = 20.0;

  final String regionCode;
  final String name;
  final List<String> tags;
  final int? delayMs;
  final bool timeout;
  final bool testing;
  final bool selected;
  final double height;
  final bool compact;
  final bool narrow;
  final Widget? action;
  final VoidCallback? onTap;

  Color _delayColor(ColorScheme scheme) =>
      businessDelayColor(scheme, timeout ? -1 : delayMs);

  Widget _delay(BuildContext context, Color color) {
    final scheme = context.colorScheme;
    final style = TjText.number(
      TjText.footnoteStrong(context),
    ).copyWith(color: color);
    if (testing) {
      return Center(
        child: TestingBolt(testing: true, size: 14, color: scheme.primary),
      );
    }
    if (timeout) {
      return Text(context.tjStrings.timeout, style: style);
    }
    final delay = delayMs;
    if (delay == null) {
      return Text('—', style: style);
    }
    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.baseline,
      textBaseline: TextBaseline.alphabetic,
      children: [
        RollingNumber(value: '$delay', style: style),
        Text(' ms', style: style),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;
    final showRegion = !narrow;
    final showTags = !compact && !narrow && tags.isNotEmpty;
    final shape = AppShape.all(_radius);
    final nameStyle = AppTextStyle.custom(
      context,
      size: 15,
      leading: 20,
      weight: selected ? FontWeight.w600 : FontWeight.w500,
    ).copyWith(color: scheme.onSurface);
    return DecoratedBox(
      decoration: ShapeDecoration(
        shape: shape,
        shadows: selected ? null : TjElevation.edge(context),
      ),
      child: PressSurface(
        fill: selected
            ? accentSoftOf(scheme)
            : context.raisedSurfaceLevel.colorOf(scheme),
        shape: shape,
        onPressed: onTap,
        child: SizedBox(
          height: height,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
            child: Row(
              children: [
                if (showRegion) ...[
                  _RegionBadge(code: regionCode, selected: selected),
                  const SizedBox(width: TjSpace.sm),
                ],
                Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: nameStyle,
                      ),
                      if (showTags)
                        Padding(
                          padding: const EdgeInsets.only(top: 4),
                          child: SizedBox(
                            height: 18,
                            child: ClipRect(
                              child: OverflowBox(
                                alignment: Alignment.centerLeft,
                                maxWidth: double.infinity,
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    for (var i = 0; i < tags.length; i++) ...[
                                      if (i > 0) const SizedBox(width: 6),
                                      _LineTag(label: tags[i]),
                                    ],
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(width: TjSpace.sm),
                SizedBox(
                  width: _delayWidth,
                  child: Align(
                    alignment: Alignment.centerRight,
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerRight,
                      child: _delay(context, _delayColor(scheme)),
                    ),
                  ),
                ),
                if (action != null) ...[
                  const SizedBox(width: TjSpace.xxs),
                  action!,
                ],
                const SizedBox(width: TjSpace.sm),
                SizedBox(
                  width: _badgeSize,
                  height: _badgeSize,
                  child: selected
                      ? BusinessSelectionBadge(
                          size: _badgeSize,
                          outlineColor: scheme.primary,
                        )
                      : null,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _RegionBadge extends StatelessWidget {
  const _RegionBadge({required this.code, required this.selected});

  final String code;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;
    return SizedBox.square(
      dimension: 30,
      child: DecoratedBox(
        decoration: ShapeDecoration(
          color: selected
              ? context.raisedSurfaceLevel.colorOf(scheme)
              : SurfaceLevel.inset.colorOf(scheme),
          shape: AppShape.all(9),
        ),
        child: Center(
          child: Text(
            code.toUpperCase(),
            maxLines: 1,
            style: AppTextStyle.custom(
              context,
              size: 11,
              leading: 14,
              weight: FontWeight.w600,
            ).copyWith(color: scheme.onSurfaceVariant),
          ),
        ),
      ),
    );
  }
}

class _LineTag extends StatelessWidget {
  const _LineTag({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;
    return DecoratedBox(
      decoration: ShapeDecoration(
        color: SurfaceLevel.inset.colorOf(scheme),
        shape: AppShape.all(6),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
        child: Text(
          label,
          maxLines: 1,
          style: AppTextStyle.custom(
            context,
            size: 11,
            leading: 14,
          ).copyWith(color: scheme.onSurfaceVariant),
        ),
      ),
    );
  }
}
