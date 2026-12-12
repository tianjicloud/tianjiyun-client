import 'package:fl_clash/common/app_localizations.dart';
import 'package:fl_clash/common/system.dart';
import 'package:fl_clash/l10n/l10n.dart';
import 'package:fl_clash/providers/providers.dart';
import 'package:fl_clash/state.dart';
import 'package:fl_clash/views/config/advanced.dart';
import 'package:fl_clash/ui/tj/tj.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/test_app.dart';
import '../manual/fidelity_shell.dart';
import '../helpers/test_profiles.dart';
import '../helpers/scrollbar.dart';
import 'package:prism_ui/prism_ui.dart' show ThemeData;

Future<ProviderContainer> _pump(WidgetTester tester) async {
  const size = Size(390, 844);
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  final container = ProviderContainer();
  addTearDown(container.dispose);
  globalState.container = container;
  container.read(viewSizeProvider.notifier).value = size;
  system.isAndroidOverride = true;
  addTearDown(() => system.isAndroidOverride = null);
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: const TestApp(
        locale: Locale('zh', 'CN'),
        child: AdvancedConfigView(),
      ),
    ),
  );
  await tester.pump();
  return container;
}

void main() {
  setUpAll(() => AppLocalizations.load(const Locale('zh', 'CN')));

  testWidgets('keeps the original items under the warning notice', (
    tester,
  ) async {
    await _pump(tester);
    expect(find.text('这里的改动可能导致无法连接，建议只在客服指导下修改。'), findsOneWidget);
    final l10n = currentAppLocalizations;
    for (final label in [
      l10n.outboundMode,
      l10n.network,
      'DNS',
      l10n.addedRules,
      l10n.script,
      l10n.advancedConfigGroup,
      l10n.resources,
      l10n.proxies,
      l10n.ruleProviders,
      l10n.filters,
      l10n.iconSets,
    ]) {
      expect(find.text(label), findsOneWidget, reason: label);
    }
  });

  testWidgets('drops the old override and restore-defaults rows', (
    tester,
  ) async {
    await _pump(tester);
    expect(find.text('覆写配置'), findsNothing);
    expect(find.text('编辑覆写内容'), findsNothing);
    expect(find.text('查看运行时配置'), findsNothing);
    expect(find.text('恢复默认设置'), findsNothing);
  });

  testWidgets('desktop advanced hides its bar when the list fits', (
    tester,
  ) async {
    const size = Size(1280, 800);
    final oldDesktop = system.isDesktopOverride;
    final oldAndroid = system.isAndroidOverride;
    final oldWindows = system.isWindowsOverride;
    final oldMacOS = system.isMacOSOverride;
    tester.view
      ..physicalSize = size
      ..devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final container = ProviderContainer(
      overrides: [
        profilesProvider.overrideWith(TestProfiles.new),
        tianjiApiEnabledProvider.overrideWithValue(false),
      ],
    );
    addTearDown(container.dispose);
    globalState.container = container;
    container.read(viewSizeProvider.notifier).value = size;
    system.isDesktopOverride = true;
    system.isAndroidOverride = false;
    system.isWindowsOverride = true;
    system.isMacOSOverride = false;
    addTearDown(() {
      system.isDesktopOverride = oldDesktop;
      system.isAndroidOverride = oldAndroid;
      system.isWindowsOverride = oldWindows;
      system.isMacOSOverride = oldMacOS;
    });
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: TestApp(
          theme: ThemeData(platform: TargetPlatform.windows),
          homeBuilder: (child) => fidelityDesktopShell(
            macOS: false,
            child: ScrollConfiguration(
              behavior: const TjScrollBehavior(),
              child: child,
            ),
          ),
          child: const AdvancedConfigView(desktopCrumb: '设置'),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final pageScrollables = find.descendant(
      of: find.byType(AdvancedConfigView),
      matching: find.byType(Scrollable),
    );
    expect(pageScrollables, findsOneWidget);
    final scrollable = tester.state<ScrollableState>(pageScrollables);
    expect(scrollable.position.maxScrollExtent, 0);
    expect(scrollbarPainter(tester).fadeoutOpacityAnimation.value, 0);
    expect(tester.takeException(), isNull);
  });
}
