import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:fl_clash/common/constant.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/models/models.dart';
import 'package:fl_clash/providers/providers.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:riverpod/riverpod.dart';

import '../helpers/test_profiles.dart';

const _url = 'https://sub1.tianjiyun.org/s/abcdefgh';
const _testUrl = 'https://test.example';

const _profile = Profile(
  id: 1,
  type: ProfileType.url,
  url: _url,
  autoUpdateDuration: Duration.zero,
);

List<Group> _automaticGroups() => const [
  Group(
    name: appName,
    type: GroupType.Selector,
    now: '⚡ 自动选择',
    all: [Proxy(name: '⚡ 自动选择', type: 'select')],
  ),
  Group(
    name: '⚡ 自动选择',
    type: GroupType.URLTest,
    now: '香港 01',
    testUrl: _testUrl,
    all: [
      Proxy(name: '香港 01', type: 'ss'),
      Proxy(name: '香港 03', type: 'ss'),
    ],
  ),
];

List<Group> _manualGroups() => const [
  Group(
    name: appName,
    type: GroupType.Selector,
    now: '📍 指定节点',
    all: [Proxy(name: '📍 指定节点', type: 'select')],
  ),
  Group(
    name: '📍 指定节点',
    type: GroupType.Selector,
    now: '香港 01',
    all: [Proxy(name: '香港 01', type: 'ss')],
  ),
];

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late ProviderContainer container;
  late DateTime now;
  late int lineTests;
  late int exitChecks;
  late List<String> groupTests;
  late List<String> notices;
  int? delayValue;

  setUp(() {
    now = DateTime(2026, 1, 1, 12);
    lineTests = 0;
    exitChecks = 0;
    groupTests = [];
    notices = [];
    delayValue = -1;
    container = ProviderContainer(
      overrides: [
        profilesProvider.overrideWith(() => TestProfiles([_profile])),
        currentProfileIdProvider.overrideWithBuild((_, _) => 1),
        isStartProvider.overrideWith((_) => true),
        coreStatusProvider.overrideWithBuild((_, _) => CoreStatus.connected),
        networkSelfCheckClockProvider.overrideWithValue(() => now),
        networkSelfCheckLineTestProvider.overrideWithValue((
          proxy,
          testUrl,
        ) async {
          lineTests++;
          return delayValue;
        }),
        networkSelfCheckGroupTestProvider.overrideWithValue((group) async {
          groupTests.add(group.name);
        }),
        networkSelfCheckExitCheckProvider.overrideWithValue(() {
          exitChecks++;
        }),
        networkSelfCheckNoticeProvider.overrideWithValue((node) {
          notices.add(node);
        }),
      ],
    );
  });

  tearDown(() => container.dispose());

  NetworkSelfCheck check() => container.read(networkSelfCheckProvider);

  testWidgets('runs the check five seconds after a network change', (
    tester,
  ) async {
    container.read(groupsProvider.notifier).value = _automaticGroups();
    check().onNetworkChanged([ConnectivityResult.wifi]);
    await tester.pump(const Duration(seconds: 4));
    expect(lineTests, 0);
    await tester.pump(const Duration(seconds: 1));
    await tester.pump();
    expect(lineTests, 1);
    expect(exitChecks, 1);
    expect(groupTests, ['⚡ 自动选择']);
    expect(notices, isEmpty);
  });

  testWidgets('a healthy line leaves both groups and notices alone', (
    tester,
  ) async {
    delayValue = 120;
    container.read(groupsProvider.notifier).value = _automaticGroups();
    check().onNetworkChanged([ConnectivityResult.wifi]);
    await tester.pump(const Duration(seconds: 5));
    await tester.pump();
    expect(lineTests, 1);
    expect(exitChecks, 1);
    expect(groupTests, isEmpty);
    expect(notices, isEmpty);
  });

  testWidgets('debounces repeated checks within a minute', (tester) async {
    container.read(groupsProvider.notifier).value = _automaticGroups();
    check().onNetworkChanged([ConnectivityResult.wifi]);
    await tester.pump(const Duration(seconds: 5));
    await tester.pump();
    expect(lineTests, 1);
    check().onNetworkChanged([ConnectivityResult.mobile]);
    await tester.pump(const Duration(seconds: 5));
    await tester.pump();
    expect(lineTests, 1);
    now = now.add(const Duration(minutes: 1, seconds: 1));
    check().onNetworkChanged([ConnectivityResult.wifi]);
    await tester.pump(const Duration(seconds: 5));
    await tester.pump();
    expect(lineTests, 2);
  });

  testWidgets('a manual line retries once and only warns if still failing', (
    tester,
  ) async {
    container.read(groupsProvider.notifier).value = _manualGroups();
    check().onNetworkChanged([ConnectivityResult.wifi]);
    await tester.pump(const Duration(seconds: 5));
    await tester.pump();
    expect(lineTests, 2);
    expect(exitChecks, 1);
    expect(groupTests, isEmpty);
    expect(notices, ['香港 01']);
  });

  testWidgets('resuming after more than two minutes checks again', (
    tester,
  ) async {
    container.read(groupsProvider.notifier).value = _automaticGroups();
    check().onPaused();
    now = now.add(const Duration(minutes: 3));
    check().onResumed();
    await tester.pump(const Duration(seconds: 5));
    await tester.pump();
    expect(lineTests, 1);
  });

  testWidgets('a brief resume does not check', (tester) async {
    container.read(groupsProvider.notifier).value = _automaticGroups();
    check().onPaused();
    now = now.add(const Duration(seconds: 30));
    check().onResumed();
    await tester.pump(const Duration(seconds: 5));
    await tester.pump();
    expect(lineTests, 0);
  });

  testWidgets('ignores network change during post-connect grace window', (
    tester,
  ) async {
    container.read(groupsProvider.notifier).value = _automaticGroups();
    container.read(runTimeProvider.notifier).value = 2000;
    check().onNetworkChanged([ConnectivityResult.wifi]);
    await tester.pump(const Duration(seconds: 5));
    await tester.pump();
    expect(lineTests, 0);
    expect(exitChecks, 0);
  });
}
