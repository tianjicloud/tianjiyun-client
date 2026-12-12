import 'package:fl_clash/ui/icons/icons.dart';
import 'package:fl_clash/ui/scaffold/scaffold.dart';
import 'package:fl_clash/ui/search_field.dart';
import 'package:fl_clash/ui/tj/tj_strings.dart';
import 'package:flutter/widgets.dart';
import 'package:prism_ui/prism_ui.dart' hide SearchField;

import 'tj_detail_page.dart';
import 'tj_page_header.dart' show BusinessPageStyle;
import 'tj_subpage_header.dart';
import 'tokens.dart';

/// A settings-detail page (T3) over a list that manages itself: search, a
/// selection mode, sorting and a loading bar. A phone gets the card back
/// button header; a desktop page keeps the [Scaffold] bar, which reads
/// "crumb / title" at 22/700.
class TjListPage extends StatefulWidget {
  const TjListPage({
    super.key,
    required this.title,
    this.footnote,
    this.actions = const [],
    this.iconActions = const [],
    this.selectionActions = const [],
    this.searchState,
    this.canSort = false,
    this.isLoading = false,
    this.desktopCrumb,
    required this.body,
  });

  final String title;
  final String? footnote;

  /// Widgets for the bar (a menu anchor, for one).
  final List<Widget> actions;
  final List<IconButtonData> iconActions;
  final List<IconButtonData> selectionActions;
  final AppBarSearchState? searchState;
  final bool canSort;
  final bool isLoading;
  final Widget body;

  /// The parent a desktop page's bar names before the title; null names the
  /// settings.
  final String? desktopCrumb;

  /// Padding for a list that fills [body]: a phone page is already inset by
  /// its header column, a desktop sheet is not.
  static EdgeInsets listPadding(BuildContext context) => context.isMobileView
      ? EdgeInsets.only(bottom: 16 + context.bottomInset)
      : EdgeInsets.fromLTRB(
          16,
          context.contentTopPadding,
          16,
          16 + context.bottomInset,
        );

  @override
  State<TjListPage> createState() => _TjListPageState();
}

class _TjListPageState extends State<TjListPage> {
  var _searching = false;
  var _sorting = false;

  @override
  Widget build(BuildContext context) =>
      BusinessPageStyle(enabled: true, child: Builder(builder: _build));

  Widget _build(BuildContext context) {
    final mobile =
        ViewScope.isMobileOf(context) && !ScaffoldSurface.of(context).isModal;
    final footnote = widget.footnote;
    if (!mobile) {
      return Scaffold(
        title: widget.title,
        desktopCrumb: widget.desktopCrumb ?? context.tjStrings.settings,
        actions: widget.actions,
        iconActions: widget.iconActions,
        selectionActions: widget.selectionActions,
        searchState: widget.searchState,
        canSort: widget.canSort,
        isLoading: widget.isLoading,
        body: footnote == null
            ? widget.body
            : Column(
                children: [
                  Padding(
                    padding: EdgeInsets.fromLTRB(
                      16,
                      context.sectionsTopPadding,
                      16,
                      TjDetailPage.groupGap,
                    ),
                    child: TjFootnote(footnote),
                  ),
                  Expanded(child: widget.body),
                ],
              ),
      );
    }
    final selecting = widget.selectionActions.isNotEmpty;
    final search = widget.searchState;
    final headerActions = <Widget>[
      if (selecting)
        for (final a in widget.selectionActions) TjHeaderAction.fromData(a)
      else ...[
        if (search != null)
          TjHeaderAction(
            glyph: AppGlyphs.search,
            tooltip: UiLocalizations.of(context).search,
            onPressed: () {
              if (_searching) search.onSearch('');
              setState(() => _searching = !_searching);
            },
          ),
        ...widget.actions,
        if (widget.canSort)
          TjHeaderAction.fromData(
            sortModeAction(
              context,
              sorting: _sorting,
              onPressed: () => setState(() => _sorting = !_sorting),
            ),
          ),
        for (final a in widget.iconActions) TjHeaderAction.fromData(a),
      ],
    ];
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
              TjSubpageHeader(title: widget.title, actions: headerActions),
              const SizedBox(height: TjDetailPage.groupGap),
              if (widget.isLoading) const LinearProgressIndicator(),
              if (_searching && search != null) ...[
                SearchField(
                  autofocus: true,
                  hintText: UiLocalizations.of(context).search,
                  onChanged: search.onSearch,
                ),
                const SizedBox(height: TjSpace.xs),
              ],
              if (footnote != null) ...[
                TjFootnote(footnote),
                const SizedBox(height: TjDetailPage.groupGap),
              ],
              Expanded(
                child: TopInsetScope(
                  inset: 0,
                  child: SortModeScope(
                    sorting: _sorting && widget.canSort,
                    child: widget.body,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
