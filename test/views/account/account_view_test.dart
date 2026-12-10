import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/models/models.dart';
import 'package:fl_clash/providers/providers.dart';
import 'package:fl_clash/state.dart';
import 'package:fl_clash/ui/business_style.dart';
import 'package:fl_clash/ui/tj/tj.dart';
import 'package:fl_clash/views/account/account_view.dart';
import 'package:fl_clash/views/diagnostics.dart';
import 'package:fl_clash/views/profiles/profiles.dart';
import 'package:fl_clash/views/proxies/proxies.dart';
import 'package:fl_clash/views/tools.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:prism_ui/prism_ui.dart';

import '../../helpers/test_app.dart';
import '../../helpers/test_profiles.dart';
import '../../helpers/traffic_stats_store.dart';

const _subscriptionUrl = 'https://sub1.tianjiyun.org/s/test_subscription_001';
const _gigabyte = 1024 * 1024 * 1024;

Profile? _profile({
  Duration? expiresIn,
  int upload = 0,
  int download = 0,
  int total = 0,
}) {
  if (expiresIn == null) return null;
  final expire = DateTime.now().add(expiresIn);
  return Profile.normal(label: 'Tianji Plan', url: _subscriptionUrl).copyWith(
    subscriptionInfo: SubscriptionInfo(
      upload: upload,
      download: download,
      total: total,
      expire: expire.millisecondsSinceEpoch ~/ 1000,
    ),
  );
}

Future<ProviderContainer> _pumpAccount(
  WidgetTester tester, {
  required Profile? profile,
  double width = 390,
  ViewMode mode = ViewMode.mobile,
}) async {
  final size = Size(width, 3000);
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  final container = ProviderContainer(
    overrides: [
      idleTrafficStatsOverride(),
      viewModeProvider.overrideWithValue(mode),
      profilesProvider.overrideWith(() => TestProfiles([?profile])),
      currentProfileIdProvider.overrideWithBuild((_, _) => profile?.id),
    ],
  );
  addTearDown(container.dispose);
  globalState.container = container;
  container.read(viewSizeProvider.notifier).value = size;

  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: const TestApp(child: AccountView()),
    ),
  );
  await tester.pump();
  await tester.pump();
  return container;
}

Future<void> _pumpProxies(
  WidgetTester tester, {
  required Profile? profile,
  required Size size,
  required ViewMode mode,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  final container = ProviderContainer(
    overrides: [
      idleTrafficStatsOverride(),
      viewModeProvider.overrideWithValue(mode),
      profilesProvider.overrideWith(() => TestProfiles([?profile])),
      currentProfileIdProvider.overrideWithBuild((_, _) => profile?.id),
      currentGroupsStateProvider.overrideWithValue(
        const GroupsState(value: []),
      ),
      groupsProvider.overrideWithValue(const []),
    ],
  );
  addTearDown(container.dispose);
  globalState.container = container;
  container.read(viewSizeProvider.notifier).value = size;

  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: const TestApp(child: ProxiesView()),
    ),
  );
  await tester.pump();
  await tester.pump();
}

TjChip _chip(WidgetTester tester) => tester.widget<TjChip>(
  find.descendant(of: find.byType(AccountView), matching: find.byType(TjChip)),
);

Color _usageColor(WidgetTester tester) {
  final fill = tester.widget<DecoratedBox>(
    find
        .descendant(
          of: find.byType(FractionallySizedBox),
          matching: find.byType(DecoratedBox),
        )
        .last,
  );
  return (fill.decoration as ShapeDecoration).color!;
}

Future<void> _expectPushAndReturn(
  WidgetTester tester, {
  required Finder target,
  required Finder page,
}) async {
  await tester.scrollUntilVisible(
    target,
    200,
    scrollable: find.byType(Scrollable).first,
  );
  await tester.tap(target);
  await tester.pumpAndSettle();
  expect(page, findsOneWidget);

  final back = find.byTooltip('Back');
  expect(back, findsOneWidget);
  await tester.tap(back);
  await tester.pumpAndSettle();
  expect(page, findsNothing);
  expect(find.byType(AccountView), findsOneWidget);
}

Future<void> _settle(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pump(const Duration(seconds: 2));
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

  testWidgets('without a subscription the card shows the empty state', (
    tester,
  ) async {
    await _pumpAccount(tester, profile: null);
    final l10n = currentAppLocalizations;
    expect(find.text(l10n.businessNoSubscription), findsOneWidget);
    expect(find.text(l10n.importSubscription), findsOneWidget);
    expect(find.text(l10n.residentialManageSubscription), findsNothing);
    expect(find.byType(TjChip), findsNothing);
  });

  testWidgets('an active subscription shows plan, usage and renewal', (
    tester,
  ) async {
    final profile = _profile(
      expiresIn: const Duration(days: 30),
      upload: 20 * _gigabyte,
      download: 5 * _gigabyte,
      total: 100 * _gigabyte,
    )!;
    await _pumpAccount(tester, profile: profile);
    final l10n = currentAppLocalizations;
    final info = profile.subscriptionInfo!;
    expect(find.text('Tianji Plan'), findsOneWidget);
    expect(find.text(l10n.renewUpgrade), findsOneWidget);
    expect(find.text(l10n.immediateUpdate), findsOneWidget);
    expect(find.text(info.expireDate!.show), findsOneWidget);
    expect(find.text('25'), findsOneWidget);
    expect(find.text('Total 100 GB'), findsOneWidget);
    final chip = _chip(tester);
    expect(chip.label, l10n.businessStatusActive);
    expect(chip.tone, TjChipTone.ok);
  });

  testWidgets('the usage stats never ellipsize on narrow phones', (
    tester,
  ) async {
    for (final width in [320.0, 390.0]) {
      await _pumpAccount(
        tester,
        width: width,
        profile: _profile(
          expiresIn: const Duration(days: 30),
          upload: 20 * _gigabyte,
          download: 5 * _gigabyte,
          total: 100 * _gigabyte,
        ),
      );
      expect(tester.takeException(), isNull);
      final value = tester.renderObject<RenderParagraph>(find.text('25'));
      expect(value.didExceedMaxLines, isFalse);
      final footnote = tester.renderObject<RenderParagraph>(
        find.text('Total 100 GB'),
      );
      expect(footnote.didExceedMaxLines, isFalse);
      await _settle(tester);
    }
  });

  testWidgets('a plan expiring within a week warns', (tester) async {
    await _pumpAccount(
      tester,
      profile: _profile(
        expiresIn: const Duration(days: 3),
        total: 100 * _gigabyte,
      ),
    );
    final chip = _chip(tester);
    expect(chip.label, currentAppLocalizations.businessStatusExpiringSoon);
    expect(chip.tone, TjChipTone.warn);
  });

  testWidgets('an expired plan reads as expired', (tester) async {
    await _pumpAccount(
      tester,
      profile: _profile(
        expiresIn: const Duration(days: -2),
        total: 100 * _gigabyte,
      ),
    );
    final chip = _chip(tester);
    expect(chip.label, currentAppLocalizations.expiredStatus);
    expect(chip.tone, TjChipTone.danger);
  });

  testWidgets('the usage bar is brand below 80 percent', (tester) async {
    await _pumpAccount(
      tester,
      profile: _profile(
        expiresIn: const Duration(days: 30),
        upload: 250,
        download: 250,
        total: 1000,
      ),
    );
    final element = tester.element(find.byType(AccountView));
    expect(_usageColor(tester), element.colorScheme.primary);
  });

  testWidgets('the usage bar warns from 80 percent', (tester) async {
    await _pumpAccount(
      tester,
      profile: _profile(
        expiresIn: const Duration(days: 30),
        upload: 425,
        download: 425,
        total: 1000,
      ),
    );
    final element = tester.element(find.byType(AccountView));
    expect(
      _usageColor(tester),
      BusinessPalette.warningForegroundFor(
        MediaQuery.platformBrightnessOf(element),
      ),
    );
  });

  testWidgets('the usage bar errors from 95 percent', (tester) async {
    await _pumpAccount(
      tester,
      profile: _profile(
        expiresIn: const Duration(days: 30),
        upload: 480,
        download: 480,
        total: 1000,
      ),
    );
    final element = tester.element(find.byType(AccountView));
    expect(
      _usageColor(tester),
      BusinessPalette.errorForegroundFor(
        MediaQuery.platformBrightnessOf(element),
      ),
    );
  });

  testWidgets('the account title lines up with the lines page title', (
    tester,
  ) async {
    final profile = _profile(
      expiresIn: const Duration(days: 30),
      total: 100 * _gigabyte,
    );
    final l10n = currentAppLocalizations;
    for (final (width, mode, accountTitle) in [
      (390.0, ViewMode.mobile, l10n.businessMine),
      (1400.0, ViewMode.desktop, l10n.businessAccount),
    ]) {
      await _pumpAccount(tester, profile: profile, width: width, mode: mode);
      final accountTop = tester.getTopLeft(find.text(accountTitle)).dy;

      await _pumpProxies(
        tester,
        profile: profile,
        size: Size(width, 1000),
        mode: mode,
      );
      final linesTop = tester.getTopLeft(find.text(l10n.businessLines)).dy;

      expect(accountTop, linesTop, reason: 'at $width wide');
      await _settle(tester);
    }
  });

  testWidgets('the account rows push their pages and come back', (
    tester,
  ) async {
    await _pumpAccount(
      tester,
      profile: _profile(
        expiresIn: const Duration(days: 30),
        total: 100 * _gigabyte,
      ),
    );
    final l10n = currentAppLocalizations;

    await _expectPushAndReturn(
      tester,
      target: find.text(l10n.residentialManageSubscription),
      page: find.byType(ProfilesView),
    );
    await _expectPushAndReturn(
      tester,
      target: find.text(l10n.diagnosticsTitle),
      page: find.byType(DiagnosticsView),
    );
    await _expectPushAndReturn(
      tester,
      target: find.text(l10n.settings).last,
      page: find.byType(BusinessMobileSettingsView),
    );
  });

  testWidgets('wide desktop fills the content width in two columns', (
    tester,
  ) async {
    const width = 1200.0;
    await _pumpAccount(
      tester,
      width: width,
      mode: ViewMode.desktop,
      profile: _profile(
        expiresIn: const Duration(days: 30),
        upload: 20 * _gigabyte,
        download: 5 * _gigabyte,
        total: 100 * _gigabyte,
      ),
    );
    expect(tester.takeException(), isNull);
    final l10n = currentAppLocalizations;
    final leftCard = tester.getRect(
      find.ancestor(
        of: find.text('Tianji Plan'),
        matching: find.byType(TjSection),
      ),
    );
    final rightCard = tester.getRect(
      find.ancestor(
        of: find.text(l10n.businessHelp),
        matching: find.byType(TjSection),
      ),
    );
    expect(rightCard.left, greaterThan(leftCard.right));
    expect(rightCard.right, closeTo(width - 32, 1));
    await _settle(tester);
  });

  testWidgets('desktop help keeps support and log upload rows', (tester) async {
    await _pumpAccount(
      tester,
      width: 1200,
      mode: ViewMode.desktop,
      profile: _profile(
        expiresIn: const Duration(days: 30),
        total: 100 * _gigabyte,
      ),
    );
    final l10n = currentAppLocalizations;
    expect(find.text(l10n.diagnosticsTitle), findsOneWidget);
    expect(find.text(l10n.businessContactSupport), findsOneWidget);
    expect(find.text(l10n.serviceStatus), findsOneWidget);
    expect(find.text(l10n.logUploadFeedbackTitle), findsOneWidget);
    expect(find.text(l10n.logUploadRecords), findsOneWidget);
    expect(find.text(l10n.businessVersion), findsNothing);
    expect(find.text(l10n.businessToolsRuntimeLogs), findsNothing);
    await _settle(tester);
  });

  testWidgets('mobile account lists one row per entry', (tester) async {
    await _pumpAccount(
      tester,
      profile: _profile(
        expiresIn: const Duration(days: 30),
        total: 100 * _gigabyte,
      ),
    );
    final l10n = currentAppLocalizations;
    final titles = [
      for (final row in tester.widgetList<TjRow>(find.byType(TjRow))) row.title,
    ];
    expect(
      titles,
      containsAll(<String>[
        l10n.residentialManageSubscription,
        l10n.diagnosticsTitle,
        l10n.businessContactSupport,
        l10n.serviceStatus,
        l10n.logUploadFeedbackTitle,
        l10n.logUploadRecords,
        l10n.settings,
      ]),
    );
    expect(titles, isNot(contains(l10n.businessToolsRuntimeLogs)));
    expect(titles, isNot(contains(l10n.businessToolsConnectionRequests)));
    expect(titles, isNot(contains(l10n.businessVersion)));
    await _settle(tester);
  });

  testWidgets('mobile help matches the desktop support rows', (tester) async {
    await _pumpAccount(
      tester,
      profile: _profile(
        expiresIn: const Duration(days: 30),
        total: 100 * _gigabyte,
      ),
    );
    final l10n = currentAppLocalizations;
    expect(find.text(l10n.diagnosticsTitle), findsOneWidget);
    expect(find.text(l10n.businessContactSupport), findsOneWidget);
    expect(find.text(l10n.serviceStatus), findsOneWidget);
    expect(find.text(l10n.logUploadFeedbackTitle), findsOneWidget);
    expect(find.text(l10n.logUploadRecords), findsOneWidget);
    expect(find.text(l10n.businessToolsRuntimeLogs), findsNothing);
    expect(find.text(l10n.businessToolsConnectionRequests), findsNothing);
    expect(find.text(l10n.businessVersion), findsNothing);
    await _settle(tester);
  });
}
