import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/models/models.dart';
import 'package:fl_clash/providers/providers.dart';
import 'package:fl_clash/state.dart';
import 'package:fl_clash/ui/tj/tj.dart';
import 'package:fl_clash/views/activity/activity_view.dart';
import 'package:fl_clash/views/dashboard/business_theme.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/test_app.dart';
import '../../helpers/test_profiles.dart';
import '../../helpers/traffic_stats_store.dart';

Future<ProviderContainer> _pumpActivity(
  WidgetTester tester, {
  ActivityTab initial = ActivityTab.logs,
  Future<List<TrackerInfo>> Function()? connectionsReader,
  bool business = false,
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
      child: TestApp(
        child: business
            ? BusinessTheme(
                child: ActivityView(connectionsReader: connectionsReader),
              )
            : ActivityView(connectionsReader: connectionsReader),
      ),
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
    expect(find.textContaining(l10n.businessActivity), findsOneWidget);
    expect(_stackIndex(tester), ActivityTab.logs.index);

    await tester.tap(find.text(l10n.connectionsAndRequests));
    await tester.pump();
    expect(_stackIndex(tester), ActivityTab.connections.index);
    expect(container.read(activityTabProvider), ActivityTab.connections);

    await tester.tap(find.text(l10n.dnsQueries));
    await tester.pump();
    expect(_stackIndex(tester), ActivityTab.dns.index);
    expect(container.read(activityTabProvider), ActivityTab.dns);

    await tester.tap(find.text(l10n.businessToolsRuntimeLogs));
    await tester.pump();
    expect(_stackIndex(tester), ActivityTab.logs.index);
    expect(container.read(activityTabProvider), ActivityTab.logs);

    await _settleTimers(tester);
  });

  testWidgets('the connections table uses the network activity columns', (
    tester,
  ) async {
    await _pumpActivity(
      tester,
      initial: ActivityTab.connections,
      business: true,
      connectionsReader: () async => [
        TrackerInfo(
          id: 'a',
          download: 1258291,
          start: DateTime.now().subtract(const Duration(minutes: 2)),
          metadata: const Metadata(
            network: 'tcp',
            host: 'chatgpt.com',
            destinationIP: '1.1.1.1',
            destinationPort: '443',
          ),
          chains: const ['美国家宽 · 洛杉矶'],
          rule: 'App 规则',
          rulePayload: 'ChatGPT',
        ),
      ],
    );
    for (var i = 0; i < 4; i++) {
      await tester.pump(const Duration(milliseconds: 500));
    }
    final l10n = currentAppLocalizations;
    expect(find.text(l10n.host), findsOneWidget);
    expect(find.text(l10n.line), findsOneWidget);
    expect(find.text(l10n.rule), findsOneWidget);
    expect(find.text(l10n.traffic), findsOneWidget);
    expect(find.text(l10n.duration), findsOneWidget);
    expect(find.textContaining('chatgpt.com'), findsWidgets);
    await _settleTimers(tester);
  });

  testWidgets('the embedded pages do not draw their own page header', (
    tester,
  ) async {
    await _pumpActivity(tester, initial: ActivityTab.dns);
    final l10n = currentAppLocalizations;

    expect(find.byType(TjPageHeader), findsOneWidget);
    expect(find.textContaining(l10n.businessActivity), findsOneWidget);
    expect(find.text(l10n.dnsQueries), findsWidgets);
    expect(find.text(l10n.logsAndDiagnostics), findsNothing);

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

    expect(find.text(l10n.disconnectAll), findsOneWidget);
    expect(find.byTooltip(l10n.search), findsOneWidget);

    await tester.tap(find.text(l10n.businessToolsRuntimeLogs));
    await tester.pump();
    expect(find.byKey(const ValueKey('logsDnsSegment')), findsNothing);

    await tester.tap(find.text(l10n.dnsQueries));
    await tester.pump();
    expect(find.text(l10n.clearDnsCache), findsOneWidget);

    await _settleTimers(tester);
  });
}
