import 'package:fl_clash/ui/business_style.dart';
import 'package:fl_clash/ui/icons/icons.dart';
import 'package:flutter/widgets.dart';
import 'package:prism_ui/prism_ui.dart';

import 'tj_chip.dart';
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

  Color _delayColor(ColorScheme scheme) {
    final brightness = scheme.brightness;
    if (timeout) {
      return BusinessPalette.errorForegroundFor(brightness);
    }
    final delay = delayMs;
    if (delay == null) {
      return scheme.onSurfaceVariant;
    }
    if (delay < 150) {
      return BusinessPalette.connectedForegroundFor(brightness);
    }
    if (delay < 300) {
      return BusinessPalette.warningForegroundFor(brightness);
    }
    return BusinessPalette.errorForegroundFor(brightness);
  }

  Widget _delay(BuildContext context, Color color) {
    final scheme = context.colorScheme;
    if (testing) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          ActivityIndicator(size: 12, color: scheme.primary),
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
        Text(
          '$delay ms',
          style: TjText.number(TjText.footnote(context)).copyWith(color: color),
        ),
      ],
    );
  }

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
    final body = SizedBox(
      height: height,
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: narrow ? TjSpace.xs : TjSpace.sm,
        ),
        child: Row(
          children: [
            if (!narrow) ...[
              SizedBox(
                width: 34,
                child: Center(child: TjChip(label: regionCode)),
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
                  ? GlyphIcon(
                      AppGlyphs.check,
                      size: narrow ? 16 : 20,
                      fill: 1,
                      color: scheme.primary,
                    )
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
    return PressSurface(
      fill: selected
          ? scheme.primary.withValues(alpha: 0.08)
          : Colors.transparent,
      shape: _shapeOf(ItemPositionProvider.of(context)?.position),
      onPressed: onTap,
      child: body,
    );
  }
}
