import 'package:fl_clash/ui/tj/tokens.dart';
import 'package:fl_clash/ui/ui.dart';
import 'package:fl_clash/widgets/business_dialog.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/test_app.dart';

List<BoxShadow> _accentShadowsUnder(WidgetTester tester, Finder f) {
  for (final box in tester.widgetList<DecoratedBox>(
    find.ancestor(of: f, matching: find.byType(DecoratedBox)),
  )) {
    final decoration = box.decoration;
    if (decoration is! ShapeDecoration) {
      continue;
    }
    final shadows = decoration.shadows;
    if (shadows == null || shadows.length != 1) {
      continue;
    }
    final shadow = shadows.single;
    if (shadow.blurRadius == 12 &&
        shadow.offset == const Offset(0, 4) &&
        shadow.spreadRadius == -4) {
      return shadows;
    }
  }
  return const [];
}

void main() {
  testWidgets('the default alert action glows like the business primary', (
    tester,
  ) async {
    tester.view
      ..physicalSize = const Size(800, 600)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      TestApp(
        wrapInProviderScope: true,
        child: Center(
          child: AlertDialog(
            title: '删除主题',
            actions: [
              TextButton(onPressed: () {}, child: const Text('取消')),
              TextButton(onPressed: () {}, child: const Text('删除')),
            ],
          ),
        ),
      ),
    );
    final alertShadows = _accentShadowsUnder(
      tester,
      find.widgetWithText(TextButton, '删除'),
    );
    expect(alertShadows, isNotEmpty);
    final primary = Theme.of(
      tester.element(find.byType(AlertDialog)),
    ).colorScheme.primary;
    expect(alertShadows, TjElevation.accent(primary));
  });

  testWidgets('the business primary glows with the same shadow', (
    tester,
  ) async {
    await tester.pumpWidget(
      TestApp(
        wrapInProviderScope: true,
        child: Center(
          child: BusinessDialogButton.primary(label: '删除', onPressed: () {}),
        ),
      ),
    );
    final shadow = _accentShadowsUnder(
      tester,
      find.descendant(
        of: find.byType(BusinessDialogButton),
        matching: find.text('删除'),
      ),
    );
    expect(shadow, isNotEmpty);
    final primary = Theme.of(
      tester.element(find.byType(BusinessDialogButton)),
    ).colorScheme.primary;
    expect(shadow, TjElevation.accent(primary));
  });

  testWidgets('a destructive alert action keeps no glow', (tester) async {
    await tester.pumpWidget(
      TestApp(
        wrapInProviderScope: true,
        child: Center(
          child: AlertDialog(
            title: '删除主题',
            destructive: true,
            actions: [
              TextButton(onPressed: () {}, child: const Text('取消')),
              TextButton(onPressed: () {}, child: const Text('删除')),
            ],
          ),
        ),
      ),
    );
    expect(
      _accentShadowsUnder(tester, find.widgetWithText(TextButton, '删除')),
      isEmpty,
    );
  });
}
