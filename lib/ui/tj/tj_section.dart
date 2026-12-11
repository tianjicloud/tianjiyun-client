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

class TjSectionHeader extends StatelessWidget {
  const TjSectionHeader({
    super.key,
    required this.title,
    this.trailing,
    this.gutter,
    this.top = TjSpace.xl,
  });

  final String title;
  final Widget? trailing;
  final double? gutter;
  final double top;

  @override
  Widget build(BuildContext context) {
    final inset = gutter ?? TjSpace.pageGutter(context);
    final trailing = this.trailing;
    return Padding(
      padding: EdgeInsetsDirectional.only(
        start: inset + TjSpace.md,
        end: inset + TjSpace.md,
        top: top,
        bottom: TjSpace.xs,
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
          if (trailing != null) ...[
            const SizedBox(width: TjSpace.xs),
            trailing,
          ],
        ],
      ),
    );
  }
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
    required this.children,
  });

  final String? title;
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
