import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/common/subscription_expiry.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/models/models.dart';
import 'package:fl_clash/providers/providers.dart';
import 'package:fl_clash/state.dart';
import 'package:fl_clash/ui/business_style.dart';
import 'package:fl_clash/ui/tj/tj_subpage_header.dart';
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
const _supportLinks = RemoteSupportLinks(
  telegram: 'https://t.me/tianjiyun_support',
  email: 'support@tianjiyun.org',
  renewUrl: 'https://tianjiyun.org/renew',
);

Profile? _profile({
  Duration? expiresIn,
  int upload = 0,
  int download = 0,
  int total = 0,
}) {
  if (expiresIn == null) return null;
  final expire = DateTime.now().add(expiresIn);
  return Profile.normal(label: 'Tianji Plan', url: _subscriptionUrl).copyWith(
    lastUpdateDate: DateTime.now().subtract(const Duration(minutes: 10)),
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
      remoteSupportLinksProvider.overrideWithValue(_supportLinks),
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
      child: const TestApp(locale: Locale('zh', 'CN'), child: AccountView()),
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
      child: const TestApp(locale: Locale('zh', 'CN'), child: ProxiesView()),
    ),
  );
  await tester.pump();
  await tester.pump();
}

Color _labelColor(WidgetTester tester, String label) =>
    tester.widget<Text>(find.text(label)).style!.color!;

Color _chipBackground(WidgetTester tester, String label) {
  final box = find
      .ancestor(
        of: find.text(label),
        matching: find.byWidgetPredicate(
          (widget) =>
              widget is DecoratedBox && widget.decoration is ShapeDecoration,
        ),
      )
      .first;
  return (tester.widget<DecoratedBox>(box).decoration as ShapeDecoration)
      .color!;
}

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

  final back = find.byTooltip(UiLocalizations.of(tester.element(page)).back);
  if (back.evaluate().isNotEmpty) {
    await tester.tap(back.first);
  } else {
    final subpageBack = find.descendant(
      of: find.byType(TjSubpageHeader),
      matching: find.byType(PressSurface),
    );
    expect(subpageBack, findsOneWidget);
    await tester.tap(subpageBack);
  }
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
    expect(find.text(l10n.businessStatusActive), findsNothing);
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
    final used = (info.upload + info.download).traffic;
    final total = info.total.traffic;
    expect(find.text('Tianji Plan'), findsOneWidget);
    expect(find.text(l10n.renewUpgrade), findsOneWidget);
    expect(find.text(l10n.immediateUpdate), findsOneWidget);
    expect(find.text(info.expireDate!.show), findsOneWidget);
    expect(find.text('${used.value} ${used.unit}'), findsOneWidget);
    expect(
      find.text(l10n.businessTrafficTotal('${total.value} ${total.unit}')),
      findsOneWidget,
    );
    expect(find.text(l10n.daysUnit), findsNothing);
    expect(find.text(l10n.businessStatusActive), findsOneWidget);
    final brightness = tester
        .element(find.byType(AccountView))
        .colorScheme
        .brightness;
    expect(
      _labelColor(tester, l10n.businessStatusActive),
      BusinessPalette.connectedForegroundFor(brightness),
    );
    expect(
      _chipBackground(tester, l10n.businessStatusActive),
      tester
          .element(find.byType(AccountView))
          .colorScheme
          .primary
          .withValues(alpha: brightness == Brightness.dark ? 0.16 : 0.08),
    );
  });

  testWidgets('the usage values never ellipsize on narrow phones', (
    tester,
  ) async {
    for (final width in [360.0, 390.0]) {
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
      final used = (25 * _gigabyte).traffic;
      final value = tester.renderObject<RenderParagraph>(
        find.text('${used.value} ${used.unit}'),
      );
      expect(value.didExceedMaxLines, isFalse);
      final footnote = tester.renderObject<RenderParagraph>(
        find.text(currentAppLocalizations.businessTrafficTotal('100 GB')),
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
    final label = currentAppLocalizations.businessStatusExpiringSoon;
    final brightness = tester
        .element(find.byType(AccountView))
        .colorScheme
        .brightness;
    expect(
      _labelColor(tester, label),
      BusinessPalette.warningForegroundFor(brightness),
    );
  });

  testWidgets('an expired plan reads as expired', (tester) async {
    await _pumpAccount(
      tester,
      profile: _profile(
        expiresIn: const Duration(days: -2),
        total: 100 * _gigabyte,
      ),
    );
    final l10n = currentAppLocalizations;
    final label = l10n.expiredStatus;
    final brightness = tester
        .element(find.byType(AccountView))
        .colorScheme
        .brightness;
    final error = BusinessPalette.errorForegroundFor(brightness);
    expect(_labelColor(tester, label), error);
    expect(_chipBackground(tester, label), error.withValues(alpha: 0.12));
    expect(find.text(l10n.businessExpiredNotice), findsOneWidget);
    expect(
      find.byKey(const ValueKey('account-expired-notice')),
      findsOneWidget,
    );
    expect(find.text(l10n.renew), findsOneWidget);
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
      BusinessPalette.warningForegroundFor(element.colorScheme.brightness),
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
      BusinessPalette.errorForegroundFor(element.colorScheme.brightness),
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
      final accountTop = tester.getCenter(find.text(accountTitle)).dy;

      await _pumpProxies(
        tester,
        profile: profile,
        size: Size(width, 1000),
        mode: mode,
      );
      final linesTop = tester.getCenter(find.text(l10n.businessLines)).dy;

      expect(accountTop, closeTo(linesTop, 1), reason: 'at $width wide');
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
    final leftCard = tester.getRect(
      find.byKey(const ValueKey('account-subscription-card')),
    );
    final rightCard = tester.getRect(
      find.byKey(const ValueKey('account-help-section')),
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
    expect(find.text(l10n.remoteTelegramSupport), findsOneWidget);
    expect(find.text(l10n.serviceStatus), findsOneWidget);
    expect(find.text(l10n.feedbackTitle), findsOneWidget);
    expect(find.text(l10n.logUploadRecords), findsOneWidget);
    expect(find.text(l10n.settings), findsNothing);
    await _settle(tester);
  });

  testWidgets('mobile account lists one row per entry plus settings', (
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
    for (final title in [
      l10n.residentialManageSubscription,
      l10n.diagnosticsTitle,
      l10n.businessContactSupport,
      l10n.remoteTelegramSupport,
      l10n.serviceStatus,
      l10n.feedbackTitle,
      l10n.logUploadRecords,
      l10n.settings,
    ]) {
      expect(find.text(title), findsOneWidget, reason: title);
    }
    expect(
      find.byKey(const ValueKey('account-settings-section')),
      findsOneWidget,
    );
    await _settle(tester);
  });

  testWidgets('the manage row summarizes the profiles and last update', (
    tester,
  ) async {
    final profile = _profile(
      expiresIn: const Duration(days: 30),
      total: 100 * _gigabyte,
    );
    await _pumpAccount(tester, profile: profile);
    final l10n = currentAppLocalizations;
    expect(find.textContaining(l10n.businessConfigCount(1)), findsOneWidget);
    expect(
      find.textContaining(
        l10n.businessSubscriptionUpdatedAt(
          profile!.lastUpdateDate!.getLastUpdateTimeDesc(
            tester.element(find.byType(AccountView)),
          ),
        ),
      ),
      findsOneWidget,
    );
    expect(profileExpiryStatus(profile).daysLeft, isNotNull);
    await _settle(tester);
  });
}
