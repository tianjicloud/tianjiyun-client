import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/models/models.dart';
import 'package:fl_clash/providers/providers.dart';
import 'package:fl_clash/state.dart';
import 'package:fl_clash/ui/business_style.dart';
import 'package:fl_clash/ui/icons/icons.dart';
import 'package:fl_clash/ui/tj/tj.dart' show TjButton, TjMenu;
import 'package:fl_clash/views/profiles/profiles.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/widgets.dart';
import 'package:prism_ui/prism_ui.dart' show PressSurface, Theme, ThemeData;

import '../helpers/host_scaffold.dart';
import '../helpers/test_app.dart';
import '../helpers/test_profiles.dart';

Future<void> _pumpBusinessProfiles(
  WidgetTester tester,
  Size size, {
  bool macOS = false,
  bool mobile = false,
  bool sealed = false,
  bool withSubscriptionInfo = false,
  Locale locale = const Locale('en'),
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  final profile =
      Profile.normal(
        label: 'Plan',
        url: 'https://sub1.tianjiyun.org/s/test_subscription_001',
      ).copyWith(
        sealed: sealed,
        lastUpdateDate: withSubscriptionInfo
            ? DateTime.now().subtract(const Duration(minutes: 10))
            : null,
        subscriptionInfo: withSubscriptionInfo
            ? SubscriptionInfo(
                upload: 20 * 1024 * 1024 * 1024,
                download: (26 * 1024 * 1024 * 1024).round(),
                total: 200 * 1024 * 1024 * 1024,
                expire: DateTime(2028, 1, 2).millisecondsSinceEpoch ~/ 1000,
              )
            : null,
      );
  final container = ProviderContainer(
    overrides: [
      viewModeProvider.overrideWithValue(
        mobile ? ViewMode.mobile : ViewMode.desktop,
      ),
      profilesProvider.overrideWith(
        () => TestProfiles([
          profile,
          Profile.normal(
            label: 'Backup',
            url: 'https://example.com/profile.yaml',
          ),
        ]),
      ),
      currentProfileIdProvider.overrideWithBuild((_, _) => profile.id),
    ],
  );
  addTearDown(container.dispose);
  globalState.container = container;
  container.read(viewSizeProvider.notifier).value = size;

  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: TestApp(
        locale: locale,
        theme: ThemeData(
          platform: mobile
              ? TargetPlatform.android
              : macOS
              ? TargetPlatform.macOS
              : TargetPlatform.windows,
        ),
        homeBuilder: (child) => HostScaffold(body: child),
        child: const ProfilesView(),
      ),
    ),
  );
  await tester.pump();
  await tester.pump();
}

void main() {
  testWidgets('mobile subscription page renders the signed design copy', (
    tester,
  ) async {
    await _pumpBusinessProfiles(
      tester,
      const Size(390, 844),
      mobile: true,
      withSubscriptionInfo: true,
    );
    final l10n = currentAppLocalizations;
    expect(find.text(l10n.businessSubscriptions), findsWidgets);
    expect(find.text('Plan'), findsOneWidget);
    expect(find.text(l10n.inUse), findsOneWidget);
    expect(find.text(l10n.immediateUpdate), findsOneWidget);
    expect(find.text(l10n.zzRenewUpgradeShort), findsOneWidget);
    expect(find.text(l10n.otherProfilesTitle), findsOneWidget);
    expect(find.text(l10n.switchProfileShort), findsOneWidget);
    expect(find.text(l10n.residentialOutbound), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('mobile profile switch remains immediate', (tester) async {
    await _pumpBusinessProfiles(tester, const Size(390, 844), mobile: true);
    final l10n = currentAppLocalizations;
    final profiles = globalState.container.read(profilesProvider);
    await tester.tap(find.text('Backup'));
    await tester.pumpAndSettle();
    expect(
      globalState.container.read(currentProfileIdProvider),
      profiles.last.id,
    );
    expect(find.text(l10n.switchProfile), findsNothing);
  });

  testWidgets('subscription overflow menu shows every action', (tester) async {
    await _pumpBusinessProfiles(tester, const Size(390, 844), mobile: true);
    final l10n = currentAppLocalizations;
    final more = find.byTooltip(l10n.more);
    expect(
      find.descendant(
        of: more,
        matching: find.byWidgetPredicate(
          (widget) =>
              widget is GlyphIcon && widget.glyph == AppGlyphs.moreHorizontal,
        ),
      ),
      findsOneWidget,
    );
    await tester.tap(more);
    await tester.pumpAndSettle();
    expect(find.byType(TjMenu), findsOneWidget);
    final scheme = Theme.of(tester.element(find.text('Plan'))).colorScheme;
    expect(
      tester
          .widget<PressSurface>(
            find.descendant(of: more, matching: find.byType(PressSurface)),
          )
          .fill,
      accentSoftOf(scheme),
    );
    for (final label in [
      l10n.edit,
      l10n.copySubscriptionLink,
      l10n.qrcode,
      l10n.exportFile,
      l10n.sync,
      l10n.delete,
    ]) {
      expect(find.text(label), findsOneWidget);
    }
    await tester.tap(find.text(l10n.delete));
    await tester.pumpAndSettle();
    expect(
      find.text(l10n.businessDeleteSubscriptionConfirm, findRichText: true),
      findsOneWidget,
    );
    await tester.tap(find.text(l10n.cancel).last);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('desktop subscription page renders the signed design copy', (
    tester,
  ) async {
    await _pumpBusinessProfiles(
      tester,
      const Size(1280, 800),
      withSubscriptionInfo: true,
    );
    final l10n = currentAppLocalizations;
    expect(find.text('Plan'), findsOneWidget);
    expect(find.text(l10n.inUse), findsOneWidget);
    expect(find.text(l10n.currentUsage), findsOneWidget);
    expect(find.text(l10n.currentExpiry), findsOneWidget);
    expect(find.text(l10n.lastUpdated), findsOneWidget);
    expect(find.text(l10n.renewUpgrade), findsOneWidget);
    expect(find.text(l10n.immediateUpdate), findsOneWidget);
    expect(find.text(l10n.copyLink), findsOneWidget);
    expect(find.text(l10n.businessUsagePercent(23)), findsOneWidget);
    expect(find.text(l10n.otherProfilesTitle), findsOneWidget);
    expect(find.text(l10n.switchProfileShort), findsOneWidget);
    expect(find.textContaining('••••'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('desktop subscription overflow menu shows every action', (
    tester,
  ) async {
    await _pumpBusinessProfiles(
      tester,
      const Size(1280, 800),
      withSubscriptionInfo: true,
    );
    final l10n = currentAppLocalizations;
    final more = find.byTooltip(l10n.more);
    expect(
      find.descendant(
        of: more,
        matching: find.byWidgetPredicate(
          (widget) =>
              widget is GlyphIcon && widget.glyph == AppGlyphs.moreHorizontal,
        ),
      ),
      findsOneWidget,
    );
    await tester.tap(more);
    await tester.pumpAndSettle();
    expect(find.byType(TjMenu), findsOneWidget);
    for (final label in [
      l10n.edit,
      l10n.copySubscriptionLink,
      l10n.qrcode,
      l10n.exportFile,
      l10n.sync,
      l10n.delete,
    ]) {
      expect(find.text(label), findsOneWidget);
    }
    expect(tester.takeException(), isNull);
  });

  testWidgets('desktop profile switch waits for panel confirmation', (
    tester,
  ) async {
    await _pumpBusinessProfiles(tester, const Size(1280, 800));
    final l10n = currentAppLocalizations;
    final profiles = globalState.container.read(profilesProvider);
    final currentId = profiles.first.id;
    final backupId = profiles.last.id;
    await tester.tap(find.text(l10n.switchProfileShort));
    await tester.pumpAndSettle();

    expect(globalState.container.read(currentProfileIdProvider), currentId);
    expect(find.text(l10n.switchProfile), findsOneWidget);
    expect(find.text(l10n.profileSwitchNote), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.tap(find.widgetWithText(TjButton, l10n.switchProfileShort));
    await tester.pumpAndSettle();
    expect(globalState.container.read(currentProfileIdProvider), backupId);
    expect(find.text(l10n.switchProfile), findsNothing);
  });

  testWidgets(
    'desktop profile switch panel cancels and dismisses with escape',
    (tester) async {
      await _pumpBusinessProfiles(tester, const Size(1280, 800));
      final l10n = currentAppLocalizations;
      final currentId = globalState.container.read(currentProfileIdProvider);
      await tester.tap(find.text(l10n.switchProfileShort));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      await tester.tap(find.text(l10n.cancel));
      await tester.pumpAndSettle();
      expect(globalState.container.read(currentProfileIdProvider), currentId);

      await tester.tap(find.text(l10n.switchProfileShort));
      await tester.pumpAndSettle();
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(globalState.container.read(currentProfileIdProvider), currentId);
    },
  );

  testWidgets('profiles page reports rows the database could not read', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final profile = Profile.normal(
      label: 'Visible',
      url: 'https://sub1.tianjiyun.org/s/test_subscription_001',
    );
    final container = ProviderContainer(
      overrides: [
        viewModeProvider.overrideWithValue(ViewMode.desktop),
        profilesProvider.overrideWith(() => TestProfiles([profile])),
        unreadableProfileRowsProvider.overrideWith((ref) => Stream.value(2)),
      ],
    );
    addTearDown(container.dispose);
    globalState.container = container;
    container.read(viewSizeProvider.notifier).value = const Size(1280, 800);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: TestApp(
          homeBuilder: (child) => HostScaffold(body: child),
          child: const ProfilesView(),
        ),
      ),
    );
    await tester.pump();

    final l10n = tester.element(find.byType(ProfilesView)).appLocalizations;
    expect(find.text(l10n.unreadableProfileRows(2)), findsOneWidget);
    expect(find.text('Visible'), findsOneWidget);
  });

  testWidgets('desktop profile leaves unknown quota and expiry unknown', (
    tester,
  ) async {
    await _pumpBusinessProfiles(tester, const Size(1280, 800));
    expect(find.text('Plan'), findsOneWidget);
    expect(find.text('—'), findsNWidgets(3));
    expect(
      find.text(
        tester.element(find.byType(ProfilesView)).appLocalizations.infiniteTime,
      ),
      findsNothing,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('a protected subscription hides source actions', (tester) async {
    await _pumpBusinessProfiles(
      tester,
      const Size(1280, 800),
      macOS: true,
      sealed: true,
    );
    final l10n = currentAppLocalizations;
    expect(find.text(l10n.edit), findsNothing);
    expect(find.text(l10n.copySubscriptionLink), findsNothing);
    expect(find.text(l10n.copyLink), findsNothing);
    expect(find.text(l10n.immediateUpdate), findsOneWidget);
    expect(find.text(l10n.renewUpgrade), findsOneWidget);
  });

  testWidgets('desktop import opens the binding actions', (tester) async {
    await _pumpBusinessProfiles(tester, const Size(1280, 800));
    final l10n = currentAppLocalizations;
    await tester.tap(find.text(l10n.importSubscription).first);
    await tester.pumpAndSettle();
    expect(find.text(l10n.enterBindCode), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
