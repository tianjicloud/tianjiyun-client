import 'package:fl_clash/widgets/vpn_authorization_sheet.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/test_app.dart';

void main() {
  test('a non-Android build never asks and starts right away', () async {
    var asked = false;
    var started = false;
    await runWithVpnAuthorization(
      isAndroid: false,
      permissionGranted: () async => false,
      requestAuthorization: () async {
        asked = true;
        return false;
      },
      start: () => started = true,
    );
    expect(asked, isFalse);
    expect(started, isTrue);
  });

  test('an unauthorized Android build asks before starting', () async {
    var asked = false;
    var started = false;
    await runWithVpnAuthorization(
      isAndroid: true,
      permissionGranted: () async => false,
      requestAuthorization: () async {
        asked = true;
        return true;
      },
      start: () => started = true,
    );
    expect(asked, isTrue);
    expect(started, isTrue);
  });

  test('declining the panel does not start', () async {
    var started = false;
    await runWithVpnAuthorization(
      isAndroid: true,
      permissionGranted: () async => false,
      requestAuthorization: () async => false,
      start: () => started = true,
    );
    expect(started, isFalse);
  });

  test('a permission check that fails does not block the connection', () async {
    var asked = false;
    var started = false;
    await runWithVpnAuthorization(
      isAndroid: true,
      permissionGranted: () async => throw Exception('channel'),
      requestAuthorization: () async {
        asked = true;
        return false;
      },
      start: () => started = true,
    );
    expect(asked, isFalse);
    expect(started, isTrue);
  });

  testWidgets('the sheet shows the permission copy and can be declined', (
    tester,
  ) async {
    bool? answer;
    await tester.pumpWidget(
      TestApp(
        locale: const Locale('zh', 'CN'),
        child: Builder(
          builder: (context) => GestureDetector(
            onTap: () async {
              answer = await showVpnAuthorizationSheet(context);
            },
            child: const Text('open'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    expect(find.text('需要一次系统授权'), findsOneWidget);
    final title = tester
        .renderObject<RenderParagraph>(find.text('需要一次系统授权'))
        .text
        .style!;
    expect(title.fontSize, 17, reason: 'a bottom sheet title is 17/600');
    expect(title.fontWeight, FontWeight.w600);
    expect(
      find.text('接下来系统会询问是否允许天机云建立 VPN 连接，点「确定」即可。只需授权一次，天机云不会读取你的浏览内容。'),
      findsOneWidget,
    );
    expect(find.text('继续'), findsOneWidget);
    expect(find.text('暂不连接'), findsOneWidget);

    await tester.tap(find.text('暂不连接'));
    await tester.pumpAndSettle();
    expect(answer, isFalse);
  });
}
