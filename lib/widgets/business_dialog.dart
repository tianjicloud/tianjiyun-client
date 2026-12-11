import 'package:fl_clash/ui/tj/tj.dart';
import 'package:flutter/widgets.dart';
import 'package:prism_ui/prism_ui.dart';

/// The card shared by every customer dialog: 34 corner, 22/20/18 inset, a
/// 14 gap between its blocks.
class BusinessDialogCard extends StatelessWidget {
  const BusinessDialogCard({super.key, required this.child, this.width = 330});

  final Widget child;
  final double width;

  @override
  Widget build(BuildContext context) {
    final level = SurfaceLevel.floatingOf(context.colorScheme);
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: TjSpace.xl),
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: width),
          child: SurfaceScope(
            level: level,
            child: DecoratedBox(
              decoration: ShapeDecoration(
                color: level.colorOf(context.colorScheme),
                shape: AppShape.all(AppCorner.alert),
                shadows: const [
                  BoxShadow(
                    color: Color(0x40000000),
                    offset: Offset(0, 24),
                    blurRadius: 60,
                  ),
                ],
              ),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  TjSpace.lg,
                  22,
                  TjSpace.lg,
                  18,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 14,
                  children: [child],
                ),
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
  Widget build(BuildContext context) => Text(
    text,
    textAlign: textAlign,
    style: TjText.bodySmall(
      context,
    ).copyWith(color: context.colorScheme.onSurfaceVariant),
  );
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
    double height = 44,
  }) : this._(
         label: label,
         isPrimary: true,
         height: height,
         onPressed: onPressed,
       );

  const BusinessDialogButton.secondary({
    required String label,
    VoidCallback? onPressed,
    double height = 44,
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
    spacing: 10,
    children: [
      Expanded(child: secondary),
      Expanded(child: primary),
    ],
  );
}
