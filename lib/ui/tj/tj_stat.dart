import 'package:flutter/widgets.dart';

import 'tokens.dart';

enum TjStatSize { regular, large }

class TjStat extends StatelessWidget {
  const TjStat({
    super.key,
    required this.label,
    required this.value,
    this.unit,
    this.footnote,
    this.valueColor,
    this.size = TjStatSize.regular,
    this.minWidth,
  });

  final String label;
  final String value;
  final String? unit;
  final String? footnote;
  final Color? valueColor;
  final TjStatSize size;
  final double? minWidth;

  @override
  Widget build(BuildContext context) {
    final valueStyle = switch (size) {
      TjStatSize.regular => TjText.title2(context),
      TjStatSize.large => TjText.display(context),
    };
    final color = valueColor;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TjText.caption(context),
        ),
        const SizedBox(height: TjSpace.xxs),
        ConstrainedBox(
          constraints: BoxConstraints(minWidth: minWidth ?? 0),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final valueText = Text(
                value,
                maxLines: 1,
                softWrap: false,
                overflow: TextOverflow.ellipsis,
                style: TjText.number(valueStyle).copyWith(color: color),
              );
              return Row(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  if (constraints.maxWidth.isFinite)
                    Flexible(child: valueText)
                  else
                    valueText,
                  if (unit case final unit?) ...[
                    const SizedBox(width: 2),
                    Text(unit, style: TjText.footnote(context)),
                  ],
                ],
              );
            },
          ),
        ),
        if (footnote case final footnote?) ...[
          const SizedBox(height: TjSpace.xxs),
          Text(
            footnote,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TjText.footnote(context),
          ),
        ],
      ],
    );
  }
}
