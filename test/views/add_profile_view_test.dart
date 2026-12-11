import 'package:fl_clash/l10n/l10n.dart';
import 'package:fl_clash/ui/ui.dart';
import 'package:fl_clash/views/profiles/add.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/test_app.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('AddProfileMenu only offers scan QR and enter binding code', (
    tester,
  ) async {
    final l10n = await AppLocalizations.load(const Locale('zh', 'CN'));
    final container = ProviderContainer();
    addTearDown(container.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: TestApp(
          locale: const Locale('zh', 'CN'),
          child: Center(
            child: AddProfileMenu(
              builder: (open) =>
                  FilledButton(onPressed: open, child: const Text('Add')),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Add'));
    await tester.pumpAndSettle();

    // Windows and Linux cannot read a QR image, so the item is left out there.
    expect(
      find.text(scanBindLabel(l10n)),
      canScanBindQr ? findsOneWidget : findsNothing,
    );
    expect(find.text(l10n.enterBindCode), findsOneWidget);
    expect(find.text(l10n.batchImport), findsNothing);
    expect(find.text(l10n.customProfile), findsNothing);
    expect(find.text(l10n.file), findsNothing);
  });
}
