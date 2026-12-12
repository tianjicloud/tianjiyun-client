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
    this.fixedHeight,
    this.scrollBody = true,
    this.fillBody = false,
  });

  final String title;
  final Widget child;
  final Widget? primary;
  final Widget? secondary;

  /// Shows the design's 30 circle close in a phone sheet's title row.
  final bool mobileClose;

  /// A phone sheet that fills this height with its primary action pinned to
  /// the foot, as the design draws the rules panels, rather than following its
  /// content.
  final double? fixedHeight;

  /// With [fixedHeight], whether the body scrolls at its natural height; if
  /// not, it is laid out inside the room the panel leaves it.
  final bool scrollBody;

  /// Lays the body out inside the room the sheet leaves it instead of wrapping
  /// it in a scroll view, for a body that owns its scrolling.
  final bool fillBody;

  @override
  Widget build(BuildContext context) {
    final mobile = context.isMobileView;
    final primary = this.primary;
    final secondary = this.secondary;
    if (mobile && fixedHeight != null) return _buildFixed(context);
    final routed = ModalRoute.of(context) != null;
    final showMobileClose = mobile && mobileClose && routed;
    final showDesktopClose = !mobile && routed;
    final showClose = showMobileClose || showDesktopClose;
    final body = fillBody
        ? Padding(
            padding: const EdgeInsets.symmetric(horizontal: TjSpace.lg),
            child: child,
          )
        : SingleChildScrollView(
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

  Widget _buildFixed(BuildContext context) {
    final scheme = context.colorScheme;
    final primary = this.primary;
    return SurfaceScope(
      level: SurfaceLevel.page,
      child: Surface(
        color: scheme.brightness == Brightness.dark
            ? SurfaceLevel.page.colorOf(scheme)
            : SurfaceLevel.card.colorOf(scheme),
        child: SizedBox(
          height: fixedHeight,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: SizedBox(
                    width: 36,
                    height: 5,
                    child: DecoratedBox(
                      decoration: ShapeDecoration(
                        color: scheme.onSurfaceVariant.withValues(alpha: 0.35),
                        shape: AppShape.full,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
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
                      const SizedBox(width: TjSpace.xs),
                      _SheetCloseButton(
                        onPressed: () => Navigator.of(context).maybePop(),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                Expanded(
                  child: scrollBody
                      ? SingleChildScrollView(child: child)
                      : child,
                ),
                if (primary != null) ...[const SizedBox(height: 14), primary],
              ],
            ),
          ),
        ),
      ),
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
