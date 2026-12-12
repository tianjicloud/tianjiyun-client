import 'dart:async';

import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:prism_ui/prism_ui.dart' as prism;
import 'package:prism_ui/prism_ui.dart'
    show AppShape, BaseScrollBehavior, isTouchPlatform;

/// Scrollbar behavior used by desktop views and app-owned scrollable lists.
class TjScrollBehavior extends BaseScrollBehavior {
  const TjScrollBehavior()
    : super(scrollbarPadding: const EdgeInsets.only(right: 4));

  @override
  Widget buildScrollbar(
    BuildContext context,
    Widget child,
    ScrollableDetails details,
  ) {
    if (axisDirectionToAxis(details.direction) == Axis.horizontal ||
        !showScrollbar(context)) {
      return child;
    }
    return TjScrollbar.ambient(
      controller: details.controller,
      padding: scrollbarPadding,
      child: child,
    );
  }
}

/// Keeps the same scrollbar implementation on pages that always expose one.
class TjShowBarScrollBehavior extends TjScrollBehavior {
  const TjShowBarScrollBehavior();

  @override
  bool showScrollbar(BuildContext context) => true;
}

/// A fine, fading scrollbar. Its viewport hover reveals the thumb so it is
/// available before the user starts scrolling.
class TjScrollbar extends StatefulWidget {
  const TjScrollbar({
    super.key,
    required this.child,
    this.controller,
    this.thumbVisibility = false,
    this.padding = EdgeInsets.zero,
    this.onScrub,
  });

  const TjScrollbar.ambient({
    super.key,
    required this.child,
    required this.controller,
    this.padding = EdgeInsets.zero,
  }) : thumbVisibility = false,
       onScrub = null;

  final ScrollController? controller;
  final Widget child;
  final bool thumbVisibility;
  final EdgeInsets padding;
  final ValueChanged<double?>? onScrub;

  @override
  State<TjScrollbar> createState() => _TjScrollbarState();
}

class _TjScrollbarState extends State<TjScrollbar> {
  var _viewportHovered = false;

  @override
  Widget build(BuildContext context) {
    final touch = isTouchPlatform(prism.Theme.of(context).platform);
    if (touch) {
      return prism.Scrollbar(
        controller: widget.controller,
        thumbVisibility: widget.thumbVisibility,
        padding: widget.padding,
        onScrub: widget.onScrub,
        child: widget.child,
      );
    }
    final barPadding = widget.padding == EdgeInsets.zero
        ? const EdgeInsets.only(right: 4)
        : widget.padding;
    return ScrollConfiguration(
      behavior: _TjOwnBarBehavior(
        ambient: ScrollConfiguration.of(context),
        controller:
            widget.controller ?? PrimaryScrollController.maybeOf(context),
      ),
      child: MouseRegion(
        onEnter: (_) => setState(() => _viewportHovered = true),
        onExit: (_) => setState(() => _viewportHovered = false),
        child: _TjRawScrollbar(
          controller: widget.controller,
          thumbVisibility: widget.thumbVisibility || _viewportHovered,
          padding: barPadding,
          onScrub: widget.onScrub,
          child: widget.child,
        ),
      ),
    );
  }
}

class _TjRawScrollbar extends RawScrollbar {
  const _TjRawScrollbar({
    required super.child,
    super.controller,
    super.thumbVisibility,
    super.padding,
    required this.onScrub,
  }) : super(
         interactive: true,
         shape: AppShape.full,
         minThumbLength: 48,
         crossAxisMargin: 0,
         fadeDuration: const Duration(milliseconds: 250),
         timeToFade: const Duration(milliseconds: 1000),
       );

  final ValueChanged<double?>? onScrub;

  @override
  RawScrollbarState<_TjRawScrollbar> createState() => _TjRawScrollbarState();
}

class _TjRawScrollbarState extends RawScrollbarState<_TjRawScrollbar> {
  var _hovered = false;
  var _dragging = false;

  @override
  void updateScrollbarPainter() {
    super.updateScrollbarPainter();
    final scheme = prism.Theme.of(context).colorScheme;
    final alpha = _dragging
        ? 0.45
        : _hovered
        ? 0.35
        : 0.2;
    scrollbarPainter
      ..color = scheme.onSurface.withValues(alpha: alpha)
      ..trackColor = const Color(0x00000000)
      ..trackBorderColor = const Color(0x00000000)
      ..thickness = _hovered || _dragging ? 10 : 6;
  }

  @override
  void handleThumbPressStart(Offset localPosition) {
    super.handleThumbPressStart(localPosition);
    _dragging = true;
    widget.onScrub?.call(1);
    updateScrollbarPainter();
  }

  @override
  void handleThumbPressEnd(Offset localPosition, Velocity velocity) {
    super.handleThumbPressEnd(localPosition, velocity);
    _dragging = false;
    widget.onScrub?.call(null);
    updateScrollbarPainter();
  }

  @override
  void handleHover(PointerHoverEvent event) {
    super.handleHover(event);
    final hovered = isPointerOverScrollbar(
      event.position,
      event.kind,
      forHover: true,
    );
    if (hovered != _hovered) {
      _hovered = hovered;
      updateScrollbarPainter();
    }
  }

  @override
  void handleHoverExit(PointerExitEvent event) {
    super.handleHoverExit(event);
    if (_hovered) {
      _hovered = false;
      updateScrollbarPainter();
    }
  }
}

class _TjOwnBarBehavior extends ScrollBehavior {
  const _TjOwnBarBehavior({required this.ambient, required this.controller});

  final ScrollBehavior ambient;
  final ScrollController? controller;

  @override
  Widget buildScrollbar(
    BuildContext context,
    Widget child,
    ScrollableDetails details,
  ) => details.controller == controller
      ? child
      : ambient.buildScrollbar(context, child, details);

  @override
  Widget buildOverscrollIndicator(
    BuildContext context,
    Widget child,
    ScrollableDetails details,
  ) => ambient.buildOverscrollIndicator(context, child, details);

  @override
  Set<PointerDeviceKind> get dragDevices => ambient.dragDevices;

  @override
  Set<LogicalKeyboardKey> get pointerAxisModifiers =>
      ambient.pointerAxisModifiers;

  @override
  TargetPlatform getPlatform(BuildContext context) =>
      ambient.getPlatform(context);

  @override
  ScrollPhysics getScrollPhysics(BuildContext context) =>
      ambient.getScrollPhysics(context);

  @override
  bool shouldNotify(_TjOwnBarBehavior oldDelegate) =>
      oldDelegate.controller != controller ||
      oldDelegate.ambient.runtimeType != ambient.runtimeType ||
      ambient.shouldNotify(oldDelegate.ambient);
}

/// A scrollbar that shows a position hint while its thumb is dragged.
class TjFloatingScrollbar extends StatefulWidget {
  const TjFloatingScrollbar({
    super.key,
    required this.controller,
    required this.hintBuilder,
    required this.child,
    this.thumbVisibility = false,
  });

  final ScrollController controller;
  final String Function(double fraction) hintBuilder;
  final Widget child;
  final bool thumbVisibility;

  @override
  State<TjFloatingScrollbar> createState() => _TjFloatingScrollbarState();
}

class _TjFloatingScrollbarState extends State<TjFloatingScrollbar> {
  Timer? _hideTimer;
  var _scrubbing = false;

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_syncPosition);
  }

  @override
  void didUpdateWidget(TjFloatingScrollbar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller.removeListener(_syncPosition);
      widget.controller.addListener(_syncPosition);
    }
  }

  void _syncPosition() {
    if (_scrubbing && mounted) setState(() {});
  }

  @override
  void dispose() {
    _hideTimer?.cancel();
    widget.controller.removeListener(_syncPosition);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (isTouchPlatform(prism.Theme.of(context).platform)) {
      return prism.FloatingScrollbar(
        controller: widget.controller,
        hintBuilder: widget.hintBuilder,
        thumbVisibility: widget.thumbVisibility,
        child: widget.child,
      );
    }
    return LayoutBuilder(
      builder: (context, constraints) {
        final hintFraction =
            widget.controller.hasClients &&
                widget.controller.position.maxScrollExtent > 0
            ? (widget.controller.position.pixels /
                      widget.controller.position.maxScrollExtent)
                  .clamp(0.0, 1.0)
            : 0.0;
        final hintTop =
            24 +
            hintFraction *
                (constraints.maxHeight - 72).clamp(0.0, double.infinity);
        return Stack(
          children: [
            TjScrollbar(
              controller: widget.controller,
              thumbVisibility: widget.thumbVisibility,
              onScrub: (rate) {
                _hideTimer?.cancel();
                if (rate != null) {
                  setState(() => _scrubbing = true);
                } else {
                  _hideTimer = Timer(const Duration(milliseconds: 450), () {
                    if (mounted) setState(() => _scrubbing = false);
                  });
                }
              },
              child: widget.child,
            ),
            if (_scrubbing)
              PositionedDirectional(
                end: 24,
                top: hintTop,
                child: IgnorePointer(
                  child: DecoratedBox(
                    decoration: ShapeDecoration(
                      color: prism.Theme.of(context).colorScheme.surface,
                      shape: AppShape.all(12),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      child: Text(widget.hintBuilder(hintFraction)),
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}
