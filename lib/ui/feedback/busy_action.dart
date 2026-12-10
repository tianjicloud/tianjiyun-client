import 'dart:async';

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
  BusyPhase _phase = BusyPhase.idle;
  Timer? _resultTimer;
  Timer? _minimumTimer;
  Completer<void>? _minimumDone;
  var _running = false;

  bool get _blocked => _running || widget.busy;

  Future<void> _run() async {
    if (_blocked) return;
    final reduced = context.disableAnimations;
    final watch = Stopwatch()..start();
    setState(() => _running = true);
    var success = false;
    try {
      success = await widget.action();
    } catch (_) {
      success = false;
    } finally {
      final remaining = widget.minimum - watch.elapsed;
      if (!reduced && remaining > Duration.zero) {
        await _waitMinimum(remaining);
      }
    }
    if (!mounted) return;
    setState(() {
      _phase = success ? BusyPhase.success : BusyPhase.failure;
      _running = false;
    });
    _resultTimer?.cancel();
    _resultTimer = Timer(widget.hold, () {
      if (!mounted) return;
      setState(() => _phase = BusyPhase.idle);
    });
  }

  Future<void> _waitMinimum(Duration remaining) {
    final completer = Completer<void>();
    _minimumDone = completer;
    _minimumTimer = Timer(remaining, () {
      if (!completer.isCompleted) {
        completer.complete();
      }
    });
    return completer.future;
  }

  @override
  void dispose() {
    _resultTimer?.cancel();
    _minimumTimer?.cancel();
    final minimum = _minimumDone;
    if (minimum != null && !minimum.isCompleted) {
      minimum.complete();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final phase = widget.busy
        ? BusyPhase.busy
        : _running
        ? BusyPhase.busy
        : _phase;
    return widget.builder(context, phase, _blocked ? null : _run);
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
  final _phase = ValueNotifier(BusyPhase.idle);
  Timer? _resultTimer;
  Timer? _minimumTimer;
  Completer<void>? _minimumDone;
  var _working = false;

  Future<void> _run() async {
    if (_working || (!widget.repeatable && _phase.value != BusyPhase.idle)) {
      return;
    }
    final reduced = context.disableAnimations;
    final watch = Stopwatch()..start();
    _resultTimer?.cancel();
    _working = true;
    _phase.value = BusyPhase.busy;
    var success = false;
    try {
      success = await widget.action!();
    } catch (_) {
      success = false;
    } finally {
      _working = false;
      final remaining = FeedbackTokens.busyMin - watch.elapsed;
      if (!reduced && remaining > Duration.zero) {
        await _waitMinimum(remaining);
      }
    }
    if (!mounted) return;
    _phase.value = success ? BusyPhase.success : BusyPhase.failure;
    _resultTimer?.cancel();
    _resultTimer = Timer(FeedbackTokens.resultHold, () {
      if (mounted) {
        _phase.value = BusyPhase.idle;
      }
    });
  }

  Future<void> _waitMinimum(Duration remaining) {
    final completer = Completer<void>();
    _minimumDone = completer;
    _minimumTimer = Timer(remaining, () {
      if (!completer.isCompleted) {
        completer.complete();
      }
    });
    return completer.future;
  }

  @override
  void dispose() {
    _resultTimer?.cancel();
    _minimumTimer?.cancel();
    final minimum = _minimumDone;
    if (minimum != null && !minimum.isCompleted) {
      minimum.complete();
    }
    _phase.dispose();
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
      icon: ValueListenableBuilder<BusyPhase>(
        valueListenable: _phase,
        builder: (context, phase, _) => BusyIcon(
          phase: widget.busy ? BusyPhase.busy : phase,
          glyph: widget.glyph,
          failureGlyph: widget.failureGlyph,
          size: widget.size ?? 18,
          color: widget.color,
        ),
      ),
    );
  }
}
