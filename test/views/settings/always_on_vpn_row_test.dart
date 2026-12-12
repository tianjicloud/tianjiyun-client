import 'package:fl_clash/common/app_localizations.dart';
import 'package:fl_clash/providers/app.dart';
import 'package:fl_clash/widgets/always_on_vpn_row.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/test_app.dart';

typedef _VpnStatus = ({bool alwaysOn, bool lockdown});

Future<void> _pump(
  WidgetTester tester, {
  required _VpnStatus? status,
  Future<void> Function()? openSettings,
  void Function()? onRead,
}) async {
  const size = Size(390, 844);
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [viewSizeProvider.overrideWithBuild((_, _) => size)],
      child: TestApp(
        child: AlwaysOnVpnRow(
          readStatus: () async {
            onRead?.call();
            return status;
          },
          openSettings: openSettings,
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('unknown state keeps the system-settings hint', (tester) async {
    await _pump(tester, status: null);
    expect(
      find.text(currentAppLocalizations.alwaysOnVpnDescription),
      findsOneWidget,
    );
  });

  testWidgets('disabled state recommends turning it on', (tester) async {
    await _pump(tester, status: (alwaysOn: false, lockdown: false));
    expect(
      find.text(currentAppLocalizations.alwaysOnVpnRecommended),
      findsOneWidget,
    );
  });

  testWidgets('always-on without lockdown asks for lockdown', (tester) async {
    await _pump(tester, status: (alwaysOn: true, lockdown: false));
    expect(
      find.text(currentAppLocalizations.alwaysOnVpnAlwaysOnOnly),
      findsOneWidget,
    );
  });

  testWidgets('always-on with lockdown reports breakdown protection', (
    tester,
  ) async {
    await _pump(tester, status: (alwaysOn: true, lockdown: true));
    expect(
      find.text(currentAppLocalizations.alwaysOnVpnProtected),
      findsOneWidget,
    );
  });

  testWidgets('the explanation opens first and only confirms into settings', (
    tester,
  ) async {
    var opened = 0;
    await _pump(
      tester,
      status: (alwaysOn: false, lockdown: false),
      openSettings: () async => opened++,
    );
    final l = currentAppLocalizations;

    await tester.tap(find.text(l.alwaysOnVpn));
    await tester.pumpAndSettle();
    expect(find.text(l.alwaysOnVpnPointCutoffDesc), findsOneWidget);
    expect(find.text(l.alwaysOnVpnPointLocationDesc), findsOneWidget);
    final title = tester
        .renderObject<RenderParagraph>(find.text(l.alwaysOnVpn).last)
        .text
        .style!;
    expect(title.fontSize, 17, reason: 'a bottom sheet title is 17/600');
    expect(title.fontWeight, FontWeight.w600);
    expect(opened, 0);

    await tester.tap(find.text(l.alwaysOnVpnLater));
    await tester.pumpAndSettle();
    expect(opened, 0);

    await tester.tap(find.text(l.alwaysOnVpn));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l.alwaysOnVpnGoToSettings));
    await tester.pumpAndSettle();
    expect(opened, 1);
  });

  testWidgets('re-reads the status when the app returns to the foreground', (
    tester,
  ) async {
    var reads = 0;
    await _pump(
      tester,
      status: (alwaysOn: false, lockdown: false),
      onRead: () => reads++,
    );
    expect(reads, 1);

    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    await tester.pump();
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpAndSettle();

    expect(reads, 2);
  });
}
