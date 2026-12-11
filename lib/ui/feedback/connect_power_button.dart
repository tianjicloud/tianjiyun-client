import 'dart:async';
import 'dart:math' as math;

import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/ui/business_style.dart';
import 'package:fl_clash/ui/feedback/drawn_check.dart';
import 'package:fl_clash/ui/icons/icons.dart';
import 'package:flutter/widgets.dart';
import 'package:prism_ui/prism_ui.dart';

enum ConnectPowerState { off, connecting, on }

/// The one connect switch: a power icon while free, the same icon inside a
/// turning arc while connecting, and a drawn shield check once protected.
/// The floating phone switch and the desktop card button both mount this.
class ConnectPowerButton extends StatefulWidget {
  const ConnectPowerButton({
    super.key,
    required this.state,
    required this.size,
    required this.onTap,
    this.disabled = false,
    this.semanticLabel,
  });

  final ConnectPowerState state;
  final double size;
  final VoidCallback? onTap;
  final bool disabled;
  final String? semanticLabel;

  static const busyHold = Duration(milliseconds: 500);
  static const colorDuration = Duration(milliseconds: 240);
  static const iconFade = Duration(milliseconds: 200);
  static const iconMove = Duration(milliseconds: 280);
  static const checkDelay = Duration(milliseconds: 120);
  static const ringDuration = Duration(milliseconds: 600);
  static const spinLoop = Duration(milliseconds: 900);

  @override
  State<ConnectPowerButton> createState() => _ConnectPowerButtonState();
}

class _ConnectPowerButtonState extends State<ConnectPowerButton>
    with TickerProviderStateMixin {
  late ConnectPowerState _visual;
  late final _ring = AnimationController(
    vsync: this,
    duration: ConnectPowerButton.ringDuration,
  );
  late final _spin = AnimationController(
    vsync: this,
    duration: ConnectPowerButton.spinLoop,
  );
  DateTime? _busySince;
  Timer? _holdTimer;
  Timer? _checkTimer;
  var _checkVisible = false;
  var _reduced = false;

  @override
  void initState() {
    super.initState();
    _visual = widget.state;
    _checkVisible = widget.state == ConnectPowerState.on;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final reduced = context.disableAnimations;
    if (reduced == _reduced) return;
    _reduced = reduced;
    if (reduced) {
      _holdTimer?.cancel();
      _checkTimer?.cancel();
      _visual = widget.state;
      _checkVisible = widget.state == ConnectPowerState.on;
      _spin.stop();
    } else if (_visual == ConnectPowerState.connecting) {
      _spin.repeat();
    }
  }

  @override
  void didUpdateWidget(covariant ConnectPowerButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.state == widget.state &&
        oldWidget.disabled == widget.disabled) {
      return;
    }
    if (widget.disabled) {
      _holdTimer?.cancel();
      _setVisual(ConnectPowerState.off);
      return;
    }
    if (_reduced) {
      _holdTimer?.cancel();
      _setVisual(widget.state);
      return;
    }
    _apply(widget.state);
  }

  void _apply(ConnectPowerState target) {
    if (target == ConnectPowerState.connecting) {
      _holdTimer?.cancel();
      _busySince ??= DateTime.now();
      _setVisual(ConnectPowerState.connecting);
      return;
    }
    if (_visual == ConnectPowerState.connecting) {
      final since = _busySince;
      final elapsed = since == null
          ? ConnectPowerButton.busyHold
          : DateTime.now().difference(since);
      final left = ConnectPowerButton.busyHold - elapsed;
      if (left > Duration.zero) {
        _holdTimer?.cancel();
        _holdTimer = Timer(left, () {
          if (mounted) _apply(widget.state);
        });
        return;
      }
    }
    _busySince = null;
    _setVisual(target);
  }

  void _setVisual(ConnectPowerState next) {
    final wasOn = _visual == ConnectPowerState.on;
    final spinning = _visual == ConnectPowerState.connecting;
    if (next == _visual) {
      _syncSpin(spinning);
      return;
    }
    setState(() => _visual = next);
    _syncSpin(next == ConnectPowerState.connecting);
    if (next == ConnectPowerState.on && !wasOn) {
      _checkTimer?.cancel();
      if (_reduced) {
        if (!_checkVisible) setState(() => _checkVisible = true);
      } else {
        _checkTimer = Timer(ConnectPowerButton.checkDelay, () {
          if (mounted) setState(() => _checkVisible = true);
        });
      }
      if (!_reduced) _ring.forward(from: 0);
    } else if (next != ConnectPowerState.on) {
      _checkTimer?.cancel();
      if (_checkVisible) setState(() => _checkVisible = false);
      _ring.value = 0;
    }
  }

  void _syncSpin(bool spinning) {
    if (_reduced) {
      _spin.stop();
      return;
    }
    if (spinning && !_spin.isAnimating) {
      _spin.repeat();
    } else if (!spinning && _spin.isAnimating) {
      _spin.stop();
      _spin.value = 0;
    }
  }

  @override
  void dispose() {
    _holdTimer?.cancel();
    _checkTimer?.cancel();
    _ring.dispose();
    _spin.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final strings = context.appLocalizations;
    final scheme = context.colorScheme;
    final dark = scheme.brightness == Brightness.dark;
    final on = _visual == ConnectPowerState.on;
    final connecting = _visual == ConnectPowerState.connecting;
    final fill = widget.disabled
        ? (dark ? const Color(0xFF1F2733) : SurfaceLevel.card.colorOf(scheme))
        : on
        ? (dark ? const Color(0xFF2BD49A) : BusinessPalette.connected)
        : connecting
        ? scheme.primary
        : (dark ? const Color(0xFF232A36) : SurfaceLevel.card.colorOf(scheme));
    final iconColor = widget.disabled
        ? scheme.onSurfaceVariant
        : on
        ? (dark ? const Color(0xFF06231A) : const Color(0xFFFFFFFF))
        : connecting
        ? scheme.onPrimary
        : scheme.onSurfaceVariant;
    final glow = widget.disabled
        ? const Color(0x00000000)
        : on
        ? const Color.fromRGBO(14, 138, 95, 0.35)
        : connecting
        ? scheme.primary.withValues(alpha: 0.30)
        : (dark
              ? const Color.fromRGBO(0, 0, 0, 0.35)
              : const Color.fromRGBO(14, 23, 38, 0.18));
    final label =
        widget.semanticLabel ??
        switch (_visual) {
          ConnectPowerState.on => strings.homeConnectAriaOn,
          ConnectPowerState.connecting => strings.homeConnectAriaBusy,
          ConnectPowerState.off => strings.homeConnectAriaOff,
        };
    final duration = _reduced
        ? Duration.zero
        : ConnectPowerButton.colorDuration;
    final iconSize = widget.size * (on ? 0.44 : 0.41);
    return Tooltip(
      message: label,
      child: Semantics(
        button: true,
        label: label,
        child: SizedBox.square(
          dimension: widget.size,
          child: Opacity(
            opacity: widget.disabled ? 0.5 : 1,
            child: Stack(
              clipBehavior: Clip.none,
              alignment: Alignment.center,
              children: [
                AnimatedContainer(
                  duration: duration,
                  curve: Curves.easeOutCubic,
                  decoration: ShapeDecoration(
                    color: fill,
                    shape: AppShape.circle,
                    shadows: [
                      BoxShadow(
                        color: glow,
                        blurRadius: 28,
                        offset: const Offset(0, 10),
                      ),
                    ],
                  ),
                  child: SizedBox.square(dimension: widget.size),
                ),
                Positioned.fill(
                  child: IgnorePointer(
                    child: _Ring(
                      progress: _ring,
                      color: const Color(0xFF2BD49A),
                    ),
                  ),
                ),
                if (!_reduced)
                  Positioned(
                    left: -5,
                    top: -5,
                    width: widget.size + 10,
                    height: widget.size + 10,
                    child: IgnorePointer(
                      child: AnimatedOpacity(
                        opacity: connecting ? 1 : 0,
                        duration: const Duration(milliseconds: 120),
                        child: CustomPaint(
                          painter: _SpinPainter(
                            progress: _spin,
                            color: widget.disabled
                                ? scheme.onSurfaceVariant
                                : scheme.primary,
                          ),
                        ),
                      ),
                    ),
                  ),
                FocusRing(
                  shape: AppShape.circle,
                  standsOff: true,
                  child: PressRegion(
                    onTap: widget.disabled || connecting ? null : widget.onTap,
                    shape: AppShape.circle,
                    overlay: PressRegion.pressOverlay,
                    child: SizedBox.square(
                      dimension: widget.size,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          AnimatedOpacity(
                            opacity: on ? 0 : 1,
                            duration: _reduced
                                ? Duration.zero
                                : ConnectPowerButton.iconFade,
                            curve: Curves.easeOut,
                            child: AnimatedRotation(
                              turns: on ? -0.25 : 0,
                              duration: _reduced
                                  ? Duration.zero
                                  : ConnectPowerButton.iconMove,
                              curve: Curves.easeOutCubic,
                              child: AnimatedScale(
                                scale: on ? 0.6 : 1,
                                duration: _reduced
                                    ? Duration.zero
                                    : ConnectPowerButton.iconMove,
                                curve: Curves.easeOutCubic,
                                child: GlyphIcon(
                                  AppGlyphs.power,
                                  size: iconSize,
                                  color: iconColor,
                                ),
                              ),
                            ),
                          ),
                          AnimatedOpacity(
                            opacity: on ? 1 : 0,
                            duration: _reduced
                                ? Duration.zero
                                : ConnectPowerButton.iconFade,
                            curve: Curves.easeOut,
                            child: AnimatedScale(
                              scale: on ? 1 : 0.5,
                              duration: _reduced
                                  ? Duration.zero
                                  : ConnectPowerButton.iconMove,
                              curve: Curves.easeOutCubic,
                              child: _Shield(
                                size: iconSize,
                                color: iconColor,
                                checkVisible: _checkVisible,
                                reduced: _reduced,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Ring extends StatelessWidget {
  const _Ring({required this.progress, required this.color});

  final Animation<double> progress;
  final Color color;

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: progress,
    builder: (context, _) {
      if (progress.value == 0) return const SizedBox.shrink();
      final t = Curves.easeOutCubic.transform(progress.value);
      return Transform.scale(
        scale: 1 + 0.6 * t,
        child: DecoratedBox(
          decoration: ShapeDecoration(
            shape: AppShape.circle.copyWith(
              side: BorderSide(
                color: color.withValues(alpha: 0.7 * (1 - t)),
                width: 2,
              ),
            ),
          ),
          child: const SizedBox.expand(),
        ),
      );
    },
  );
}

class _SpinPainter extends CustomPainter {
  _SpinPainter({required this.progress, required this.color})
    : super(repaint: progress);

  final Animation<double> progress;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final side = size.shortestSide;
    final rect = Rect.fromLTWH(1.5, 1.5, side - 3, side - 3);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round
      ..color = color;
    canvas.drawArc(
      rect,
      progress.value * 2 * math.pi - math.pi * 0.75,
      math.pi,
      false,
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant _SpinPainter oldDelegate) =>
      oldDelegate.color != color;
}

class _Shield extends StatelessWidget {
  const _Shield({
    required this.size,
    required this.color,
    required this.checkVisible,
    required this.reduced,
  });

  final double size;
  final Color color;
  final bool checkVisible;
  final bool reduced;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: size,
    child: Stack(
      alignment: Alignment.center,
      children: [
        CustomPaint(
          size: Size.square(size),
          painter: _ShieldPainter(glyph: AppGlyphs.shield, color: color),
        ),
        DrawnCheck(
          visible: checkVisible,
          size: size * 0.52,
          color: color,
          strokeWidth: 2.4,
        ),
      ],
    ),
  );
}

class _ShieldPainter extends CustomPainter {
  const _ShieldPainter({required this.glyph, required this.color});

  final Glyph glyph;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.shortestSide / Glyph.size);
    final fill = Paint()
      ..style = PaintingStyle.fill
      ..color = color.withValues(alpha: 0.16);
    final stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..color = color;
    for (final shape in glyph.shapes) {
      canvas.drawPath(shape.path, fill);
      canvas.drawPath(shape.path, stroke);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _ShieldPainter oldDelegate) =>
      oldDelegate.color != color;
}
