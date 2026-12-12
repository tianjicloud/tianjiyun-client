import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/features/form/form.dart';
import 'package:fl_clash/models/models.dart';
import 'package:fl_clash/state.dart';
import 'package:fl_clash/ui/tj/tj.dart';
import 'package:fl_clash/widgets/widgets.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/test_app.dart';

void _expectUnclipped(WidgetTester tester, Finder finder, String reason) {
  final paragraph = tester.renderObject<RenderParagraph>(finder);
  final needed = paragraph.getMinIntrinsicHeight(paragraph.size.width);
  expect(
    paragraph.size.height,
    greaterThanOrEqualTo(needed - 0.05),
    reason: '$reason: ${paragraph.size.height} < $needed',
  );
}

void main() {
  for (final scale in [1.0, 1.4]) {
    testWidgets('a rule row is measured from its TjText lines at $scale', (
      tester,
    ) async {
      tester.view
        ..physicalSize = const Size(900, 600)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      const rule = Rule(
        ruleAction: RuleAction.DOMAIN,
        content: 'long-content-name.example.com',
        ruleTarget: 'PROXY-TARGET',
      );
      await tester.pumpWidget(
        TestApp(
          wrapInProviderScope: true,
          textScale: scale,
          child: Builder(
            builder: (context) {
              final measure = globalState.measure;
              final expected =
                  measure.lineHeight(TjText.rowTitle) +
                  measure.lineHeight(TjText.rowSubtitle) +
                  14;
              expect(ruleItemHeight, moreOrLessEquals(expected, epsilon: 0.01));
              return Align(
                alignment: Alignment.topLeft,
                child: SizedBox(
                  width: 900,
                  height: ruleItemHeight,
                  child: RuleItem(
                    isSelected: false,
                    rule: rule,
                    onSelected: () {},
                    onEdit: (_) {},
                  ),
                ),
              );
            },
          ),
        ),
      );
      await tester.pump();
      expect(tester.takeException(), isNull);
      _expectUnclipped(tester, find.text('DOMAIN'), 'rule action');
      _expectUnclipped(
        tester,
        find.text('long-content-name.example.com'),
        'rule content',
      );
      _expectUnclipped(tester, find.text('PROXY-TARGET'), 'rule target');
    });

    testWidgets('a form row hint sits on the footnote step at $scale', (
      tester,
    ) async {
      tester.view
        ..physicalSize = const Size(800, 600)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      const hint = '例如 example.com';
      await tester.pumpWidget(
        TestApp(
          wrapInProviderScope: true,
          textScale: scale,
          child: const Align(
            alignment: Alignment.topLeft,
            child: SizedBox(
              width: 600,
              child: FormRow(
                title: '规则内容',
                trailing: FormRowTextField(hintText: hint),
              ),
            ),
          ),
        ),
      );
      await tester.pump();
      expect(tester.takeException(), isNull);
      final context = tester.element(find.byType(FormRow));
      final style = tester
          .renderObject<RenderParagraph>(find.text(hint))
          .text
          .style;
      expect(style?.fontSize, TjText.footnote(context).fontSize);
      expect(style?.height, TjText.footnote(context).height);
      _expectUnclipped(tester, find.text(hint), 'form row hint');
      _expectUnclipped(tester, find.text('规则内容'), 'form row title');
    });

    testWidgets('a custom issue banner reads on the subheadline at $scale', (
      tester,
    ) async {
      const message = '该规则的目标指向一个不存在的策略组，请检查后重新保存这条规则。';
      await tester.pumpWidget(
        TestApp(
          wrapInProviderScope: true,
          textScale: scale,
          child: const Align(
            alignment: Alignment.topLeft,
            child: SizedBox(width: 600, child: ErrorBanner(message: message)),
          ),
        ),
      );
      await tester.pump();
      expect(tester.takeException(), isNull);
      final context = tester.element(find.byType(ErrorBanner));
      final style = tester
          .renderObject<RenderParagraph>(find.text(message))
          .text
          .style;
      expect(style?.fontSize, TjText.subheadline(context).fontSize);
      expect(style?.height, TjText.subheadline(context).height);
      _expectUnclipped(tester, find.text(message), 'issue banner');
    });

    testWidgets('a filter regex reads on the mono footnote at $scale', (
      tester,
    ) async {
      const regex = r'PROCESS-NAME-REGEX,(?i)^(qbittorrent|transmission.*)$';
      await tester.pumpWidget(
        TestApp(
          wrapInProviderScope: true,
          textScale: scale,
          child: const Align(
            alignment: Alignment.topLeft,
            child: SizedBox(width: 600, child: FilterRegexText(regex)),
          ),
        ),
      );
      await tester.pump();
      expect(tester.takeException(), isNull);
      final context = tester.element(find.byType(FilterRegexText));
      final mono = TjText.footnote(context).toJetBrainsMono;
      final style = tester
          .renderObject<RenderParagraph>(find.text(regex))
          .text
          .style;
      expect(style?.fontSize, mono.fontSize);
      expect(style?.fontFamily, mono.fontFamily);
      _expectUnclipped(tester, find.text(regex), 'filter regex');
    });
  }
}
