import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/providers/providers.dart';
import 'package:fl_clash/state.dart';
import 'package:fl_clash/ui/tj/tj.dart';
import 'package:fl_clash/views/activity/activity_view.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/test_app.dart';
import '../../helpers/test_profiles.dart';
import '../../helpers/traffic_stats_store.dart';

Future<ProviderContainer> _pumpActivity(
  WidgetTester tester, {
  ActivityTab initial = ActivityTab.logs,
}) async {
  const size = Size(1400, 1000);
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  final container = ProviderContainer(
    overrides: [
      idleTrafficStatsOverride(),
      viewModeProvider.overrideWithValue(ViewMode.desktop),
      profilesProvider.overrideWith(TestProfiles.new),
    ],
  );
  addTearDown(container.dispose);
  globalState.container = container;
  container.read(viewSizeProvider.notifier).value = size;
  container.read(activityTabProvider.notifier).select(initial);

  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: const TestApp(child: ActivityView()),
    ),
  );
  await tester.pump();
  await tester.pump();
  return container;
}

int _stackIndex(WidgetTester tester) =>
    tester.widget<IndexedStack>(find.byType(IndexedStack)).index!;

Future<void> _settleTimers(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pump(const Duration(seconds: 2));
}

void main() {
  setUpAll(() {
    globalState.appEnv = 'dev';
  });

  testWidgets('the activity tabs switch and remember the choice', (
    tester,
  ) async {
    final container = await _pumpActivity(tester);
    final l10n = currentAppLocalizations;

    expect(find.byType(TjPageHeader), findsOneWidget);
    expect(find.text(l10n.businessActivity), findsOneWidget);
    expect(_stackIndex(tester), ActivityTab.logs.index);

    await tester.tap(find.text(l10n.connections));
    await tester.pump();
    expect(_stackIndex(tester), ActivityTab.connections.index);
    expect(container.read(activityTabProvider), ActivityTab.connections);

    await tester.tap(find.text(l10n.dnsQueries));
    await tester.pump();
    expect(_stackIndex(tester), ActivityTab.dns.index);
    expect(container.read(activityTabProvider), ActivityTab.dns);

    await tester.tap(find.text(l10n.logs));
    await tester.pump();
    expect(_stackIndex(tester), ActivityTab.logs.index);
    expect(container.read(activityTabProvider), ActivityTab.logs);

    await _settleTimers(tester);
  });

  testWidgets('the embedded pages do not draw their own page header', (
    tester,
  ) async {
    await _pumpActivity(tester, initial: ActivityTab.dns);
    final l10n = currentAppLocalizations;

    expect(find.byType(TjPageHeader), findsOneWidget);
    expect(find.text(l10n.businessActivity), findsOneWidget);
    expect(find.text(l10n.dnsQueries), findsOneWidget);
    expect(find.text(l10n.logsAndDiagnostics), findsNothing);
    expect(find.text(l10n.connectionsAndRequests), findsNothing);

    await _settleTimers(tester);
  });

  testWidgets('a rebuilt activity page keeps the last selected tab', (
    tester,
  ) async {
    final container = await _pumpActivity(tester, initial: ActivityTab.dns);
    expect(_stackIndex(tester), ActivityTab.dns.index);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const TestApp(child: ActivityView()),
      ),
    );
    await tester.pump();
    await tester.pump();

    expect(container.read(activityTabProvider), ActivityTab.dns);
    expect(_stackIndex(tester), ActivityTab.dns.index);

    await _settleTimers(tester);
  });

  testWidgets('embedded activity tabs expose their own controls', (
    tester,
  ) async {
    await _pumpActivity(tester, initial: ActivityTab.connections);
    final l10n = currentAppLocalizations;

    expect(
      find.byKey(const ValueKey('embeddedRequestFeedSelector')),
      findsOneWidget,
    );
    expect(find.text(l10n.closeAllConnections), findsOneWidget);

    await tester.tap(find.text(l10n.logs));
    await tester.pump();
    expect(find.byKey(const ValueKey('logsDnsSegment')), findsNothing);

    await tester.tap(find.text(l10n.dnsQueries));
    await tester.pump();
    expect(find.text(l10n.clearDnsCache), findsOneWidget);

    await _settleTimers(tester);
  });
}
