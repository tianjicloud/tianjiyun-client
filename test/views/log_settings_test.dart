import 'package:fl_clash/common/system.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/l10n/l10n.dart';
import 'package:fl_clash/providers/providers.dart';
import 'package:fl_clash/state.dart';
import 'package:fl_clash/views/logs.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/test_app.dart';

Future<ProviderContainer> _pump(
  WidgetTester tester, {
  required Size size,
  required bool desktop,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  final container = ProviderContainer();
  addTearDown(container.dispose);
  globalState.container = container;
  container.read(viewSizeProvider.notifier).value = size;
  system.isDesktopOverride = desktop;
  system.isAndroidOverride = !desktop;
  addTearDown(() {
    system.isDesktopOverride = null;
    system.isAndroidOverride = null;
  });
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: const TestApp(
        locale: Locale('zh', 'CN'),
        child: LogsView(embedded: true),
      ),
    ),
  );
  await tester.pump(const Duration(milliseconds: 300));
  await tester.pump();
  return container;
}

void main() {
  setUpAll(() => AppLocalizations.load(const Locale('zh', 'CN')));

  for (final (name, size, desktop) in [
    ('phone', const Size(390, 844), false),
    ('desktop', const Size(1280, 800), true),
  ]) {
    testWidgets('$name run log offers the log settings', (tester) async {
      final container = await _pump(tester, size: size, desktop: desktop);
      expect(find.text('日志设置'), findsOneWidget);
      expect(find.text('记录级别'), findsOneWidget);
      expect(find.text('保存日志到本机'), findsOneWidget);

      final before = container.read(appSettingProvider).openLogs;
      await tester.tap(find.text('保存日志到本机'));
      await tester.pump();
      expect(container.read(appSettingProvider).openLogs, !before);
      expect(
        container.read(patchClashConfigProvider).logLevel,
        isA<LogLevel>(),
      );
    });
  }
}
