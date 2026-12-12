import 'package:fl_clash/ui/icons/icons.dart';
import 'package:fl_clash/ui/tj/tj.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:prism_ui/prism_ui.dart';

import 'harness.dart';

void main() {
  testWidgets('a row arrow is 20 in the secondary colour', (tester) async {
    await tester.pumpWidget(tjHarness(const Center(child: TjChevron.row())));

    final icon = tester.widget<GlyphIcon>(find.byType(GlyphIcon));
    expect(icon.glyph, same(AppGlyphs.chevronForward));
    expect(icon.size, TjChevron.rowSize);
    expect(icon.size, 20);
    final context = tester.element(find.byType(TjChevron));
    expect(icon.color, context.colorScheme.onSurfaceVariant);
  });

  testWidgets('an inline arrow follows its font size plus three', (
    tester,
  ) async {
    await tester.pumpWidget(
      tjHarness(
        const Center(
          child: TjChevron.inline(
            style: TextStyle(fontSize: 13, color: Color(0xFF123456)),
          ),
        ),
      ),
    );
    final small = tester.widget<GlyphIcon>(find.byType(GlyphIcon));
    expect(small.size, 16);
    expect(small.color, const Color(0xFF123456));

    await tester.pumpWidget(
      tjHarness(
        const Center(
          child: TjChevron.inline(
            style: TextStyle(fontSize: 15, color: Color(0xFF654321)),
          ),
        ),
      ),
    );
    final large = tester.widget<GlyphIcon>(find.byType(GlyphIcon));
    expect(large.size, 18);
  });

  testWidgets('an inline arrow centers on the text line', (tester) async {
    await tester.pumpWidget(
      tjHarness(
        const Center(
          child: Row(
            mainAxisSize: MainAxisSize.min,
            spacing: 3,
            children: [
              Text('查看全部', style: TextStyle(fontSize: 13, height: 18 / 13)),
              TjChevron.inline(style: TextStyle(fontSize: 13)),
            ],
          ),
        ),
      ),
    );

    final text = tester.getRect(find.text('查看全部'));
    final arrow = tester.getRect(find.byType(TjChevron));
    expect((text.center.dy - arrow.center.dy).abs(), lessThan(0.5));
    expect(arrow.left - text.right, 3);
  });
}
