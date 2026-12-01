import 'package:fl_clash/ui/tj/tj.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'harness.dart';

void main() {
  testWidgets('a const header builds with no actions', (tester) async {
    const header = TjPageHeader(title: 'Title');
    await tester.pumpWidget(tjHarness(const Center(child: header)));
    expect(find.text('Title'), findsOneWidget);
  });
}
