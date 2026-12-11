import 'package:fl_clash/common/constant.dart';
import 'package:fl_clash/common/dialog.dart';
import 'package:flutter/widgets.dart';
import 'package:prism_ui/prism_ui.dart';

const _splashDuration = Duration(milliseconds: 1700);
const _reducedSplashDuration = Duration(milliseconds: 500);

const _darkAsset = 'assets/images/splash_dark.jpg';
const _lightAsset = 'assets/images/splash_light.jpg';
const _emblemAsset = 'assets/images/splash_emblem.png';

// The Android 12+ splash draws its logo at 0.476 of a 288 dp icon box, centred;
// matching it keeps the emblem still while the system splash hands over.
const _emblemWidth = 288 * 0.476;
const _darkBase = Color(0xFF0B0F14);
const _lightBase = Color(0xFFF1F3F6);

/// Covers [child] with the launch artwork on the first mount, plays the
/// entrance once, then dissolves to reveal the home it has been building
/// underneath. The native splash hands off to the matching [_darkBase] /
/// [_lightBase] fill, so the image fades in without a flash.
class BrandSplashGate extends StatefulWidget {
  const BrandSplashGate({super.key, this.enabled = true, required this.child});

  final bool enabled;

  final Widget child;

  @override
  State<BrandSplashGate> createState() => _BrandSplashGateState();
}

class _BrandSplashGateState extends State<BrandSplashGate>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(vsync: this);
  bool _started = false;
  bool _done = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started || !widget.enabled) {
      return;
    }
    _started = true;
    dialogs.holdBanners();
    _controller.duration = context.disableAnimations
        ? _reducedSplashDuration
        : _splashDuration;
    _controller.forward().whenComplete(() {
      dialogs.releaseBanners();
      if (mounted) {
        setState(() => _done = true);
      }
    });
  }

  @override
  void dispose() {
    dialogs.releaseBanners();
    _controller.dispose();
    super.dispose();
  }

  double _interval(double t, double begin, double end) =>
      ((t - begin) / (end - begin)).clamp(0.0, 1.0);

  @override
  Widget build(BuildContext context) {
    if (!widget.enabled || _done) {
      return widget.child;
    }
    final scheme = context.colorScheme;
    final dark = scheme.brightness == Brightness.dark;
    final reduceMotion = context.disableAnimations;
    final sloganStyle =
        AppTextStyle.custom(
          context,
          size: 17,
          leading: 24,
          weight: FontWeight.w500,
        ).copyWith(
          color: scheme.onSurface.withValues(alpha: 0.86),
          letterSpacing: 4,
        );
    return Stack(
      children: [
        widget.child,
        Positioned.fill(
          child: RepaintBoundary(
            child: AnimatedBuilder(
              animation: _controller,
              builder: (context, _) {
                final t = _controller.value;
                final imageIn = reduceMotion
                    ? 1.0
                    : Curves.easeOut.transform(_interval(t, 0.0, 0.35));
                final sloganIn = reduceMotion
                    ? 1.0
                    : Curves.easeOut.transform(_interval(t, 0.25, 0.6));
                final exit = reduceMotion
                    ? _interval(t, 0.7, 1.0)
                    : Curves.easeIn.transform(_interval(t, 0.82, 1.0));
                final overlayOpacity = 1.0 - exit;
                if (overlayOpacity <= 0) {
                  return const SizedBox.shrink();
                }
                return Opacity(
                  opacity: overlayOpacity,
                  child: ColoredBox(
                    color: dark ? _darkBase : _lightBase,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        Opacity(
                          opacity: imageIn,
                          child: Transform.scale(
                            scale: reduceMotion ? 1.0 : 1.04 - 0.04 * imageIn,
                            child: Image.asset(
                              dark ? _darkAsset : _lightAsset,
                              fit: BoxFit.cover,
                              filterQuality: FilterQuality.medium,
                            ),
                          ),
                        ),
                        const Center(
                          child: Image(
                            image: AssetImage(_emblemAsset),
                            width: _emblemWidth,
                            filterQuality: FilterQuality.medium,
                          ),
                        ),
                        Align(
                          alignment: const Alignment(0, 0.42),
                          child: Opacity(
                            opacity: sloganIn,
                            child: Transform.translate(
                              offset: Offset(0, (1 - sloganIn) * 12),
                              child: Text(
                                appSlogan,
                                textAlign: TextAlign.center,
                                style: sloganStyle,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ],
    );
  }
}
