import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:prism_ui/prism_ui.dart';
export 'package:fl_clash/ui/business_style.dart'
    show BusinessPalette, BusinessRadius, BusinessText;

class BusinessTheme extends InheritedTheme {
  const BusinessTheme({super.key, required super.child});

  static bool of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<BusinessTheme>() != null;

  @override
  bool updateShouldNotify(BusinessTheme oldWidget) => false;

  @override
  Widget wrap(BuildContext context, Widget child) =>
      BusinessTheme(child: child);
}

class BusinessAppearance extends StatelessWidget {
  const BusinessAppearance({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => BusinessTheme(child: child);
}

class OrbitPainter extends CustomPainter {
  const OrbitPainter({
    required this.color,
    required this.primary,
    required this.idleCore,
    required this.idleStroke,
    required this.idleShadow,
    required this.idlePlate,
    required this.focused,
    required this.running,
    this.includePulseOverflow = false,
    this.loadingProgress,
    this.pulse,
    this.progress,
    this.ignitionWave,
  });

  final Color color;
  final Color primary;
  final Color idleCore;
  final Color idleStroke;
  final Color idleShadow;
  final Color idlePlate;
  final bool focused;
  final bool running;
  final bool includePulseOverflow;
  final double? loadingProgress;
  final double? pulse;
  final double? progress;
  final double? ignitionWave;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = includePulseOverflow
        ? (size.shortestSide / 2 - 2) / 1.3
        : size.shortestSide / 2;
    final tickStart = radius * 0.85;
    final tickEnd = radius * 0.95;
    final ballRadius = radius * 0.71;
    final t = (progress ?? (running ? 1.0 : 0.0)).clamp(0.0, 1.0);
    final activeColor = running || t > 0.05 ? color : primary;

    if (t < 1.0) {
      final plate = Rect.fromCircle(center: center, radius: radius);
      canvas.drawCircle(
        center,
        radius,
        Paint()
          ..shader = RadialGradient(
            colors: [
              idlePlate.withValues(alpha: idlePlate.a * (1 - t)),
              idlePlate.withValues(alpha: 0),
            ],
            stops: const [0.82, 1],
          ).createShader(plate),
      );
    }
    if (t > 0.0) {
      final haloRect = Rect.fromCircle(center: center, radius: radius * 1.04);
      canvas.drawCircle(
        center,
        radius * 1.04,
        Paint()
          ..shader = RadialGradient(
            colors: [
              activeColor.withValues(alpha: 0.24 * t),
              activeColor.withValues(alpha: 0.08 * t),
              activeColor.withValues(alpha: 0),
            ],
            stops: const [0.55, 0.80, 1.0],
          ).createShader(haloRect),
      );
    }
    if (pulse case final pulse? when pulse < 0.3) {
      final wave = pulse / 0.3;
      canvas.drawCircle(
        center,
        radius * (1.06 + 0.22 * wave),
        Paint()
          ..color = color.withValues(alpha: 0.32 * (1 - wave))
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2,
      );
    }
    if (ignitionWave case final wave? when wave > 0 && wave < 1) {
      final eased = Curves.easeOutCubic.transform(wave);
      canvas.drawCircle(
        center,
        radius * (0.92 + 0.36 * eased),
        Paint()
          ..color = activeColor.withValues(alpha: 0.52 * (1 - wave))
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.6 * (1 - 0.5 * wave),
      );
      if (wave > 0.14) {
        final second = ((wave - 0.14) / 0.86).clamp(0.0, 1.0);
        final eased2 = Curves.easeOutCubic.transform(second);
        canvas.drawCircle(
          center,
          radius * (0.88 + 0.34 * eased2),
          Paint()
            ..color = activeColor.withValues(alpha: 0.30 * (1 - second))
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.6 * (1 - 0.5 * second),
        );
      }
    }

    final charging = t > 0 && t < 1;
    for (var i = 0; i < 48; i++) {
      final fraction = i / 48;
      double alpha;
      double widthFactor = 0.022;
      if (loadingProgress != null) {
        final phase = ((fraction - loadingProgress!) % 1 + 1) % 1;
        final highlighted = phase < 0.22;
        alpha = highlighted ? 0.65 + 0.35 * (1 - phase / 0.22) : 0.10;
        if (highlighted) widthFactor = 0.034;
      } else if (charging) {
        final lit = fraction <= t;
        final lead = (t - fraction).abs() < 0.06;
        alpha = lead
            ? 1.0
            : lit
            ? 0.88
            : 0.16;
        if (lead) widthFactor = 0.036;
      } else if (running) {
        alpha = focused ? 0.98 : 0.90;
        widthFactor = 0.026;
      } else {
        alpha = focused ? 0.48 : 0.26;
      }
      final tick = Paint()
        ..color =
            (loadingProgress != null || running || charging
                    ? activeColor
                    : color)
                .withValues(alpha: alpha)
        ..strokeWidth = math.max(1.2, radius * widthFactor)
        ..strokeCap = StrokeCap.round;
      final angle = i * math.pi / 24 - math.pi / 2;
      final direction = Offset(math.cos(angle), math.sin(angle));
      canvas.drawLine(
        center + direction * tickStart,
        center + direction * tickEnd,
        tick,
      );
    }

    final ball = Rect.fromCircle(center: center, radius: ballRadius);
    if (t < 1.0) {
      canvas.drawCircle(
        center + Offset(0, radius * 0.06),
        ballRadius,
        Paint()
          ..color = idleShadow.withValues(alpha: idleShadow.a * (1 - t))
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, radius * 0.09),
      );
    }
    if (t > 0.0) {
      canvas.drawCircle(
        center,
        ballRadius + radius * 0.05,
        Paint()
          ..color = activeColor.withValues(alpha: 0.26 * t)
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, radius * 0.11),
      );
    }
    final litCenter = Color.lerp(activeColor, Colors.white, 0.36)!;
    final litEdge = Color.lerp(activeColor, Colors.black, 0.20)!;
    canvas.drawCircle(
      center,
      ballRadius,
      Paint()
        ..color = Color.lerp(idleCore, activeColor, t)!
        ..shader = t > 0.02
            ? RadialGradient(
                center: const Alignment(0, -0.44),
                radius: 1.12,
                colors: [
                  Color.lerp(idleCore, litCenter, t)!,
                  Color.lerp(idleCore, activeColor, t)!,
                  Color.lerp(idleCore, litEdge, t)!,
                ],
                stops: const [0, 0.52, 1],
              ).createShader(ball)
            : null,
    );
    if (t > 0.02) {
      canvas.drawCircle(
        center,
        ballRadius,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.center,
            colors: [
              Colors.white.withValues(alpha: 0.44 * t),
              const Color(0x00FFFFFF),
            ],
          ).createShader(ball),
      );
    }
    canvas.drawCircle(
      center,
      ballRadius,
      Paint()
        ..color = Color.lerp(
          idleStroke,
          Colors.white.withValues(alpha: 0.28),
          t,
        )!
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.75 + 0.75 * t,
    );
  }

  @override
  bool shouldRepaint(OrbitPainter oldDelegate) =>
      color != oldDelegate.color ||
      focused != oldDelegate.focused ||
      running != oldDelegate.running ||
      includePulseOverflow != oldDelegate.includePulseOverflow ||
      primary != oldDelegate.primary ||
      idleCore != oldDelegate.idleCore ||
      idleStroke != oldDelegate.idleStroke ||
      idleShadow != oldDelegate.idleShadow ||
      idlePlate != oldDelegate.idlePlate ||
      pulse != oldDelegate.pulse ||
      loadingProgress != oldDelegate.loadingProgress ||
      progress != oldDelegate.progress ||
      ignitionWave != oldDelegate.ignitionWave;
}
