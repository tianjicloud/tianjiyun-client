import 'dart:io';

import 'package:test/test.dart';

void main() {
  test('business line header glyphs share one size', () {
    final source = File(
      'lib/views/proxies/business_lines.dart',
    ).readAsStringSync();

    expect(source, contains('const double _headerActionGlyphSize = 24;'));
    expect(
      RegExp(r'size: _headerActionGlyphSize').allMatches(source).length,
      3,
    );
    expect(source, isNot(contains('TestingBolt(testing: testing, size: 12)')));
  });
}
