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
}) => showSheet<T>(
  context: context,
  builder: (_) => TjSheet(
    title: title,
    primary: primary,
    secondary: secondary,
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
  });

  final String title;
  final Widget child;
  final Widget? primary;
  final Widget? secondary;

  @override
  Widget build(BuildContext context) {
    final mobile = context.isMobileView;
    final primary = this.primary;
    final secondary = this.secondary;
    final showDesktopClose = !mobile && ModalRoute.of(context) != null;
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
                showDesktopClose ? TjSpace.sm : TjSpace.lg,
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
                  if (showDesktopClose) ...[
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
