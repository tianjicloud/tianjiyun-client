import 'package:flutter/widgets.dart';
import 'package:prism_ui/measure.dart';

/// A TjText step, such as `TjText.rowTitle`.
typedef TjTextStep = TextStyle Function(BuildContext context);

final _lineHeights = Expando<Map<TjTextStep, double>>('TjMeasure');

/// Line heights on the TjText scale, for the extents a virtual list or grid
/// has to know before it lays a row out.
///
/// Prism's [Measure] only reads its own AppTextStyle steps; this lays one line
/// of the actual TjText style out with the same painter, so a box sized from
/// it fits the text at the system text scale and the app's text size setting
/// alike. [MeasureScope] makes a new [Measure] whenever either changes, which
/// drops this cache with it.
extension TjMeasure on Measure {
  /// The height of one line of [step].
  double lineHeight(TjTextStep step) =>
      (_lineHeights[this] ??= {})[step] ??= styleLineHeight(step(context));

  /// The height of one line of [style], for a step with extra features such
  /// as tabular figures or another font.
  double styleLineHeight(TextStyle style) =>
      computeTextSize(Text('X', style: style)).height;
}
