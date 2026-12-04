import 'dart:async';

import 'package:fl_clash/providers/app.dart';
import 'package:fl_clash/ui/tj/tj.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:prism_ui/prism_ui.dart';

import '../../helpers/test_app.dart';

void main() {
  testWidgets('a sheet shows its title, body and pinned primary button', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          viewSizeProvider.overrideWithBuild((_, _) => const Size(400, 800)),
        ],
        child: TestApp(
          child: Builder(
            builder: (context) => TjButton.primary(
              label: 'Open',
              onPressed: () => unawaited(
                showTjSheet<void>(
                  context,
                  title: 'Sheet title',
                  primary: TjButton.primary(label: 'OK', onPressed: () {}),
                  child: const Text('Body'),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    expect(find.byType(TjSheet), findsOneWidget);
    expect(
      tester.getSize(find.byType(SheetDragHandle)),
      const Size(28, SheetDragHandle.height),
    );
    expect(find.text('Sheet title'), findsOneWidget);
    expect(find.text('Body'), findsOneWidget);
    expect(find.text('OK'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a desktop sheet shows a close button and secondary action', (
    tester,
  ) async {
    const size = Size(1280, 800);
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [viewSizeProvider.overrideWithBuild((_, _) => size)],
        child: TestApp(
          child: Builder(
            builder: (context) => TjButton.primary(
              label: 'Open',
              onPressed: () => unawaited(
                showTjSheet<void>(
                  context,
                  title: 'Confirm',
                  secondary: TjButton.secondary(
                    label: 'Cancel',
                    onPressed: () {},
                  ),
                  primary: TjButton.primary(label: 'Switch', onPressed: () {}),
                  child: const Text('Details'),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    expect(find.byType(TjSheet), findsOneWidget);
    expect(find.text('Cancel'), findsOneWidget);
    expect(find.text('Switch'), findsOneWidget);
    expect(find.byTooltip('Close'), findsOneWidget);
    await tester.tap(find.byTooltip('Close'));
    await tester.pumpAndSettle();
    expect(find.byType(TjSheet), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
