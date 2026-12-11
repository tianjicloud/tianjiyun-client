import 'package:fl_clash/views/log_upload.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/test_app.dart';

void main() {
  testWidgets('the upload dialog shows the privacy note and actions', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        child: TestApp(
          locale: const Locale('zh', 'CN'),
          child: Consumer(
            builder: (context, ref, _) => GestureDetector(
              onTap: () => showLogUploadSheet(context: context, ref: ref),
              child: const Text('open'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    expect(find.text('上传日志给客服'), findsOneWidget);
    expect(find.text('上传前会去掉网址和 IP。'), findsOneWidget);
    expect(find.text('问题描述（可选，最多 500 字）'), findsOneWidget);
    expect(find.text('取消'), findsOneWidget);
    expect(find.text('上传'), findsOneWidget);

    await tester.tap(find.text('取消'));
    await tester.pumpAndSettle();
    expect(find.text('上传日志给客服'), findsNothing);
  });

  testWidgets('the done dialog shows the code and guidance', (tester) async {
    await tester.pumpWidget(
      TestApp(
        locale: const Locale('zh', 'CN'),
        child: Builder(
          builder: (context) => Center(
            child: LogUploadDoneDialog(
              code: 'TJ-7K3M-Q9',
              onCopy: () {},
              onContact: () {},
            ),
          ),
        ),
      ),
    );
    await tester.pump();

    expect(find.text('日志已上传'), findsOneWidget);
    expect(find.text('TJ-7K3M-Q9'), findsOneWidget);
    expect(find.text('把这串记录码发给客服即可。上传前已去掉网址和 IP。'), findsOneWidget);
    expect(find.text('复制'), findsOneWidget);
    expect(find.text('联系客服'), findsOneWidget);
    expect(
      tester.getSize(find.byKey(const ValueKey('log-upload-done-check'))),
      const Size(56, 56),
    );
  });
}
