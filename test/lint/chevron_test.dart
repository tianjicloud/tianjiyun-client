import 'dart:io';

import 'package:test/test.dart';

const _viewsRoot = 'lib/views';

/// Files where a bare `›` belongs to a path, such as a settings trail or a
/// "group › item" breadcrumb, rather than a link into another page.
const _pathSeparatorFiles = <String>{};

/// ARB keys whose value is a path, such as a settings trail.
const _pathSeparatorKeys = <String>{};

void main() {
  test('a right arrow in lib/views goes through TjChevron', () {
    final offenders = <String>[];
    for (final entity in Directory(_viewsRoot).listSync(recursive: true)) {
      if (entity is! File || !entity.path.endsWith('.dart')) {
        continue;
      }
      final lines = entity.readAsLinesSync();
      for (var i = 0; i < lines.length; i++) {
        final line = lines[i];
        if (line.contains('AppGlyphs.chevronForward') ||
            line.contains('Glyphs.chevronForward')) {
          offenders.add('${entity.path}:${i + 1}: ${line.trim()}');
        }
      }
    }
    expect(offenders, isEmpty, reason: offenders.join('\n'));
  });

  test('link copy does not trail off in a bare chevron', () {
    final offenders = <String>[];
    final trailing = RegExp(r""" ›['"]""");
    for (final entity in Directory(_viewsRoot).listSync(recursive: true)) {
      if (entity is! File || !entity.path.endsWith('.dart')) {
        continue;
      }
      if (_pathSeparatorFiles.contains(entity.path)) {
        continue;
      }
      final lines = entity.readAsLinesSync();
      for (var i = 0; i < lines.length; i++) {
        final line = lines[i];
        if (trailing.hasMatch(line)) {
          offenders.add('${entity.path}:${i + 1}: ${line.trim()}');
        }
      }
    }
    expect(offenders, isEmpty, reason: offenders.join('\n'));
  });

  test('localized copy does not end in a bare chevron', () {
    final offenders = <String>[];
    final trailing = RegExp(r'"[^"]* ›"');
    for (final entity in Directory('arb').listSync()) {
      if (entity is! File || !entity.path.endsWith('.arb')) {
        continue;
      }
      final lines = entity.readAsLinesSync();
      for (var i = 0; i < lines.length; i++) {
        final line = lines[i];
        if (_pathSeparatorKeys.any(line.contains)) {
          continue;
        }
        if (trailing.hasMatch(line)) {
          offenders.add('${entity.path}:${i + 1}: ${line.trim()}');
        }
      }
    }
    expect(offenders, isEmpty, reason: offenders.join('\n'));
  });
}
