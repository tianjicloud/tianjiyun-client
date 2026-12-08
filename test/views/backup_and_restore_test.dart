import 'package:fl_clash/l10n/l10n.dart';
import 'package:fl_clash/models/models.dart';
import 'package:fl_clash/providers/providers.dart';
import 'package:fl_clash/views/backup_and_restore.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/preferences.dart';
import '../helpers/test_app.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    await mockPreferences();
  });

  testWidgets('shows Tianji cloud backup actions and removes WebDAV/local UI', (
    tester,
  ) async {
    final l10n = await AppLocalizations.load(const Locale('zh', 'CN'));
    final profile = Profile.normal(
      label: 'Tianji',
      url: 'https://bslvn.divinations.top/s/abcd1234EFGH',
    );
    final container = ProviderContainer(
      overrides: [currentProfileProvider.overrideWithValue(profile)],
    );
    addTearDown(container.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const TestApp(
          locale: Locale('zh', 'CN'),
          child: BackupAndRestore(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text(l10n.cloudBackupTitle), findsAtLeastNWidgets(1));
    expect(find.text(l10n.cloudBackupNow), findsOneWidget);
    expect(find.text(l10n.cloudRestoreNow), findsOneWidget);
    expect(find.text('WebDAV'), findsNothing);
  });

  testWidgets('shows Tianji-only hint when no Tianji profile is active', (
    tester,
  ) async {
    final l10n = await AppLocalizations.load(const Locale('zh', 'CN'));
    final container = ProviderContainer(
      overrides: [currentProfileProvider.overrideWithValue(null)],
    );
    addTearDown(container.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const TestApp(
          locale: Locale('zh', 'CN'),
          child: BackupAndRestore(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text(l10n.tianjiSubscriptionOnly), findsAtLeastNWidgets(1));
  });
}
