import 'package:fl_clash/ui/business_style.dart';
import 'package:fl_clash/ui/feedback/feedback.dart';
import 'package:fl_clash/ui/region_code_badge.dart';
import 'package:flutter/widgets.dart';
import 'package:prism_ui/prism_ui.dart';

import 'tj_chip.dart';
import 'tj_row_surface.dart';
import 'tj_strings.dart';
import 'tokens.dart';

class TjLineRow extends StatelessWidget {
  const TjLineRow({
    super.key,
    required this.regionCode,
    required this.name,
    this.tags = const [],
    this.delayMs,
    this.timeout = false,
    this.testing = false,
    this.selected = false,
    this.height = 64,
    this.compact = false,
    this.narrow = false,
    this.action,
    this.onTap,
  });

  final String regionCode;
  final String name;
  final List<String> tags;
  final int? delayMs;
  final bool timeout;
  final bool testing;
  final bool selected;
  final double height;
  final bool compact;
  final bool narrow;
  final Widget? action;
  final VoidCallback? onTap;

  Color _delayColor(ColorScheme scheme) =>
      businessDelayColor(scheme, timeout ? -1 : delayMs);

  Widget _delay(BuildContext context, Color color) {
    final scheme = context.colorScheme;
    if (testing) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          TestingBolt(testing: true, size: 12, color: scheme.primary),
          const SizedBox(width: TjSpace.xxs),
          Text('—', style: TjText.footnote(context)),
        ],
      );
    }
    if (timeout) {
      return Text(
        context.tjStrings.timeout,
        style: TjText.footnote(context).copyWith(color: color),
      );
    }
    final delay = delayMs;
    if (delay == null) {
      return Text('—', style: TjText.footnote(context).copyWith(color: color));
    }
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        DecoratedBox(
          decoration: ShapeDecoration(color: color, shape: AppShape.circle),
          child: const SizedBox.square(dimension: 6),
        ),
        const SizedBox(width: TjSpace.xxs),
        RollingNumber(
          value: '$delay',
          style: TjText.number(TjText.footnote(context)).copyWith(color: color),
        ),
        Text(
          ' ms',
          style: TjText.number(TjText.footnote(context)).copyWith(color: color),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;
    final inset = TjRowSurface.insetOf(context);
    final body = SizedBox(
      height: height - inset * 2,
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: (narrow ? TjSpace.xs : TjSpace.sm) - inset,
        ),
        child: Row(
          children: [
            if (!narrow) ...[
              SizedBox(
                width: 34,
                child: Center(child: RegionCodeBadge(code: regionCode)),
              ),
              const SizedBox(width: TjSpace.sm),
            ],
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: selected
                        ? TjText.bodyStrong(context)
                        : TjText.body(context),
                  ),
                  if (!compact && !narrow && tags.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: TjSpace.xxs),
                      child: SizedBox(
                        height: TjChip.height,
                        child: ClipRect(
                          child: OverflowBox(
                            alignment: Alignment.centerLeft,
                            maxWidth: double.infinity,
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                for (
                                  var index = 0;
                                  index < tags.length;
                                  index++
                                ) ...[
                                  if (index > 0)
                                    const SizedBox(width: TjSpace.xxs),
                                  TjChip(label: tags[index]),
                                ],
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            SizedBox(width: narrow ? TjSpace.xxs : TjSpace.sm),
            SizedBox(
              width: narrow ? 48 : 72,
              child: Align(
                alignment: Alignment.centerRight,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerRight,
                  child: _delay(context, _delayColor(scheme)),
                ),
              ),
            ),
            SizedBox(width: narrow ? 4 : TjSpace.xs),
            SizedBox(
              width: narrow ? 16 : 20,
              child: selected
                  ? DrawnCheck(size: narrow ? 16 : 20, color: scheme.primary)
                  : null,
            ),
            if (action != null) ...[
              const SizedBox(width: TjSpace.xxs),
              action!,
            ],
          ],
        ),
      ),
    );
    return _LineSelectionPop(
      selected: selected,
      child: TjRowSurface(selected: selected, onTap: onTap, child: body),
    );
  }
}

/// A selected line settles in with one small bounce; nothing else about it
/// moves, so the list keeps its layout.
class _LineSelectionPop extends StatefulWidget {
  const _LineSelectionPop({required this.selected, required this.child});

  final bool selected;
  final Widget child;

  @override
  State<_LineSelectionPop> createState() => _LineSelectionPopState();
}

class _LineSelectionPopState extends State<_LineSelectionPop>
    with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(
    vsync: this,
    duration: FeedbackTokens.settle,
    value: 1,
  );
  late final _curve = CurvedAnimation(
    parent: _controller,
    curve: Curves.easeOutBack,
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _controller.duration = FeedbackTokens.of(context, FeedbackTokens.settle);
  }

  @override
  void didUpdateWidget(covariant _LineSelectionPop oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.selected || !widget.selected) return;
    if (_controller.duration == Duration.zero) {
      _controller.value = 1;
    } else {
      _controller.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _curve.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _curve,
      builder: (context, child) {
        final lift = widget.selected ? 0.015 * (1 - _curve.value) : 0.0;
        return Transform.scale(scale: 1 + lift, child: child);
      },
      child: widget.child,
    );
  }
}
