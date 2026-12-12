import 'package:fl_clash/ui/icons/icons.dart';
import 'package:fl_clash/ui/tj/tj_page_header.dart';
import 'package:fl_clash/ui/tj/tokens.dart';
import 'package:flutter/widgets.dart';
import 'package:prism_ui/prism_ui.dart';

/// The shared back button of every pushed page: a 36 square card-back with a
/// chevron, labelled by the localized "back" tooltip.
class TjSubpageBackButton extends StatelessWidget {
  const TjSubpageBackButton({super.key, this.onPressed});

  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;
    final fill = context.raisedSurfaceLevel.colorOf(scheme);
    return Tooltip(
      // A page another covers keeps its bar, but only the top page's back
      // button is one to find.
      message: ModalRoute.of(context)?.isCurrent == false
          ? ''
          : UiLocalizations.of(context).back,
      child: SizedBox.square(
        dimension: 36,
        child: PressSurface(
          fill: fill,
          shape: AppShape.all(12),
          look: PressLook.tint,
          onPressed: onPressed ?? () => Navigator.of(context).maybePop(),
          child: Center(
            child: IconTheme(
              data: IconThemeData(size: 20, color: scheme.onSurface),
              child: const GlyphIcon(AppGlyphs.chevronBack),
            ),
          ),
        ),
      ),
    );
  }
}

/// A pushed page's bar: a 36 square card-back plus a 17 title, two actions at
/// most.
class TjSubpageHeader extends StatelessWidget {
  const TjSubpageHeader({
    super.key,
    required this.title,
    this.onBack,
    this.actions = const [],
  });

  final String title;
  final VoidCallback? onBack;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(
        TjSpace.xxs,
        0,
        TjSpace.xxs,
        6,
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 40),
        child: Row(
          spacing: TjSpace.sm - 2,
          children: [
            TjSubpageBackButton(onPressed: onBack),
            Expanded(
              child: Text(
                title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TjText.title2(context),
              ),
            ),
            ...actions,
          ],
        ),
      ),
    );
  }
}

/// The back of a desktop subpage: a bare 24 chevron before its
/// "crumb / title", as the desktop boards draw it.
class TjDesktopBackChevron extends StatelessWidget {
  const TjDesktopBackChevron({super.key, this.onPressed});

  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => Tooltip(
    message: ModalRoute.of(context)?.isCurrent == false
        ? ''
        : UiLocalizations.of(context).back,
    child: PressRegion(
      onTap: onPressed ?? () => Navigator.of(context).maybePop(),
      shape: AppShape.all(8),
      child: GlyphIcon(
        AppGlyphs.chevronBack,
        size: 24,
        color: context.colorScheme.onSurface,
      ),
    ),
  );
}

/// A desktop subpage's bar: the back chevron and "crumb / title" at 22/700
/// in the content gutter, two actions at most. Without a crumb it reads the
/// title alone.
class TjDesktopSubpageBar extends StatelessWidget {
  const TjDesktopSubpageBar({
    super.key,
    required this.title,
    this.crumb,
    this.onBack,
    this.actions = const [],
  });

  final String title;
  final String? crumb;
  final VoidCallback? onBack;
  final List<Widget> actions;

  static String label(String title, String? crumb) =>
      crumb == null ? title : '$crumb / $title';

  @override
  Widget build(BuildContext context) => TjPageToolbar(
    leading: TjDesktopBackChevron(onPressed: onBack),
    title: Text(label(title, crumb)),
    actions: actions,
    top: TjPageToolbar.topOf(context),
    titleStyle: TjText.desktopTitle(context),
  );
}

/// A pushed page that lays itself out under its bar: on a phone the card back
/// and a 17/600 title inset 12/18; on a desktop the "crumb / title" bar at
/// 22/700 over the content gutter. [children] fill a column, so one of them
/// may be [Expanded].
class TjSubpageLayout extends StatelessWidget {
  const TjSubpageLayout({
    super.key,
    required this.title,
    this.desktopCrumb,
    this.actions = const [],
    required this.children,
  });

  final String title;
  final String? desktopCrumb;
  final List<Widget> actions;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final fill = SurfaceLevel.page.colorOf(context.colorScheme);
    if (!ViewScope.isMobileOf(context)) {
      final gutter = TjSpace.pageGutter(context);
      return ColoredBox(
        color: fill,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final contentWidth = (TjSpace.contentMaxWidth + gutter * 2).clamp(
              0.0,
              constraints.maxWidth,
            );
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Align(
                  alignment: AlignmentDirectional.topStart,
                  child: SizedBox(
                    width: contentWidth,
                    child: TjDesktopSubpageBar(
                      title: title,
                      crumb: desktopCrumb,
                      actions: actions,
                    ),
                  ),
                ),
                const SizedBox(height: TjSpace.sm),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (final child in children)
                        if (child is Expanded || child is Flexible)
                          child
                        else
                          Padding(
                            padding: EdgeInsets.symmetric(horizontal: gutter),
                            child: child,
                          ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      );
    }
    return ColoredBox(
      color: fill,
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(
            TjSpace.sm,
            18,
            TjSpace.sm,
            0,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TjSubpageHeader(title: title, actions: actions),
              const SizedBox(height: 10),
              ...children,
            ],
          ),
        ),
      ),
    );
  }
}
