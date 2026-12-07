import 'dart:math' as math;

import 'package:fl_clash/common/window_drag_area.dart';
import 'package:fl_clash/ui/icons/icons.dart';
import 'package:fl_clash/ui/macos_style.dart';
import 'package:flutter/widgets.dart';
import 'package:prism_ui/prism_ui.dart';

import 'tokens.dart';

class TjPageHeader extends StatelessWidget {
  const TjPageHeader({super.key, required this.title, this.actions = const []});

  final String title;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    assert(actions.length <= 2, 'A TjPageHeader holds at most two actions.');
    final navigator = Navigator.maybeOf(context);
    final canPop = navigator?.canPop() ?? false;
    final gutter = TjSpace.pageGutter(context);
    // Lines the title up with the title a page's own bar would draw.
    final macOS = MacOSStyle.of(context);
    final top = macOS
        ? MacOSMetrics.pageHeaderTopInset(context, fallback: 14) + 8
        : math.max(context.isMobileView ? 0.0 : 12.0, context.appBarInset - 51);
    return MacOSWindowDragArea(
      enabled: macOS,
      child: Padding(
        padding: EdgeInsets.fromLTRB(gutter, top, gutter, TjSpace.xs),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minHeight: context.isMobileView ? 40 : 32,
          ),
          child: Row(
            children: [
              if (canPop) ...[
                IconButton(
                  tooltip: UiLocalizations.of(context).back,
                  onPressed: () => context.safeNestedPop(),
                  icon: const GlyphIcon(AppGlyphs.arrowBack),
                ),
                const SizedBox(width: TjSpace.xxs),
              ],
              Expanded(
                child: Text(
                  title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TjText.title1(context),
                ),
              ),
              for (final action in actions) ...[
                const SizedBox(width: TjSpace.xs),
                action,
              ],
            ],
          ),
        ),
      ),
    );
  }
}
