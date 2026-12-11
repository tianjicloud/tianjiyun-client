import 'dart:io';

import 'package:test/test.dart';

void main() {
  test('business theme choices use the shared selection badge', () {
    final source = File('lib/views/theme.dart').readAsStringSync();
    final badge = File(
      'lib/ui/feedback/business_selection_badge.dart',
    ).readAsStringSync();
    for (final name in const [
      '_AppearanceChoice',
      '_ThemeSetCard',
      '_CustomThemeCard',
      '_BackgroundChoiceCard',
      '_AndroidLauncherIconSectionState',
    ]) {
      expect(
        _classSource(source, name),
        matches(RegExp(r'BusinessSelectionBadge\s*\(')),
        reason: '$name must use the shared selection badge',
      );
      expect(_classSource(source, name), isNot(contains('DrawnCheck(')));
    }
    expect(source, contains('businessSelection: true'));
    expect(badge, contains('class BusinessSelectionBadge'));
  });
}

String _classSource(String source, String name) {
  final declaration = RegExp('class $name(?:\\s|\\{)').firstMatch(source);
  final start = declaration?.start ?? -1;
  expect(start, isNot(-1), reason: 'Missing $name');
  final open = source.indexOf('{', start);
  var depth = 0;
  for (var index = open; index < source.length; index++) {
    if (source[index] == '{') depth++;
    if (source[index] == '}' && --depth == 0) {
      return source.substring(start, index + 1);
    }
  }
  throw StateError('Unclosed $name');
}
