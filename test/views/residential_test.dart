import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/common/service_probe.dart' show routedOutbound;
import 'package:fl_clash/common/residential.dart';
import 'package:fl_clash/core/residential.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/models/models.dart';
import 'package:fl_clash/providers/outbound_ip.dart';
import 'package:fl_clash/providers/routed_probe.dart';
import 'package:fl_clash/providers/selection_check.dart';
import 'package:fl_clash/providers/selection_verification.dart';
import 'package:fl_clash/providers/providers.dart';
import 'package:fl_clash/state.dart';
import 'package:fl_clash/ui/tj/tj.dart';
import 'package:fl_clash/views/proxies/business_lines.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/host_scaffold.dart';
import '../helpers/test_app.dart';
import '../helpers/test_profiles.dart';

const _url = 'https://sub1.tianjiyun.org/s/test_subscription_001';
const _exit = 'Tokyo home';
const _exitGroup = Group(
  name: _exit,
  type: GroupType.Selector,
  hidden: false,
  all: [Proxy(name: 'Tokyo home', type: 'ss')],
);

class _MutableProbe extends OutboundIpProbe {
  @override
  RoutedProbeState<String, IpInfo> build() => const RoutedProbeState();

  @override
  void watch(String target) {}

  @override
  void unwatch(String target) {}
}

void main() {
  testWidgets('residential lines keep their rect through every state', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final profile = Profile.normal(url: _url).copyWith(
      currentGroupName: tianjiResidentialRootName,
      selectedMap: const {tianjiResidentialRootName: _exit},
    );
    final container = ProviderContainer(
      overrides: [
        tianjiApiEnabledProvider.overrideWithValue(false),
        profilesProvider.overrideWith(() => TestProfiles([profile])),
        currentProfileIdProvider.overrideWithBuild((_, _) => profile.id),
        groupsProvider.overrideWithValue([
          const Group(
            name: tianjiResidentialRootName,
            type: GroupType.Selector,
            hidden: false,
            now: _exit,
            all: [Proxy(name: _exit, type: 'ss')],
          ),
          _exitGroup,
        ]),
        currentGroupsStateProvider.overrideWithValue(
          const GroupsState(
            value: [
              Group(
                name: tianjiResidentialRootName,
                type: GroupType.Selector,
                hidden: false,
                now: _exit,
                all: [Proxy(name: _exit, type: 'ss')],
              ),
            ],
          ),
        ),
        patchClashConfigProvider.overrideWithBuild(
          (_, _) => const PatchClashConfig(testUrl: ''),
        ),
        residentialPolicyProvider.overrideWithValue(
          const ResidentialPolicy(
            profileId: 1,
            fingerprint: 'fingerprint',
            configuredExit: _exit,
            selectedExit: _exit,
            active: true,
            rootAvailable: true,
            choices: [_exit],
            catalogReady: true,
          ),
        ),
        outboundIpProbeProvider.overrideWith(_MutableProbe.new),
        selectionCheckProvider.overrideWithBuild(
          (_, _) => SelectionVerdict.confirming,
        ),
      ],
    );
    addTearDown(container.dispose);
    globalState.container = container;
    container.read(viewSizeProvider.notifier).value = const Size(390, 844);
    container.read(runTimeProvider.notifier).value = 1;

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: TestApp(
          homeBuilder: (child) => HostScaffold(body: child),
          child: const BusinessLinesPage(),
        ),
      ),
    );
    await tester.pump();
    await tester.pump();
    expect(tester.takeException(), isNull, reason: 'initial layout');

    final row = find.byType(TjLineRow);
    expect(row, findsOneWidget);
    // 基准矩形：检测中、未检测、一致时不留空白、行不动；只有异常提醒被确认后
    // 才在入口卡下方展开一次并下推列表，之后同一状态内保持不动（不来回跳）。
    final initial = tester.getRect(row);
    var baseline = initial;
    void expectRowRect() {
      expect(
        tester.getRect(find.byType(TjLineRow)),
        baseline,
        reason: 'verdict ${container.read(selectionCheckProvider)}',
      );
    }

    container
        .read(outboundIpProbeProvider.notifier)
        .state = const RoutedProbeState({
      routedOutbound: ProbeEntry(phase: ProbePhase.fresh),
    });
    await tester.pump();
    expectRowRect();
    container
        .read(outboundIpProbeProvider.notifier)
        .state = const RoutedProbeState({
      routedOutbound: ProbeEntry(
        phase: ProbePhase.fresh,
        value: IpInfo(ip: '203.0.113.9', isp: 'Example Fiber'),
      ),
    });
    await tester.pump();
    expectRowRect();

    for (final verdict in [
      SelectionVerdict.consistent,
      SelectionVerdict.egressMismatch,
    ]) {
      container.read(selectionCheckProvider.notifier).state = verdict;
      await tester.pump();
      expect(tester.takeException(), isNull, reason: 'verdict $verdict');
      if (verdict == SelectionVerdict.egressMismatch) {
        // 异常提醒展开动画结束后，行才下移到新位置并固定。
        await tester.pumpAndSettle();
        final alerted = tester.getRect(find.byType(TjLineRow));
        expect(alerted.top, greaterThan(initial.top), reason: 'notice shown');
        baseline = alerted;
      }
      expectRowRect();
    }

    final testUrl = container.read(realTestUrlProvider());
    final key = delayTestKey(testUrl, _exit);
    container
        .read(pendingDelayTestsProvider.notifier)
        .apply(acquired: [key], started: [key]);
    await tester.pump();
    expect(tester.takeException(), isNull, reason: 'delay running');
    expectRowRect();
    container.read(pendingDelayTestsProvider.notifier).apply(finished: [key]);
    await tester.pump();
    container
        .read(delayDataSourceProvider.notifier)
        .setDelay(Delay(name: _exit, url: testUrl, value: 123));
    await tester.pump();
    expect(find.text('123'), findsOneWidget);
    expectRowRect();
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 1));
  });
}
