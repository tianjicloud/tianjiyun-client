import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/common/system.dart';
import 'package:fl_clash/l10n/l10n.dart';
import 'package:fl_clash/providers/providers.dart';
import 'package:fl_clash/views/dashboard/business_theme.dart';
import 'package:fl_clash/views/onboarding/onboarding.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/test_app.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<(ProviderContainer, AppLocalizations)> pumpOnboarding(
    WidgetTester tester, {
    required Size size,
    required bool mobile,
  }) async {
    final l10n = await AppLocalizations.load(const Locale('zh', 'CN'));
    final container = ProviderContainer();
    addTearDown(container.dispose);
    container.read(viewSizeProvider.notifier).value = size;
    system.isDesktopOverride = !mobile;
    system.isAndroidOverride = mobile;
    system.isWindowsOverride = false;
    system.isMacOSOverride = false;
    system.isLinuxOverride = !mobile;
    addTearDown(() {
      system.isDesktopOverride = null;
      system.isAndroidOverride = null;
      system.isWindowsOverride = null;
      system.isMacOSOverride = null;
      system.isLinuxOverride = null;
    });
    tester.view
      ..physicalSize = size
      ..devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const TestApp(
          locale: Locale('zh', 'CN'),
          child: BusinessTheme(child: OnboardingView()),
        ),
      ),
    );
    await tester.pump();
    return (container, l10n);
  }

  testWidgets('phone welcome shows the bind intro and both actions', (
    tester,
  ) async {
    final (_, l10n) = await pumpOnboarding(
      tester,
      size: const Size(390, 844),
      mobile: true,
    );

    expect(find.text(l10n.onboardingTitle), findsOneWidget);
    expect(find.text(l10n.onboardingDescription), findsOneWidget);
    expect(find.text(l10n.scanBindQr), findsOneWidget);
    expect(find.text(l10n.enterBindCode), findsOneWidget);
    expect(find.text(l10n.onboardingNoSubscription), findsOneWidget);
  });

  testWidgets('the bind dialog reports an invalid code in place', (
    tester,
  ) async {
    final (_, l10n) = await pumpOnboarding(
      tester,
      size: const Size(390, 844),
      mobile: true,
    );

    await tester.tap(find.text(l10n.enterBindCode));
    await tester.pumpAndSettle();
    expect(find.byType(EditableText), findsOneWidget);

    await tester.enterText(find.byType(EditableText), 'ABCD-EFGU');
    await tester.pump(const Duration(milliseconds: 50));
    await tester.tap(find.text(l10n.bind));
    await tester.pumpAndSettle();

    expect(find.text(l10n.bindCodeInvalidError), findsOneWidget);
    expect(find.text(l10n.enterBindCode), findsNWidgets(2));
  });

  testWidgets('wide welcome shows the three steps and an inline bind form', (
    tester,
  ) async {
    final (_, l10n) = await pumpOnboarding(
      tester,
      size: const Size(1280, 800),
      mobile: false,
    );

    expect(find.text(l10n.bindDevice), findsOneWidget);
    expect(find.text(l10n.onboardingConfirmTitle), findsOneWidget);
    expect(find.text(l10n.onboardingConnect), findsOneWidget);
    expect(find.text(l10n.onboardingTitle), findsOneWidget);
    expect(find.byType(EditableText), findsOneWidget);
    expect(find.text(l10n.bind), findsOneWidget);
  });
}
