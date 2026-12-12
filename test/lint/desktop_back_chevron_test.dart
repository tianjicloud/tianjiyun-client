import 'dart:io';

import 'package:test/test.dart';

import 'sources.dart';

void main() {
  test('lib uses an interactive desktop back chevron', () {
    final offenders = <String>[];
    for (final entity in sourceEntities()) {
      if (entity is! File ||
          !entity.path.endsWith('.dart') ||
          entity.path.contains('/generated/')) {
        continue;
      }
      final source = entity.readAsStringSync();
      if (source.contains('‹')) {
        offenders.add(entity.path);
      }
    }
    expect(offenders, isEmpty, reason: offenders.join('\n'));
  });
}
