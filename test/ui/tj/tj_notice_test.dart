import 'package:fl_clash/ui/business_style.dart';
import 'package:fl_clash/ui/tj/tj.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:prism_ui/prism_ui.dart';

import 'harness.dart';

Widget _notice(TjNoticeLevel level, {bool dark = false}) => tjHarness(
  Center(
    child: SizedBox(
      width: 360,
      child: TjNotice(level: level, title: 'Title', message: 'Message'),
    ),
  ),
  brightness: dark ? Brightness.dark : Brightness.light,
);

Color _fillOf(WidgetTester tester) {
  final box = tester.widget<DecoratedBox>(
    find
        .descendant(
          of: find.byType(TjNotice),
          matching: find.byType(DecoratedBox),
        )
        .first,
  );
  return (box.decoration as ShapeDecoration).color!;
}

Color _textColor(WidgetTester tester, String text) =>
    tester.widget<Text>(find.text(text)).style!.color!;

double _contrast(Color a, Color b) {
  final first = a.computeLuminance();
  final second = b.computeLuminance();
  final lighter = first > second ? first : second;
  final darker = first > second ? second : first;
  return (lighter + 0.05) / (darker + 0.05);
}

void main() {
  testWidgets('each level fills with its own container color', (tester) async {
    final expected = <TjNoticeLevel, Color Function(ColorScheme)>{
      TjNoticeLevel.warn: (scheme) =>
          BusinessPalette.warningContainerFor(scheme.brightness),
      TjNoticeLevel.danger: (scheme) =>
          BusinessPalette.errorBackgroundFor(scheme.brightness),
      TjNoticeLevel.info: (scheme) => Color.alphaBlend(
        scheme.primaryContainer.withValues(alpha: 0.5),
        SurfaceLevel.card.colorOf(scheme),
      ),
    };

    for (final entry in expected.entries) {
      await tester.pumpWidget(_notice(entry.key));
      final scheme = Theme.of(
        tester.element(find.byType(TjNotice)),
      ).colorScheme;
      expect(_fillOf(tester), entry.value(scheme));
    }
  });

  for (final level in TjNoticeLevel.values) {
    testWidgets('$level keeps its text readable on its fill in the dark', (
      tester,
    ) async {
      await tester.pumpWidget(_notice(level, dark: true));
      final fill = _fillOf(tester);
      expect(
        _contrast(_textColor(tester, 'Title'), fill),
        greaterThanOrEqualTo(4.5),
      );
      expect(
        _contrast(_textColor(tester, 'Message'), fill),
        greaterThanOrEqualTo(4.5),
      );
    });
  }
}
