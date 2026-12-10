import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/ui/tj/tj.dart';
import 'package:fl_clash/views/dashboard/business.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/preferences.dart' as preferences;
import '../../helpers/test_app.dart';

void main() {
  testWidgets('the Android home carries the beta badge without overflowing', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await preferences.mockPreferences();

    await tester.pumpWidget(
      const TestApp(
        locale: Locale('zh', 'CN'),
        wrapInProviderScope: true,
        child: BusinessDashboardView(platform: SupportPlatform.Android),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(TjBetaBadge), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(milliseconds: 1));
  });
}
