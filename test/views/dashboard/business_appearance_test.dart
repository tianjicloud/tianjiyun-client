import 'package:fl_clash/common/constant.dart';
import 'package:fl_clash/models/models.dart';
import 'package:fl_clash/providers/providers.dart';
import 'package:fl_clash/ui/tj/tj.dart';
import 'package:fl_clash/views/dashboard/business_theme.dart';
import 'package:fl_clash/views/dashboard/widgets/profiles.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:prism_ui/prism_ui.dart';

import '../../helpers/test_app.dart';

void main() {
  testWidgets('business appearance inherits the application palette', (
    tester,
  ) async {
    final colors = <Color>[];
    final primaries = <Color>[];
    final markers = <bool>[];
    Widget sample() => Builder(
      builder: (context) {
        colors.add(Theme.of(context).colorScheme.surface);
        primaries.add(Theme.of(context).colorScheme.primary);
        markers.add(BusinessTheme.of(context));
        return const SizedBox();
      },
    );
    final scheme = seededColorScheme(
      seedColor: const Color(0xFF123456),
      brightness: Brightness.dark,
    );
    await tester.pumpWidget(
      TestApp(
        theme: ThemeData(colorScheme: scheme),
        child: Column(
          children: [
            sample(),
            BusinessAppearance(child: sample()),
            sample(),
          ],
        ),
      ),
    );
    expect(colors, [scheme.surface, scheme.surface, scheme.surface]);
    expect(primaries, [scheme.primary, scheme.primary, scheme.primary]);
    expect(markers, [false, true, false]);
  });

  testWidgets('an accent reaches business buttons and selected line rows', (
    tester,
  ) async {
    final scheme = seededColorScheme(
      seedColor: const Color(0xFF0F9D8E),
      brightness: Brightness.light,
    );
    Widget harness(Widget child) => TestApp(
      wrapInProviderScope: true,
      theme: ThemeData(colorScheme: scheme),
      child: BusinessAppearance(
        child: Align(alignment: Alignment.topLeft, child: child),
      ),
    );

    await tester.pumpWidget(
      harness(TjButton.primary(label: 'Connect', onPressed: () {})),
    );
    final button = tester.widget<PressSurface>(
      find.descendant(
        of: find.byType(TjButton),
        matching: find.byType(PressSurface),
      ),
    );
    expect(button.fill, scheme.primary);

    await tester.pumpWidget(
      harness(
        const TjLineRow(
          regionCode: 'JP',
          name: 'Tokyo',
          delayMs: 42,
          selected: true,
        ),
      ),
    );
    final row = tester.widget<PressSurface>(
      find.descendant(
        of: find.byType(TjLineRow),
        matching: find.byType(PressSurface),
      ),
    );
    expect(row.fill, scheme.primary.withValues(alpha: 0.08));
  });

  test('the default accent stays Tianji blue', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    final sub = container.listen(themeSettingProvider, (_, _) {});
    addTearDown(sub.close);
    container
        .read(themeSettingProvider.notifier)
        .update((state) => state.copyWith(primaryColor: defaultPrimaryColor));
    final scheme = container.read(genColorSchemeProvider(Brightness.light));
    expect(scheme.primary, const Color(defaultPrimaryColor));
  });

  for (final days in [5, 28]) {
    testWidgets('expiry banner only appears near expiry: $days days', (
      tester,
    ) async {
      final expiry = DateTime.now().add(Duration(days: days, hours: 1));
      final profile = Profile(
        id: 1,
        autoUpdateDuration: Duration.zero,
        subscriptionInfo: SubscriptionInfo(
          expire: expiry.millisecondsSinceEpoch ~/ 1000,
        ),
      );
      await tester.pumpWidget(
        TestApp(
          locale: const Locale('en'),
          overrides: [currentProfileProvider.overrideWithValue(profile)],
          child: const BusinessAppearance(child: BusinessSubscriptionStatus()),
        ),
      );
      expect(
        find.textContaining('Expires'),
        days <= 7 ? findsOneWidget : findsNothing,
      );
      expect(tester.takeException(), isNull);
    });
  }
}
