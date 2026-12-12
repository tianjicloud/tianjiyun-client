import 'package:fl_clash/ui/tj/tj.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:prism_ui/prism_ui.dart';

import '../helpers/scrollbar.dart';
import '../helpers/test_app.dart';

Offset _thumbCenter(WidgetTester tester) {
  final painter = scrollbarPainter(tester);
  final box = tester.renderObject<RenderBox>(
    find
        .byWidgetPredicate(
          (widget) =>
              widget is CustomPaint &&
              widget.foregroundPainter is ScrollbarPainter,
        )
        .first,
  );
  double? left;
  double? right;
  double? top;
  double? bottom;
  for (var x = 0.0; x < box.size.width; x++) {
    for (var y = 0.0; y < box.size.height; y++) {
      if (!painter.hitTestOnlyThumbInteractive(
        Offset(x, y),
        PointerDeviceKind.mouse,
      )) {
        continue;
      }
      left ??= x;
      right = x;
      top = top == null
          ? y
          : top < y
          ? top
          : y;
      bottom = bottom == null
          ? y
          : bottom > y
          ? bottom
          : y;
    }
  }
  expect(left, isNotNull);
  return box.localToGlobal(Offset((left! + right!) / 2, (top! + bottom!) / 2));
}

void main() {
  testWidgets('desktop scrollbar reveals, emphasizes and fades', (
    tester,
  ) async {
    const size = Size(1280, 800);
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final controller = ScrollController();
    addTearDown(controller.dispose);

    await tester.pumpWidget(
      TestApp(
        theme: ThemeData(platform: TargetPlatform.windows),
        homeBuilder: (child) => ScrollConfiguration(
          behavior: const TjScrollBehavior(),
          child: child,
        ),
        child: ListView.builder(
          controller: controller,
          itemCount: 100,
          itemBuilder: (_, index) => SizedBox(
            height: 56,
            child: ColoredBox(
              key: ValueKey('card-$index'),
              color: const Color(0xffeeeeee),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    controller.jumpTo(56);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 250));
    final painter = scrollbarPainter(tester);
    expect(painter.thickness, 6);
    expect(painter.color.a, 0.2);
    expect(painter.fadeoutOpacityAnimation.value, 1);

    final thumb = _thumbCenter(tester);
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: thumb);
    await mouse.moveTo(thumb);
    await tester.pump();
    expect(scrollbarPainter(tester).thickness, 10);
    expect(scrollbarPainter(tester).color.a, 0.35);
    await mouse.down(thumb);
    await mouse.moveBy(const Offset(0, 12));
    await tester.pump();
    expect(scrollbarPainter(tester).thickness, 10);
    expect(scrollbarPainter(tester).color.a, 0.45);
    await mouse.up();
    await tester.pump();

    await mouse.removePointer();
    expect(tester.takeException(), isNull);
  });

  testWidgets('desktop scrollbar fades one second after scrolling stops', (
    tester,
  ) async {
    final controller = ScrollController();
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      TestApp(
        theme: ThemeData(platform: TargetPlatform.windows),
        homeBuilder: (child) => ScrollConfiguration(
          behavior: const TjScrollBehavior(),
          child: child,
        ),
        child: ListView.builder(
          controller: controller,
          itemCount: 100,
          itemBuilder: (_, index) =>
              SizedBox(height: 56, child: Text('$index')),
        ),
      ),
    );
    await tester.pumpAndSettle();
    controller.jumpTo(240);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 250));
    expect(scrollbarPainter(tester).fadeoutOpacityAnimation.value, 1);
    await tester.pump(const Duration(milliseconds: 1000));
    expect(scrollbarPainter(tester).fadeoutOpacityAnimation.value, 1);
    await tester.pump(const Duration(milliseconds: 250));
    expect(scrollbarPainter(tester).fadeoutOpacityAnimation.value, 0);
  });

  testWidgets('desktop thumb stays outside a left aligned max-width card', (
    tester,
  ) async {
    const size = Size(1280, 800);
    tester.view
      ..physicalSize = size
      ..devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final controller = ScrollController();
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      TestApp(
        theme: ThemeData(platform: TargetPlatform.windows),
        homeBuilder: (child) => ScrollConfiguration(
          behavior: const TjScrollBehavior(),
          child: child,
        ),
        child: ListView.builder(
          controller: controller,
          itemCount: 100,
          itemBuilder: (_, index) => Align(
            alignment: AlignmentDirectional.centerStart,
            child: SizedBox(
              key: index == 0 ? const ValueKey('card') : null,
              width: 680,
              height: 56,
              child: const ColoredBox(color: Color(0xffeeeeee)),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    controller.jumpTo(1);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 250));

    final card = tester.getRect(find.byKey(const ValueKey('card')));
    final thumb = _thumbCenter(tester);
    expect(
      thumb.dx - scrollbarPainter(tester).thickness / 2,
      greaterThan(card.right),
      reason: 'the thumb should remain beyond the card edge',
    );
  });

  testWidgets('a short desktop list has no visible scrollbar', (tester) async {
    await tester.pumpWidget(
      TestApp(
        theme: ThemeData(platform: TargetPlatform.windows),
        homeBuilder: (child) => ScrollConfiguration(
          behavior: const TjScrollBehavior(),
          child: child,
        ),
        child: ListView(children: [const SizedBox(height: 24)]),
      ),
    );
    await tester.pumpAndSettle();
    expect(scrollbarPainter(tester).fadeoutOpacityAnimation.value, 0);
  });
}
