import 'package:fl_clash/ui/tj/tokens.dart';
import 'package:flutter/widgets.dart';
import 'package:prism_ui/prism_ui.dart';

/// One option of a [TjSegmented]: a value, its label, and an optional mark
/// that follows the label, such as an unread dot.
class TjSegment<T> {
  const TjSegment({required this.value, required this.label, this.trailing});

  final T value;
  final String label;
  final Widget? trailing;
}

/// The quiet segmented control: an inset track with the chosen option raised
/// as a card, at the size the design system sets for a page.
class TjSegmented<T> extends StatelessWidget {
  const TjSegmented({
    super.key,
    required this.segments,
    required this.value,
    required this.onChanged,
  });

  final List<TjSegment<T>> segments;
  final T value;
  final ValueChanged<T> onChanged;

  static const _radius = 13.0;
  static const _segmentRadius = 10.0;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;
    return DecoratedBox(
      decoration: ShapeDecoration(
        color: SurfaceLevel.inset.colorOf(scheme),
        shape: AppShape.all(_radius),
      ),
      child: Padding(
        padding: const EdgeInsets.all(3),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final segment in segments)
              _Segment(
                segment: segment,
                selected: segment.value == value,
                onPressed: () => onChanged(segment.value),
              ),
          ],
        ),
      ),
    );
  }
}

class _Segment<T> extends StatelessWidget {
  const _Segment({
    required this.segment,
    required this.selected,
    required this.onPressed,
  });

  final TjSegment<T> segment;
  final bool selected;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;
    final shape = AppShape.all(TjSegmented._segmentRadius);
    final foreground = selected ? scheme.onSurface : scheme.onSurfaceVariant;
    return DecoratedBox(
      decoration: ShapeDecoration(
        color: selected
            ? SurfaceLevel.card.colorOf(scheme)
            : const Color(0x00000000),
        shape: shape,
        shadows: selected ? TjElevation.control(context) : null,
      ),
      child: PressSurface(
        fill: const Color(0x00000000),
        shape: shape,
        onPressed: onPressed,
        child: SizedBox(
          height: 32,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 22),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  segment.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style:
                      (selected
                              ? TjText.footnoteStrong(context)
                              : TjText.footnote(context))
                          .copyWith(color: foreground),
                ),
                if (segment.trailing case final trailing?) ...[
                  const SizedBox(width: 5),
                  trailing,
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
