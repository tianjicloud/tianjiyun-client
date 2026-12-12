import 'package:fl_clash/state.dart';
import 'package:fl_clash/ui/tj/tj.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:prism_ui/prism_ui.dart';

import '../../helpers/test_app.dart';

const _steps = <String, TjTextStep>{
  'rowTitle': TjText.rowTitle,
  'subheadline': TjText.subheadline,
  'bodyStrong': TjText.bodyStrong,
  'title2': TjText.title2,
  'footnote': TjText.footnote,
  'footnoteStrong': TjText.footnoteStrong,
  'captionRegular': TjText.captionRegular,
  'captionStrong': TjText.captionStrong,
  'micro': TjText.micro,
  'microStrong': TjText.microStrong,
};

void main() {
  for (final scale in [1.0, 1.3, 1.4]) {
    testWidgets('a TjText line measures what it renders at $scale', (
      tester,
    ) async {
      await tester.pumpWidget(
        TestApp(
          textScale: scale,
          child: Builder(
            builder: (context) => Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final MapEntry(:key, :value) in _steps.entries)
                  Text('$key 天机 Ág', key: ValueKey(key), style: value(context)),
              ],
            ),
          ),
        ),
      );
      final measure = globalState.measure;
      for (final MapEntry(:key, :value) in _steps.entries) {
        final rendered = tester.getSize(find.byKey(ValueKey(key))).height;
        expect(
          measure.lineHeight(value),
          moreOrLessEquals(rendered, epsilon: 0.01),
          reason: '$key at $scale',
        );
        // Each step's leading, scaled; the engine rounds a scaled line to a
        // whole pixel, which is why a list measures instead of multiplying.
        final style = value(tester.element(find.byKey(ValueKey(key))));
        expect(
          rendered,
          moreOrLessEquals(
            style.fontSize! * style.height! * scale,
            epsilon: 0.5,
          ),
          reason: '$key at $scale',
        );
      }
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('a new text scale measures anew', (tester) async {
    Future<double> rowTitleAt(double scale) async {
      await tester.pumpWidget(
        TestApp(textScale: scale, child: const SizedBox.shrink()),
      );
      return globalState.measure.lineHeight(TjText.rowTitle);
    }

    expect(await rowTitleAt(1.0), moreOrLessEquals(22, epsilon: 0.01));
    expect(await rowTitleAt(1.3), moreOrLessEquals(22 * 1.3, epsilon: 0.5));
    expect(await rowTitleAt(1.0), moreOrLessEquals(22, epsilon: 0.01));
  });

  testWidgets(
    'prism steps and the TjText steps replacing them differ in leading',
    (tester) async {
      // Why a box sized by the prism step a page used to set clips the TjText
      // step that replaced it: a two-line proxy name was 2 × 20, its 15/22
      // rowTitle needs 2 × 22.
      await tester.pumpWidget(const TestApp(child: SizedBox.shrink()));
      final measure = globalState.measure;
      expect(measure.textHeight(AppTextStyle.subheadline), 20);
      expect(measure.lineHeight(TjText.rowTitle), 22);
      expect(measure.textHeight(AppTextStyle.caption2), 13);
      expect(measure.lineHeight(TjText.micro), 14);
    },
  );
}
