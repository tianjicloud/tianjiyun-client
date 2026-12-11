import 'package:fl_clash/common/app_localizations.dart';
import 'package:fl_clash/common/system.dart';
import 'package:fl_clash/l10n/l10n.dart';
import 'package:fl_clash/providers/providers.dart';
import 'package:fl_clash/state.dart';
import 'package:fl_clash/views/config/advanced.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/test_app.dart';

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
}
