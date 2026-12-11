import 'package:fl_clash/ui/feedback/drawn_check.dart';
import 'package:flutter/widgets.dart';
import 'package:prism_ui/context.dart';
import 'package:prism_ui/shape.dart';

class BusinessSelectionBadge extends StatelessWidget {
  const BusinessSelectionBadge({super.key, this.size = 22, this.outlineColor});

  static const double checkRatio = 0.55;
  static const double checkStrokeWidth = 3.2;

  final double size;
  final Color? outlineColor;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: SizedBox.square(
      dimension: size,
      child: DecoratedBox(
        decoration: ShapeDecoration(
          color: context.colorScheme.primary,
          shape: AppShape.circle.copyWith(
            side: BorderSide(
              color: outlineColor ?? context.colorScheme.surface,
              width: 2,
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
