import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/models/models.dart';
import 'package:fl_clash/providers/providers.dart';
import 'package:fl_clash/state.dart';
import 'package:fl_clash/ui/tj/tj.dart';
import 'package:fl_clash/views/proxies/business_lines.dart';
import 'package:fl_clash/views/proxies/proxies.dart';
import 'package:fl_clash/views/proxies/tab.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/host_scaffold.dart';
import '../helpers/test_app.dart';
import '../helpers/test_profiles.dart';

const _subscriptionUrl = 'https://sub1.tianjiyun.org/s/test_subscription_001';

class _RecordingProxiesAction extends ProxiesAction {
  static final groupsTested = <String>[];

  @override
  Future<void> delayTestPageGroup(
    String groupName, {
    bool matchSearch = true,
  }) async {
    groupsTested.add(groupName);
  }
}

void main() {
  testWidgets('mobile business lines use the unified list', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final profile = Profile.normal(
      url: _subscriptionUrl,
    ).copyWith(currentGroupName: null);
    const groups = [
      Group(
        name: '🇯🇵 Japan',
        type: GroupType.Selector,
        hidden: false,
        all: [Proxy(name: '🇯🇵 Tokyo 01', type: 'ss')],
      ),
      Group(
        name: '🇺🇸 US',
        type: GroupType.Selector,
        hidden: false,
        all: [Proxy(name: '🇺🇸 Los Angeles 01', type: 'vmess')],
      ),
    ];
    final container = ProviderContainer(
      overrides: [
        tianjiApiEnabledProvider.overrideWithValue(false),
        profilesProvider.overrideWith(() => TestProfiles([profile])),
        currentProfileIdProvider.overrideWithBuild((_, _) => profile.id),
        groupsProvider.overrideWithValue(groups),
        currentGroupsStateProvider.overrideWithValue(
          const GroupsState(value: groups),
        ),
        proxiesActionProvider.overrideWith(_RecordingProxiesAction.new),
      ],
    );
    addTearDown(container.dispose);
    globalState.container = container;
    container.read(viewSizeProvider.notifier).value = const Size(390, 844);
    container
        .read(proxiesStyleSettingProvider.notifier)
        .update(
          (state) => state.copyWith(
            type: ProxiesType.list,
            cardType: ProxyCardType.compact,
          ),
        );
    _RecordingProxiesAction.groupsTested.clear();

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: TestApp(
          homeBuilder: (child) => HostScaffold(body: child),
          child: const ProxiesView(),
        ),
      ),
    );
    await tester.pump();
    await tester.pump();

    expect(find.byType(BusinessLinesPage), findsOneWidget);
    expect(find.byType(TjLineRow), findsOneWidget);
    expect(find.text('JP'), findsOneWidget);
    expect(find.text('Tokyo 01'), findsOneWidget);
    expect(
      container.read(currentProfileProvider)?.currentGroupName,
      '🇯🇵 Japan',
    );
    expect(tester.takeException(), isNull);

    final l10n = tester
        .element(find.byType(BusinessLinesPage))
        .appLocalizations;
    await tester.tap(find.byTooltip(l10n.delayTest));
    await tester.pump();
    expect(_RecordingProxiesAction.groupsTested, ['🇯🇵 Japan']);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 1));
  });

  testWidgets('business lines ignore the old tab preference', (tester) async {
    final profile = Profile.normal(
      url: _subscriptionUrl,
    ).copyWith(currentGroupName: 'Japan');
    const groups = [
      Group(
        name: 'Japan',
        type: GroupType.Selector,
        hidden: false,
        all: [Proxy(name: 'Tokyo', type: 'ss')],
      ),
    ];
    final container = ProviderContainer(
      overrides: [
        tianjiApiEnabledProvider.overrideWithValue(false),
        profilesProvider.overrideWith(() => TestProfiles([profile])),
        currentProfileIdProvider.overrideWithBuild((_, _) => profile.id),
        groupsProvider.overrideWithValue(groups),
        currentGroupsStateProvider.overrideWithValue(
          const GroupsState(value: groups),
        ),
      ],
    );
    addTearDown(container.dispose);
    globalState.container = container;
    container.read(viewSizeProvider.notifier).value = const Size(390, 844);
    container
        .read(proxiesStyleSettingProvider.notifier)
        .update((state) => state.copyWith(type: ProxiesType.tab));

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: TestApp(
          homeBuilder: (child) => HostScaffold(body: child),
          child: const ProxiesView(),
        ),
      ),
    );
    await tester.pump();

    expect(find.byType(BusinessLinesPage), findsOneWidget);
    expect(find.byType(ProxiesTabView), findsNothing);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 1));
  });
}
