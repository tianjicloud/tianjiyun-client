import 'package:flutter/widgets.dart';
import 'package:prism_ui/prism_ui.dart';

import 'tokens.dart';

Future<T?> showTjSheet<T>(
  BuildContext context, {
  required String title,
  required Widget child,
  Widget? primary,
}) => showSheet<T>(
  context: context,
  builder: (_) => TjSheet(title: title, primary: primary, child: child),
);

class TjSheet extends StatelessWidget {
  const TjSheet({
    super.key,
    required this.title,
    required this.child,
    this.primary,
  });

  final String title;
  final Widget child;
  final Widget? primary;

  @override
  Widget build(BuildContext context) {
    final primary = this.primary;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (context.isMobileView) const SheetDragHandle(),
        Padding(
          padding: const EdgeInsets.fromLTRB(
            TjSpace.lg,
            TjSpace.xs,
            TjSpace.lg,
            TjSpace.sm,
          ),
          child: Text(
            title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TjText.title2(context),
          ),
        ),
        ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.sizeOf(context).height * 0.6,
          ),
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: TjSpace.lg),
            child: child,
          ),
        ),
        if (primary != null)
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                TjSpace.lg,
                TjSpace.sm,
                TjSpace.lg,
                TjSpace.md,
              ),
              child: SizedBox(width: double.infinity, child: primary),
            ),
          )
        else
          const SizedBox(height: TjSpace.xs),
      ],
    );
  }
}
