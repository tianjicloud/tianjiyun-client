import 'package:fl_clash/ui/icons/icons.dart';
import 'package:flutter/widgets.dart';
import 'package:prism_ui/prism_ui.dart';

/// The one right-pointing arrow in the app.
///
/// A row's disclosure arrow is [rowSize]; an arrow after link text follows the
/// text it sits in, at its font size plus [inlineIncrement], so the two never
/// drift apart. Both draw [AppGlyphs.chevronForward], whose fuller view box
/// keeps the arrow from reading small beside the app's other glyphs.
class TjChevron extends StatelessWidget {
  const TjChevron.row({super.key, Color? color})
    : _size = rowSize,
      _style = null,
      _color = color;

  const TjChevron.inline({
    super.key,
    TextStyle? style,
    double? size,
    Color? color,
  }) : _size = size,
       _style = style,
       _color = color;

  /// The arrow at the end of a row.
  static const rowSize = 20.0;

  /// How much larger an inline arrow's box is than its font size.
  static const inlineIncrement = 3.0;

  final double? _size;
  final TextStyle? _style;
  final Color? _color;

  @override
  Widget build(BuildContext context) {
    final style = _style;
    return GlyphIcon(
      AppGlyphs.chevronForward,
      size: _size ?? (style?.fontSize ?? 13) + inlineIncrement,
      color: _color ?? style?.color ?? context.colorScheme.onSurfaceVariant,
    );
  }
}
