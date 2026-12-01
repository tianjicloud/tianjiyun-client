import 'dart:async';

import 'package:fl_clash/providers/app.dart';
import 'package:fl_clash/ui/tj/tj.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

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
    expect(find.text('Sheet title'), findsOneWidget);
    expect(find.text('Body'), findsOneWidget);
    expect(find.text('OK'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
