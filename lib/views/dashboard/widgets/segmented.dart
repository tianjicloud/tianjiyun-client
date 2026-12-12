import 'package:fl_clash/ui/icons/icons.dart';
import 'package:fl_clash/ui/macos_style.dart';
import 'package:fl_clash/ui/tj/tj.dart';
import 'package:fl_clash/views/dashboard/business_theme.dart';
import 'package:fl_clash/views/dashboard/style.dart';
import 'package:flutter/widgets.dart';
import 'package:prism_ui/prism_ui.dart';

class BusinessSegment<T> {
  const BusinessSegment({required this.value, required this.label, this.glyph});

  final T value;
  final String label;
  final Glyph? glyph;
}

/// A compact segmented control with a neutral track and raised selection.
class BusinessSegmented<T> extends StatelessWidget {
  const BusinessSegmented({
    super.key,
    required this.items,
    required this.selected,
    required this.onSelected,
    this.height = 38,
    this.expand = false,
    this.mobile = false,
    this.segmentPadding,
  });

  final List<BusinessSegment<T>> items;
  final T selected;
  final ValueChanged<T>? onSelected;
  final double height;
  final bool expand;
  final bool mobile;
  final double? segmentPadding;

  @override
  Widget build(BuildContext context) {
    final colors = DashboardColors.of(context);
    final business = BusinessTheme.of(context);
    final row = Row(
      mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
      spacing: 4,
      children: [
        for (final item in items)
          if (expand)
            Expanded(child: _option(context, item))
          else
            _option(context, item),
      ],
    );
    return Container(
      padding: EdgeInsets.all(
        MacOSStyle.of(context) && !business
            ? 0
            : mobile
            ? 4
            : 2,
      ),
      decoration: ShapeDecoration(
        color: context.colorScheme.brightness == Brightness.dark
            ? colors.tone
            : colors.tone2,
        shape: AppShape.full,
      ),
      child: row,
    );
  }

  /// A segment's label: 13, semibold only where it is chosen.
  static TextStyle labelStyle(BuildContext context, {required bool selected}) =>
      selected ? TjText.footnoteStrong(context) : TjText.footnote(context);

  Widget _option(BuildContext context, BusinessSegment<T> item) {
    final controlHeight = BusinessTheme.of(context)
        ? height
        : MacOSMetrics.segmentedHeight(context, fallback: height);
    final isSelected = item.value == selected;
    final foreground = isSelected
        ? context.colorScheme.onSurface
        : context.colorScheme.onSurfaceVariant;
    final style = labelStyle(context, selected: isSelected);
    return PressRegion(
      shape: AppShape.full,
      overlay: PressRegion.hoverOverlay,
      onTap: onSelected == null ? null : () => onSelected!(item.value),
      child: Container(
        height: controlHeight,
        padding: EdgeInsets.symmetric(
          horizontal: segmentPadding ?? (mobile ? 7 : 9),
        ),
        decoration: ShapeDecoration(
          color: !isSelected
              ? null
              : context.colorScheme.brightness == Brightness.dark
              ? Color.lerp(
                  context.colorScheme.surfaceBright,
                  context.colorScheme.onSurface,
                  0.08,
                )
              : SurfaceLevel.card.colorOf(context.colorScheme),
          shape: AppShape.full,
          shadows: isSelected ? TjElevation.control(context) : null,
        ),
        child: Center(
          child: Row(
            mainAxisSize: MainAxisSize.min,
            spacing: 6,
            children: [
              if (item.glyph case final glyph?)
                GlyphIcon(glyph, size: mobile ? 14 : 16, color: foreground),
              if (expand)
                Flexible(
                  child: Text(
                    item.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: style.copyWith(color: foreground),
                  ),
                )
              else
                Text(
                  item.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: style.copyWith(color: foreground),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
