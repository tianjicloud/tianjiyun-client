import 'package:fl_clash/ui/business_style.dart';
import 'package:fl_clash/ui/feedback/feedback.dart';
import 'package:flutter/widgets.dart';
import 'package:prism_ui/prism_ui.dart';

import 'tokens.dart';

enum TjButtonSize { regular, small }

enum _TjButtonKind { primary, secondary, plain }

class TjButton extends StatelessWidget {
  const TjButton._({
    super.key,
    required this.label,
    this.onPressed,
    this.icon,
    this.busy = false,
    this.phase = BusyPhase.idle,
    this.size = TjButtonSize.regular,
    this.height,
    this.flat = false,
    required _TjButtonKind kind,
  }) : _kind = kind;

  const TjButton.primary({
    Key? key,
    required String label,
    VoidCallback? onPressed,
    Widget? icon,
    bool busy = false,
    BusyPhase phase = BusyPhase.idle,
    TjButtonSize size = TjButtonSize.regular,
    double? height,
  }) : this._(
         key: key,
         label: label,
         onPressed: onPressed,
         icon: icon,
         busy: busy,
         phase: phase,
         size: size,
         height: height,
         kind: _TjButtonKind.primary,
       );

  const TjButton.secondary({
    Key? key,
    required String label,
    VoidCallback? onPressed,
    Widget? icon,
    bool busy = false,
    BusyPhase phase = BusyPhase.idle,
    TjButtonSize size = TjButtonSize.regular,
    double? height,
    bool flat = false,
  }) : this._(
         key: key,
         label: label,
         onPressed: onPressed,
         icon: icon,
         busy: busy,
         phase: phase,
         size: size,
         height: height,
         flat: flat,
         kind: _TjButtonKind.secondary,
       );

  const TjButton.plain({
    Key? key,
    required String label,
    VoidCallback? onPressed,
    Widget? icon,
    bool busy = false,
    BusyPhase phase = BusyPhase.idle,
    TjButtonSize size = TjButtonSize.regular,
    double? height,
  }) : this._(
         key: key,
         label: label,
         onPressed: onPressed,
         icon: icon,
         busy: busy,
         phase: phase,
         size: size,
         height: height,
         kind: _TjButtonKind.plain,
       );

  static const smallPadding = TjSpace.sm + 2;

  final String label;
  final VoidCallback? onPressed;
  final Widget? icon;
  final bool busy;
  final BusyPhase phase;
  final TjButtonSize size;

  /// Overrides the height a size gives, where a board draws its own.
  final double? height;

  /// A secondary button drawn as the page's tinted well instead of a raised
  /// card, as the boards draw it beside a filled action.
  final bool flat;
  final _TjButtonKind _kind;

  double _heightOf(BuildContext context) =>
      height ??
      switch (size) {
        TjButtonSize.regular => context.isMobileView ? 48 : 36,
        TjButtonSize.small => context.isMobileView ? 36 : 28,
      };

  double get _horizontalPadding =>
      size == TjButtonSize.regular ? TjSpace.lg : smallPadding;

  Color _fillOf(BuildContext context) => switch (_kind) {
    _TjButtonKind.primary => context.colorScheme.primary,
    _TjButtonKind.secondary =>
      flat
          ? SurfaceLevel.block.colorOf(context.colorScheme)
          : context.raisedSurfaceLevel.colorOf(context.colorScheme),
    _TjButtonKind.plain => Colors.transparent,
  };

  /// A filled action glows, and a light button on a bare page is raised like
  /// the cards around it. Inside a card it is a flat well.
  List<BoxShadow>? _shadowsOf(BuildContext context) => switch (_kind) {
    _ when onPressed == null => null,
    _TjButtonKind.primary => TjElevation.accent(context.colorScheme.primary),
    _TjButtonKind.secondary
        when !flat && context.surfaceLevel == SurfaceLevel.page =>
      TjElevation.control(context),
    _ => null,
  };

  Color _foregroundOf(ColorScheme scheme) => switch (_kind) {
    _TjButtonKind.primary => scheme.onPrimary,
    _TjButtonKind.secondary => scheme.onSurface,
    _TjButtonKind.plain => accentInkOf(scheme),
  };

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;
    final foreground = _foregroundOf(scheme);
    final style = switch (size) {
      TjButtonSize.regular => TjText.subheadlineStrong(context),
      TjButtonSize.small => TjText.footnoteStrong(context),
    };
    final labelText = Text(
      label,
      maxLines: 1,
      softWrap: false,
      overflow: TextOverflow.ellipsis,
      style: style.copyWith(color: foreground),
    );
    final row = LayoutBuilder(
      builder: (context, constraints) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon case final icon?) ...[
            IconTheme(
              data: IconThemeData(size: 18, color: foreground),
              child: icon,
            ),
            const SizedBox(width: TjSpace.xs),
          ],
          if (constraints.maxWidth.isFinite)
            Flexible(child: labelText)
          else
            labelText,
        ],
      ),
    );
    final busy = this.busy || phase != BusyPhase.idle;
    final content = Stack(
      alignment: Alignment.center,
      children: [
        Visibility(
          visible: !busy,
          maintainSize: true,
          maintainAnimation: true,
          maintainState: true,
          child: row,
        ),
        if (busy)
          BusyIcon(
            phase: phase == BusyPhase.idle ? BusyPhase.busy : phase,
            size: 16,
            color: foreground,
          ),
      ],
    );
    final button = SizedBox(
      height: _heightOf(context),
      child: DecoratedBox(
        decoration: ShapeDecoration(
          shape: TjRadius.buttonShape,
          shadows: _shadowsOf(context),
        ),
        child: PressSurface(
          fill: _fillOf(context),
          shape: TjRadius.buttonShape,
          foreground: foreground,
          textStyle: style,
          padding: EdgeInsets.symmetric(horizontal: _horizontalPadding),
          onPressed: busy ? null : onPressed,
          look: PressLook.tint,
          childFills: true,
          child: content,
        ),
      ),
    );
    return onPressed == null ? Opacity(opacity: 0.38, child: button) : button;
  }
}
