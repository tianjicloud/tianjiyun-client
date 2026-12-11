import 'package:fl_clash/ui/business_style.dart';
import 'package:fl_clash/ui/tj/tj.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:prism_ui/prism_ui.dart';

import 'harness.dart';

void main() {
  testWidgets('a selected choice uses the brand color and a tap fires', (
    tester,
  ) async {
    var tapped = 0;
    await tester.pumpWidget(
      tjHarness(
        Center(
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              TjChoiceChip(
                label: 'Chosen',
                count: 3,
                selected: true,
                onTap: () => tapped++,
              ),
              const SizedBox(width: 8),
              const TjChoiceChip(label: 'Other', count: 5),
            ],
          ),
        ),
      ),
    );
    final scheme = Theme.of(
      tester.element(find.byType(TjChoiceChip).first),
    ).colorScheme;
    expect(
      tester.widget<Text>(find.text('Chosen')).style?.color,
      accentInkOf(scheme),
    );
    expect(
      tester.widget<Text>(find.text('Other')).style?.color,
      scheme.onSurfaceVariant,
    );
    expect(tester.getSize(find.byType(TjChoiceChip).first).height, 31);
    expect(find.text('3'), findsOneWidget);
    await tester.tap(find.text('Chosen'));
    expect(tapped, 1);
  });
}
