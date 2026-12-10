import 'dart:math' as math;

import 'package:fl_clash/ui/feedback/feedback_tokens.dart';
import 'package:fl_clash/ui/icons/icons.dart';
import 'package:flutter/widgets.dart';

/// The one in-progress look for a delay or speed test: the bolt lifts and dips
/// in a slow loop. Outside a test it is a still bolt, so a row never changes
/// size between the two states.
class TestingBolt extends StatefulWidget {
  const TestingBolt({
    super.key,
    required this.testing,
    this.glyph = AppGlyphs.bolt,
    this.size = FeedbackTokens.boltSize,
    this.color,
    this.semanticLabel,
  });

  final bool testing;
  final Glyph glyph;
  final double size;
  final Color? color;
  final String? semanticLabel;

  @override
  State<TestingBolt> createState() => _TestingBoltState();
}

class _TestingBoltState extends State<TestingBolt>
    with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(
    vsync: this,
    duration: FeedbackTokens.boltLoop,
  );

  @override
  void initState() {
    super.initState();
    if (widget.testing) {
      _controller.repeat();
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final duration = FeedbackTokens.of(context, FeedbackTokens.boltLoop);
    _controller.duration = duration;
    if (!widget.testing || duration == Duration.zero) {
      _controller
        ..stop()
        ..value = 0;
      return;
    }
    if (!_controller.isAnimating) {
      _controller.repeat();
    }
  }

  @override
  void didUpdateWidget(covariant TestingBolt oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.testing == widget.testing) return;
    if (widget.testing) {
      if (_controller.duration != Duration.zero) {
        _controller.repeat();
      }
    } else {
      _controller
        ..stop()
        ..value = 0;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: widget.semanticLabel,
      child: RepaintBoundary(
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, child) {
            final turn = widget.testing
                ? math.sin(_controller.value * math.pi * 2)
                : 0.0;
            final lift = turn * FeedbackTokens.boltLift * widget.size;
            final scale = 1 + turn.abs() * FeedbackTokens.boltDip;
            return Transform.translate(
              offset: Offset(0, -lift),
              child: Transform.scale(scale: scale, child: child),
            );
          },
          child: GlyphIcon(
            widget.glyph,
            size: widget.size,
            color: widget.color,
          ),
        ),
      ),
    );
  }
}
