import 'package:fl_clash/ui/tj/tj.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'harness.dart';

const _below = Key('below');

Widget _stack(ValueNotifier<bool> visible) => tjHarness(
  Column(
    mainAxisAlignment: MainAxisAlignment.start,
    children: [
      TjNoticeSlot(
        height: 96,
        child: ValueListenableBuilder<bool>(
          valueListenable: visible,
          builder: (context, shown, child) => shown
              ? const TjNotice(
                  level: TjNoticeLevel.warn,
                  title: 'Warning',
                  message: 'Something happened',
                )
              : const SizedBox.shrink(),
        ),
      ),
      const SizedBox(height: 40, key: _below),
    ],
  ),
);

void main() {
  testWidgets('the content fades without moving what sits below it', (
    tester,
  ) async {
    final visible = ValueNotifier(false);
    addTearDown(visible.dispose);
    await tester.pumpWidget(_stack(visible));
    final before = tester.getTopLeft(find.byKey(_below));

    visible.value = true;
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 250));
    expect(tester.getTopLeft(find.byKey(_below)), before);

    visible.value = false;
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 250));
    expect(tester.getTopLeft(find.byKey(_below)), before);
  });
}
