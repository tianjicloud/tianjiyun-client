import 'package:fl_clash/l10n/l10n.dart';
import 'package:fl_clash/ui/business_style.dart';
import 'package:fl_clash/ui/tj/tj.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:prism_ui/prism_ui.dart';

import 'harness.dart';

Widget _line(TjLineRow row) => _lineAt(360, row);

Widget _lineAt(double width, TjLineRow row) => tjHarness(
  Center(
    child: SizedBox(width: width, child: row),
  ),
);

Color? _colorOf(WidgetTester tester, String text) =>
    tester.widget<Text>(find.text(text)).style?.color;

void main() {
  testWidgets('every line state lays out to the same size', (tester) async {
    final rows = <TjLineRow>[
      const TjLineRow(regionCode: 'HK', name: 'Hong Kong', delayMs: 80),
      const TjLineRow(
        regionCode: 'HK',
        name: 'Hong Kong',
        delayMs: 80,
        selected: true,
      ),
      const TjLineRow(
        regionCode: 'HK',
        name: 'Hong Kong',
        testing: true,
        tags: ['IEPL'],
      ),
      const TjLineRow(regionCode: 'HK', name: 'Hong Kong', timeout: true),
      const TjLineRow(regionCode: 'HK', name: 'Hong Kong'),
    ];
    final sizes = <Size>[];
    for (final row in rows) {
      await tester.pumpWidget(_line(row));
      sizes.add(tester.getSize(find.byType(TjLineRow)));
    }
    for (final size in sizes.skip(1)) {
      expect(size, sizes.first);
      expect(size, const Size(360, 64));
    }
  });

  testWidgets('a delay is colored by its threshold', (tester) async {
    await tester.pumpWidget(
      _line(const TjLineRow(regionCode: 'HK', name: 'One', delayMs: 149)),
    );
    expect(
      _colorOf(tester, '149 ms'),
      BusinessPalette.connectedForegroundFor(Brightness.light),
    );

    await tester.pumpWidget(
      _line(const TjLineRow(regionCode: 'HK', name: 'Two', delayMs: 299)),
    );
    expect(
      _colorOf(tester, '299 ms'),
      BusinessPalette.warningForegroundFor(Brightness.light),
    );

    await tester.pumpWidget(
      _line(const TjLineRow(regionCode: 'HK', name: 'Three', delayMs: 300)),
    );
    expect(
      _colorOf(tester, '300 ms'),
      BusinessPalette.errorForegroundFor(Brightness.light),
    );
  });

  testWidgets('a timeout and an untested line read as errors and dashes', (
    tester,
  ) async {
    await tester.pumpWidget(
      _line(const TjLineRow(regionCode: 'HK', name: 'One', timeout: true)),
    );
    final timeout = AppLocalizations.of(
      tester.element(find.byType(TjLineRow)),
    ).timeout;
    expect(
      _colorOf(tester, timeout),
      BusinessPalette.errorForegroundFor(Brightness.light),
    );

    final scheme = Theme.of(tester.element(find.byType(TjLineRow))).colorScheme;
    await tester.pumpWidget(
      _line(const TjLineRow(regionCode: 'HK', name: 'Two')),
    );
    expect(_colorOf(tester, '—'), scheme.onSurfaceVariant);
  });

  for (final width in [320.0, 390.0]) {
    testWidgets('long tags and names clip instead of overflowing at $width', (
      tester,
    ) async {
      await tester.pumpWidget(
        _lineAt(
          width,
          const TjLineRow(
            regionCode: 'HK',
            name: '一二三四五六七八九十一二三四五六七八九十一二三四五六七八九十一二三四五六七八九十',
            tags: ['倍率 1.0×', '住宅节点', '流媒体解锁', '人工智能', '全球加速', '高倍率节点'],
            delayMs: 120,
          ),
        ),
      );
      expect(tester.takeException(), isNull);
      expect(tester.getSize(find.byType(TjLineRow)).height, 64);
    });
  }
}
