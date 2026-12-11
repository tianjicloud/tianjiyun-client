import 'package:fl_clash/core/health/feedback.dart';
import 'package:fl_clash/core/health/log_uploader.dart';
import 'package:fl_clash/ui/feedback/feedback.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:prism_ui/prism_ui.dart';

import '../helpers/test_app.dart';
import 'package:fl_clash/views/feedback.dart';

const _success = FeedbackResult.success(
  ticketId: 42,
  ticketUrl: 'https://support.example/42',
);

Future<void> _pump(
  WidgetTester tester, {
  FeedbackSubmitter? submit,
  FeedbackLogUploader? upload,
  FeedbackIssueFallback? fallback,
}) async {
  tester.view.physicalSize = const Size(800, 1000);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      child: TestApp(
        locale: const Locale('zh', 'CN'),
        child: FeedbackForm(
          submit: submit,
          uploadLogs: upload,
          onIssueFallback: fallback,
        ),
      ),
    ),
  );
  await tester.pump();
}

Future<void> _submit(WidgetTester tester) async {
  await tester.tap(find.text('提交'));
  await tester.pump(const Duration(milliseconds: 600));
  await tester.pump();
}

void main() {
  testWidgets('switching to an idea hides the log toggle', (tester) async {
    await _pump(tester);
    expect(find.text('同时上传日志'), findsOneWidget);

    await tester.tap(find.text('功能建议'));
    await tester.pump();

    expect(find.text('同时上传日志'), findsNothing);
  });

  testWidgets('the type rows use the shared selection badge', (tester) async {
    await _pump(tester);
    expect(find.byType(BusinessSelectionBadge), findsOneWidget);

    await tester.tap(find.text('功能建议'));
    await tester.pump();

    expect(find.byType(BusinessSelectionBadge), findsOneWidget);
  });

  testWidgets('the text box shows its character count', (tester) async {
    await _pump(tester);
    expect(find.text('0/1000'), findsOneWidget);

    await tester.enterText(find.byType(TextField), '你好');
    await tester.pump();

    expect(find.text('2/1000'), findsOneWidget);
  });

  testWidgets('an empty submission is refused before any request', (
    tester,
  ) async {
    var submitted = false;
    await _pump(
      tester,
      submit: (_, _, _) async {
        submitted = true;
        return _success;
      },
    );

    await _submit(tester);

    expect(find.text('请填写反馈内容'), findsOneWidget);
    expect(submitted, isFalse);
  });

  testWidgets('success shows the reply button', (tester) async {
    await _pump(
      tester,
      submit: (_, _, _) async => _success,
      upload: (_) async => const LogUploadResult.success('TJ-CODE'),
    );
    await tester.enterText(find.byType(TextField), '线路一直断');
    await _submit(tester);
    await tester.pump(const Duration(milliseconds: 1200));

    expect(find.text('已收到，我们会尽快回复'), findsOneWidget);
    expect(find.text('客服回复后，可在「查看回复」里看到。日志已一起上传。'), findsOneWidget);
    expect(find.text('查看回复'), findsOneWidget);
    expect(find.text('关闭'), findsOneWidget);
  });

  testWidgets('404 sends an issue into the old log upload flow', (
    tester,
  ) async {
    await _pump(
      tester,
      submit: (_, _, _) async =>
          const FeedbackResult.failure(FeedbackFailureKind.unavailable),
    );
    await tester.enterText(find.byType(TextField), '线路一直断');
    await tester.tap(find.text('同时上传日志'));
    await tester.pump();

    await _submit(tester);
    await tester.pumpAndSettle();

    expect(find.text('上传日志给客服'), findsOneWidget);
  });

  testWidgets('404 keeps an idea and its text on the form', (tester) async {
    await _pump(
      tester,
      submit: (_, _, _) async =>
          const FeedbackResult.failure(FeedbackFailureKind.unavailable),
    );
    await tester.tap(find.text('功能建议'));
    await tester.pump();
    await tester.enterText(find.byType(TextField), '希望增加深色模式');

    await _submit(tester);

    expect(find.text('暂时无法提交，请稍后再试'), findsOneWidget);
    final field = tester.widget<TextField>(find.byType(TextField));
    expect(field.controller?.text, '希望增加深色模式');
  });

  testWidgets('403 shows the server message and a fallback button', (
    tester,
  ) async {
    await _pump(
      tester,
      submit: (_, _, _) async => const FeedbackResult.failure(
        FeedbackFailureKind.forbidden,
        message: '仅有效实付或充值客户可提交工单',
      ),
      upload: (_) async => const LogUploadResult.success('TJ-CODE'),
    );
    await tester.enterText(find.byType(TextField), '线路一直断');

    await _submit(tester);

    expect(find.text('仅有效实付或充值客户可提交工单'), findsOneWidget);
    expect(find.text('上传日志并联系客服'), findsOneWidget);
  });

  testWidgets('503 keeps the message, the text and the submit action', (
    tester,
  ) async {
    await _pump(
      tester,
      submit: (_, _, _) async => const FeedbackResult.failure(
        FeedbackFailureKind.serverError,
        message: '服务维护中',
      ),
      upload: (_) async => const LogUploadResult.success('TJ-CODE'),
    );
    await tester.enterText(find.byType(TextField), '线路一直断');

    await _submit(tester);

    expect(find.text('服务维护中'), findsOneWidget);
    final field = tester.widget<TextField>(find.byType(TextField));
    expect(field.controller?.text, '线路一直断');
    expect(find.text('提交'), findsOneWidget);
  });

  testWidgets('429 asks the user to wait', (tester) async {
    await _pump(
      tester,
      submit: (_, _, _) async => const FeedbackResult.failure(
        FeedbackFailureKind.tooManyRequests,
        retryAfter: Duration(minutes: 2),
      ),
      upload: (_) async => const LogUploadResult.success('TJ-CODE'),
    );
    await tester.enterText(find.byType(TextField), '线路一直断');

    await _submit(tester);

    expect(find.text('提交太频繁，请约 2 分钟后再试'), findsOneWidget);
  });

  testWidgets('401 asks for a rebind and keeps the text', (tester) async {
    await _pump(
      tester,
      submit: (_, _, _) async =>
          const FeedbackResult.failure(FeedbackFailureKind.unauthorized),
      upload: (_) async => const LogUploadResult.success('TJ-CODE'),
    );
    await tester.enterText(find.byType(TextField), '线路一直断');

    await _submit(tester);

    expect(find.text('请先绑定设备。'), findsOneWidget);
    final field = tester.widget<TextField>(find.byType(TextField));
    expect(field.controller?.text, '线路一直断');
  });
}
