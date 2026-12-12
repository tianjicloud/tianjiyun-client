import 'package:fl_clash/ui/tj/tj.dart';
import 'package:flutter/widgets.dart';
import 'package:prism_ui/prism_ui.dart';

/// The card shared by every customer dialog, on [TjDialog]'s geometry as an
/// alert is.
class BusinessDialogCard extends StatelessWidget {
  const BusinessDialogCard({
    super.key,
    required this.child,
    this.width = TjDialog.width,
  });

  final Widget child;
  final double width;

  @override
  Widget build(BuildContext context) {
    final level = SurfaceLevel.floatingOf(context.colorScheme);
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: TjDialog.screenInset),
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: width),
          child: SurfaceScope(
            level: level,
            child: DecoratedBox(
              decoration: ShapeDecoration(
                color: level.colorOf(context.colorScheme),
                shape: AppShape.all(TjDialog.corner),
                shadows: TjDialog.shadows,
              ),
              child: Padding(
                padding: TjDialog.padding,
                child: SizedBox(width: double.infinity, child: child),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class BusinessDialogTitle extends StatelessWidget {
  const BusinessDialogTitle(this.title, {super.key});

  final String title;

  @override
  Widget build(BuildContext context) =>
      Text(title, textAlign: TextAlign.center, style: TjText.title2(context));
}

class BusinessDialogBody extends StatelessWidget {
  const BusinessDialogBody(
    this.text, {
    super.key,
    this.textAlign = TextAlign.center,
  });

  final String text;
  final TextAlign textAlign;

  @override
  Widget build(BuildContext context) =>
      Text(text, textAlign: textAlign, style: TjText.subheadline(context));
}

class BusinessDialogButton extends StatelessWidget {
  const BusinessDialogButton._({
    required this.label,
    required this.isPrimary,
    required this.height,
    this.onPressed,
  });

  const BusinessDialogButton.primary({
    required String label,
    VoidCallback? onPressed,
    double height = TjDialog.actionHeight,
  }) : this._(
         label: label,
         isPrimary: true,
         height: height,
         onPressed: onPressed,
       );

  const BusinessDialogButton.secondary({
    required String label,
    VoidCallback? onPressed,
    double height = TjDialog.actionHeight,
  }) : this._(
         label: label,
         isPrimary: false,
         height: height,
         onPressed: onPressed,
       );

  final String label;
  final bool isPrimary;
  final double height;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;
    final fill = isPrimary
        ? scheme.primary
        : context.raisedSurfaceLevel.colorOf(scheme);
    final foreground = isPrimary ? scheme.onPrimary : scheme.onSurface;
    final style = TjText.subheadlineStrong(context).copyWith(color: foreground);
    final button = SizedBox(
      height: height,
      child: DecoratedBox(
        decoration: ShapeDecoration(
          shape: AppShape.all(TjRadius.button),
          shadows: isPrimary && onPressed != null
              ? TjElevation.accent(scheme.primary)
              : null,
        ),
        child: PressSurface(
          fill: fill,
          shape: AppShape.all(TjRadius.button),
          foreground: foreground,
          textStyle: style,
          look: PressLook.tint,
          padding: const EdgeInsets.symmetric(horizontal: TjSpace.sm),
          onPressed: onPressed,
          childFills: true,
          child: Center(
            child: Text(
              label,
              maxLines: 1,
              softWrap: false,
              overflow: TextOverflow.ellipsis,
              style: style,
            ),
          ),
        ),
      ),
    );
    return onPressed == null ? Opacity(opacity: 0.38, child: button) : button;
  }
}

class BusinessDialogActions extends StatelessWidget {
  const BusinessDialogActions({
    super.key,
    required this.secondary,
    required this.primary,
  });

  final Widget secondary;
  final Widget primary;

  @override
  Widget build(BuildContext context) => Row(
    spacing: TjDialog.actionGap,
    children: [
      Expanded(child: secondary),
      Expanded(child: primary),
    ],
  );
}
