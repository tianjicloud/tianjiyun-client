import 'package:fl_clash/ui/business_style.dart';
import 'package:flutter/widgets.dart';
import 'package:prism_ui/prism_ui.dart';

import 'tokens.dart';

enum TjChipTone { neutral, brand, ok, warn, danger }

class TjChip extends StatelessWidget {
  const TjChip({
    super.key,
    required this.label,
    this.tone = TjChipTone.neutral,
    this.dot = false,
  });

  static const height = 22.0;

  final String label;
  final TjChipTone tone;
  final bool dot;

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
                  style: TjText.caption(
                    context,
                  ).copyWith(color: colors.foreground),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
