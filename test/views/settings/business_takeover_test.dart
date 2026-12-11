import 'package:fl_clash/common/app_localizations.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/models/models.dart';
import 'package:fl_clash/providers/providers.dart';
import 'package:fl_clash/state.dart';
import 'package:fl_clash/ui/tj/tj.dart';
import 'package:fl_clash/ui/feedback/business_selection_badge.dart';
import 'package:fl_clash/views/dashboard/business_theme.dart';
import 'package:fl_clash/views/tools.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/test_app.dart';
import '../../helpers/test_profiles.dart';
import '../../helpers/traffic_stats_store.dart';

const _subscriptionUrl = 'https://sub1.tianjiyun.org/s/test_subscription_001';

Profile _profile() =>
    Profile.normal(label: 'Tianji Plan', url: _subscriptionUrl);

Future<ProviderContainer> _pumpTakeover(WidgetTester tester) async {
  const size = Size(1400, 2000);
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

  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: const TestApp(
        child: BusinessTheme(
          child: BusinessSettingsCategoryView(
            category: BusinessSettingsCategory.network,
            developerMode: false,
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return container;
}

bool _selected(WidgetTester tester, String title) => find
    .descendant(
      of: find
          .ancestor(of: find.text(title), matching: find.byType(TjRow))
          .first,
      matching: find.byType(BusinessSelectionBadge),
    )
    .evaluate()
    .isNotEmpty;

void main() {
  setUpAll(() {
    globalState.appEnv = 'dev';
  });

  testWidgets('both switches on reads as TUN selected', (tester) async {
    final container = await _pumpTakeover(tester);
    final l = currentAppLocalizations;
    container
        .read(patchClashConfigProvider.notifier)
        .update((state) => state.copyWith.tun(enable: true));
    container
        .read(networkSettingProvider.notifier)
        .update((state) => state.copyWith(systemProxy: true));
    await tester.pump();

    expect(_selected(tester, l.tun), isTrue);
    expect(_selected(tester, l.systemProxy), isFalse);
  });

  testWidgets('choosing system proxy turns TUN off and the proxy on', (
    tester,
  ) async {
    final container = await _pumpTakeover(tester);
    final l = currentAppLocalizations;
    container
        .read(patchClashConfigProvider.notifier)
        .update((state) => state.copyWith.tun(enable: true));
    await tester.pump();

    await tester.tap(find.text(l.systemProxy));
    await tester.pump();

    expect(container.read(patchClashConfigProvider).tun.enable, isFalse);
    expect(container.read(networkSettingProvider).systemProxy, isTrue);
    expect(_selected(tester, l.systemProxy), isTrue);
  });

  testWidgets('choosing TUN turns TUN on and the system proxy off', (
    tester,
  ) async {
    final container = await _pumpTakeover(tester);
    final l = currentAppLocalizations;
    container
        .read(networkSettingProvider.notifier)
        .update((state) => state.copyWith(systemProxy: true));
    await tester.pump();

    await tester.tap(find.text(l.tun));
    await tester.pump();

    expect(container.read(patchClashConfigProvider).tun.enable, isTrue);
    expect(container.read(networkSettingProvider).systemProxy, isFalse);
    expect(_selected(tester, l.tun), isTrue);
  });

  testWidgets('old both-off settings select only the system proxy', (
    tester,
  ) async {
    final container = await _pumpTakeover(tester);
    final l = currentAppLocalizations;
    container
        .read(patchClashConfigProvider.notifier)
        .update((state) => state.copyWith.tun(enable: false));
    container
        .read(networkSettingProvider.notifier)
        .update((state) => state.copyWith(systemProxy: false));
    await tester.pump();

    expect(_selected(tester, l.systemProxy), isTrue);
    expect(_selected(tester, l.tun), isFalse);
  });

  testWidgets('the page leaves fallback to the shared entry point', (
    tester,
  ) async {
    final container = await _pumpTakeover(tester);
    final l = currentAppLocalizations;
    container
        .read(networkSettingProvider.notifier)
        .update((state) => state.copyWith(systemProxy: true));
    await tester.pump();

    await tester.tap(find.text(l.tun));
    await tester.pump();
    expect(container.read(networkSettingProvider).systemProxy, isFalse);

    container
        .read(patchClashConfigProvider.notifier)
        .update((state) => state.copyWith.tun(enable: false));
    await tester.pump();

    expect(container.read(networkSettingProvider).systemProxy, isFalse);
    expect(_selected(tester, l.systemProxy), isTrue);
    expect(_selected(tester, l.tun), isFalse);
  });
}
