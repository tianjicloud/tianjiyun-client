import 'dart:io';

import 'package:test/test.dart';

void main() {
  test('business line header buttons share one size', () {
    final source = File(
      'lib/views/proxies/business_lines.dart',
    ).readAsStringSync();

    expect(source, contains('const double _headerIconSize = 18;'));
    expect(source, contains('const double _headerButtonSize = 36;'));
    expect(
      RegExp(r'_headerButtonSize').allMatches(source).length,
      greaterThanOrEqualTo(3),
    );
    expect(source, isNot(contains('_headerActionGlyphSize')));
    expect(source, isNot(contains('TestingBolt(testing: testing, size: 12)')));
  });
}
