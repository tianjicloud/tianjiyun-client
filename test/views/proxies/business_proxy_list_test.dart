import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/models/models.dart';
import 'package:fl_clash/providers/providers.dart';
import 'package:fl_clash/state.dart';
import 'package:fl_clash/ui/tj/tj.dart';
import 'package:fl_clash/views/proxies/business_lines.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/host_scaffold.dart';
import '../../helpers/test_app.dart';
import '../../helpers/test_profiles.dart';

const _url = 'https://sub1.tianjiyun.org/s/test_subscription_001';

ProviderContainer _container({
  required Profile profile,
  required List<Group> groups,
  List<Override> extra = const [],
}) {
  final container = ProviderContainer(
    overrides: [
      tianjiApiEnabledProvider.overrideWithValue(false),
      profilesProvider.overrideWith(() => TestProfiles([profile])),
      currentProfileIdProvider.overrideWithBuild((_, _) => profile.id),
      groupsProvider.overrideWithValue(groups),
      currentGroupsStateProvider.overrideWithValue(GroupsState(value: groups)),
      patchClashConfigProvider.overrideWithBuild(
        (_, _) => const PatchClashConfig(testUrl: ''),
      ),
      ...extra,
    ],
  );
  globalState.container = container;
  return container;
}

Future<void> _pump(
  WidgetTester tester,
  ProviderContainer container, {
  TextScaler textScaler = TextScaler.noScaling,
  Locale locale = const Locale('en'),
}) async {
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: MediaQuery(
        data: MediaQueryData(
          size: tester.view.physicalSize / tester.view.devicePixelRatio,
          textScaler: textScaler,
        ),
        child: TestApp(
          locale: locale,
          homeBuilder: (child) => HostScaffold(body: child),
          child: const BusinessLinesPage(),
        ),
      ),
    ),
  );
  await tester.pump();
  await tester.pump();
}

void main() {
  for (final platform in [
    TargetPlatform.windows,
    TargetPlatform.macOS,
    TargetPlatform.android,
  ]) {
    testWidgets('business delay keeps its row rect on $platform', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(1280, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final profile = Profile.normal(url: _url).copyWith(
        currentGroupName: 'Japan',
        selectedMap: const {'Japan': 'Tokyo'},
      );
      const proxy = Proxy(name: 'Tokyo', type: 'ss');
      const groups = [
        Group(
          name: 'Japan',
          type: GroupType.Selector,
          hidden: false,
          now: 'Tokyo',
          all: [proxy],
        ),
      ];
      final container = _container(
        profile: profile,
        groups: groups,
        extra: [
          tianjiNodeProvider(
            'Tokyo',
          ).overrideWithValue(const TianjiNode(name: 'Tokyo', multiplier: 0.5)),
        ],
      );
      addTearDown(container.dispose);
      container.read(viewSizeProvider.notifier).value = const Size(1280, 900);

      await _pump(tester, container);
      final row = find.byType(TjLineRow);
      final rect = tester.getRect(row);
      expect(find.text('Rate 0.5×'), findsOneWidget);
      expect(find.text('—'), findsOneWidget);

      container
          .read(delayDataSourceProvider.notifier)
          .setDelay(const Delay(name: 'Tokyo', url: '', value: 85));
      await tester.pump();
      expect(find.text('85 ms'), findsOneWidget);
      expect(tester.getRect(row), rect);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(seconds: 1));
    });
  }

  testWidgets('localized timeout delay fits at text scale 1.6', (tester) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final profile = Profile.normal(
      url: _url,
    ).copyWith(currentGroupName: 'Japan');
    const groups = [
      Group(
        name: 'Japan',
        type: GroupType.Selector,
        hidden: false,
        all: [Proxy(name: 'Tokyo', type: 'ss')],
      ),
    ];
    final container = _container(profile: profile, groups: groups);
    addTearDown(container.dispose);
    container.read(viewSizeProvider.notifier).value = const Size(1280, 900);

    await _pump(
      tester,
      container,
      textScaler: const TextScaler.linear(1.6),
      locale: const Locale('ru'),
    );
    container
        .read(delayDataSourceProvider.notifier)
        .setDelay(const Delay(name: 'Tokyo', url: '', value: -1));
    await tester.pump();
    expect(find.byType(TjLineRow), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 1));
  });

  testWidgets('a group chip switches the visible lines', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final profile = Profile.normal(url: _url).copyWith(currentGroupName: 'AI');
    const groups = [
      Group(
        name: 'AI',
        type: GroupType.Selector,
        hidden: false,
        all: [
          Proxy(name: '🇯🇵 Tokyo', type: 'ss'),
          Proxy(name: '🇺🇸 Los Angeles', type: 'ss'),
        ],
      ),
      Group(
        name: '🇺🇸 US',
        type: GroupType.Selector,
        hidden: false,
        all: [Proxy(name: '🇺🇸 New York', type: 'ss')],
      ),
    ];
    final container = _container(profile: profile, groups: groups);
    addTearDown(container.dispose);
    container.read(viewSizeProvider.notifier).value = const Size(390, 844);

    await _pump(tester, container);
    expect(find.text('Tokyo'), findsOneWidget);
    expect(find.text('New York'), findsNothing);

    await tester.tap(find.widgetWithText(TjChoiceChip, 'US'));
    await tester.pump();
    expect(find.text('Tokyo'), findsNothing);
    expect(find.text('New York'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 1));
  });
}
