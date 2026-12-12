import 'package:fl_clash/core/health/log_records.dart';
import 'package:fl_clash/common/system.dart';
import 'package:fl_clash/common/app_localizations.dart';
import 'package:fl_clash/providers/providers.dart';
import 'package:fl_clash/state.dart';
import 'package:fl_clash/ui/feedback/feedback.dart';
import 'package:fl_clash/ui/tj/tj.dart';
import 'package:fl_clash/views/log_records.dart';
import 'package:fl_clash/views/log_upload.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:prism_ui/prism_ui.dart' show ViewScope;

import '../helpers/test_app.dart';

void main() {
  for (final size in [const Size(1280, 800), const Size(1600, 1000)]) {
    testWidgets('desktop log records align at $size', (tester) async {
      tester.view
        ..physicalSize = size
        ..devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final container = ProviderContainer(
        overrides: [
          logRecordsProvider.overrideWith(
            (ref) async => const LogRecordsData(
              items: [LogRecord(code: 'TJ-ALIGN')],
              remoteFailed: false,
            ),
          ),
        ],
      );
      addTearDown(container.dispose);
      final oldDesktop = system.isDesktopOverride;
      final oldAndroid = system.isAndroidOverride;
      system.isDesktopOverride = true;
      system.isAndroidOverride = false;
      addTearDown(() {
        system.isDesktopOverride = oldDesktop;
        system.isAndroidOverride = oldAndroid;
      });
      container.read(viewSizeProvider.notifier).value = size;
      globalState.container = container;
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: TestApp(
            homeBuilder: (child) =>
                ViewScope(size: size, isMobile: false, child: child),
            child: const LogRecordsView(desktopCrumb: '设置'),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final description = tester.getRect(
        find.text(currentAppLocalizations.logRecordsDescription),
      );
      final record = tester.getRect(
        find.byKey(const ValueKey('log-record:TJ-ALIGN')),
      );
      final back = tester.getRect(find.byType(TjDesktopBackChevron));
      final upload = tester.getRect(find.byType(TjHeaderAction));
      expect(
        description.left,
        TjSpace.pageGutter(tester.element(find.byType(LogRecordsView))),
      );
      expect(record.left, description.left);
      expect(back.left, record.left);
      expect(upload.right, record.right);
      expect(record.width, TjSpace.contentMaxWidth);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('records follow the description and copying marks the row', (
    tester,
  ) async {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform, (call) async {
          return null;
        });
    addTearDown(
      () => TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(SystemChannels.platform, null),
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          logRecordsProvider.overrideWith(
            (ref) async => const LogRecordsData(
              items: [LogRecord(code: 'TJ-ABC123')],
              remoteFailed: false,
            ),
          ),
        ],
        child: const TestApp(
          locale: Locale('zh', 'CN'),
          child: LogRecordsView(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('把记录码发给客服，客服就能找到对应的日志。点一行即可复制。'), findsOneWidget);
    final description = tester.getRect(
      find.text('把记录码发给客服，客服就能找到对应的日志。点一行即可复制。'),
    );
    final code = tester.getRect(find.text('TJ-ABC123'));
    expect(code.top, greaterThanOrEqualTo(description.bottom));

    expect(find.text('复制'), findsOneWidget);
    expect(find.byTooltip('上传日志给客服'), findsOneWidget);
    await tester.tap(find.text('TJ-ABC123'));
    await tester.pump();
    expect(find.byType(DrawnCheck), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 1200));
    expect(find.text('复制'), findsOneWidget);
    await tester.tap(find.byTooltip('上传日志给客服'));
    await tester.pumpAndSettle();
    expect(find.byType(LogUploadDialog), findsOneWidget);
  });
}
