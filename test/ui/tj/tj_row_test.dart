import 'package:fl_clash/ui/icons/icons.dart';
import 'package:fl_clash/ui/tj/tj.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:prism_ui/prism_ui.dart';

import 'harness.dart';

Widget _row(Widget child) =>
    tjHarness(Center(child: SizedBox(width: 320, child: child)));

void main() {
  testWidgets('a row without a subtitle is at least 52 tall', (tester) async {
    await tester.pumpWidget(_row(const TjRow(title: 'Title')));
    expect(tester.getSize(find.byType(TjRow)).height, greaterThanOrEqualTo(52));
  });

  testWidgets('a row with a subtitle is at least 64 tall', (tester) async {
    await tester.pumpWidget(
      _row(const TjRow(title: 'Title', subtitle: 'Subtitle')),
    );
    expect(tester.getSize(find.byType(TjRow)).height, greaterThanOrEqualTo(64));
  });

  testWidgets('a toggle row toggles when the row is tapped', (tester) async {
    var value = false;
    await tester.pumpWidget(
      tjHarness(
        Center(
          child: SizedBox(
            width: 320,
            child: StatefulBuilder(
              builder: (context, setState) => TjRow.toggle(
                title: 'Toggle',
                value: value,
                onChanged: (next) => setState(() => value = next),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Toggle'));
    await tester.pumpAndSettle();
    expect(value, isTrue);
  });

  testWidgets('a check row shows its check only while selected', (
    tester,
  ) async {
    await tester.pumpWidget(
      _row(TjRow.check(title: 'Selected', selected: true)),
    );
    expect(find.byType(SelectionCheck), findsOneWidget);

    await tester.pumpWidget(
      _row(TjRow.check(title: 'Selected', selected: false)),
    );
    expect(find.byType(SelectionCheck), findsNothing);
  });

  testWidgets('a check row shows its value beside the check', (tester) async {
    await tester.pumpWidget(
      _row(TjRow.check(title: 'Line', value: '12', selected: true)),
    );
    expect(find.text('12'), findsOneWidget);
    expect(find.byType(SelectionCheck), findsOneWidget);
  });

  testWidgets('a press does not change the row size', (tester) async {
    await tester.pumpWidget(_row(TjRow(title: 'Press', onTap: () {})));
    final before = tester.getSize(find.byType(TjRow));
    final gesture = await tester.startGesture(
      tester.getCenter(find.byType(TjRow)),
    );
    await tester.pump(const Duration(milliseconds: 60));
    expect(tester.getSize(find.byType(TjRow)), before);
    await gesture.up();
    await tester.pumpAndSettle();
  });

  for (final width in [320.0, 390.0]) {
    testWidgets('a long row fits without overflowing at $width', (
      tester,
    ) async {
      await tester.pumpWidget(
        tjHarness(
          Center(
            child: SizedBox(
              width: width,
              child: TjRow.nav(
                leading: const GlyphIcon(AppGlyphs.info),
                title: '一二三四五六七八九十一二三四五六七八九十一二三四五六七八九十一二三四五六七八九十',
                subtitle: '一二三四五六七八九十一二三四五六七八九十一二三四五六七八九十一二三四五六七八九十',
                value: '一二三四五六七八九十一二三四五六七八九十一二三四五六七八九十',
                onTap: () {},
              ),
            ),
          ),
        ),
      );
      expect(tester.takeException(), isNull);
    });
  }
}
