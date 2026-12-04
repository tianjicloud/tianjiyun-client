import 'package:fl_clash/common/app_localizations.dart';
import 'package:fl_clash/core/app_proxy.dart';
import 'package:fl_clash/core/app_proxy_discovery.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/models/models.dart';
import 'package:fl_clash/providers/providers.dart';
import 'package:fl_clash/state.dart';
import 'package:fl_clash/views/dashboard/business_theme.dart';
import 'package:fl_clash/views/settings/app_proxy_view.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/test_app.dart';

Future<ProviderContainer> _pumpAppProxyView(
  WidgetTester tester, {
  required AppProxyPlatform platform,
  bool tunEnabled = false,
  NetworkProps network = const NetworkProps(),
  VpnProps vpn = defaultVpnProps,
  Future<List<AppProxyCandidate>> Function(AppProxyPlatform)?
  discoverDesktopCandidates,
}) async {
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
      .read(patchClashConfigProvider.notifier)
      .update((state) => state.copyWith.tun(enable: tunEnabled));
  container.read(networkSettingProvider.notifier).update((_) => network);
  container.read(vpnSettingProvider.notifier).update((_) => vpn);

  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: TestApp(
        child: BusinessTheme(
          child: AppProxyView(
            platformOverride: platform,
            discoverDesktopCandidates:
                discoverDesktopCandidates ?? (_) async => const [],
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return container;
}

void main() {
  setUpAll(() {
    globalState.appEnv = 'dev';
  });

  testWidgets('desktop prompts for TUN permission before enabling app proxy', (
    tester,
  ) async {
    final container = await _pumpAppProxyView(
      tester,
      platform: AppProxyPlatform.windows,
      tunEnabled: false,
    );
    final l = currentAppLocalizations;

    await tester.tap(find.text(l.appProxyEnableLabel));
    await tester.pumpAndSettle();

    expect(find.text(l.appProxyTunPromptTitle), findsOneWidget);
    expect(find.text(l.appProxyTunPromptMessage), findsOneWidget);

    await tester.tap(find.text(l.cancel));
    await tester.pumpAndSettle();
    expect(container.read(networkSettingProvider).appProxyEnabled, isFalse);
    expect(container.read(patchClashConfigProvider).tun.enable, isFalse);

    await tester.tap(find.text(l.appProxyEnableLabel));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l.appProxyTunPromptConfirm));
    await tester.pumpAndSettle();

    expect(container.read(networkSettingProvider).appProxyEnabled, isTrue);
    expect(container.read(networkSettingProvider).systemProxy, isFalse);
    expect(container.read(patchClashConfigProvider).tun.enable, isTrue);
  });

  testWidgets('desktop shows warning when enabled while TUN is disabled', (
    tester,
  ) async {
    await _pumpAppProxyView(
      tester,
      platform: AppProxyPlatform.macos,
      tunEnabled: false,
      network: const NetworkProps(appProxyEnabled: true),
    );
    final l = currentAppLocalizations;

    expect(find.text(l.appProxyTunInactiveBanner), findsOneWidget);
    expect(find.text(l.appProxyTunEnableAction), findsOneWidget);
  });

  testWidgets('desktop shows discovered apps directly and toggles selection', (
    tester,
  ) async {
    final container = await _pumpAppProxyView(
      tester,
      platform: AppProxyPlatform.macos,
      tunEnabled: true,
      discoverDesktopCandidates: (_) async => const [
        AppProxyCandidate(
          label: 'Cursor',
          subtitle: 'Cursor.app',
          pattern: '*/Cursor.app/*',
          matchType: AppProxyMatchType.processPathWildcard,
          source: AppProxyCandidateSource.installed,
        ),
        AppProxyCandidate(
          label: 'Trae',
          subtitle: 'Trae.app',
          pattern: '*/Trae.app/*',
          matchType: AppProxyMatchType.processPathWildcard,
          source: AppProxyCandidateSource.installed,
        ),
      ],
    );

    expect(find.text('Cursor'), findsOneWidget);
    expect(find.text('Trae'), findsOneWidget);

    await tester.tap(find.text('Trae'));
    await tester.pumpAndSettle();

    expect(
      container
          .read(networkSettingProvider)
          .appProxyCustomEntries
          .map((e) => e.pattern),
      ['*/Trae.app/*'],
    );

    await tester.tap(find.text('Cursor'));
    await tester.pumpAndSettle();
    expect(
      container.read(networkSettingProvider).appProxyPresetIds,
      isNot(contains('cursor')),
    );
  });

  testWidgets('per-app route picker binds multiple exits and persists them', (
    tester,
  ) async {
    final container = await _pumpAppProxyView(
      tester,
      platform: AppProxyPlatform.macos,
      tunEnabled: true,
      network: const NetworkProps(
        appProxyEnabled: true,
        appProxyPresetIds: ['chatgpt'],
      ),
      discoverDesktopCandidates: (_) async => const [
        AppProxyCandidate(
          label: 'ChatGPT',
          subtitle: 'ChatGPT.app',
          pattern: '*/ChatGPT.app/*',
          matchType: AppProxyMatchType.processPathWildcard,
          source: AppProxyCandidateSource.installed,
        ),
      ],
    );
    container.read(groupsProvider.notifier).value = const [
      Group(
        name: '🏠 家宽',
        type: GroupType.Selector,
        hidden: false,
        all: [
          Proxy(name: '🇯🇵 东京家宽 · 01', type: 'hysteria2'),
          Proxy(name: '🇺🇸 美国家宽 · 01', type: 'hysteria2'),
        ],
      ),
    ];
    await tester.pumpAndSettle();

    final l = currentAppLocalizations;
    await tester.tap(find.text(l.appProxyRouteDefault));
    await tester.pumpAndSettle();

    await tester.tap(find.text('🇯🇵 东京家宽 · 01'));
    await tester.pump();
    await tester.tap(find.text('🇺🇸 美国家宽 · 01'));
    await tester.pump();
    await tester.tap(find.text(l.save));
    await tester.pumpAndSettle();

    expect(
      container
          .read(networkSettingProvider)
          .appProxyTargets[appProxyPresetRouteKey('chatgpt')],
      ['🇯🇵 东京家宽 · 01', '🇺🇸 美国家宽 · 01'],
    );
    expect(find.text(l.appProxyRouteMultiCount(2)), findsOneWidget);
  });

  testWidgets(
    'android enables directly and warns on per-app VPN exclusion conflict',
    (tester) async {
      final container = await _pumpAppProxyView(
        tester,
        platform: AppProxyPlatform.android,
        network: const NetworkProps(appProxyEnabled: true),
        vpn: const VpnProps(
          accessControlProps: AccessControlProps(
            enable: true,
            mode: AccessControlMode.acceptSelected,
            acceptList: ['com.android.chrome'],
          ),
        ),
      );
      final l = currentAppLocalizations;

      expect(find.text(l.appProxyAndroidAccessConflict), findsOneWidget);
      expect(find.text(l.appProxyTunInactiveBanner), findsNothing);

      await tester.tap(find.text(l.appProxyEnableLabel));
      await tester.pumpAndSettle();
      expect(container.read(networkSettingProvider).appProxyEnabled, isFalse);

      await tester.tap(find.text(l.appProxyEnableLabel));
      await tester.pumpAndSettle();
      expect(container.read(networkSettingProvider).appProxyEnabled, isTrue);
      expect(find.text(l.appProxyTunPromptTitle), findsNothing);
    },
  );
}
