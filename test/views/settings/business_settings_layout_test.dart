import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/l10n/l10n.dart';
import 'package:fl_clash/models/models.dart';
import 'package:fl_clash/providers/providers.dart';
import 'package:fl_clash/state.dart';
import 'package:fl_clash/ui/feedback/feedback.dart';
import 'package:fl_clash/views/dashboard/business_theme.dart';
import 'package:fl_clash/views/tools.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:prism_ui/prism_ui.dart';

import '../../helpers/test_app.dart';
import '../../helpers/test_profiles.dart';
import '../../helpers/traffic_stats_store.dart';

const _subscriptionUrl = 'https://sub1.tianjiyun.org/s/test_subscription_001';

Profile _profile() =>
    Profile.normal(label: 'Tianji Plan', url: _subscriptionUrl);

Future<ProviderContainer> _pumpDesktop(WidgetTester tester, Size size) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  final profile = _profile();
  final container = ProviderContainer(
    overrides: [
      idleTrafficStatsOverride(),
      viewModeProvider.overrideWithValue(ViewMode.desktop),
      profilesProvider.overrideWith(() => TestProfiles([profile])),
      currentProfileIdProvider.overrideWithBuild((_, _) => profile.id),
    ],
  );
  addTearDown(container.dispose);
  globalState.container = container;
  container.read(viewSizeProvider.notifier).update((_) => size);
  container
      .read(appSettingProvider.notifier)
      .update((state) => state.copyWith(developerMode: true));

  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: const TestApp(
        child: BusinessTheme(
          child: BusinessSettingsDesktopView(developerMode: true),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return container;
}

Rect? _cardRect(Finder switchFinder) {
  final element = switchFinder.evaluate().single;
  Rect? rect;
  element.visitAncestorElements((ancestor) {
    final widget = ancestor.widget;
    if (widget is DecoratedBox && widget.decoration is ShapeDecoration) {
      final box = ancestor.renderObject;
      if (box is RenderBox && box.hasSize) {
        rect = box.localToGlobal(Offset.zero) & box.size;
        return false;
      }
    }
    return true;
  });
  return rect;
}

void main() {
  setUpAll(() {
    globalState.appEnv = 'dev';
    globalState.packageInfo = PackageInfo(
      appName: 'TianjiCloud',
      packageName: 'org.tianjiyun.app',
      version: '0.9.10',
      buildNumber: '1',
    );
  });

  for (final width in [1024.0, 1280.0]) {
    testWidgets('settings fit and keep switches inside their card at $width', (
      tester,
    ) async {
      final container = await _pumpDesktop(tester, Size(width, 2000));
      for (final category in BusinessSettingsCategory.values) {
        container
            .read(macOSSettingsSelectionProvider.notifier)
            .select(category.name);
        await tester.pumpAndSettle();

        expect(
          tester.takeException(),
          isNull,
          reason: '${category.name} at $width',
        );

        final switches = find.byType(Switch);
        expect(switches, findsWidgets, reason: category.name);
        for (var index = 0; index < switches.evaluate().length; index++) {
          final switchFinder = switches.at(index);
          final card = _cardRect(switchFinder);
          expect(card, isNotNull, reason: '${category.name} switch $index');
          final rect = tester.getRect(switchFinder);
          expect(
            rect.left,
            greaterThanOrEqualTo(card!.left - 0.5),
            reason: '${category.name} switch $index',
          );
          expect(
            rect.right,
            lessThanOrEqualTo(card.right + 0.5),
            reason: '${category.name} switch $index',
          );
          expect(
            rect.top,
            greaterThanOrEqualTo(card.top - 0.5),
            reason: '${category.name} switch $index',
          );
          expect(
            rect.bottom,
            lessThanOrEqualTo(card.bottom + 0.5),
            reason: '${category.name} switch $index',
          );
        }
      }
    });
  }

  testWidgets(
    'anti-leak toggle renders in privacy section and persists state',
    (tester) async {
      final container = await _pumpDesktop(tester, const Size(1280, 2000));
      container
          .read(macOSSettingsSelectionProvider.notifier)
          .select(BusinessSettingsCategory.general.name);
      await tester.pumpAndSettle();

      final l10n = currentAppLocalizations;
      final label = find.text(l10n.antiLeakMode);
      expect(label, findsOneWidget);
      expect(container.read(networkSettingProvider).antiLeakMode, isTrue);
      await tester.ensureVisible(label);
      await tester.tap(label);
      await tester.pumpAndSettle();

      expect(container.read(networkSettingProvider).antiLeakMode, isFalse);
    },
  );

  testWidgets('network takeover uses the shared selection badge', (
    tester,
  ) async {
    final container = await _pumpDesktop(tester, const Size(1280, 2000));
    container
        .read(macOSSettingsSelectionProvider.notifier)
        .select(BusinessSettingsCategory.network.name);
    await tester.pumpAndSettle();

    final l10n = currentAppLocalizations;
    expect(find.text(l10n.businessTunTakeoverRecommended), findsOneWidget);
    expect(find.text(l10n.businessSystemProxyTakeoverDesc), findsOneWidget);
    expect(find.byType(BusinessSelectionBadge), findsOneWidget);
    expect(
      tester.getTopLeft(find.text(l10n.tun)).dy,
      lessThan(tester.getTopLeft(find.text(l10n.systemProxy)).dy),
    );

    await tester.tap(find.text(l10n.systemProxy));
    await tester.pumpAndSettle();
    expect(
      container.read(desktopTakeoverProvider),
      DesktopTakeover.systemProxy,
    );
    expect(find.byType(BusinessSelectionBadge), findsOneWidget);
  });

  testWidgets('desktop general keeps the design group order', (tester) async {
    final container = await _pumpDesktop(tester, const Size(1280, 2400));
    container
        .read(macOSSettingsSelectionProvider.notifier)
        .select(BusinessSettingsCategory.general.name);
    await tester.pumpAndSettle();

    final l = currentAppLocalizations;
    final appearance = tester.getTopLeft(
      find.text(l.businessToolsAppearanceLanguage),
    );
    final reminders = tester.getTopLeft(find.text(l.businessSettingsReminders));
    final startup = tester.getTopLeft(find.text(l.businessSettingsStartup));
    final privacy = tester.getTopLeft(find.text(l.businessSettingsPrivacy));
    final general = tester.getTopLeft(find.text(l.businessToolsGeneral).last);
    expect(appearance.dy, lessThan(reminders.dy));
    expect(reminders.dy, lessThan(startup.dy));
    expect(startup.dy, lessThan(privacy.dy));
    expect(privacy.dy, lessThan(general.dy));
    expect(find.text(l.businessCloseWindow), findsOneWidget);
    expect(find.text(l.businessMinimizeToTray), findsOneWidget);
  });

  testWidgets('a preview build shows its build number beside the version', (
    tester,
  ) async {
    globalState.appEnv = 'preview';
    globalState.previewBuild = 2026121101;
    addTearDown(() {
      globalState.appEnv = 'dev';
      globalState.previewBuild = 0;
    });

    final container = await _pumpDesktop(tester, const Size(1280, 2000));
    container
        .read(macOSSettingsSelectionProvider.notifier)
        .select(BusinessSettingsCategory.update.name);
    await tester.pumpAndSettle();

    expect(find.textContaining('0.9.10'), findsWidgets);
    expect(find.textContaining('2026121101'), findsOneWidget);
  });

  testWidgets('joining beta explains the stability risk before changing it', (
    tester,
  ) async {
    final container = await _pumpDesktop(tester, const Size(1024, 2000));
    container
        .read(macOSSettingsSelectionProvider.notifier)
        .select(BusinessSettingsCategory.update.name);
    await tester.pumpAndSettle();

    await tester.tap(find.byType(Switch).first);
    await tester.pumpAndSettle();

    final l10n = AppLocalizations.current;
    expect(find.text(l10n.betaChannelConfirmTitle), findsNWidgets(2));
    expect(find.text(l10n.betaChannelConfirmDesc), findsOneWidget);
    await tester.tap(find.text(l10n.cancel));
    await tester.pumpAndSettle();
    expect(
      container.read(appSettingProvider).updateChannel,
      UpdateChannel.stable,
    );
  });

  testWidgets('confirming beta participation changes the saved channel', (
    tester,
  ) async {
    final container = await _pumpDesktop(tester, const Size(1024, 2000));
    container
        .read(macOSSettingsSelectionProvider.notifier)
        .select(BusinessSettingsCategory.update.name);
    await tester.pumpAndSettle();

    await tester.tap(find.text(AppLocalizations.current.betaChannel).first);
    await tester.pumpAndSettle();
    await tester.tap(find.text(AppLocalizations.current.confirm).last);
    await tester.pumpAndSettle();

    expect(
      container.read(appSettingProvider).updateChannel,
      UpdateChannel.beta,
    );
  });
}
