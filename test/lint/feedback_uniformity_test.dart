import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:test/test.dart';

import 'sources.dart';

const _feedbackRoot = 'lib/ui/feedback/';

/// A confirmation button's check is the button's own glyph, chosen by whether
/// there is something to save, not a success mark. Those stay static, because
/// `IconButtonData` carries a `Glyph` and the bar renders it itself.
const _allowedCheckFiles = {
  'lib/features/form/form_page.dart': 'save confirmation action',
  'lib/features/form/list_edit_view.dart': 'save confirmation action',
  'lib/features/form/quick_edit.dart': 'save confirmation action',
  'lib/features/form/rule_preset.dart': 'confirm action',
  'lib/pages/editor.dart': 'save confirmation action',
  'lib/views/access.dart': 'save confirmation action',
  'lib/views/dashboard/dashboard.dart': 'done editing action',
  'lib/views/profiles/edit.dart': 'save confirmation action',
  'lib/views/profiles/profiles.dart': 'save sort order action',
  'lib/views/theme.dart': 'confirm custom color action',
  'lib/views/about.dart': 'a check-circle marks an already installed version',
  'lib/views/dashboard/widgets/update_status.dart':
      'a check-circle marks a downloaded update as ready',
  'lib/views/proxies/card.dart': 'a check-circle is the select menu item glyph',
  'lib/widgets/update_release_dialog.dart':
      'a check-circle marks the current release',
  'lib/ui/icons/app_glyphs.dart': 'defines the shared check glyphs',
};

final _directCheck = RegExp(r'\b(?:AppGlyphs|Glyphs)\.check\w*');
final _selectionCheck = RegExp(r'\bSelectionCheck\s*\(');
final _haptics = RegExp(r'\b(?:HapticFeedback|Vibration|SystemSound)\b');
final _delayPhase = RegExp(r'DelayTestPhase\.running|isDelayTesting');

Iterable<File> _libFiles() sync* {
  for (final entity in sourceEntities()) {
    if (entity is! File ||
        !entity.path.endsWith('.dart') ||
        entity.path.contains('/generated/')) {
      continue;
    }
    yield entity;
  }
}

String _relative(File file) => p.relative(file.path);

void main() {
  test('lib draws every check through DrawnCheck', () {
    final offenders = <String>[];
    for (final file in _libFiles()) {
      final path = _relative(file);
      if (path.startsWith(_feedbackRoot)) continue;
      final lines = file.readAsLinesSync();
      for (var i = 0; i < lines.length; i++) {
        if (!_directCheck.hasMatch(lines[i])) continue;
        if (_allowedCheckFiles.containsKey(path)) continue;
        offenders.add(
          '$path:${i + 1} — draw it with DrawnCheck from '
          'lib/ui/feedback/ so every check animates the same way.',
        );
      }
    }
    expect(offenders, isEmpty, reason: offenders.join('\n'));
  });

  test('lib marks a selection through DrawnCheck, not SelectionCheck', () {
    final offenders = <String>[];
    for (final file in _libFiles()) {
      final path = _relative(file);
      if (path.startsWith(_feedbackRoot)) continue;
      final lines = file.readAsLinesSync();
      for (var i = 0; i < lines.length; i++) {
        if (!_selectionCheck.hasMatch(lines[i])) continue;
        offenders.add(
          '$path:${i + 1} — use DrawnCheck from lib/ui/feedback/ so the mark '
          'is drawn in like every other check.',
        );
      }
    }
    expect(offenders, isEmpty, reason: offenders.join('\n'));
  });

  test('lib never calls a haptic or a vibration API', () {
    final offenders = <String>[];
    for (final file in _libFiles()) {
      final lines = file.readAsLinesSync();
      for (var i = 0; i < lines.length; i++) {
        final match = _haptics.firstMatch(lines[i]);
        if (match == null) continue;
        offenders.add('${_relative(file)}:${i + 1} — ${match[0]} is banned.');
      }
    }
    expect(offenders, isEmpty, reason: offenders.join('\n'));
  });

  test('a delay test in progress never falls back to a spinner', () {
    final offenders = <String>[];
    for (final file in _libFiles()) {
      final path = _relative(file);
      if (path.startsWith(_feedbackRoot)) continue;
      final lines = file.readAsLinesSync();
      for (var i = 0; i < lines.length; i++) {
        if (!_delayPhase.hasMatch(lines[i])) continue;
        final window = lines.skip(i).take(4).join('\n');
        if (window.contains('ActivityIndicator')) {
          offenders.add(
            '$path:${i + 1} — show TestingBolt from lib/ui/feedback/ while a '
            'delay test runs, not an ActivityIndicator.',
          );
        }
      }
    }
    expect(offenders, isEmpty, reason: offenders.join('\n'));
  });
}
