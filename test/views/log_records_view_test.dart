import 'package:fl_clash/core/health/log_records.dart';
import 'package:fl_clash/providers/providers.dart';
import 'package:fl_clash/ui/feedback/feedback.dart';
import 'package:fl_clash/views/log_records.dart';
import 'package:fl_clash/views/log_upload.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/test_app.dart';

void main() {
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
