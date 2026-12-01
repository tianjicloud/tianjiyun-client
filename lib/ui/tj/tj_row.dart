import 'package:fl_clash/ui/icons/icons.dart';
import 'package:flutter/widgets.dart';
import 'package:prism_ui/prism_ui.dart';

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
  });

  factory TjRow.nav({
    Key? key,
    Widget? leading,
    required String title,
    String? subtitle,
    String? value,
    VoidCallback? onTap,
    bool destructive = false,
  }) => TjRow(
    key: key,
    leading: leading,
    title: title,
    subtitle: subtitle,
    trailing: _NavTrailing(value),
    onTap: onTap,
    destructive: destructive,
  );

  factory TjRow.toggle({
    Key? key,
    Widget? leading,
    required String title,
    String? subtitle,
    required bool value,
    ValueChanged<bool>? onChanged,
    bool destructive = false,
  }) => TjRow(
    key: key,
    leading: leading,
    title: title,
    subtitle: subtitle,
    trailing: Switch(value: value, onChanged: onChanged),
    onTap: onChanged == null ? null : () => onChanged(!value),
    destructive: destructive,
  );

  factory TjRow.check({
    Key? key,
    Widget? leading,
    required String title,
    String? subtitle,
    required bool selected,
    VoidCallback? onTap,
    bool destructive = false,
  }) => TjRow(
    key: key,
    leading: leading,
    title: title,
    subtitle: subtitle,
    trailing: selected
        ? const SelectionCheck()
        : const SizedBox(width: SelectionCheck.size),
    onTap: onTap,
    destructive: destructive,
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

  OutlinedBorder _shapeOf(ItemPosition? position) {
    if (position == null) {
      return TjRadius.highlightShape;
    }
    final first =
        position == ItemPosition.start || position == ItemPosition.startAndEnd;
    final last =
        position == ItemPosition.end || position == ItemPosition.startAndEnd;
    return AppShape.vertical(
      top: first ? TjRadius.card : AppCorner.none,
      bottom: last ? TjRadius.card : AppCorner.none,
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;
    final subtitle = this.subtitle;
    final row = ConstrainedBox(
      constraints: BoxConstraints(minHeight: subtitle == null ? 52 : 64),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: TjSpace.md,
          vertical: TjSpace.xs,
        ),
        child: Row(
          children: [
            if (leading case final leading?) ...[
              _LeadingWell(leading),
              const SizedBox(width: TjSpace.sm),
            ],
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TjText.body(context).copyWith(
                      color: destructive ? scheme.error : scheme.onSurface,
                    ),
                  ),
                  if (subtitle != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 2),
                      child: Text(
                        subtitle,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TjText.footnote(context),
                      ),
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
    );
    final onTap = this.onTap;
    if (onTap == null) {
      return row;
    }
    return PressSurface(
      fill: Colors.transparent,
      shape: _shapeOf(ItemPositionProvider.of(context)?.position),
      onPressed: onTap,
      child: row,
    );
  }
}

class _LeadingWell extends StatelessWidget {
  const _LeadingWell(this.child);

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;
    return SizedBox.square(
      dimension: 32,
      child: DecoratedBox(
        decoration: ShapeDecoration(
          color: SurfaceLevel.inset.colorOf(scheme),
          shape: TjRadius.chipShape,
        ),
        child: Center(
          child: IconTheme(
            data: IconThemeData(size: 18, color: scheme.onSurfaceVariant),
            child: child,
          ),
        ),
      ),
    );
  }
}

class _NavTrailing extends StatelessWidget {
  const _NavTrailing(this.value);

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
              style: TjText.footnote(context),
            ),
          ),
          const SizedBox(width: TjSpace.xxs),
        ],
        GlyphIcon(
          AppGlyphs.chevronForward,
          size: 18,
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
        style: TjText.footnote(context),
      ),
    );
  }
}
