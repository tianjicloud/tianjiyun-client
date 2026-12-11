import 'package:fl_clash/ui/feedback/drawn_check.dart';
import 'package:flutter/widgets.dart';
import 'package:prism_ui/context.dart';
import 'package:prism_ui/shape.dart';

class BusinessSelectionBadge extends StatelessWidget {
  const BusinessSelectionBadge({
    super.key,
    this.size = 22,
    this.outlineColor,
    this.outlineWidth = 2,
  });

  static const double checkRatio = 0.55;
  static const double checkStrokeWidth = 3.2;

  final double size;
  final Color? outlineColor;

  /// A list row draws the badge at its full size; a card or thumbnail rings it
  /// so it stays apart from what it sits on.
  final double outlineWidth;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: SizedBox.square(
      dimension: size,
      child: DecoratedBox(
        decoration: ShapeDecoration(
          color: context.colorScheme.primary,
          shape: AppShape.circle.copyWith(
            side: outlineWidth == 0
                ? BorderSide.none
                : BorderSide(
                    color: outlineColor ?? context.colorScheme.surface,
                    width: outlineWidth,
                  ),
          ),
        ),
        child: Center(
          child: DrawnCheck(
            size: size * checkRatio,
            color: const Color(0xFFFFFFFF),
            strokeWidth: checkStrokeWidth,
          ),
        ),
      ),
    ),
  );
}
