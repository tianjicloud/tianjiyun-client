import 'package:fl_clash/ui/tj/tj.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:prism_ui/prism_ui.dart';

import 'harness.dart';

void main() {
  testWidgets('a const header builds with no actions', (tester) async {
    const header = TjPageHeader(title: 'Title');
    await tester.pumpWidget(tjHarness(const Center(child: header)));
    expect(find.text('Title'), findsOneWidget);
  });

  testWidgets('a header clamps top padding when appBarInset is zero', (
    tester,
  ) async {
    await tester.pumpWidget(
      tjHarness(
        const FloatingBarScope(
          inset: 0,
          child: Align(
            alignment: Alignment.topCenter,
            child: TjPageHeader(title: 'Embedded'),
          ),
        ),
      ),
    );
    expect(tester.takeException(), isNull);
    expect(find.text('Embedded'), findsOneWidget);
  });
}
