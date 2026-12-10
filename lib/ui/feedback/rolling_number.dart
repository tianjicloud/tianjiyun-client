import 'package:fl_clash/ui/feedback/feedback_tokens.dart';
import 'package:flutter/widgets.dart';
import 'package:prism_ui/context.dart';

/// A value that rolls to its next reading instead of snapping, including the
/// first reading it shows. Only this widget animates, so a list of them never
/// rebuilds for one changed number.
class RollingNumber extends StatefulWidget {
  const RollingNumber({
    super.key,
    required this.value,
    required this.style,
    this.textAlign = TextAlign.start,
    this.maxLines = 1,
    this.semanticLabel,
  });

  final String value;
  final TextStyle style;
  final TextAlign textAlign;
  final int maxLines;
  final String? semanticLabel;

  @override
  State<RollingNumber> createState() => _RollingNumberState();
}

class _RollingNumberState extends State<RollingNumber>
    with SingleTickerProviderStateMixin {
  late var _display = widget.value;
  String? _previous;
  late final _controller = AnimationController(
    vsync: this,
    duration: FeedbackTokens.numberRoll,
  )..addStatusListener(_settle);
  late final _progress = CurvedAnimation(
    parent: _controller,
    curve: FeedbackTokens.numberCurve,
  );
  var _started = false;

  void _settle(AnimationStatus status) {
    if (status != AnimationStatus.completed || _previous == null) return;
    setState(() => _previous = null);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _controller.duration = FeedbackTokens.of(
      context,
      FeedbackTokens.numberRoll,
    );
    if (_started) return;
    _started = true;
    if (_controller.duration == Duration.zero) {
      _controller.value = 1;
    } else {
      _controller.forward(from: 0);
    }
  }

  @override
  void didUpdateWidget(covariant RollingNumber oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.value == widget.value) return;
    _previous = oldWidget.value;
    _display = widget.value;
    if (_controller.duration == Duration.zero) {
      _previous = null;
      _controller.value = 1;
    } else {
      _controller.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _controller.removeStatusListener(_settle);
    _progress.dispose();
    _controller.dispose();
    super.dispose();
  }

  Widget _text(String value, {required double opacity, required double slide}) {
    return Opacity(
      opacity: opacity,
      child: Transform.translate(
        offset: Offset(0, FeedbackTokens.numberSlide * slide),
        child: Text(
          value,
          maxLines: widget.maxLines,
          softWrap: false,
          overflow: TextOverflow.clip,
          textAlign: widget.textAlign,
          style: widget.style,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (context.disableAnimations) {
      return Text(
        widget.value,
        maxLines: widget.maxLines,
        softWrap: false,
        overflow: TextOverflow.clip,
        textAlign: widget.textAlign,
        style: widget.style,
      );
    }
    return Semantics(
      label: widget.semanticLabel,
      child: RepaintBoundary(
        child: AnimatedBuilder(
          animation: _progress,
          builder: (context, _) {
            final progress = _progress.value;
            return ClipRect(
              child: Stack(
                alignment: Alignment.center,
                children: [
                  if (_previous case final previous?)
                    _text(previous, opacity: 1 - progress, slide: -progress),
                  _text(_display, opacity: progress, slide: 1 - progress),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
