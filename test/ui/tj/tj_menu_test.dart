import 'package:fl_clash/ui/tj/tj.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'harness.dart';

Widget _anchor({
  required GlobalKey targetKey,
  required List<TjMenuItem> items,
  void Function()? onEdit,
}) {
  return Navigator(
    onGenerateRoute: (_) => PageRouteBuilder<void>(
      pageBuilder: (context, animation, secondaryAnimation) => Padding(
        padding: const EdgeInsets.only(top: 100, right: 40),
        child: Align(
          alignment: Alignment.topRight,
          child: TjMenuAnchor(
            barrierLabel: 'Close',
            targetBuilder: (context, open, isOpen) => GestureDetector(
              onTap: open,
              child: ColoredBox(
                key: targetKey,
                color: isOpen
                    ? const Color(0xFFFF0000)
                    : const Color(0xFF0000FF),
                child: const SizedBox.square(dimension: 40),
              ),
            ),
            menuBuilder: (_) => TjMenu(
              items: [
                for (final item in items)
                  TjMenuItem(
                    label: item.label,
                    danger: item.danger,
                    onPressed: item.label == 'Edit' ? onEdit : null,
                  ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

void main() {
  testWidgets('the menu hangs below the trigger, its right edge aligned', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final targetKey = GlobalKey();
    await tester.pumpWidget(
      tjHarness(
        _anchor(
          targetKey: targetKey,
          items: const [
            TjMenuItem(label: 'Edit'),
            TjMenuItem(label: 'Delete'),
          ],
        ),
      ),
    );

    final target = tester.getRect(find.byKey(targetKey));
    await tester.tap(find.byKey(targetKey));
    await tester.pumpAndSettle();

    final menu = tester.getRect(find.byType(TjMenu));
    expect(menu.right, closeTo(target.right, 0.5));
    expect(menu.top, closeTo(target.bottom + 6, 0.5));
    expect(menu.width, 220);
  });

  testWidgets('an open menu highlights its trigger and dims the page', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final targetKey = GlobalKey();
    await tester.pumpWidget(
      tjHarness(
        _anchor(
          targetKey: targetKey,
          items: const [
            TjMenuItem(label: 'Edit'),
            TjMenuItem(label: 'Delete'),
          ],
        ),
      ),
    );

    expect(
      tester.widget<ColoredBox>(find.byKey(targetKey)).color,
      const Color(0xFF0000FF),
    );
    await tester.tap(find.byKey(targetKey));
    await tester.pumpAndSettle();

    expect(
      tester.widget<ColoredBox>(find.byKey(targetKey)).color,
      const Color(0xFFFF0000),
    );
    expect(find.byKey(const ValueKey('tj-menu-scrim')), findsOneWidget);
  });

  testWidgets('tapping the scrim closes the menu', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final targetKey = GlobalKey();
    await tester.pumpWidget(
      tjHarness(
        _anchor(
          targetKey: targetKey,
          items: const [TjMenuItem(label: 'Edit')],
        ),
      ),
    );

    await tester.tap(find.byKey(targetKey));
    await tester.pumpAndSettle();
    expect(find.byType(TjMenu), findsOneWidget);

    await tester.tapAt(const Offset(20, 700));
    await tester.pumpAndSettle();
    expect(find.byType(TjMenu), findsNothing);
    expect(
      tester.widget<ColoredBox>(find.byKey(targetKey)).color,
      const Color(0xFF0000FF),
    );
  });

  testWidgets('tapping a row closes the menu and runs its action', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final targetKey = GlobalKey();
    var edits = 0;
    await tester.pumpWidget(
      tjHarness(
        _anchor(
          targetKey: targetKey,
          items: const [
            TjMenuItem(label: 'Edit'),
            TjMenuItem(label: 'Delete'),
          ],
          onEdit: () => edits++,
        ),
      ),
    );

    await tester.tap(find.byKey(targetKey));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Edit'));
    await tester.pumpAndSettle();

    expect(edits, 1);
    expect(find.byType(TjMenu), findsNothing);
  });
}
