import 'package:fl_clash/providers/app.dart';
import 'package:fl_clash/ui/ui.dart';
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

Future<void> _pump(WidgetTester tester, Widget child) => tester.pumpWidget(
  TestApp(
    overrides: [_viewSizeOverride],
    child: HostScaffold(body: child),
  ),
);

void main() {
  testWidgets('an alert sets its message 15/22 and every action 15/600', (
    tester,
  ) async {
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

    final body = _styleOf(tester, 'Body');
    expect(body.fontSize, 15);
    expect(body.height, closeTo(22 / 15, 1e-9));
    for (final label in ['Cancel', 'OK']) {
      final style = _styleOf(tester, label);
      expect(style.fontSize, 15, reason: label);
      expect(style.fontWeight, FontWeight.w600, reason: label);
    }
  });

  testWidgets('a section footer is 12 in the secondary colour', (tester) async {
    late ColorScheme colorScheme;
    await _pump(
      tester,
      Builder(
        builder: (context) {
          colorScheme = context.colorScheme;
          return generateSection(
            items: const [ListItem(title: Text('Row'))],
            footer: 'Footer',
          );
        },
      ),
    );

    final footer = _styleOf(tester, 'Footer');
    expect(footer.fontSize, 12);
    expect(footer.color, colorScheme.onSurfaceVariant);
  });

  testWidgets('a grouped row sets its title 15 and its subtitle 12', (
    tester,
  ) async {
    await _pump(
      tester,
      generateSection(
        items: [
          const ListItem(title: Text('Title'), subtitle: Text('Sub')),
          const DecorationListItem(
            title: Text('Plain title'),
            subtitle: Text('Plain sub'),
          ),
        ],
      ),
    );

    expect(_styleOf(tester, 'Title').fontSize, 15);
    expect(_styleOf(tester, 'Sub').fontSize, 12);
    expect(_styleOf(tester, 'Plain title').fontSize, 15);
    expect(_styleOf(tester, 'Plain sub').fontSize, 12);
  });

  testWidgets('an options row shows its value at 14', (tester) async {
    await _pump(
      tester,
      generateSection(
        items: [
          ListItem<String>.options(
            title: const Text('Mode'),
            options: const ['rule', 'global'],
            value: 'rule',
            textBuilder: (value) => value,
            onChanged: (_) {},
          ),
        ],
      ),
    );

    expect(_styleOf(tester, 'rule').fontSize, 14);
  });
}
