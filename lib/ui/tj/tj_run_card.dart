import 'package:flutter/widgets.dart';
import 'package:prism_ui/prism_ui.dart';

import 'tokens.dart';

/// One row's slice of a card that runs through a lazily built list. Each slice
/// paints the whole card's fill and edge clipped to its own band, so the rows
/// join without a seam. Only the last casts a blurred shadow, which keeps its
/// cost the same however long the list is.
class TjRunCard extends StatelessWidget {
  const TjRunCard({super.key, required this.position, required this.child});

  final ItemPosition position;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final level = context.raisedSurfaceLevel;
    final first =
        position == ItemPosition.start || position == ItemPosition.startAndEnd;
    final last =
        position == ItemPosition.end || position == ItemPosition.startAndEnd;
    return CustomPaint(
      painter: _RunCardPainter(
        color: level.colorOf(context.colorScheme),
        shadows: last ? TjElevation.runEnd(context) : TjElevation.edge(context),
        first: first,
        last: last,
      ),
      child: SurfaceScope(
        level: level,
        child: ItemPositionProvider(position: position, child: child),
      ),
    );
  }
}

class _RunCardPainter extends CustomPainter {
  const _RunCardPainter({
    required this.color,
    required this.shadows,
    required this.first,
    required this.last,
  });

  /// Past the reach of the card's shadow and its corner.
  static const _overflow = 48.0;

  final Color color;
  final List<BoxShadow> shadows;
  final bool first;
  final bool last;

  @override
  void paint(Canvas canvas, Size size) {
    final card = Rect.fromLTRB(
      0,
      first ? 0 : -_overflow,
      size.width,
      last ? size.height : size.height + _overflow,
    );
    final painter = ShapeDecoration(
      color: color,
      shape: TjRadius.cardShape,
      shadows: shadows,
    ).createBoxPainter(() {});
    canvas
      ..save()
      ..clipRect(
        Rect.fromLTRB(
          -_overflow,
          first ? -_overflow : 0,
          size.width + _overflow,
          last ? size.height + _overflow : size.height,
        ),
        doAntiAlias: false,
      );
    painter.paint(canvas, card.topLeft, ImageConfiguration(size: card.size));
    canvas.restore();
    painter.dispose();
  }

  @override
  bool shouldRepaint(_RunCardPainter oldDelegate) =>
      color != oldDelegate.color ||
      shadows != oldDelegate.shadows ||
      first != oldDelegate.first ||
      last != oldDelegate.last;
}
