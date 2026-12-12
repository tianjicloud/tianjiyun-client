import 'package:fl_clash/features/form/form_row.dart';
import 'package:fl_clash/providers/app.dart';
import 'package:fl_clash/ui/tj/tokens.dart';
import 'package:fl_clash/ui/ui.dart';
import 'package:fl_clash/widgets/business_dialog.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/host_scaffold.dart';
import '../helpers/test_app.dart';

final _viewSizeOverride = viewSizeProvider.overrideWithBuild(
  (_, _) => const Size(400, 800),
);

TextStyle _styleOf(WidgetTester tester, String text) =>
    tester.renderObject<RenderParagraph>(find.text(text)).text.style!;

Future<void> _pump(WidgetTester tester, Widget child) async {
  tester.view
    ..physicalSize = const Size(400, 800)
    ..devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await tester.pumpWidget(
    TestApp(
      overrides: [_viewSizeOverride],
      child: HostScaffold(body: child),
    ),
  );
}

Rect _buttonRect(WidgetTester tester, String label) => tester.getRect(
  find.ancestor(of: find.text(label), matching: find.byType(TextButton)).first,
);

/// Checks the one dialog geometry of design/dialogs/README.md: 22/20/18
/// inset, 14 between blocks, two 44 buttons 10 apart.
void _expectDialogGeometry(
  WidgetTester tester, {
  required Rect card,
  required Rect title,
  required Rect body,
  required Rect cancel,
  required Rect ok,
}) {
  expect(card.width, 330);
  expect(title.top - card.top, closeTo(22, 0.5), reason: 'top inset');
  expect(body.top - title.bottom, closeTo(14, 0.5), reason: 'title → body');
  expect(cancel.top - body.bottom, closeTo(14, 0.5), reason: 'body → buttons');
  expect(cancel.left - card.left, closeTo(20, 0.5), reason: 'side inset');
  expect(card.right - ok.right, closeTo(20, 0.5), reason: 'side inset');
  expect(card.bottom - ok.bottom, closeTo(18, 0.5), reason: 'bottom inset');
  for (final button in [cancel, ok]) {
    expect(button.height, 44);
  }
  expect(cancel.width, ok.width);
  expect(ok.left - cancel.right, closeTo(10, 0.5), reason: 'button gap');
}

void main() {
  testWidgets('a banner sets its message 13/18 at 400, as a TjNotice', (
    tester,
  ) async {
    await _pump(tester, const SizedBox.shrink());
    tester
        .state<BannerHostState>(find.byType(BannerHost))
        .show('Saved', level: BannerLevel.error);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    final style = _styleOf(tester, 'Saved');
    expect(style.fontSize, 13);
    expect(style.height, closeTo(18 / 13, 1e-9));
    expect(style.fontWeight, FontWeight.w400);
    await tester.pump(const Duration(seconds: 7));
  });

  testWidgets('an alert lays out as the dialog card does', (tester) async {
    await _pump(
      tester,
      Center(
        child: AlertDialog(
          title: 'Title',
          actions: [
            TextButton(onPressed: () {}, child: const Text('Cancel')),
            TextButton(onPressed: () {}, child: const Text('OK')),
          ],
          child: const Text('Body'),
        ),
      ),
    );

    final surface = find.ancestor(
      of: find.text('Title'),
      matching: find.byType(Surface),
    );
    _expectDialogGeometry(
      tester,
      card: tester.getRect(surface.first),
      title: tester.getRect(find.text('Title')),
      body: tester.getRect(find.text('Body')),
      cancel: _buttonRect(tester, 'Cancel'),
      ok: _buttonRect(tester, 'OK'),
    );
  });

  testWidgets('a customer dialog lays out as an alert does', (tester) async {
    await _pump(
      tester,
      BusinessDialogCard(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: TjDialog.gap,
          children: [
            const BusinessDialogTitle('Title'),
            const BusinessDialogBody('Body'),
            BusinessDialogActions(
              secondary: BusinessDialogButton.secondary(
                label: 'Cancel',
                onPressed: () {},
              ),
              primary: BusinessDialogButton.primary(
                label: 'OK',
                onPressed: () {},
              ),
            ),
          ],
        ),
      ),
    );

    final card = find.ancestor(
      of: find.text('Title'),
      matching: find.byType(DecoratedBox),
    );
    Rect buttonOf(String label) => tester.getRect(
      find
          .ancestor(
            of: find.text(label),
            matching: find.byType(BusinessDialogButton),
          )
          .first,
    );
    _expectDialogGeometry(
      tester,
      card: tester.getRect(card.last),
      title: tester.getRect(find.text('Title')),
      body: tester.getRect(find.text('Body')),
      cancel: buttonOf('Cancel'),
      ok: buttonOf('OK'),
    );
  });

  testWidgets('an input dialog sets its placeholder and its text 15/22', (
    tester,
  ) async {
    late ColorScheme colorScheme;
    await _pump(
      tester,
      Builder(
        builder: (context) {
          colorScheme = context.colorScheme;
          return const Center(
            child: InputDialog(title: 'URL', value: '', hintText: 'Hint'),
          );
        },
      ),
    );

    final hint = _styleOf(tester, 'Hint');
    expect(hint.fontSize, 15);
    expect(hint.height, closeTo(22 / 15, 1e-9));
    expect(hint.color, colorScheme.onSurfaceVariant);
    final input = tester.widget<EditableText>(find.byType(EditableText)).style;
    expect(input.fontSize, 15);
    expect(input.height, closeTo(22 / 15, 1e-9));
    expect(input.color, colorScheme.onSurface);
  });

  test('a short message centres; a long or multi-part one reads from the '
      'start', () {
    expect(
      alertMessageAlignOf('删除后，这套主题的颜色与背景会一并移除，此操作无法撤销。'),
      TextAlign.center,
    );
    expect(alertMessageAlignOf('第一段。\n第二段。'), TextAlign.start);
    expect(alertMessageAlignOf('长' * 61), TextAlign.start);
  });

  testWidgets('an alert sets its message in the alignment it is given', (
    tester,
  ) async {
    Future<TextAlign> alignOf(TextAlign? align) async {
      await _pump(
        tester,
        Center(
          child: AlertDialog(
            title: 'Title',
            messageAlign: align ?? TextAlign.start,
            actions: [TextButton(onPressed: () {}, child: const Text('OK'))],
            child: const Text('Body'),
          ),
        ),
      );
      return tester.renderObject<RenderParagraph>(find.text('Body')).textAlign;
    }

    expect(await alignOf(TextAlign.center), TextAlign.center);
    expect(await alignOf(null), TextAlign.start);
  });

  testWidgets('a form row field sets its text 15 and its hint 13', (
    tester,
  ) async {
    final controller = TextEditingController(text: 'Value');
    addTearDown(controller.dispose);
    await _pump(
      tester,
      SizedBox(
        width: 300,
        child: Column(
          children: [
            FormRowTextField(controller: controller),
            const FormRowTextField(hintText: 'Hint'),
          ],
        ),
      ),
    );

    final hint = _styleOf(tester, 'Hint');
    expect(hint.fontSize, 13);
    expect(hint.height, closeTo(18 / 13, 1e-9));
    final input = tester
        .widgetList<EditableText>(find.byType(EditableText))
        .first
        .style;
    expect(input.fontSize, 15);
  });
}
