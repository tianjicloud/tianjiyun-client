import 'package:fl_clash/ui/icons/icons.dart';
import 'package:flutter/widgets.dart';
import 'package:prism_ui/prism_ui.dart';

/// The one right arrow a row or inline link ends with.
class TjChevron extends StatelessWidget {
  const TjChevron({super.key, this.size = 16, this.color});

  final double size;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return GlyphIcon(
      AppGlyphs.chevronForward,
      size: size,
      color: color ?? context.colorScheme.onSurfaceVariant,
    );
  }
}
