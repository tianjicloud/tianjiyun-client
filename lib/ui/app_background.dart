import 'dart:io';
import 'dart:ui' show ImageFilter;

import 'package:fl_clash/common/theme_background.dart';
import 'package:flutter/widgets.dart';
import 'package:prism_ui/prism_ui.dart';

class AppBackgroundScope extends InheritedWidget {
  const AppBackgroundScope({
    super.key,
    required this.preset,
    this.customOverlay = 1,
    this.customBackgroundId,
    required super.child,
  });

  final String preset;
  final int customOverlay;
  final String? customBackgroundId;

  static String of(BuildContext context) =>
      context
          .dependOnInheritedWidgetOfExactType<AppBackgroundScope>()
          ?.preset ??
      'solid';

  static const imagePresets = [
    'starfield',
    'mist',
    'aurora',
    'gold',
    'halo',
    'dusk',
  ];

  static bool hasImage(BuildContext context) =>
      imagePresets.contains(of(context)) || of(context) == 'custom';

  @override
  bool updateShouldNotify(AppBackgroundScope oldWidget) =>
      preset != oldWidget.preset ||
      customOverlay != oldWidget.customOverlay ||
      customBackgroundId != oldWidget.customBackgroundId;
}

class AppBackground extends StatelessWidget {
  const AppBackground({super.key, this.enabled = true, required this.child});

  final bool enabled;

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final inherited =
        context
            .dependOnInheritedWidgetOfExactType<_PaintedBackground>()
            ?.visible ??
        false;
    final visible = enabled && AppBackgroundScope.hasImage(context);
    final preset = AppBackgroundScope.of(context);
    final customOverlay =
        context
            .dependOnInheritedWidgetOfExactType<AppBackgroundScope>()
            ?.customOverlay ??
        1;
    final customBackgroundId = context
        .dependOnInheritedWidgetOfExactType<AppBackgroundScope>()
        ?.customBackgroundId;
    return Stack(
      children: [
        Positioned.fill(
          child: IgnorePointer(
            child: RepaintBoundary(
              child: !visible || inherited
                  ? const SizedBox.shrink()
                  : preset == 'custom'
                  ? ValueListenableBuilder<int>(
                      valueListenable: themeBackgroundRevision,
                      builder: (context, revision, _) => FutureBuilder<File?>(
                        future: existingThemeBackground(id: customBackgroundId),
                        builder: (context, snapshot) {
                          final file = snapshot.data;
                          if (file == null) {
                            return ColoredBox(
                              color: SurfaceLevel.page.colorOf(scheme),
                            );
                          }
                          final alpha = switch (customOverlay.clamp(0, 2)) {
                            0 => 0.58,
                            1 => 0.72,
                            _ => 0.84,
                          };
                          return Stack(
                            fit: StackFit.expand,
                            children: [
                              ImageFiltered(
                                imageFilter: ImageFilter.blur(
                                  sigmaX: 3,
                                  sigmaY: 3,
                                ),
                                child: Image.file(file, fit: BoxFit.cover),
                              ),
                              ColoredBox(
                                color: SurfaceLevel.page
                                    .colorOf(scheme)
                                    .withValues(alpha: alpha),
                              ),
                            ],
                          );
                        },
                      ),
                    )
                  : LayoutBuilder(
                      builder: (context, constraints) {
                        final deep = const [
                          'starfield',
                          'aurora',
                          'gold',
                          'dusk',
                        ].contains(preset);
                        final wide = constraints.maxWidth >= 640;
                        final overlay = deep ? 0.64 : 0.86;
                        return Stack(
                          fit: StackFit.expand,
                          children: [
                            Image.asset(
                              'assets/images/backgrounds/$preset.jpg',
                              fit: BoxFit.cover,
                              alignment: wide
                                  ? Alignment.center
                                  : Alignment.topCenter,
                              excludeFromSemantics: true,
                            ),
                            ColoredBox(
                              color: SurfaceLevel.page
                                  .colorOf(scheme)
                                  .withValues(alpha: overlay),
                            ),
                          ],
                        );
                      },
                    ),
            ),
          ),
        ),
        _PaintedBackground(visible: visible, child: child),
      ],
    );
  }
}

class _PaintedBackground extends InheritedWidget {
  const _PaintedBackground({required this.visible, required super.child});

  final bool visible;

  @override
  bool updateShouldNotify(_PaintedBackground oldWidget) =>
      visible != oldWidget.visible;
}
