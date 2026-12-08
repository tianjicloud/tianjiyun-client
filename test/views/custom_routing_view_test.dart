import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/core/residential.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/models/models.dart';
import 'package:fl_clash/providers/providers.dart';
import 'package:fl_clash/state.dart';
import 'package:fl_clash/views/proxies/custom_routing/custom_routing_view.dart';
import 'package:fl_clash/views/proxies/custom_routing/custom_routing_entry.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/test_app.dart';

void main() {
  setUpAll(() => globalState.appEnv = 'dev');

  testWidgets('line entry subtitle reflects configured rules', (tester) async {
    await tester.pumpWidget(
      TestApp(
        child: Builder(
          builder: (context) {
            final l10n = context.appLocalizations;
            return Column(
              children: [
                Text(customRoutingEntrySubtitle(l10n, const [])),
                Text(
                  customRoutingEntrySubtitle(l10n, const [
                    'ChatGPT',
                    'Telegram',
                    'Claude',
                  ]),
                ),
              ],
            );
          },
        ),
      ),
    );
    final l10n = currentAppLocalizations;
    expect(find.text(l10n.customRoutingEntryEmpty), findsOneWidget);
    expect(
      find.text(l10n.customRoutingEntryCount(3, 'ChatGPT、Telegram')),
      findsOneWidget,
    );
  });

  testWidgets('exit picker separates region groups and selects home root', (
    tester,
  ) async {
    const groups = <Group>[
      Group(
        name: '🇭🇰 香港 · 03',
        type: GroupType.URLTest,
        all: [
          Proxy(name: 'hk-one', type: 'ss'),
          Proxy(name: 'hk-two', type: 'ss'),
        ],
      ),
      Group(
        name: '🇰🇷 首尔 · 02',
        type: GroupType.URLTest,
        all: [
          Proxy(name: 'kr-one', type: 'ss'),
          Proxy(name: 'kr-two', type: 'ss'),
        ],
      ),
      Group(
        name: '🇯🇵 东京家宽 · 01',
        type: GroupType.URLTest,
        all: [
          Proxy(name: 'jp-home-one', type: 'ss'),
          Proxy(name: 'jp-home-two', type: 'ss'),
        ],
      ),
      Group(
        name: '⚡ 自动选择',
        type: GroupType.Selector,
        all: [
          Proxy(name: 'hk-one', type: 'ss'),
          Proxy(name: 'jp-home-one', type: 'ss'),
        ],
      ),
      Group(
        name: '🛟 备用线路',
        type: GroupType.Selector,
        all: [Proxy(name: 'backup-one', type: 'ss')],
      ),
      Group(
        name: '📍 指定节点',
        type: GroupType.Selector,
        all: [Proxy(name: 'manual-one', type: 'ss')],
      ),
      Group(
        name: tianjiResidentialRootName,
        type: GroupType.Selector,
        all: [Proxy(name: '🇯🇵 东京家宽 · 01', type: 'selector')],
      ),
      Group(
        name: '天机 TIANJI',
        type: GroupType.Selector,
        all: [Proxy(name: 'hk-one', type: 'ss')],
      ),
    ];
    final container = ProviderContainer();
    addTearDown(container.dispose);
    globalState.container = container;
    container.read(groupsProvider.notifier).value = groups;
    final testUrl = container.read(realTestUrlProvider());
    container.read(delayDataSourceProvider.notifier).value = {
      testUrl: {'hk-one': 120, 'hk-two': 45},
    };
    final draft = ValueNotifier<List<String>>([]);
    addTearDown(draft.dispose);
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: TestApp(
          child: SingleChildScrollView(
            child: CustomRoutingExitPicker(draft: draft, objectName: 'ChatGPT'),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('🇭🇰 香港 · 03'), findsOneWidget);
    expect(
      find.text(currentAppLocalizations.customRoutingFastestDelay(45)),
      findsOneWidget,
    );
    expect(
      find.text(currentAppLocalizations.customRoutingFastestDelay(0)),
      findsNothing,
    );
    expect(find.text('⚡ 自动选择'), findsNothing);
    await tester.tap(find.text(currentAppLocalizations.customRoutingMore));
    await tester.pumpAndSettle();
    expect(find.text('⚡ 自动选择'), findsOneWidget);
    expect(find.text('🇯🇵 东京家宽 · 01'), findsNothing);
    await tester.tap(find.text(currentAppLocalizations.residentialTitle).last);
    expect(draft.value, [tianjiResidentialRootName]);
    debugDefaultTargetPlatformOverride = null;
  });

  for (final platform in [
    TargetPlatform.android,
    TargetPlatform.windows,
    TargetPlatform.macOS,
    TargetPlatform.linux,
  ]) {
    testWidgets('line entry card fits $platform', (tester) async {
      debugDefaultTargetPlatformOverride = platform;
      await tester.pumpWidget(
        TestApp(
          child: Column(
            children: [
              CustomRoutingEntryCard(
                network: const NetworkProps(),
                onTap: () {},
              ),
              CustomRoutingEntryCard(
                network: const NetworkProps(
                  appProxyEnabled: true,
                  appProxyPresetIds: ['chatgpt', 'claude', 'cursor'],
                ),
                onTap: () {},
              ),
            ],
          ),
        ),
      );
      final l10n = currentAppLocalizations;
      expect(find.text(l10n.customRoutingEntryEmpty), findsOneWidget);
      expect(find.textContaining('ChatGPT'), findsOneWidget);
      expect(find.textContaining('Claude'), findsOneWidget);
      debugDefaultTargetPlatformOverride = null;
    });
  }

  for (final platform in [
    TargetPlatform.android,
    TargetPlatform.windows,
    TargetPlatform.macOS,
    TargetPlatform.linux,
  ]) {
    testWidgets('custom routing empty and TUN state on $platform', (
      tester,
    ) async {
      debugDefaultTargetPlatformOverride = platform;
      const size = Size(900, 900);
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final container = ProviderContainer();
      addTearDown(container.dispose);
      globalState.container = container;
      container.read(viewSizeProvider.notifier).update((_) => size);
      container
          .read(networkSettingProvider.notifier)
          .update((_) => const NetworkProps());
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const TestApp(child: CustomRoutingView()),
        ),
      );
      await tester.pumpAndSettle();
      final l10n = currentAppLocalizations;
      expect(find.text(l10n.customRoutingTitle), findsOneWidget);
      expect(find.text(l10n.customRoutingEmptyDescription), findsOneWidget);
      await tester.pumpWidget(const SizedBox.shrink());
      container
          .read(networkSettingProvider.notifier)
          .update(
            (_) => const NetworkProps(
              appProxyEnabled: true,
              appProxyPresetIds: ['chatgpt'],
              appProxyTargets: {
                'preset:chatgpt': ['US - 1', 'US - 2'],
              },
            ),
          );
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const TestApp(child: CustomRoutingView()),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('ChatGPT'), findsOneWidget);
      expect(find.text(l10n.appProxyRouteMultiCount(2)), findsOneWidget);
      final desktop = platform != TargetPlatform.android;
      if (desktop) {
        expect(find.text(l10n.customRoutingTunNotice), findsOneWidget);
      } else {
        expect(find.text(l10n.customRoutingTunNotice), findsNothing);
      }
      debugDefaultTargetPlatformOverride = null;
    });
  }
}
