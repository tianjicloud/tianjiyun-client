import 'package:fl_clash/ui/business_style.dart';
import 'package:flutter/widgets.dart';
import 'package:prism_ui/prism_ui.dart';

import 'tokens.dart';

enum TjChipTone { neutral, brand, ok, warn, danger }

class TjChoiceChip extends StatelessWidget {
  const TjChoiceChip({
    super.key,
    required this.label,
    this.count,
    this.selected = false,
    this.onTap,
  });

  final String label;
  final int? count;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;
    final foreground = selected ? scheme.primary : scheme.onSurface;
    final count = this.count;
    return DecoratedBox(
      decoration: ShapeDecoration(
        shape: AppShape.full,
        shadows: selected ? null : TjElevation.control(context),
      ),
      child: PressSurface(
        fill: selected
            ? scheme.primary.withValues(alpha: 0.12)
            : context.raisedSurfaceLevel.colorOf(scheme),
        shape: AppShape.full,
        onPressed: onTap,
        child: SizedBox(
          height: 32,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: TjSpace.sm),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Flexible(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style:
                        (selected
                                ? TjText.footnoteStrong(context)
                                : TjText.footnote(context))
                            .copyWith(color: foreground),
                  ),
                ),
                if (count != null) ...[
                  const SizedBox(width: TjSpace.xxs),
                  Text(
                    '$count',
                    style: TjText.caption(context).copyWith(
                      color: selected
                          ? accentInkOf(scheme)
                          : scheme.onSurfaceVariant,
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
}

class TjChip extends StatelessWidget {
  const TjChip({
    super.key,
    required this.label,
    this.tone = TjChipTone.neutral,
    this.dot = false,
    this.tabular = false,
  });

  static const height = 22.0;

  final String label;
  final TjChipTone tone;
  final bool dot;

  /// Lays out the label in tabular figures, for a value that changes width.
  final bool tabular;

  ({Color foreground, Color background}) _colorsOf(ColorScheme scheme) {
    final brightness = scheme.brightness;
    return switch (tone) {
      TjChipTone.neutral => (
        foreground: scheme.onSurfaceVariant,
        background: SurfaceLevel.block.colorOf(scheme),
      ),
      TjChipTone.brand => (
        foreground: scheme.primary,
        background: scheme.primary.withValues(alpha: 0.12),
      ),
      TjChipTone.ok => _status(
        BusinessPalette.connectedForegroundFor(brightness),
      ),
      TjChipTone.warn => _status(
        BusinessPalette.warningForegroundFor(brightness),
      ),
      TjChipTone.danger => _status(
        BusinessPalette.errorForegroundFor(brightness),
      ),
    };
  }

  static ({Color foreground, Color background}) _status(Color color) =>
      (foreground: color, background: color.withValues(alpha: 0.12));

  @override
  Widget build(BuildContext context) {
    final colors = _colorsOf(context.colorScheme);
    return SizedBox(
      height: height,
      child: DecoratedBox(
        decoration: ShapeDecoration(
          color: colors.background,
          shape: TjRadius.chipShape,
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: TjSpace.xs),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (dot) ...[
                DecoratedBox(
                  decoration: ShapeDecoration(
                    color: colors.foreground,
                    shape: AppShape.circle,
                  ),
                  child: const SizedBox.square(dimension: 6),
                ),
                const SizedBox(width: TjSpace.xxs),
              ],
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style:
                      (tabular
                              ? TjText.number(TjText.caption(context))
                              : TjText.caption(context))
                          .copyWith(color: colors.foreground),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
