import 'package:fl_clash/ui/tj/tj.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:prism_ui/prism_ui.dart';

import 'harness.dart';

Widget _secondary({SurfaceLevel? level}) {
  final button = Center(
    child: TjButton.secondary(label: 'Secondary', onPressed: () {}),
  );
  return tjHarness(
    level == null ? button : SurfaceScope(level: level, child: button),
  );
}

void main() {
  testWidgets('a busy button keeps the width it had', (tester) async {
    await tester.pumpWidget(
      tjHarness(
        Center(
          child: TjButton.primary(label: 'Save changes', onPressed: () {}),
        ),
      ),
    );
    final idle = tester.getSize(find.byType(TjButton)).width;

    await tester.pumpWidget(
      tjHarness(
        Center(
          child: TjButton.primary(
            label: 'Save changes',
            onPressed: () {},
            busy: true,
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 16));
    expect(tester.getSize(find.byType(TjButton)).width, idle);
  });

  testWidgets('a disabled button never calls back', (tester) async {
    const taps = 0;
    await tester.pumpWidget(
      tjHarness(const Center(child: TjButton.primary(label: 'Disabled'))),
    );
    await tester.tap(find.text('Disabled'));
    await tester.pumpAndSettle();
    expect(taps, 0);
  });

  testWidgets('a secondary button steps one level above the surface it is on', (
    tester,
  ) async {
    await tester.pumpWidget(_secondary());
    final scheme = Theme.of(tester.element(find.byType(TjButton))).colorScheme;
    final onPage = tester.widget<PressSurface>(find.byType(PressSurface)).fill;
    expect(onPage, SurfaceLevel.card.colorOf(scheme));
    expect(onPage, isNot(SurfaceLevel.page.colorOf(scheme)));

    await tester.pumpWidget(_secondary(level: SurfaceLevel.card));
    final onCard = tester.widget<PressSurface>(find.byType(PressSurface)).fill;
    expect(onCard, SurfaceLevel.block.colorOf(scheme));
    expect(onCard, isNot(SurfaceLevel.card.colorOf(scheme)));
    expect(onCard, isNot(onPage));
  });
}
