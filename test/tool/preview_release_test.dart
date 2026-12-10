import 'dart:convert';

import 'package:test/test.dart';

import '../../tool/src/preview_release/selection.dart';
import '../../tool/src/preview_release/tags.dart';

Map<String, dynamic> _release({
  required int id,
  required String tag,
  bool draft = false,
  bool prerelease = true,
}) {
  return {'id': id, 'tag_name': tag, 'draft': draft, 'prerelease': prerelease};
}

void main() {
  group('parsePreviewTag', () {
    test('accepts the strict preview tag', () {
      final tag = parsePreviewTag('v0.9.103-preview.2026121101');

      expect(tag, isNotNull);
      expect(tag!.version, '0.9.103');
      expect(tag.build, 2026121101);
    });

    test('ignores stable and malformed tags', () {
      for (final tag in [
        'v0.9.103',
        '0.9.103-preview.2026121101',
        'v0.9.103-preview.20261211',
        'v0.9.103-preview.20261211011',
        'v0.9.103-preview.2026131101',
        'v0.9.103-preview.2026123201',
        'v0.9.103-beta.2026121101',
        'v0.9-preview.2026121101',
        'preview-2026121101',
      ]) {
        expect(parsePreviewTag(tag), isNull, reason: tag);
      }
    });
  });

  group('nextPreviewBuild', () {
    test('starts a fresh day above the pubspec build', () {
      expect(
        nextPreviewBuild(
          date: '20261211',
          pubspecBuild: 2026121003,
          existingBuilds: [2026121004, 2026121009],
        ),
        2026121101,
      );
    });

    test('continues after the newest build of the same day', () {
      expect(
        nextPreviewBuild(
          date: '20261211',
          pubspecBuild: 2026121102,
          existingBuilds: [2026121103, 2026121101],
        ),
        2026121104,
      );
    });

    test('stays above a build number ahead of today', () {
      expect(
        nextPreviewBuild(
          date: '20261211',
          pubspecBuild: 2026121140,
          existingBuilds: const [],
        ),
        2026121141,
      );
    });

    test('fails when the day is full', () {
      expect(
        nextPreviewBuild(
          date: '20261211',
          pubspecBuild: 0,
          existingBuilds: [2026121199],
        ),
        isNull,
      );
      expect(
        nextPreviewBuild(
          date: '20261211',
          pubspecBuild: 2026121201,
          existingBuilds: const [],
        ),
        isNull,
      );
    });

    test('fails for an invalid date', () {
      expect(
        nextPreviewBuild(
          date: '20261311',
          pubspecBuild: 0,
          existingBuilds: const [],
        ),
        isNull,
      );
    });
  });

  test('allPreviewBuilds counts drafts so a new tag cannot collide', () {
    final releases = [
      _release(id: 1, tag: 'v0.9.1'),
      _release(id: 2, tag: 'v0.9.2-preview.2026121101'),
      _release(id: 3, tag: 'v0.9.3-preview.2026121105', draft: true),
      _release(id: 4, tag: 'not-a-preview'),
    ];

    expect(allPreviewBuilds(releases), [2026121101, 2026121105]);
  });

  group('selectPreviewDeletions', () {
    test('never selects stable, malformed or draft releases', () {
      final releases = [
        _release(id: 1, tag: 'v0.9.1', prerelease: false),
        _release(id: 2, tag: 'v0.9.2-preview.2026121103'),
        _release(id: 3, tag: 'not-a-preview'),
        _release(id: 4, tag: 'v0.9.4-preview.2026121104', draft: true),
        _release(id: 5, tag: 'v0.9.5-preview.2026121102'),
      ];

      final deletions = selectPreviewDeletions(releases, keep: 1);

      expect(deletions.map((release) => release.tag), [
        'v0.9.5-preview.2026121102',
      ]);
    });

    test('keeps the newest previews and deletes the rest', () {
      final releases = [
        _release(id: 10, tag: 'v0.9.1-preview.2026121101'),
        _release(id: 11, tag: 'v0.9.2-preview.2026121103'),
        _release(id: 12, tag: 'v0.9.3-preview.2026121102'),
      ];

      final deletions = selectPreviewDeletions(releases, keep: 2);

      expect(deletions.map((release) => release.tag), [
        'v0.9.1-preview.2026121101',
      ]);
    });

    test('selects nothing when few previews exist', () {
      final releases = [_release(id: 1, tag: 'v0.9.1-preview.2026121101')];

      expect(selectPreviewDeletions(releases, keep: 2), isEmpty);
    });
  });

  group('decodeReleases', () {
    test('reads an array, a paged array and newline-delimited releases', () {
      final release = _release(id: 1, tag: 'v0.9.1-preview.2026121101');
      expect(decodeReleases('[{"id":1}]'), [
        {'id': 1},
      ]);
      expect(decodeReleases('[[{"id":1}],[{"id":2}]]'), [
        {'id': 1},
        {'id': 2},
      ]);
      expect(decodeReleases('${jsonEncode(release)}\n${jsonEncode(release)}'), [
        release,
        release,
      ]);
    });
  });

  test('pinPubspecBuild rewrites only the build number', () {
    const pubspec = 'name: x\nversion: 0.9.103+2026121001\n';

    expect(
      pinPubspecBuild(pubspec, '2026121101'),
      'name: x\nversion: 0.9.103+2026121101\n',
    );
  });
}
