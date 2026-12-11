import 'package:fl_clash/ui/icons/icons.dart';
import 'package:flutter/widgets.dart';
import 'package:prism_ui/prism_ui.dart';

import 'tokens.dart';

Future<T?> showTjSheet<T>(
  BuildContext context, {
  required String title,
  required Widget child,
  Widget? primary,
  Widget? secondary,
  bool mobileClose = false,
}) => showSheet<T>(
  context: context,
  builder: (_) => TjSheet(
    title: title,
    primary: primary,
    secondary: secondary,
    mobileClose: mobileClose,
    child: child,
  ),
);

class TjSheet extends StatelessWidget {
  const TjSheet({
    super.key,
    required this.title,
    required this.child,
    this.primary,
    this.secondary,
    this.mobileClose = false,
  });

  final String title;
  final Widget child;
  final Widget? primary;
  final Widget? secondary;

  /// Shows the design's 30 circle close in a phone sheet's title row.
  final bool mobileClose;

  @override
  Widget build(BuildContext context) {
    final mobile = context.isMobileView;
    final primary = this.primary;
    final secondary = this.secondary;
    final routed = ModalRoute.of(context) != null;
    final showMobileClose = mobile && mobileClose && routed;
    final showDesktopClose = !mobile && routed;
    final showClose = showMobileClose || showDesktopClose;
    final body = SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: TjSpace.lg),
      child: child,
    );
    final footer = (primary != null || secondary != null)
        ? SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                TjSpace.lg,
                TjSpace.sm,
                TjSpace.lg,
                TjSpace.md,
              ),
              child: secondary != null && primary != null
                  ? Row(
                      spacing: TjSpace.xs,
                      children: [
                        Expanded(child: secondary),
                        Expanded(child: primary),
                      ],
                    )
                  : SizedBox(
                      width: double.infinity,
                      child: primary ?? secondary,
                    ),
            ),
          )
        : SafeArea(
            top: false,
            child: SizedBox(height: mobile ? TjSpace.xs : TjSpace.md),
          );
    return LayoutBuilder(
      builder: (context, constraints) {
        final expandDesktop = !mobile && constraints.hasBoundedHeight;
        return Column(
          mainAxisSize: expandDesktop ? MainAxisSize.max : MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (mobile) const Center(child: SheetDragHandle()),
            Padding(
              padding: EdgeInsets.fromLTRB(
                TjSpace.lg,
                mobile ? TjSpace.xs : TjSpace.md,
                showClose ? TjSpace.sm : TjSpace.lg,
                TjSpace.sm,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TjText.title2(context),
                    ),
                  ),
                  if (showMobileClose) ...[
                    const SizedBox(width: TjSpace.xs),
                    _SheetCloseButton(
                      onPressed: () => Navigator.of(context).maybePop(),
                    ),
                  ] else if (showDesktopClose) ...[
                    const SizedBox(width: TjSpace.xs),
                    IconButton(
                      tooltip: UiLocalizations.of(context).close,
                      onPressed: () => Navigator.of(context).maybePop(),
                      icon: const GlyphIcon(AppGlyphs.close),
                    ),
                  ],
                ],
              ),
            ),
            if (expandDesktop)
              Expanded(child: body)
            else if (constraints.hasBoundedHeight)
              Flexible(
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    maxHeight: MediaQuery.sizeOf(context).height * 0.6,
                  ),
                  child: body,
                ),
              )
            else
              ConstrainedBox(
                constraints: BoxConstraints(
                  maxHeight: MediaQuery.sizeOf(context).height * 0.6,
                ),
                child: body,
              ),
            footer,
          ],
        );
      },
    );
  }
}

class _SheetCloseButton extends StatelessWidget {
  const _SheetCloseButton({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;
    return Tooltip(
      message: UiLocalizations.of(context).close,
      child: SizedBox.square(
        key: const ValueKey('tj-sheet-close'),
        dimension: 30,
        child: DecoratedBox(
          decoration: ShapeDecoration(
            color: SurfaceLevel.inset.colorOf(scheme),
            shape: AppShape.circle,
          ),
          child: PressSurface(
            fill: Colors.transparent,
            shape: AppShape.circle,
            onPressed: onPressed,
            child: Center(
              child: GlyphIcon(
                AppGlyphs.close,
                size: 15,
                color: scheme.onSurfaceVariant,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
