import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:prism_ui/prism_ui.dart';

import 'tj_row.dart';
import 'tj_page_header.dart';
import 'tokens.dart';

/// A row that is not a [TjRow] but leads with a control, so the divider under
/// it starts at its text.
abstract interface class TjLeadingRow {
  double get textStart;
}

class TjSectionDivider extends StatelessWidget {
  const TjSectionDivider({
    super.key,
    this.startInset = TjSpace.md,
    this.endInset = TjSpace.md,
  });

  final double startInset;
  final double endInset;

  @override
  Widget build(BuildContext context) {
    final devicePixelRatio = MediaQuery.devicePixelRatioOf(context);
    return SizedBox(
      // A column centers its children, which left the line no width at all.
      width: double.infinity,
      height: 0.5 / devicePixelRatio,
      child: Padding(
        padding: EdgeInsetsDirectional.only(start: startInset, end: endInset),
        child: ColoredBox(color: Divider.colorOf(context)),
      ),
    );
  }
}

enum TjSectionTitleKind {
  /// Above a card of several rows: 12 muted, 6 above the card.
  group,

  /// Inside a card at its top: 17 semibold.
  block,
}

class TjSectionHeader extends StatelessWidget {
  const TjSectionHeader({
    super.key,
    required this.title,
    this.trailing,
    this.gutter,
    this.top = TjSpace.xl,
    this.kind = TjSectionTitleKind.group,
  });

  final String title;
  final Widget? trailing;
  final double? gutter;
  final double top;
  final TjSectionTitleKind kind;

  static TextStyle styleOf(BuildContext context, TjSectionTitleKind kind) =>
      switch (kind) {
        TjSectionTitleKind.group => TjText.rowSubtitle(context),
        TjSectionTitleKind.block => TjText.title2(context),
      };

  static double gapOf(TjSectionTitleKind kind) => switch (kind) {
    TjSectionTitleKind.group => _groupGap,
    TjSectionTitleKind.block => TjSpace.xs,
  };

  @override
  Widget build(BuildContext context) {
    final inset = gutter ?? TjSpace.pageGutter(context);
    final trailing = this.trailing;
    return Padding(
      padding: EdgeInsetsDirectional.only(
        start: inset + TjSpace.md,
        end: inset + TjSpace.md,
        top: top,
        bottom: gapOf(kind),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: styleOf(context, kind),
            ),
          ),
          if (trailing != null) ...[
            const SizedBox(width: TjSpace.xs),
            trailing,
          ],
        ],
      ),
    );
  }
}

const _groupGap = 6.0;

/// prism's [ListHeader] in the group style.
class TjGroupListHeader extends StatelessWidget {
  const TjGroupListHeader({
    super.key,
    required this.title,
    this.actions = const [],
    this.trailing,
    this.padding,
  });

  static const _actionSize = TonalButtonSize.section;

  final String title;
  final List<IconButtonData> actions;
  final Widget? trailing;
  final EdgeInsets? padding;

  Widget _buildActions() {
    final grouped = actions.length > 1 ? actions.take(2) : null;
    return TonalButtonTheme(
      size: _actionSize,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: appBarActionSpace,
        children: [
          if (grouped != null)
            TonalButtonGroup(
              size: _actionSize,
              children: [
                for (final data in grouped) AppBarActionButton(data: data),
              ],
            ),
          for (final data in actions.skip(grouped?.length ?? 0))
            ElasticPress(
              enabled: !data.isLoading && data.onPressed != null,
              child: AppBarActionButton(data: data),
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final padding = this.padding ?? listHeaderPaddingOf(context);
    final style = TjSectionHeader.styleOf(context, TjSectionTitleKind.group);
    final text = Text(
      title,
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
      style: style,
    );
    final trailing = this.trailing;
    if (actions.isEmpty && trailing == null) {
      return Padding(
        padding: EdgeInsets.fromLTRB(
          padding.left,
          padding.top,
          padding.right,
          _groupGap,
        ),
        child: Align(alignment: AlignmentDirectional.centerStart, child: text),
      );
    }
    final buttonHeight = _actionSize.button;
    final lineHeight = (style.fontSize ?? 12) * (style.height ?? 1);
    final overhang = (buttonHeight - lineHeight) / 2;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        padding.left,
        math.max(0, padding.top - overhang),
        padding.right,
        math.max(0, _groupGap - overhang),
      ),
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: buttonHeight),
        child: Row(
          spacing: 12,
          children: [
            Expanded(child: text),
            ?trailing,
            if (actions.isNotEmpty) _buildActions(),
          ],
        ),
      ),
    );
  }
}

Widget tjGroupSection({
  String? title,
  required Iterable<Widget> items,
  List<IconButtonData> actions = const [],
  String? footer,
}) {
  return Column(
    children: [
      if (items.isNotEmpty)
        title != null
            ? TjGroupListHeader(title: title, actions: actions)
            : const ListSectionGap(),
      generateGroup(items),
      if (items.isNotEmpty && footer != null) ListFooter(text: footer),
    ],
  );
}

Widget tjGroupSliverSection<T>({
  String? title,
  required List<T> items,
  required Widget Function(T item) itemBuilder,
  List<IconButtonData> actions = const [],
  String? footer,
}) {
  if (items.isEmpty) {
    return const SliverToBoxAdapter();
  }
  return SliverMainAxisGroup(
    slivers: [
      SliverToBoxAdapter(
        child: title != null
            ? TjGroupListHeader(title: title, actions: actions)
            : const ListSectionGap(),
      ),
      SliverPrismList(
        itemCount: items.length,
        itemBuilder: (_, index) => ItemPositionProvider(
          position: ItemPosition.get(index, items.length),
          child: itemBuilder(items[index]),
        ),
      ),
      if (footer != null) SliverToBoxAdapter(child: ListFooter(text: footer)),
    ],
  );
}

Widget tjGroupAnimatedSection({
  String? title,
  required List<Widget> items,
  String? footer,
}) {
  return Column(
    children: [
      if (items.isNotEmpty)
        title != null
            ? TjGroupListHeader(title: title)
            : const ListSectionGap(),
      AnimatedEntries(grouped: true, children: items),
      if (items.isNotEmpty && footer != null) ListFooter(text: footer),
    ],
  );
}

class TjSectionColumn extends InheritedWidget {
  const TjSectionColumn({super.key, required super.child});

  @override
  bool updateShouldNotify(TjSectionColumn oldWidget) => false;
}

class TjSection extends StatelessWidget {
  const TjSection({
    super.key,
    this.title,
    this.trailing,
    this.footer,
    this.first = false,
    this.gutter,
    this.headerTop = TjSpace.xl,
    this.edgeToEdgeDividers = false,
    this.titleKind = TjSectionTitleKind.group,
    required this.children,
  });

  final String? title;

  final TjSectionTitleKind titleKind;
  final Widget? trailing;
  final String? footer;
  final bool first;
  final double? gutter;
  final double headerTop;

  /// Whether the dividers run the card's full width, as a few designs draw
  /// them, rather than starting at each row's text.
  final bool edgeToEdgeDividers;
  final List<Widget> children;

  static bool containsRow(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_SectionRows>()?.enabled ??
      false;

  static double _textStartOf(Widget child) => child is TjLeadingRow
      ? (child as TjLeadingRow).textStart
      : child is TjRow && child.leading != null
      ? TjSpace.md + 30 + TjSpace.sm
      : TjSpace.md;

  List<Widget> _rows() {
    final rows = <Widget>[];
    for (var index = 0; index < children.length; index++) {
      rows.add(
        ItemPositionProvider(
          position: ItemPosition.get(index, children.length),
          child: children[index],
        ),
      );
      if (index < children.length - 1) {
        rows.add(
          edgeToEdgeDividers
              ? const TjSectionDivider(startInset: 0, endInset: 0)
              : TjSectionDivider(startInset: _textStartOf(children[index])),
        );
      }
    }
    return rows;
  }

  @override
  Widget build(BuildContext context) {
    final inColumn =
        context.dependOnInheritedWidgetOfExactType<TjSectionColumn>() != null;
    final gutter =
        this.gutter ?? (inColumn ? 0.0 : TjSpace.pageGutter(context));
    final title = this.title;
    final insetTitle = inColumn && first && title != null;
    final styleRows =
        BusinessPageStyle.enabledOf(context) &&
        !ScaffoldSurface.of(context).isModal;
    final level = context.raisedSurfaceLevel;
    final scheme = context.colorScheme;
    final footer = this.footer;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (title != null && !insetTitle)
          TjSectionHeader(
            title: title,
            trailing: trailing,
            gutter: gutter,
            top: headerTop,
            kind: titleKind,
          ),
        if (children.isNotEmpty)
          Padding(
            padding: EdgeInsetsDirectional.only(
              top: title == null && !first ? TjSpace.xl : 0,
            ),
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: gutter),
              child: DecoratedBox(
                decoration: ShapeDecoration(
                  color: level.colorOf(scheme),
                  shape: TjRadius.cardShape,
                  shadows: TjElevation.card(context),
                ),
                child: SurfaceScope(
                  level: level,
                  child: _SectionRows(
                    enabled: styleRows,
                    child: Column(
                      children: [
                        if (insetTitle)
                          TjSectionHeader(
                            title: title,
                            trailing: trailing,
                            gutter: 0,
                            top: TjSpace.sm,
                            kind: TjSectionTitleKind.block,
                          ),
                        ..._rows(),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        if (footer != null)
          Padding(
            padding: EdgeInsetsDirectional.only(
              start: gutter + TjSpace.md,
              end: gutter + TjSpace.md,
              top: TjSpace.xs,
            ),
            child: Text(footer, style: TjText.rowSubtitle(context)),
          ),
      ],
    );
  }
}

class _SectionRows extends InheritedWidget {
  const _SectionRows({required this.enabled, required super.child});

  final bool enabled;

  @override
  bool updateShouldNotify(_SectionRows oldWidget) =>
      enabled != oldWidget.enabled;
}
