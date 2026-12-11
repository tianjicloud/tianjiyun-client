import 'dart:convert';

import 'tags.dart';

class PreviewRelease {
  const PreviewRelease({
    required this.id,
    required this.tag,
    required this.build,
  });

  final int id;
  final String tag;
  final int build;
}

List<PreviewRelease> previewReleasesFrom(List<dynamic> releases) {
  final previews = <PreviewRelease>[];
  for (final raw in releases) {
    if (raw is! Map) continue;
    if (raw['draft'] != false || raw['prerelease'] != true) continue;
    final tag = raw['tag_name'];
    final id = raw['id'];
    if (tag is! String || id is! int) continue;
    final parsed = parsePreviewTag(tag);
    if (parsed == null) continue;
    previews.add(PreviewRelease(id: id, tag: tag, build: parsed.build));
  }
  previews.sort((a, b) {
    final byBuild = b.build.compareTo(a.build);
    return byBuild != 0 ? byBuild : b.id.compareTo(a.id);
  });
  return previews;
}

/// Every valid preview build, drafts included, so a new tag cannot collide.
Iterable<int> allPreviewBuilds(List<dynamic> releases) sync* {
  for (final raw in releases) {
    if (raw is! Map) continue;
    final tag = raw['tag_name'];
    if (tag is! String) continue;
    final parsed = parsePreviewTag(tag);
    if (parsed != null) yield parsed.build;
  }
}

/// Previews to drop so [keep] newest survive, before adding a new one.
List<PreviewRelease> selectPreviewDeletions(
  List<dynamic> releases, {
  required int keep,
}) {
  if (keep < 0) throw ArgumentError.value(keep, 'keep');
  return previewReleasesFrom(releases).skip(keep).toList();
}

List<dynamic> decodeReleases(String text) {
  final trimmed = text.trim();
  if (trimmed.isEmpty) return const [];
  try {
    return _flatten(jsonDecode(trimmed));
  } on FormatException {
    final releases = <dynamic>[];
    for (final line in const LineSplitter().convert(trimmed)) {
      final value = line.trim();
      if (value.isEmpty) continue;
      releases.addAll(_flatten(jsonDecode(value)));
    }
    return releases;
  }
}

List<dynamic> _flatten(dynamic value) {
  if (value is List) {
    return [for (final item in value) ..._flatten(item)];
  }
  return [value];
}
