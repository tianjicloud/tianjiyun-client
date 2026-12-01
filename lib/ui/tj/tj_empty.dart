import 'package:fl_clash/ui/icons/icons.dart';
import 'package:flutter/widgets.dart';
import 'package:prism_ui/prism_ui.dart';

import 'tj_button.dart';
import 'tokens.dart';

class TjEmpty extends StatelessWidget {
  const TjEmpty({
    super.key,
    required this.message,
    this.glyph = AppGlyphs.info,
    this.actionLabel,
    this.onAction,
  });

  final String message;
  final Glyph glyph;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;
    final actionLabel = this.actionLabel;
    final onAction = this.onAction;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(TjSpace.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox.square(
              dimension: 72,
              child: DecoratedBox(
                decoration: ShapeDecoration(
                  color: SurfaceLevel.inset.colorOf(scheme),
                  shape: TjRadius.cardShape,
                ),
                child: Center(
                  child: IconTheme(
                    data: IconThemeData(
                      size: 40,
                      color: scheme.onSurfaceVariant,
                    ),
                    child: GlyphIcon(glyph),
                  ),
                ),
              ),
            ),
            const SizedBox(height: TjSpace.md),
            Text(
              message,
              textAlign: TextAlign.center,
              style: TjText.body(
                context,
              ).copyWith(color: scheme.onSurfaceVariant),
            ),
            if (actionLabel != null && onAction != null) ...[
              const SizedBox(height: TjSpace.md),
              TjButton.secondary(label: actionLabel, onPressed: onAction),
            ],
          ],
        ),
      ),
    );
  }
}
