import 'package:fl_clash/ui/feedback/drawn_check.dart';
import 'package:fl_clash/ui/feedback/feedback_tokens.dart';
import 'package:fl_clash/ui/icons/icons.dart';
import 'package:flutter/widgets.dart';
import 'package:prism_ui/context.dart';
import 'package:prism_ui/loading.dart';

/// The four states a refresh, update, copy or check button moves through.
enum BusyPhase { idle, busy, success, failure }

/// The one icon for an action that can still be running: its idle glyph, a
/// spinner while it runs, then a drawn check or an exclamation before it
/// returns to the idle glyph.
class BusyIcon extends StatelessWidget {
  const BusyIcon({
    super.key,
    required this.phase,
    this.glyph = AppGlyphs.sync,
    this.failureGlyph = AppGlyphs.warning,
    this.size = 18,
    this.color,
    this.semanticLabel,
  });

  final BusyPhase phase;
  final Glyph glyph;
  final Glyph failureGlyph;
  final double size;
  final Color? color;
  final String? semanticLabel;

  Widget _icon(BuildContext context) => switch (phase) {
    BusyPhase.idle => GlyphIcon(
      glyph,
      size: size,
      color: color ?? context.colorScheme.onSurfaceVariant,
    ),
    BusyPhase.busy => ActivityIndicator(
      size: size,
      color: color ?? context.colorScheme.primary,
    ),
    BusyPhase.success => DrawnCheck(
      size: size,
      color: FeedbackTokens.success(context),
    ),
    BusyPhase.failure => GlyphIcon(
      failureGlyph,
      size: size,
      color: FeedbackTokens.failure(context),
    ),
  };

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: semanticLabel,
      child: RepaintBoundary(
        child: AnimatedSwitcher(
          duration: FeedbackTokens.of(context, FeedbackTokens.state),
          switchInCurve: FeedbackTokens.curve,
          switchOutCurve: FeedbackTokens.curve,
          child: KeyedSubtree(key: ValueKey(phase), child: _icon(context)),
        ),
      ),
    );
  }
}
