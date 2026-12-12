// Prism's AppTextStyle sizes are constants no theme reaches, and prism is a
// pinned submodule: these wrap its widgets under the same names, with the text
// on the TjText scale, and ui.dart exports them in place of prism's.
import 'package:fl_clash/ui/tj/tokens.dart';
import 'package:flutter/widgets.dart';
import 'package:prism_ui/prism_ui.dart' as prism;
import 'package:prism_ui/prism_ui.dart'
    show
        ButtonStyle,
        ButtonTheme,
        ButtonThemeData,
        IconButtonData,
        ItemPosition,
        ItemPositionProvider,
        ListHeader,
        ListSectionGap,
        AdaptiveSizeExt,
        SliverPrismList,
        generateGroup;

/// [style]'s size and leading only: prism keeps the colour and weight.
class _Scaled extends StatelessWidget {
  const _Scaled({required this.style, required this.child});

  final TextStyle Function(BuildContext context) style;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final scale = style(context);
    final inherited = DefaultTextStyle.of(context);
    final base = inherited.style;
    // Scale the inherited style rather than restate it, so prism's colour and
    // weight stay and no size is spelled out here.
    final from = base.fontSize;
    return DefaultTextStyle(
      style: from == null
          ? base.merge(scale)
          : base
                .apply(fontSizeFactor: scale.fontSize! / from)
                .copyWith(height: scale.height),
      textAlign: inherited.textAlign,
      softWrap: inherited.softWrap,
      overflow: inherited.overflow,
      maxLines: inherited.maxLines,
      textWidthBasis: inherited.textWidthBasis,
      textHeightBehavior: inherited.textHeightBehavior,
      child: child,
    );
  }
}

class TjRowTitleText extends StatelessWidget {
  const TjRowTitleText({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) =>
      _Scaled(style: TjText.rowTitle, child: child);
}

class TjRowSubtitleText extends StatelessWidget {
  const TjRowSubtitleText({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) =>
      _Scaled(style: TjText.rowSubtitle, child: child);
}

/// Message 15/22 and every action 15/600, as a primary button is.
class AlertDialog extends StatelessWidget {
  final String title;
  final Widget? trailing;
  final Widget? child;
  final List<Widget>? actions;
  final EdgeInsets? padding;
  final bool hasFields;
  final bool destructive;

  const AlertDialog({
    super.key,
    required this.title,
    this.trailing,
    this.actions,
    this.child,
    this.padding,
    this.hasFields = false,
    this.destructive = false,
  });

  @override
  Widget build(BuildContext context) {
    final child = this.child;
    return prism.AlertDialog(
      title: title,
      trailing: trailing,
      padding: padding,
      hasFields: hasFields,
      destructive: destructive,
      actions: actions
          ?.map((action) => _AlertActionText(child: action))
          .toList(),
      child: child == null
          ? null
          : _Scaled(style: TjText.subheadline, child: child),
    );
  }
}

class _AlertActionText extends StatelessWidget {
  const _AlertActionText({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => ButtonTheme.merge(
    data: ButtonThemeData(
      text: ButtonStyle(textStyle: TjText.subheadlineStrong(context)),
    ),
    child: child,
  );
}

class DecorationListItem extends StatelessWidget {
  final Widget title;
  final Widget? subtitle;
  final Widget? leading;
  final Widget? trailing;
  final bool? isSelected;
  final double? horizontalTitleGap;
  final EdgeInsetsGeometry? contentPadding;
  final VoidCallback? onPressed;
  final double? minVerticalPadding;
  final bool invalid;

  const DecorationListItem({
    super.key,
    this.contentPadding,
    required this.title,
    this.leading,
    this.trailing,
    this.subtitle,
    this.isSelected,
    this.onPressed,
    this.horizontalTitleGap,
    this.minVerticalPadding,
    this.invalid = false,
  });

  @override
  Widget build(BuildContext context) {
    final subtitle = this.subtitle;
    return prism.DecorationListItem(
      contentPadding: contentPadding,
      title: TjRowTitleText(child: title),
      leading: leading,
      trailing: trailing,
      subtitle: subtitle == null ? null : TjRowSubtitleText(child: subtitle),
      isSelected: isSelected,
      onPressed: onPressed,
      horizontalTitleGap: horizontalTitleGap,
      minVerticalPadding: minVerticalPadding,
      invalid: invalid,
    );
  }
}

class ListFooter extends StatelessWidget {
  final String text;

  const ListFooter({super.key, required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      alignment: Alignment.centerLeft,
      padding:
          const EdgeInsets.only(left: 16, right: 16, top: 8) * 1.mAp(context),
      child: Text(text, style: TjText.rowSubtitle(context)),
    );
  }
}

Widget generateSection({
  String? title,
  required Iterable<Widget> items,
  List<IconButtonData> actions = const [],
  String? footer,
}) {
  return Column(
    children: [
      if (items.isNotEmpty)
        title != null
            ? ListHeader(title: title, actions: actions)
            : const ListSectionGap(),
      generateGroup(items),
      if (items.isNotEmpty && footer != null) ListFooter(text: footer),
    ],
  );
}

Widget generateSliverSection<T>({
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
            ? ListHeader(title: title, actions: actions)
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
