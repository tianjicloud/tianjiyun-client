import 'package:fl_clash/core/health/log_records.dart';
import 'package:fl_clash/providers/providers.dart';
import 'package:fl_clash/ui/tj/tj.dart';
import 'package:fl_clash/views/log_records.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/test_app.dart';

void main() {
  testWidgets('the records start below the page title', (tester) async {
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

    final title = tester.getRect(find.text('日志上传记录').first);
    final row = tester.getRect(find.byType(TjRow).first);
    expect(row.top, greaterThanOrEqualTo(title.bottom));
  });
}
