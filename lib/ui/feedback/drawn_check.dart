import 'package:fl_clash/ui/feedback/feedback_tokens.dart';
import 'package:flutter/widgets.dart';
import 'package:prism_ui/context.dart';

/// A check that draws itself along its stroke. Every check the app shows for a
/// state — a selected row, a copied value, a finished update, a passed check —
/// goes through this widget so the motion is the same everywhere.
class DrawnCheck extends StatefulWidget {
  const DrawnCheck({
    super.key,
    this.visible = true,
    this.size = FeedbackTokens.checkSize,
    this.color,
    this.strokeWidth = FeedbackTokens.checkStroke,
    this.semanticLabel,
  });

  final bool visible;
  final double size;
  final Color? color;
  final double strokeWidth;
  final String? semanticLabel;

  @override
  State<DrawnCheck> createState() => _DrawnCheckState();
}

class _DrawnCheckState extends State<DrawnCheck>
    with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(
    vsync: this,
    duration: FeedbackTokens.checkDraw,
  );
  late final _progress = CurvedAnimation(
    parent: _controller,
    curve: FeedbackTokens.checkCurve,
  );
  var _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final duration = FeedbackTokens.of(context, FeedbackTokens.checkDraw);
    _controller.duration = duration;
    if (_started) return;
    _started = true;
    if (!widget.visible) return;
    if (duration == Duration.zero) {
      _controller.value = 1;
    } else {
      _controller.forward(from: 0);
    }
  }

  @override
  void didUpdateWidget(covariant DrawnCheck oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.visible == widget.visible) return;
    if (!widget.visible) {
      _controller.value = 0;
      return;
    }
    if (_controller.duration == Duration.zero) {
      _controller.value = 1;
    } else {
      _controller.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _progress.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final color = widget.color ?? context.colorScheme.primary;
    return Semantics(
      label: widget.semanticLabel,
      child: AnimatedBuilder(
        animation: _progress,
        builder: (context, _) {
          final progress = widget.visible ? _progress.value : 0.0;
          return RepaintBoundary(
            child: SizedBox.square(
              dimension: widget.size,
              child: CustomPaint(
                painter: DrawnCheckPainter(
                  progress: progress,
                  color: color,
                  strokeWidth: widget.strokeWidth,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

/// Draws the check at [progress] from its first vertex to its last.
class DrawnCheckPainter extends CustomPainter {
  const DrawnCheckPainter({
    required this.progress,
    required this.color,
    required this.strokeWidth,
  });

  final double progress;
  final Color color;
  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    if (progress <= 0) return;
    final scale = size.shortestSide / 24;
    final path = Path()
      ..moveTo(4.8, 12.5)
      ..lineTo(9.6, 17.3)
      ..lineTo(19.4, 6.7);
    final metric = path.computeMetrics().first;
    final drawn = metric.extractPath(0, metric.length * progress.clamp(0, 1));
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    canvas
      ..save()
      ..scale(scale)
      ..drawPath(drawn, paint)
      ..restore();
  }

  @override
  bool shouldRepaint(covariant DrawnCheckPainter oldDelegate) =>
      oldDelegate.progress != progress ||
      oldDelegate.color != color ||
      oldDelegate.strokeWidth != strokeWidth;
}
