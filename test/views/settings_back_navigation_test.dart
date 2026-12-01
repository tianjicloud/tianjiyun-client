import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/models/models.dart';
import 'package:fl_clash/providers/providers.dart';
import 'package:fl_clash/state.dart';
import 'package:fl_clash/views/dashboard/business_theme.dart';
import 'package:fl_clash/views/system_service.dart';
import 'package:fl_clash/views/tools.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/test_app.dart';
import '../helpers/test_profiles.dart';
import '../helpers/traffic_stats_store.dart';

const _subscriptionUrl = 'https://sub1.tianjiyun.org/s/test_subscription_001';

Profile _businessProfile() =>
    Profile.normal(label: 'Tianji Plan', url: _subscriptionUrl);

Future<ProviderContainer> _pumpTools(
  WidgetTester tester, {
  required Size size,
  required ViewMode mode,
  required Profile profile,
  bool developerMode = false,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  final container = ProviderContainer(
    overrides: [
      idleTrafficStatsOverride(),
      viewModeProvider.overrideWithValue(mode),
      profilesProvider.overrideWith(() => TestProfiles([profile])),
      currentProfileIdProvider.overrideWithBuild((_, _) => profile.id),
      systemServiceReadinessNameProvider.overrideWithValue(() async => 'ready'),
    ],
  );
  addTearDown(container.dispose);
  globalState.container = container;
  container.read(viewSizeProvider.notifier).update((_) => size);
  if (developerMode) {
    container
        .read(appSettingProvider.notifier)
        .update((state) => state.copyWith(developerMode: true));
  }

  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: const TestApp(child: BusinessTheme(child: ToolsView())),
    ),
  );
  await tester.pumpAndSettle();
  return container;
}

Future<void> _expectReturnsTo(
  WidgetTester tester,
  Finder page,
  Finder afterPop,
) async {
  final back = find.byTooltip('Back');
  expect(back, findsOneWidget);
  await tester.tap(back);
  await tester.pumpAndSettle();
  expect(page, findsNothing);
  expect(afterPop, findsOneWidget);
}

void main() {
  setUpAll(() {
    globalState.appEnv = 'dev';
  });

  setUp(() {
    system.hasHelperServiceOverride = true;
  });

  tearDown(() {
    system.hasHelperServiceOverride = null;
  });

  testWidgets('desktop TUN system service banner returns to TUN settings', (
    tester,
  ) async {
    final previousPlatform = debugDefaultTargetPlatformOverride;
    debugDefaultTargetPlatformOverride = TargetPlatform.windows;
    addTearDown(() => debugDefaultTargetPlatformOverride = previousPlatform);

    final container = await _pumpTools(
      tester,
      size: const Size(1400, 1000),
      mode: ViewMode.desktop,
      profile: _businessProfile(),
    );
    container.read(macOSSettingsSelectionProvider.notifier).select('advanced');
    await tester.pumpAndSettle();

    final l10n = tester.element(find.byType(ToolsView)).appLocalizations;
    await tester.tap(find.text(l10n.businessSettingsTun));
    await tester.pumpAndSettle();

    final banner = find.text(l10n.businessTunTakeoverDescription);
    expect(banner, findsOneWidget);

    await tester.tap(banner);
    await tester.pumpAndSettle();
    expect(find.byType(SystemServiceView), findsOneWidget);

    await _expectReturnsTo(tester, find.byType(SystemServiceView), banner);
    debugDefaultTargetPlatformOverride = previousPlatform;
  });

  testWidgets('mobile system service page returns to the tools list', (
    tester,
  ) async {
    await _pumpTools(
      tester,
      size: const Size(390, 3000),
      mode: ViewMode.mobile,
      profile: _businessProfile(),
    );

    final l10n = tester.element(find.byType(ToolsView)).appLocalizations;
    final row = find.text(l10n.systemService);
    await tester.scrollUntilVisible(
      row,
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(row);
    await tester.pumpAndSettle();
    expect(find.byType(SystemServiceView), findsOneWidget);

    await _expectReturnsTo(
      tester,
      find.byType(SystemServiceView),
      find.text(l10n.tools),
    );
  });

  testWidgets('mobile general page returns to the tools list', (tester) async {
    const size = Size(800, 3000);
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final container = ProviderContainer(
      overrides: [
        idleTrafficStatsOverride(),
        viewModeProvider.overrideWithValue(ViewMode.mobile),
      ],
    );
    addTearDown(container.dispose);
    globalState.container = container;
    container.read(viewSizeProvider.notifier).update((_) => size);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const TestApp(child: ToolsView()),
      ),
    );
    await tester.pumpAndSettle();

    final l10n = tester.element(find.byType(ToolsView)).appLocalizations;
    final row = find.text(l10n.general);
    await tester.scrollUntilVisible(
      row,
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(row);
    await tester.pumpAndSettle();
    expect(find.byTooltip('Back'), findsOneWidget);

    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    expect(find.text(l10n.tools), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('mobile advanced network settings pages all return', (
    tester,
  ) async {
    await _pumpTools(
      tester,
      size: const Size(800, 3000),
      mode: ViewMode.mobile,
      profile: _businessProfile(),
      developerMode: true,
    );

    final l10n = tester.element(find.byType(ToolsView)).appLocalizations;
    final advanced = find.text(l10n.businessAdvancedNetworkSettings);
    await tester.scrollUntilVisible(
      advanced,
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(advanced);
    await tester.pumpAndSettle();
    expect(advanced, findsOneWidget);

    final rows = [
      l10n.businessNetworkStack,
      l10n.businessMoreVpnSettings,
      l10n.dnsMode,
      l10n.sniffer,
      l10n.businessOverrideSettings,
      l10n.businessOnDemandConnection,
      l10n.businessSettingsRules,
      if (mitmFeature) l10n.mitm,
      l10n.developerMode,
    ];
    for (final title in rows) {
      final row = find.text(title);
      await tester.scrollUntilVisible(
        row,
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      await tester.tap(row);
      await tester.pumpAndSettle();

      expect(find.byTooltip('Back'), findsOneWidget, reason: title);
      await tester.tap(find.byTooltip('Back'));
      await tester.pumpAndSettle();
      expect(find.text(l10n.businessVpn), findsOneWidget, reason: title);
    }
    expect(tester.takeException(), isNull);
  });
}
