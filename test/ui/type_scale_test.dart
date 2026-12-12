import 'package:fl_clash/providers/app.dart';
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

  testWidgets('an alert centres its title at 17/600', (tester) async {
    await _pump(
      tester,
      Center(
        child: AlertDialog(
          title: 'Title',
          actions: [TextButton(onPressed: () {}, child: const Text('OK'))],
          child: const Text('A message long enough to fill the alert width'),
        ),
      ),
    );

    final title = tester.renderObject<RenderParagraph>(find.text('Title'));
    expect(title.text.style!.fontSize, 17);
    expect(title.text.style!.fontWeight, FontWeight.w600);
    expect(title.textAlign, TextAlign.center);
    final surface = find.ancestor(
      of: find.text('Title'),
      matching: find.byType(Surface),
    );
    expect(
      tester.getCenter(find.text('Title')).dx,
      closeTo(tester.getCenter(surface.first).dx, 0.5),
    );
  });

  testWidgets('an input dialog titles 17/600 and sets its buttons 15/600', (
    tester,
  ) async {
    await _pump(
      tester,
      const Center(
        child: InputDialog(title: 'Subscription URL', value: ''),
      ),
    );

    final title = _styleOf(tester, 'Subscription URL');
    expect(title.fontSize, 17);
    expect(title.fontWeight, FontWeight.w600);
    expect(
      tester
          .renderObject<RenderParagraph>(find.text('Subscription URL'))
          .textAlign,
      TextAlign.center,
    );
    for (final label in ['Cancel', 'Submit']) {
      final style = _styleOf(tester, label);
      expect(style.fontSize, 15, reason: label);
      expect(style.fontWeight, FontWeight.w600, reason: label);
    }
  });

  testWidgets('a customer dialog sets its body 15/22', (tester) async {
    await _pump(
      tester,
      const BusinessDialogCard(child: BusinessDialogBody('Body')),
    );

    final body = _styleOf(tester, 'Body');
    expect(body.fontSize, 15);
    expect(body.height, closeTo(22 / 15, 1e-9));
  });

  testWidgets('a banner sets its message 13/18, as a TjNotice', (tester) async {
    await _pump(tester, const SizedBox.shrink());
    tester
        .state<BannerHostState>(find.byType(BannerHost))
        .show('Saved', level: BannerLevel.error);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    final style = _styleOf(tester, 'Saved');
    expect(style.fontSize, 13);
    expect(style.height, closeTo(18 / 13, 1e-9));
    await tester.pump(const Duration(seconds: 7));
  });

  testWidgets('a search with no results is a TjEmpty at 16/600', (
    tester,
  ) async {
    late String label;
    await _pump(
      tester,
      Builder(
        builder: (context) {
          label = UiLocalizations.of(context).noSearchResults;
          return const NullStatusSwitcher(
            isEmpty: true,
            isSearching: true,
            holdsArrival: false,
            nullStatus: NullStatus(
              label: 'Nothing here',
              illustration: NullStatusIllustration.data,
            ),
            child: SizedBox.shrink(),
          );
        },
      ),
    );
    await tester.pumpAndSettle();

    final style = _styleOf(tester, label);
    expect(style.fontSize, 16);
    expect(style.fontWeight, FontWeight.w600);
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
