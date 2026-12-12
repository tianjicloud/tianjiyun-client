import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:test/test.dart';

import 'sources.dart';

// Pages take their type from the shared scale: TjText in lib/ui/tj/tokens.dart,
// or a named BusinessText role in lib/ui/business_style.dart for the few
// off-scale figures the designs call for. A page may not size its own text.
const _pages = 'lib/views/';

// The only half-point sizes the designs spell out (design/README.md): the
// sidebar items 13.5, the sidebar plan card name 12.5 and the phone dock
// labels 11.5.
const _halfPointRoles = {
  'lib/ui/business_style.dart': {'sidebarNav', 'sidebarAccount', 'dockLabel'},
};

final _custom = RegExp(r'AppTextStyle\.custom\(');
final _halfPoint = RegExp(r'\b\d+\.5\b');
final _sizeParam = RegExp(r'\b(?:labelSize|fontSize|textSize)\s*:\s*([^,)]*)');
final _role = RegExp(r'static TextStyle (\w+)\(');

String _callArgs(String source, int open) {
  var depth = 1;
  var i = open;
  while (depth > 0 && i < source.length) {
    final c = source[i];
    if (c == '(') depth++;
    if (c == ')') depth--;
    i++;
  }
  return source.substring(open, i - 1);
}

String? _enclosingRole(String source, int offset) {
  String? role;
  for (final match in _role.allMatches(source.substring(0, offset))) {
    role = match.group(1);
  }
  return role;
}

void main() {
  test('pages use the type scale, never a private size', () {
    final offenders = <String>[];

    for (final entity in sourceEntities()) {
      final path = p.relative(entity.path);
      if (entity is! File || !path.endsWith('.dart')) continue;
      if (path.contains('/generated/') || path.startsWith('lib/l10n/')) {
        continue;
      }
      final source = entity.readAsStringSync();
      int lineOf(int offset) =>
          '\n'.allMatches(source.substring(0, offset)).length + 1;

      for (final match in _custom.allMatches(source)) {
        final line = lineOf(match.start);
        if (path.startsWith(_pages)) {
          offenders.add(
            '$path:$line — sizes its own text; use a TjText step or a '
            'named BusinessText role.',
          );
          continue;
        }
        final args = _callArgs(source, match.end);
        final size = RegExp(
          r'size:\s*(.*?)(?:,\s*leading:|$)',
          dotAll: true,
        ).firstMatch(args)?.group(1);
        if (size == null || !_halfPoint.hasMatch(size)) continue;
        final role = _enclosingRole(source, match.start);
        if (_halfPointRoles[path]?.contains(role) ?? false) continue;
        offenders.add(
          '$path:$line — half-point font size; use a whole step from TjText.',
        );
      }

      for (final match in _sizeParam.allMatches(source)) {
        if (_halfPoint.hasMatch(match.group(1)!)) {
          offenders.add(
            '$path:${lineOf(match.start)} — half-point font size; use a '
            'whole step from TjText.',
          );
        }
      }
    }

    expect(offenders, isEmpty, reason: offenders.join('\n'));
  });
}
