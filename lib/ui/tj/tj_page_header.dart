import 'dart:math' as math;

import 'package:fl_clash/common/window_drag_area.dart';
import 'package:fl_clash/ui/icons/icons.dart';
import 'package:fl_clash/ui/macos_style.dart';
import 'package:flutter/widgets.dart';
import 'package:prism_ui/prism_ui.dart';

import 'tokens.dart';

class BusinessPageStyle extends InheritedWidget {
  const BusinessPageStyle({
    super.key,
    required this.enabled,
    required super.child,
  });

  final bool enabled;

  static bool enabledOf(BuildContext context) =>
      context
          .dependOnInheritedWidgetOfExactType<BusinessPageStyle>()
          ?.enabled ??
      false;

  static bool useToolbar(BuildContext context) =>
      enabledOf(context) &&
      !ScaffoldSurface.of(context).isModal &&
      ModalRoute.of(context)?.impliesAppBarDismissal == true;

  @override
  bool updateShouldNotify(BusinessPageStyle oldWidget) =>
      enabled != oldWidget.enabled;
}

class TjPageHeader extends StatelessWidget {
  const TjPageHeader({
    super.key,
    required this.title,
    this.actions = const [],
    this.gutter,
    this.titleStyle,
    this.minHeight,
    this.leading,
    this.top,
  });

  final String title;
  final List<Widget> actions;
  final double? gutter;
  final TextStyle? titleStyle;
  final double? minHeight;

  /// Replaces the back button, for a page that draws its own.
  final Widget? leading;

  /// The gap above the bar, for a page that sits its title where another
  /// page's own bar does; [TjPageToolbar.topOf] otherwise.
  final double? top;

  @override
  Widget build(BuildContext context) {
    assert(actions.length <= 2, 'A TjPageHeader holds at most two actions.');
    final navigator = Navigator.maybeOf(context);
    final canPop = navigator?.canPop() ?? false;
    return TjPageToolbar(
      leading:
          leading ??
          (canPop
              ? TjBackButton(onPressed: () => context.safeNestedPop())
              : null),
      title: Text(title, maxLines: 2, overflow: TextOverflow.ellipsis),
      actions: actions,
      top: top ?? TjPageToolbar.topOf(context),
      gutter: gutter,
      titleStyle: titleStyle,
      minHeight: minHeight,
    );
  }
}

class TjBackButton extends StatelessWidget {
  const TjBackButton({super.key, required this.onPressed});

  final VoidCallback onPressed;

  // A page's bar fills its icon buttons; the back button keeps the bare look
  // every TjPageHeader draws, wherever it is mounted.
  @override
  Widget build(BuildContext context) => ButtonTheme(
    data: const ButtonThemeData(),
    child: IconButton(
      tooltip: UiLocalizations.of(context).back,
      onPressed: onPressed,
      icon: const GlyphIcon(AppGlyphs.arrowBack),
    ),
  );
}

class TjPageToolbar extends StatelessWidget {
  const TjPageToolbar({
    super.key,
    required this.leading,
    required this.title,
    required this.actions,
    required this.top,
    this.gutter,
    this.titleStyle,
    this.minHeight,
  });

  final Widget? leading;
  final Widget title;
  final List<Widget> actions;
  final double top;
  final double? gutter;
  final TextStyle? titleStyle;
  final double? minHeight;

  static const barHeight = 48.0 + TjSpace.xs;

  static double topOf(BuildContext context) => MacOSStyle.of(context)
      ? MacOSMetrics.pageHeaderTopInset(context, fallback: 14) + 8
      : math.max(context.isMobileView ? 0.0 : 12.0, context.appBarInset - 51);

  @override
  Widget build(BuildContext context) {
    final gutter = this.gutter ?? TjSpace.pageGutter(context);
    return MacOSWindowDragArea(
      enabled: MacOSStyle.of(context),
      child: Padding(
        padding: EdgeInsets.fromLTRB(gutter, top, gutter, TjSpace.xs),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minHeight: minHeight ?? (context.isMobileView ? 40 : 32),
          ),
          child: Row(
            children: [
              if (leading case final leading?) ...[
                leading,
                const SizedBox(width: TjSpace.xxs),
              ],
              Expanded(
                child: DefaultTextStyle(
                  style: titleStyle ?? TjText.title1(context),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  child: title,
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
