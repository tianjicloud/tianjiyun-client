import 'package:fl_clash/ui/business_style.dart';
import 'package:fl_clash/ui/icons/icons.dart';
import 'package:fl_clash/ui/scaffold/scaffold.dart';
import 'package:fl_clash/ui/tj/tj_strings.dart';
import 'package:flutter/widgets.dart';
import 'package:prism_ui/prism_ui.dart';

import 'tj_page_header.dart' show BusinessPageStyle;
import 'tj_row.dart';
import 'tj_section.dart';
import 'tj_subpage_header.dart';
import 'tokens.dart';

/// A 36 square card button in a subpage bar, drawn like its back button.
class TjHeaderAction extends StatelessWidget {
  const TjHeaderAction({
    super.key,
    required this.glyph,
    required this.tooltip,
    required this.onPressed,
  });

  factory TjHeaderAction.fromData(IconButtonData data) => TjHeaderAction(
    glyph: data.glyph,
    tooltip: data.tooltip ?? '',
    onPressed: data.onPressed,
  );

  final Glyph glyph;
  final String tooltip;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;
    return Tooltip(
      message: tooltip,
      child: SizedBox.square(
        dimension: 36,
        child: PressSurface(
          fill: context.raisedSurfaceLevel.colorOf(scheme),
          shape: AppShape.all(12),
          look: PressLook.tint,
          onPressed: onPressed,
          child: Center(
            child: IconTheme(
              data: IconThemeData(
                size: 18,
                color: onPressed == null
                    ? scheme.onSurfaceVariant.withValues(alpha: 0.4)
                    : scheme.onSurfaceVariant,
              ),
              child: GlyphIcon(glyph),
            ),
          ),
        ),
      ),
    );
  }
}

/// Keeps a scrollable's viewport wide while its desktop content stays aligned
/// to the shared left edge and width.
class TjDesktopContent extends StatelessWidget {
  const TjDesktopContent({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (ViewScope.isMobileOf(context)) return child;
    return Align(
      alignment: AlignmentDirectional.topStart,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: TjSpace.contentMaxWidth),
        child: child,
      ),
    );
  }
}

/// The one-line risk note at the head of a T3 page.
class TjFootnote extends StatelessWidget {
  const TjFootnote(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: TjSpace.md),
    child: Text(
      text,
      style: TjText.captionRegular(context).copyWith(height: 17 / 12),
    ),
  );
}

/// The accent row that ends a list and adds to it: a plus and a label in the
/// brand ink.
class TjAddRow extends StatelessWidget {
  const TjAddRow({super.key, required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ink = accentInkOf(context.colorScheme);
    return TjRowContent(
      leading: GlyphIcon(AppGlyphs.add, size: 20, color: ink),
      title: Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TjText.body(context).copyWith(color: ink),
      ),
      onTap: onTap,
    );
  }
}

/// A small caption over one card of rows, the T3 group.
class TjDetailGroup extends StatelessWidget {
  const TjDetailGroup({
    super.key,
    this.title,
    this.footer,
    required this.children,
  });

  final String? title;
  final String? footer;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      if (title case final title?)
        Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(
            TjSpace.md,
            0,
            TjSpace.md,
            6,
          ),
          child: Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TjText.captionRegular(context),
          ),
        ),
      TjSection(first: true, gutter: 0, footer: footer, children: children),
    ],
  );
}

/// The settings-detail page (T3): on a phone a page of its own with the card
/// back button and a 17 title, one risk footnote, then captioned groups; in a
/// desktop sheet the sheet's own bar carries the title.
class TjDetailPage extends StatelessWidget {
  const TjDetailPage({
    super.key,
    required this.title,
    this.footnote,
    this.actions = const [],
    required this.children,
    this.searchState,
    this.desktopCrumb,
  }) : body = null;

  /// A page whose body scrolls and lays itself out.
  const TjDetailPage.custom({
    super.key,
    required this.title,
    this.footnote,
    this.actions = const [],
    required Widget this.body,
    this.searchState,
    this.desktopCrumb,
  }) : children = const [];

  final String title;
  final String? footnote;
  final List<IconButtonData> actions;
  final List<Widget> children;
  final Widget? body;
  final AppBarSearchState? searchState;

  /// On a desktop page (not a sheet) the bar reads "crumb / title" over a 680
  /// column, as the desktop boards draw it; null names the settings.
  final String? desktopCrumb;

  static const groupGap = 10.0;

  Widget _list(
    BuildContext context, {
    required EdgeInsets padding,
    bool withFootnote = true,
  }) {
    final footnote = withFootnote ? this.footnote : null;
    return ListView(
      padding: padding,
      children: [
        if (footnote != null) ...[
          TjFootnote(footnote),
          const SizedBox(height: groupGap),
        ],
        for (var i = 0; i < children.length; i++) ...[
          if (i > 0) const SizedBox(height: groupGap),
          children[i],
        ],
      ],
    );
  }

  Widget _desktopListContents(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < children.length; i++) ...[
          if (i > 0) const SizedBox(height: groupGap),
          children[i],
        ],
      ],
    );
  }

  Widget _desktopPage(BuildContext context, String crumb) {
    final scheme = context.colorScheme;
    final gutter = TjSpace.pageGutter(context);
    final body = this.body;
    final footnote = this.footnote;
    return ColoredBox(
      color: SurfaceLevel.page.colorOf(scheme),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Align(
            alignment: AlignmentDirectional.topStart,
            child: SizedBox(
              width: TjSpace.contentMaxWidth + gutter * 2,
              child: TjDesktopSubpageBar(
                title: title,
                crumb: crumb,
                actions: [for (final a in actions) TjHeaderAction.fromData(a)],
              ),
            ),
          ),
          if (footnote != null)
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: SizedBox(
                width: TjSpace.contentMaxWidth + gutter * 2,
                child: Padding(
                  padding: EdgeInsets.fromLTRB(gutter, TjSpace.xs, gutter, 0),
                  child: Text(
                    footnote,
                    style: TjText.captionRegular(
                      context,
                    ).copyWith(height: 17 / 12),
                  ),
                ),
              ),
            ),
          const SizedBox(height: TjSpace.sm),
          Expanded(
            child:
                body ??
                ListView(
                  padding: EdgeInsets.only(bottom: 16 + context.bottomInset),
                  children: [
                    Align(
                      alignment: AlignmentDirectional.topStart,
                      child: ConstrainedBox(
                        constraints: BoxConstraints(
                          maxWidth: TjSpace.contentMaxWidth + gutter * 2,
                        ),
                        child: Padding(
                          padding: EdgeInsets.symmetric(horizontal: gutter),
                          child: _desktopListContents(context),
                        ),
                      ),
                    ),
                  ],
                ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) =>
      BusinessPageStyle(enabled: true, child: Builder(builder: _build));

  Widget _build(BuildContext context) {
    final mobile =
        ViewScope.isMobileOf(context) && !ScaffoldSurface.of(context).isModal;
    final body = this.body;
    final modal = ScaffoldSurface.of(context).isModal;
    final crumb = desktopCrumb ?? context.tjStrings.settings;
    if (!mobile && !modal && searchState == null) {
      return _desktopPage(context, crumb);
    }
    if (!mobile) {
      return Scaffold(
        title: title,
        desktopCrumb: crumb,
        iconActions: actions,
        searchState: searchState,
        body: body == null
            ? Builder(
                builder: (context) => _list(
                  context,
                  padding: const EdgeInsets.symmetric(horizontal: 16).copyWith(
                    top: context.sectionsTopPadding,
                    bottom: 16 + context.bottomInset,
                  ),
                ),
              )
            : Column(
                children: [
                  if (footnote case final footnote?)
                    Padding(
                      padding: EdgeInsets.fromLTRB(
                        16,
                        context.sectionsTopPadding,
                        16,
                        groupGap,
                      ),
                      child: TjFootnote(footnote),
                    ),
                  Expanded(
                    child: Padding(
                      padding: EdgeInsets.fromLTRB(
                        16,
                        footnote == null ? context.sectionsTopPadding : 0,
                        16,
                        0,
                      ),
                      child: body,
                    ),
                  ),
                ],
              ),
      );
    }
    return ColoredBox(
      color: SurfaceLevel.page.colorOf(context.colorScheme),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(
            TjSpace.pageInset,
            18,
            TjSpace.pageInset,
            0,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TjSubpageHeader(
                title: title,
                actions: [for (final a in actions) TjHeaderAction.fromData(a)],
              ),
              const SizedBox(height: groupGap),
              Expanded(
                child: body == null
                    ? Builder(
                        builder: (context) => _list(
                          context,
                          padding: EdgeInsets.only(
                            bottom: 16 + context.bottomInset,
                          ),
                        ),
                      )
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          if (footnote case final footnote?) ...[
                            TjFootnote(footnote),
                            const SizedBox(height: groupGap),
                          ],
                          Expanded(child: body),
                        ],
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
