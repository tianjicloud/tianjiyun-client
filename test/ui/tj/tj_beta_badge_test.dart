import 'package:fl_clash/common/constant.dart';
import 'package:fl_clash/ui/tj/tj.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/test_app.dart';

void main() {
  test('the version label follows the release stage', () {
    expect(appVersionLabel('0.9.102'), '0.9.102 Beta');
    expect(appVersionLabel('0.9.102', stage: ''), '0.9.102');
    expect(appVersionLabel(''), '');
  });

  testWidgets('the badge sits on the logo and clears with the stage', (
    tester,
  ) async {
    await tester.pumpWidget(
      const TestApp(
        child: TjBetaLogo(
          stage: appReleaseStage,
          logo: SizedBox.square(dimension: 34),
        ),
      ),
    );
    expect(find.byType(TjBetaBadge), findsOneWidget);
    expect(find.text('Beta'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.pumpWidget(
      const TestApp(
        child: TjBetaLogo(stage: '', logo: SizedBox.square(dimension: 34)),
      ),
    );
    expect(find.byType(TjBetaBadge), findsNothing);
    expect(find.text('Beta'), findsNothing);
  });

  testWidgets('the badge fits the 56 wide collapsed sidebar', (tester) async {
    await tester.pumpWidget(
      const TestApp(
        child: Center(
          child: SizedBox(
            width: 56,
            child: TjBetaLogo(
              stage: appReleaseStage,
              logo: SizedBox.square(dimension: 30),
            ),
          ),
        ),
      ),
    );
    expect(tester.takeException(), isNull);
  });
}
