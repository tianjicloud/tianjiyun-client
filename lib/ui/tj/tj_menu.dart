import 'dart:math' as math;

import 'package:fl_clash/ui/business_style.dart';
import 'package:fl_clash/ui/icons/icons.dart';
import 'package:flutter/widgets.dart';
import 'package:prism_ui/prism_ui.dart';

/// One row of a [TjMenu].
class TjMenuItem {
  const TjMenuItem({
    required this.label,
    this.glyph,
    this.onPressed,
    this.danger = false,
    this.startsSection = false,
  });

  final String label;
  final Glyph? glyph;
  final VoidCallback? onPressed;
  final bool danger;

  /// Puts this row and those after it in a section of their own, below a rule.
  final bool startsSection;
}

/// The body of a pop-up menu: a surface one level above the card behind it,
/// with the rows the signed design lays out.
class TjMenu extends StatelessWidget {
  const TjMenu({
    super.key,
    required this.items,
    this.width = 220,
    this.itemHeight = 42,
    this.glyphSize = 17,
    this.labelSize = 15,
    this.labelLeading = 20,
    this.itemRadius = 10,
    this.radius = 16,
    this.padding = 6,
    this.rowPadding = 12,
    this.gap = 10,
    this.dividerInset = 10,
  });

  final List<TjMenuItem> items;
  final double width;
  final double itemHeight;
  final double glyphSize;
  final double labelSize;
  final double labelLeading;
  final double itemRadius;
  final double radius;
  final double padding;
  final double rowPadding;
  final double gap;
  final double dividerInset;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;
    final dark = scheme.brightness == Brightness.dark;
    final fill = SurfaceLevel.floatingOf(scheme).colorOf(scheme);
    final edge = dark ? const Color(0x1AFFFFFF) : const Color(0x140E1726);
    final shadows = dark
        ? const [
            BoxShadow(
              color: Color(0x8C000000),
              offset: Offset(0, 16),
              blurRadius: 40,
            ),
          ]
        : const [
            BoxShadow(
              color: Color(0x2E0E1726),
              offset: Offset(0, 12),
              blurRadius: 32,
            ),
          ];
    final labelStyle = AppTextStyle.custom(
      context,
      size: labelSize,
      leading: labelLeading,
    );
    final dangerColor = BusinessPalette.errorForegroundFor(scheme.brightness);
    final dividerColor = scheme.onSurface.withValues(alpha: dark ? 0.10 : 0.08);
    return SizedBox(
      width: width,
      child: DecoratedBox(
        decoration: ShapeDecoration(
          color: fill,
          shape: AppShape.all(
            radius,
          ).copyWith(side: BorderSide(color: edge, width: 0.5)),
          shadows: shadows,
        ),
        child: Padding(
          padding: EdgeInsets.all(padding),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final (index, item) in items.indexed) ...[
                if (item.startsSection && index > 0)
                  Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: dividerInset,
                      vertical: 4,
                    ),
                    child: SizedBox(
                      height: 0.5,
                      child: ColoredBox(color: dividerColor),
                    ),
                  ),
                _TjMenuRow(
                  item: item,
                  height: itemHeight,
                  glyphSize: glyphSize,
                  radius: itemRadius,
                  rowPadding: rowPadding,
                  gap: gap,
                  style: labelStyle.copyWith(
                    color: item.danger ? dangerColor : scheme.onSurface,
                  ),
                  glyphColor: item.danger
                      ? dangerColor
                      : scheme.onSurfaceVariant,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _TjMenuRow extends StatelessWidget {
  const _TjMenuRow({
    required this.item,
    required this.height,
    required this.glyphSize,
    required this.radius,
    required this.rowPadding,
    required this.gap,
    required this.style,
    required this.glyphColor,
  });

  final TjMenuItem item;
  final double height;
  final double glyphSize;
  final double radius;
  final double rowPadding;
  final double gap;
  final TextStyle style;
  final Color glyphColor;

  @override
  Widget build(BuildContext context) {
    final onPressed = item.onPressed;
    return SizedBox(
      height: height,
      child: PressSurface(
        fill: const Color(0x00000000),
        shape: AppShape.all(radius),
        onPressed: onPressed == null
            ? null
            : () {
                Navigator.of(context).maybePop();
                onPressed();
              },
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: rowPadding),
          child: Row(
            children: [
              if (item.glyph case final glyph?) ...[
                GlyphIcon(glyph, size: glyphSize, color: glyphColor),
                SizedBox(width: gap),
              ],
              Expanded(
                child: Text(
                  item.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: style,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Opens a [TjMenu] out of the button [targetBuilder] builds, hanging it
/// below the button with its right edge aligned, over a light scrim. The
/// trigger knows when it is open so it can show its pressed look.
class TjMenuAnchor extends StatefulWidget {
  const TjMenuAnchor({
    super.key,
    required this.targetBuilder,
    required this.menuBuilder,
    required this.barrierLabel,
    this.gap = 6,
    this.endInset = 0,
    this.dim = true,
  });

  final Widget Function(BuildContext context, VoidCallback open, bool isOpen)
  targetBuilder;

  /// How far below the button the menu hangs.
  final double gap;

  /// How far the menu's right edge sits inside the button's.
  final double endInset;

  /// Whether the page behind the menu is dimmed.
  final bool dim;

  final WidgetBuilder menuBuilder;

  final String barrierLabel;

  @override
  State<TjMenuAnchor> createState() => _TjMenuAnchorState();
}

class _TjMenuAnchorState extends State<TjMenuAnchor> {
  final _anchorKey = GlobalKey();
  bool _open = false;

  Rect? _anchorRect() {
    final box = _anchorKey.currentContext?.findRenderObject();
    if (box is! RenderBox || !box.attached || !box.hasSize) {
      return null;
    }
    return box.localToGlobal(Offset.zero) & box.size;
  }

  Future<void> _openMenu() async {
    if (_open) {
      return;
    }
    final anchor = _anchorRect();
    if (anchor == null) {
      return;
    }
    final scheme = context.colorScheme;
    final barrier = !widget.dim
        ? const Color(0x00000000)
        : scheme.brightness == Brightness.dark
        ? const Color(0x59000000)
        : const Color(0x1A000000);
    final reduced = MediaQuery.disableAnimationsOf(context);
    final navigator = Navigator.of(context);
    setState(() => _open = true);
    await navigator.push<void>(
      _TjMenuRoute(
        anchor: anchor,
        menu: widget.menuBuilder(context),
        barrier: barrier,
        label: widget.barrierLabel,
        reduced: reduced,
        gap: widget.gap,
        endInset: widget.endInset,
      ),
    );
    if (mounted) {
      setState(() => _open = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return KeyedSubtree(
      key: _anchorKey,
      child: widget.targetBuilder(context, _openMenu, _open),
    );
  }
}

class _TjMenuRoute extends PopupRoute<void> {
  _TjMenuRoute({
    required this.anchor,
    required this.menu,
    required this.barrier,
    required this.label,
    required this.reduced,
    required this.gap,
    required this.endInset,
  });

  final Rect anchor;
  final Widget menu;
  final Color barrier;
  final String label;
  final bool reduced;
  final double gap;
  final double endInset;

  @override
  Color? get barrierColor => barrier;

  /// Dims the page behind the menu but leaves the trigger at full strength,
  /// so its open look still reads through the scrim.
  @override
  Widget buildModalBarrier() {
    final fade = animation!.drive(CurveTween(curve: barrierCurve));
    return FadeTransition(
      opacity: fade,
      child: _TjMenuBarrier(
        color: barrier,
        hole: anchor,
        semanticsLabel: label,
        onDismiss: () => navigator?.maybePop(),
      ),
    );
  }

  @override
  bool get barrierDismissible => true;

  @override
  String get barrierLabel => label;

  @override
  Duration get transitionDuration =>
      reduced ? Duration.zero : const Duration(milliseconds: 180);

  @override
  Duration get reverseTransitionDuration =>
      reduced ? Duration.zero : const Duration(milliseconds: 140);

  @override
  Widget buildPage(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
  ) {
    return CustomSingleChildLayout(
      delegate: _TjMenuLayoutDelegate(
        anchor: anchor,
        safeInsets: MediaQuery.paddingOf(context),
        gap: gap,
        endInset: endInset,
      ),
      child: menu,
    );
  }

  @override
  Widget buildTransitions(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    if (reduced) {
      return FadeTransition(opacity: animation, child: child);
    }
    final curved = CurvedAnimation(
      parent: animation,
      curve: Curves.easeOutCubic,
      reverseCurve: Curves.easeInCubic,
    );
    return FadeTransition(
      opacity: curved,
      child: ScaleTransition(
        scale: Tween<double>(begin: 0.94, end: 1).animate(curved),
        alignment: Alignment.topRight,
        child: child,
      ),
    );
  }
}

class _TjMenuBarrier extends StatelessWidget {
  const _TjMenuBarrier({
    required this.color,
    required this.hole,
    required this.semanticsLabel,
    required this.onDismiss,
  });

  final Color color;
  final Rect hole;
  final String semanticsLabel;
  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: semanticsLabel,
      onTap: onDismiss,
      child: GestureDetector(
        key: const ValueKey('tj-menu-scrim'),
        behavior: HitTestBehavior.opaque,
        excludeFromSemantics: true,
        onTap: onDismiss,
        child: CustomPaint(
          painter: _TjMenuScrimPainter(color: color, hole: hole),
          size: Size.infinite,
        ),
      ),
    );
  }
}

class _TjMenuScrimPainter extends CustomPainter {
  const _TjMenuScrimPainter({required this.color, required this.hole});

  final Color color;
  final Rect hole;

  @override
  void paint(Canvas canvas, Size size) {
    final cut = AppShape.circle.getOuterPath(hole.inflate(0.5));
    final path = Path.combine(
      PathOperation.difference,
      Path()..addRect(Offset.zero & size),
      cut,
    );
    canvas.drawPath(path, Paint()..color = color);
  }

  @override
  bool shouldRepaint(_TjMenuScrimPainter oldDelegate) {
    return oldDelegate.color != color || oldDelegate.hole != hole;
  }
}

class _TjMenuLayoutDelegate extends SingleChildLayoutDelegate {
  const _TjMenuLayoutDelegate({
    required this.anchor,
    required this.safeInsets,
    required this.gap,
    required this.endInset,
  });

  final Rect anchor;
  final EdgeInsets safeInsets;
  final double gap;
  final double endInset;

  static const _margin = 12.0;

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) {
    return BoxConstraints.loose(
      Size(
        math.max(0, constraints.maxWidth - 2 * _margin),
        math.max(0, constraints.maxHeight - 2 * _margin),
      ),
    );
  }

  @override
  Offset getPositionForChild(Size size, Size childSize) {
    final minX = math.min(_margin, size.width - childSize.width);
    final maxX = math.max(_margin, size.width - _margin - childSize.width);
    final x = (anchor.right - endInset - childSize.width)
        .clamp(minX, maxX)
        .toDouble();
    final bottomLimit =
        size.height - _margin - safeInsets.bottom - childSize.height;
    final below = anchor.bottom + gap;
    final above = anchor.top - gap - childSize.height;
    final y = below <= bottomLimit
        ? below
        : (above >= safeInsets.top + _margin
              ? above
              : math.max(safeInsets.top + _margin, bottomLimit));
    return Offset(x, y);
  }

  @override
  bool shouldRelayout(_TjMenuLayoutDelegate oldDelegate) {
    return oldDelegate.anchor != anchor ||
        oldDelegate.safeInsets != safeInsets ||
        oldDelegate.gap != gap ||
        oldDelegate.endInset != endInset;
  }
}
