import 'package:fl_clash/ui/feedback/feedback.dart';
import 'package:fl_clash/ui/icons/icons.dart';
import 'package:flutter/widgets.dart';
import 'package:prism_ui/prism_ui.dart';

import 'tj_row_surface.dart';
import 'tj_switch.dart';
import 'tokens.dart';

class TjRow extends StatelessWidget {
  const TjRow({
    super.key,
    this.leading,
    required this.title,
    this.subtitle,
    this.trailing,
    this.onTap,
    this.destructive = false,
    this.highlighted = false,
    this.titleMaxLines = 2,
    this.subtitleMaxLines = 2,
    this.titleTooltip = false,
    this.wrapTitle = false,
    this.minHeight = 52,
  });

  factory TjRow.nav({
    Key? key,
    Widget? leading,
    required String title,
    String? subtitle,
    String? value,
    VoidCallback? onTap,
    bool destructive = false,
    int subtitleMaxLines = 2,
  }) => TjRow(
    key: key,
    leading: leading,
    title: title,
    subtitle: subtitle,
    trailing: TjNavTrailing(value),
    onTap: onTap,
    destructive: destructive,
    subtitleMaxLines: subtitleMaxLines,
  );

  factory TjRow.toggle({
    Key? key,
    Widget? leading,
    required String title,
    String? subtitle,
    required bool value,
    ValueChanged<bool>? onChanged,
    bool destructive = false,
    int subtitleMaxLines = 2,
  }) => TjRow(
    key: key,
    leading: leading,
    title: title,
    subtitle: subtitle,
    trailing: TjSwitch(value: value, onChanged: onChanged),
    onTap: onChanged == null ? null : () => onChanged(!value),
    destructive: destructive,
    subtitleMaxLines: subtitleMaxLines,
  );

  factory TjRow.check({
    Key? key,
    Widget? leading,
    required String title,
    String? subtitle,
    String? value,
    required bool selected,
    VoidCallback? onTap,
    bool destructive = false,
    int titleMaxLines = 2,
    bool titleTooltip = false,
    bool wrapTitle = false,
  }) => TjRow(
    key: key,
    leading: leading,
    title: title,
    subtitle: subtitle,
    trailing: _CheckTrailing(value: value, selected: selected),
    onTap: onTap,
    destructive: destructive,
    highlighted: selected,
    titleMaxLines: titleMaxLines,
    titleTooltip: titleTooltip,
    wrapTitle: wrapTitle,
  );

  factory TjRow.value({
    Key? key,
    Widget? leading,
    required String title,
    String? subtitle,
    required String value,
    bool destructive = false,
  }) => TjRow(
    key: key,
    leading: leading,
    title: title,
    subtitle: subtitle,
    trailing: _ValueTrailing(value),
    destructive: destructive,
  );

  final Widget? leading;
  final String title;
  final String? subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;
  final bool destructive;

  /// A selected row in a run stands out with the brand tint.
  final bool highlighted;

  final int titleMaxLines;
  final int subtitleMaxLines;
  final bool titleTooltip;

  /// Lets the title wrap without a line cap or ellipsis, for long option names.
  final bool wrapTitle;

  /// A choice row is shorter than a row that carries a control.
  final double minHeight;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;
    final subtitle = this.subtitle;
    final titleStyle = TjText.rowTitle(
      context,
    ).copyWith(color: destructive ? scheme.error : scheme.onSurface);
    final Widget titleText = wrapTitle
        ? EmojiText(title, style: titleStyle)
        : Text(
            title,
            maxLines: titleMaxLines,
            overflow: TextOverflow.ellipsis,
            style: titleStyle,
          );
    return TjRowContent(
      leading: leading == null ? null : _LeadingWell(leading!),
      title: titleTooltip
          ? Tooltip(message: title, child: titleText)
          : titleText,
      subtitle: subtitle == null
          ? null
          : Text(
              subtitle,
              maxLines: subtitleMaxLines,
              overflow: TextOverflow.ellipsis,
              style: TjText.rowSubtitle(context),
            ),
      trailing: trailing,
      onTap: onTap,
      highlighted: highlighted,
      minHeight: minHeight,
    );
  }
}

class TjRowContent extends StatelessWidget {
  const TjRowContent({
    super.key,
    required this.title,
    this.subtitle,
    this.leading,
    this.trailing,
    this.onTap,
    this.highlighted = false,
    this.minHeight = 52,
  });

  final double minHeight;
  final Widget title;
  final Widget? subtitle;
  final Widget? leading;
  final Widget? trailing;
  final VoidCallback? onTap;
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    final inset = onTap == null ? 0.0 : TjRowSurface.insetOf(context);
    final row = ConstrainedBox(
      constraints: BoxConstraints(minHeight: minHeight - inset * 2),
      child: Align(
        heightFactor: 1,
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: TjSpace.md - inset,
            vertical: 10 - inset,
          ),
          child: Row(
            children: [
              if (leading case final leading?) ...[
                leading,
                const SizedBox(width: TjSpace.sm),
              ],
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    title,
                    if (subtitle case final subtitle?)
                      Padding(
                        padding: const EdgeInsets.only(top: 2),
                        child: subtitle,
                      ),
                  ],
                ),
              ),
              if (trailing case final trailing?) ...[
                const SizedBox(width: TjSpace.sm),
                trailing,
              ],
            ],
          ),
        ),
      ),
    );
    if (onTap == null) {
      return row;
    }
    return TjRowSurface(selected: highlighted, onTap: onTap, child: row);
  }
}

class _LeadingWell extends StatelessWidget {
  const _LeadingWell(this.child);

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;
    return SizedBox.square(
      dimension: 30,
      child: DecoratedBox(
        decoration: ShapeDecoration(
          color: SurfaceLevel.inset.colorOf(scheme),
          shape: AppShape.all(9),
        ),
        child: Center(
          child: IconTheme(
            data: IconThemeData(size: 17, color: scheme.onSurfaceVariant),
            child: child,
          ),
        ),
      ),
    );
  }
}

const _checkSize = 24.0;

class _CheckTrailing extends StatelessWidget {
  const _CheckTrailing({required this.value, required this.selected});

  final String? value;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final value = this.value;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (value != null) ...[
          Text(value, style: TjText.rowValue(context)),
          const SizedBox(width: TjSpace.xs),
        ],
        if (selected)
          DrawnCheck(size: _checkSize, color: context.colorScheme.primary)
        else
          const SizedBox(width: _checkSize),
      ],
    );
  }
}

class TjNavTrailing extends StatelessWidget {
  const TjNavTrailing(this.value, {super.key});

  final String? value;

  @override
  Widget build(BuildContext context) {
    final value = this.value;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (value != null) ...[
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 160),
            child: Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TjText.rowValue(context),
            ),
          ),
          const SizedBox(width: 6),
        ],
        GlyphIcon(
          AppGlyphs.chevronForward,
          size: 16,
          color: context.colorScheme.onSurfaceVariant,
        ),
      ],
    );
  }
}

class _ValueTrailing extends StatelessWidget {
  const _ValueTrailing(this.value);

  final String value;

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 200),
      child: Text(
        value,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        textAlign: TextAlign.end,
        style: TjText.rowValue(context),
      ),
    );
  }
}
