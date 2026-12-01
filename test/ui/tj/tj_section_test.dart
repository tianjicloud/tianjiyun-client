import 'package:fl_clash/ui/tj/tj.dart';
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
}
