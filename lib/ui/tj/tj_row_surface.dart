import 'package:flutter/widgets.dart';
import 'package:prism_ui/prism_ui.dart';

import 'tokens.dart';

/// The press and selection fill of a row. In a section it sits inside the card
/// with a concentric corner, while the whole row still takes the tap.
class TjRowSurface extends StatelessWidget {
  const TjRowSurface({
    super.key,
    this.selected = false,
    required this.onTap,
    required this.child,
  });

  final bool selected;
  final VoidCallback? onTap;
  final Widget child;

  /// What a row takes off its own padding and height so that the inset fill
  /// leaves its size and its text where they were.
  static double insetOf(BuildContext context) =>
      ItemPositionProvider.of(context) == null ? 0 : TjRadius.rowInset;

  @override
  Widget build(BuildContext context) {
    final inset = insetOf(context);
    final fill = selected
        ? context.colorScheme.primary.withValues(alpha: 0.08)
        : Colors.transparent;
    if (inset == 0) {
      return PressSurface(
        fill: fill,
        shape: TjRadius.highlightShape,
        onPressed: onTap,
        child: child,
      );
    }
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      excludeFromSemantics: true,
      onTap: onTap,
      child: Padding(
        padding: EdgeInsets.all(inset),
        child: PressSurface(
          fill: fill,
          shape: TjRadius.rowShape,
          onPressed: onTap,
          child: child,
        ),
      ),
    );
  }
}
