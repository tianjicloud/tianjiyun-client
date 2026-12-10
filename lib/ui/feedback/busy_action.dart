import 'package:fl_clash/ui/feedback/busy_controller.dart';
import 'package:fl_clash/ui/feedback/busy_icon.dart';
import 'package:fl_clash/ui/feedback/feedback_tokens.dart';
import 'package:fl_clash/ui/icons/icons.dart';
import 'package:flutter/widgets.dart';
import 'package:prism_ui/prism_ui.dart';

typedef BusyActionBuilder =
    Widget Function(
      BuildContext context,
      BusyPhase phase,
      VoidCallback? onPress,
    );

/// Runs an action and owns only the display side of its feedback: busy, then a
/// drawn check or an exclamation, then back to idle. The caller's provider or
/// domain state stays authoritative; this widget never invents a result.
class BusyAction extends StatefulWidget {
  const BusyAction({
    super.key,
    required this.action,
    required this.builder,
    this.busy = false,
    this.minimum = FeedbackTokens.busyMin,
    this.hold = FeedbackTokens.resultHold,
  });

  /// Returns whether the action succeeded. A throw counts as a failure.
  final Future<bool> Function() action;

  final Widget Function(
    BuildContext context,
    BusyPhase phase,
    VoidCallback? onPress,
  )
  builder;

  /// A caller-owned busy state, such as a provider watching a profile update.
  final bool busy;

  final Duration minimum;
  final Duration hold;

  @override
  State<BusyAction> createState() => _BusyActionState();
}

class _BusyActionState extends State<BusyAction> {
  late final _controller = BusyController(
    minimum: widget.minimum,
    hold: widget.hold,
  );

  bool get _blocked => widget.busy || _controller.phase == BusyPhase.busy;

  Future<void> _run() async {
    if (_blocked) return;
    await _controller.run(widget.action, reduced: context.disableAnimations);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _controller,
      builder: (context, _) {
        final phase = widget.busy ? BusyPhase.busy : _controller.phase;
        return widget.builder(context, phase, _blocked ? null : _run);
      },
    );
  }
}

/// An icon button whose icon runs through [BusyIcon]. A copy button, a sync
/// button and a refresh button are all this widget with a different glyph.
class FeedbackIconButton extends StatefulWidget {
  const FeedbackIconButton({
    super.key,
    required this.glyph,
    required this.tooltip,
    this.action,
    this.onPressed,
    this.failureGlyph = AppGlyphs.warning,
    this.size,
    this.style,
    this.color,
    this.repeatable = false,
    this.busy = false,
  });

  final Glyph glyph;
  final String tooltip;
  final Future<bool> Function()? action;
  final VoidCallback? onPressed;
  final Glyph failureGlyph;
  final double? size;
  final ButtonStyle? style;
  final Color? color;

  /// Lets a second tap start a new action while the check still shows, for a
  /// copy or a refresh where nothing is in flight any more.
  final bool repeatable;

  /// A caller-owned busy state, such as a provider watching every resource.
  final bool busy;

  @override
  State<FeedbackIconButton> createState() => _FeedbackIconButtonState();
}

class _FeedbackIconButtonState extends State<FeedbackIconButton> {
  late final _controller = BusyController();

  Future<void> _run() async {
    if (widget.busy ||
        _controller.working ||
        (!widget.repeatable && _controller.phase != BusyPhase.idle)) {
      return;
    }
    await _controller.run(widget.action!, reduced: context.disableAnimations);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final action = widget.action;
    if (action == null) {
      return IconButton(
        tooltip: widget.tooltip,
        style: widget.style,
        onPressed: widget.onPressed,
        icon: GlyphIcon(widget.glyph, size: widget.size),
      );
    }
    return IconButton(
      tooltip: widget.tooltip,
      style: widget.style,
      onPressed: widget.busy ? null : _run,
      icon: ListenableBuilder(
        listenable: _controller,
        builder: (context, _) => BusyIcon(
          phase: widget.busy ? BusyPhase.busy : _controller.phase,
          glyph: widget.glyph,
          failureGlyph: widget.failureGlyph,
          size: widget.size ?? 18,
          color: widget.color,
        ),
      ),
    );
  }
}
