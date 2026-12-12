import 'package:fl_clash/ui/icons/icons.dart';
import 'package:flutter/widgets.dart';
import 'package:prism_ui/prism_ui.dart';

import 'tj_button.dart';
import 'tokens.dart';

/// The one empty state: 16 semibold title, 13 note.
class TjEmpty extends StatelessWidget {
  const TjEmpty({
    super.key,
    this.message,
    this.description,
    this.glyph = AppGlyphs.info,
    this.error = false,
    this.actionLabel,
    this.onAction,
    this.action,
  });

  final String? message;
  final String? description;
  final Glyph glyph;

  final bool error;
  final String? actionLabel;
  final VoidCallback? onAction;

  final Widget? action;

  static TextStyle titleStyle(BuildContext context) =>
      TjText.bodyStrong(context);

  static TextStyle descriptionStyle(BuildContext context) =>
      TjText.footnote(context);

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;
    final message = this.message;
    final description = this.description;
    final actionLabel = this.actionLabel;
    final onAction = this.onAction;
    final action = actionLabel != null && onAction != null
        ? TjButton.secondary(label: actionLabel, onPressed: onAction)
        : this.action;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(TjSpace.xl),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 320),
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
                        color: error ? scheme.error : scheme.onSurfaceVariant,
                      ),
                      child: GlyphIcon(glyph),
                    ),
                  ),
                ),
              ),
              if (message != null) ...[
                const SizedBox(height: TjSpace.md),
                Text(
                  message,
                  textAlign: TextAlign.center,
                  style: titleStyle(context),
                ),
              ],
              if (description != null) ...[
                const SizedBox(height: TjSpace.xs),
                Text(
                  description,
                  textAlign: TextAlign.center,
                  style: descriptionStyle(context),
                ),
              ],
              if (action != null) ...[
                const SizedBox(height: TjSpace.md),
                action,
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// prism's [NullStatus] drawn as a [TjEmpty], for a [NullStatusSwitcher].
class TjNullStatus extends NullStatus {
  const TjNullStatus({
    super.key,
    super.label,
    super.description,
    super.action,
    required super.illustration,
  });

  @override
  State<NullStatus> createState() => _TjNullStatusState();
}

class _TjNullStatusState extends State<NullStatus> {
  @override
  Widget build(BuildContext context) {
    final status = widget;
    return TjEmpty(
      message: status.label,
      description: status.description,
      glyph: status.illustration.glyph,
      error: status.illustration.isError,
      action: status.action,
    );
  }
}
