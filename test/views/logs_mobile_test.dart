import 'package:fl_clash/common/system.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/l10n/l10n.dart';
import 'package:fl_clash/models/models.dart';
import 'package:fl_clash/providers/providers.dart';
import 'package:fl_clash/state.dart';
import 'package:fl_clash/ui/tj/tj.dart';
import 'package:fl_clash/views/logs.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/test_app.dart';

const _logs = [
  Log(logLevel: LogLevel.info, payload: '[TCP] 连接成功', dateTime: '21:40:12'),
  Log(
    logLevel: LogLevel.warning,
    payload: '延迟测试超时：伦敦 01',
    dateTime: '21:39:58',
  ),
  Log(logLevel: LogLevel.error, payload: '订阅更新失败：网络超时', dateTime: '21:39:40'),
];

Future<ProviderContainer> _pump(
  WidgetTester tester, {
  bool embedded = false,
  double bottomInset = 0,
  int extraLogs = 0,
}) async {
  const size = Size(390, 844);
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  tester.view.padding = FakeViewPadding(bottom: bottomInset);
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  addTearDown(tester.view.resetPadding);
  final container = ProviderContainer();
  addTearDown(container.dispose);
  globalState.container = container;
  container.read(viewSizeProvider.notifier).value = size;
  system.isDesktopOverride = false;
  system.isAndroidOverride = true;
  addTearDown(() {
    system.isDesktopOverride = null;
    system.isAndroidOverride = null;
  });
  final notifier = container.read(logsProvider.notifier);
  for (final log in _logs) {
    notifier.add(log);
  }
  for (var index = 0; index < extraLogs; index++) {
    notifier.add(
      Log(
        logLevel: LogLevel.info,
        payload: '[TCP] 192.168.1.5:${51000 + index} → example.com:443 使用 美国家宽',
        dateTime: '21:4${index % 10}:0${index % 10}',
      ),
    );
  }
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: TestApp(
        locale: const Locale('zh', 'CN'),
        child: LogsView(embedded: embedded),
      ),
    ),
  );
  await tester.pump(const Duration(milliseconds: 300));
  await tester.pump();
  return container;
}

void main() {
  setUpAll(() => AppLocalizations.load(const Locale('zh', 'CN')));

  testWidgets('shows the four level segments and the log card', (tester) async {
    await _pump(tester);
    for (final label in ['全部', '信息', '警告', '错误']) {
      expect(find.text(label), findsWidgets);
    }
    expect(find.textContaining('连接成功'), findsOneWidget);
    expect(find.textContaining('延迟测试超时'), findsOneWidget);
    expect(find.textContaining('订阅更新失败'), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('selecting a level keeps only its logs', (tester) async {
    await _pump(tester);
    await tester.tap(find.text('错误').first);
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.textContaining('订阅更新失败'), findsOneWidget);
    expect(find.textContaining('连接成功'), findsNothing);
    expect(find.textContaining('延迟测试超时'), findsNothing);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('the settings card clears the gesture bar on the logs page', (
    tester,
  ) async {
    await _pump(tester, bottomInset: 34, extraLogs: 40);
    _expectSettingsCardClearOfGestureBar(tester);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('the settings card clears the gesture bar when embedded', (
    tester,
  ) async {
    await _pump(tester, embedded: true, bottomInset: 34, extraLogs: 40);
    _expectSettingsCardClearOfGestureBar(tester);
    await tester.pumpWidget(const SizedBox.shrink());
  });
}

void _expectSettingsCardClearOfGestureBar(WidgetTester tester) {
  final card = find
      .descendant(
        of: find.byType(TjSection).first,
        matching: find.byType(DecoratedBox),
      )
      .first;
  final bottom = tester.getRect(card).bottom;
  expect(bottom, lessThanOrEqualTo(844 - 34 - 12));
}
