import 'package:fl_clash/ui/tj/tokens.dart';
import 'package:fl_clash/ui/ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/test_app.dart';

void main() {
  testWidgets('the search field types and hints at TjText.field', (
    tester,
  ) async {
    tester.view
      ..physicalSize = const Size(800, 600)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      const TestApp(
        wrapInProviderScope: true,
        child: Center(
          child: SizedBox(width: 420, child: SearchField(hintText: '搜索线路')),
        ),
      ),
    );

    final context = tester.element(find.byType(SearchField));
    final field = TjText.field(context);
    final decoration = tester
        .widget<TextField>(find.byType(TextField))
        .decoration!;
    expect(decoration.hintStyle?.fontSize, field.fontSize);
    expect(decoration.hintStyle?.height, field.height);
    expect(
      decoration.hintStyle?.color,
      Theme.of(context).colorScheme.onSurfaceVariant,
    );

    await tester.enterText(find.byType(EditableText), '日本东京 · 东京中转');
    await tester.pump();
    final style = tester.widget<EditableText>(find.byType(EditableText)).style;
    expect(style.fontSize, field.fontSize);
    expect(style.height, field.height);
    expect(
      tester.getSize(find.byType(SearchField)).height,
      moreOrLessEquals(44),
    );
  });
}
