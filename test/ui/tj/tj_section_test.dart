import 'package:fl_clash/ui/tj/tj.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'harness.dart';

void main() {
  testWidgets('a section draws one divider between its children', (
    tester,
  ) async {
    await tester.pumpWidget(
      tjHarness(
        const TjSection(
          title: 'Section',
          footer: 'Footer',
          children: [
            TjRow(title: 'One'),
            TjRow(title: 'Two'),
            TjRow(title: 'Three'),
          ],
        ),
      ),
    );
    expect(find.byType(TjSectionDivider), findsNWidgets(2));
  });

  testWidgets('an untitled section keeps a top gap unless it leads the list', (
    tester,
  ) async {
    double cardTopOf(WidgetTester tester) {
      final section = find.byType(TjSection);
      return tester
              .getTopLeft(
                find
                    .descendant(
                      of: section,
                      matching: find.byType(DecoratedBox),
                    )
                    .first,
              )
              .dy -
          tester.getTopLeft(section).dy;
    }

    await tester.pumpWidget(
      tjHarness(
        const Align(
          alignment: Alignment.topLeft,
          child: SizedBox(
            width: 390,
            child: TjSection(first: true, children: [TjRow(title: 'First')]),
          ),
        ),
      ),
    );
    expect(cardTopOf(tester), 0);

    await tester.pumpWidget(
      tjHarness(
        const Align(
          alignment: Alignment.topLeft,
          child: SizedBox(
            width: 390,
            child: TjSection(children: [TjRow(title: 'Next')]),
          ),
        ),
      ),
    );
    expect(cardTopOf(tester), 24);
  });

  testWidgets('a section header carries a trailing action', (tester) async {
    await tester.pumpWidget(
      tjHarness(
        const TjSection(
          title: 'Section',
          trailing: SizedBox(key: Key('action'), width: 24),
          children: [TjRow(title: 'One')],
        ),
      ),
    );
    expect(find.byKey(const Key('action')), findsOneWidget);
  });
}
