import 'package:fl_clash/common/app_localizations.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/models/models.dart';
import 'package:fl_clash/providers/providers.dart';
import 'package:fl_clash/state.dart';
import 'package:fl_clash/views/dashboard/business_theme.dart';
import 'package:fl_clash/views/theme.dart';
import 'package:fl_clash/views/tools.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../../helpers/test_app.dart';
import '../../helpers/test_profiles.dart';
import '../../helpers/traffic_stats_store.dart';

const _subscriptionUrl = 'https://sub1.tianjiyun.org/s/test_subscription_001';

Profile _profile() =>
    Profile.normal(label: 'Tianji Plan', url: _subscriptionUrl);

Future<void> _pumpSettings(WidgetTester tester) async {
  const size = Size(390, 2000);
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  final profile = _profile();
  final container = ProviderContainer(
    overrides: [
      idleTrafficStatsOverride(),
      viewModeProvider.overrideWithValue(ViewMode.mobile),
      profilesProvider.overrideWith(() => TestProfiles([profile])),
      currentProfileIdProvider.overrideWithBuild((_, _) => profile.id),
    ],
  );
  addTearDown(container.dispose);
  globalState.container = container;
  container.read(viewSizeProvider.notifier).update((_) => size);

  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: const TestApp(
        child: BusinessTheme(child: BusinessMobileSettingsView()),
      ),
    ),
  );
  await tester.pumpAndSettle();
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

  testWidgets('every settings category opens and comes back', (tester) async {
    await _pumpSettings(tester);
    final l = currentAppLocalizations;
    final categories = <String>[
      l.businessToolsGeneral,
      l.network,
      l.businessSettingsAboutAndUpdate,
      l.businessSettingsAdvanced,
    ];
    for (final title in categories) {
      await tester.tap(find.text(title));
      await tester.pumpAndSettle();

      expect(
        find.byType(BusinessSettingsCategoryView),
        findsOneWidget,
        reason: title,
      );
      expect(tester.takeException(), isNull, reason: 'opening $title');
      final back = find.byTooltip('Back');
      expect(back, findsOneWidget, reason: title);

      await tester.tap(back);
      await tester.pumpAndSettle();
      expect(find.byType(BusinessSettingsCategoryView), findsNothing);
      expect(find.text(title), findsOneWidget);
    }
    expect(tester.takeException(), isNull);
  });

  testWidgets('personalization is the first standalone mobile settings row', (
    tester,
  ) async {
    await _pumpSettings(tester);
    final appearance = find.text(
      currentAppLocalizations.businessPersonalizationTitle,
    );
    final general = find.text(currentAppLocalizations.businessToolsGeneral);

    expect(appearance, findsOneWidget);
    expect(
      tester.getTopLeft(appearance).dy,
      lessThan(tester.getTopLeft(general).dy),
    );
    await tester.tap(appearance);
    await tester.pumpAndSettle();
    expect(find.byType(ThemeView), findsOneWidget);
  });

  testWidgets('mobile home shows each category summary and no version footer', (
    tester,
  ) async {
    await _pumpSettings(tester);
    final l = currentAppLocalizations;
    expect(find.text(l.businessSettingsGeneralSummary), findsOneWidget);
    expect(find.text(l.businessSettingsNetworkSummary), findsOneWidget);
    expect(find.text(l.businessSettingsUpdateSummary), findsOneWidget);
    expect(find.text(l.businessSettingsAdvancedSummary), findsOneWidget);
    expect(find.textContaining(l.businessSettingsChannelStable), findsNothing);
    expect(find.textContaining(globalState.packageInfo.version), findsNothing);
  });
}
