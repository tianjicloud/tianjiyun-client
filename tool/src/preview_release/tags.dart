final previewTagPattern = RegExp(r'^v(\d+)\.(\d+)\.(\d+)-preview\.(\d{10})$');

class PreviewTag {
  const PreviewTag({required this.version, required this.build});

  final String version;
  final int build;
}

PreviewTag? parsePreviewTag(String tag) {
  final match = previewTagPattern.firstMatch(tag);
  if (match == null) return null;
  final digits = match.group(4)!;
  final year = int.parse(digits.substring(0, 4));
  final month = int.parse(digits.substring(4, 6));
  final day = int.parse(digits.substring(6, 8));
  final date = DateTime(year, month, day);
  if (date.year != year || date.month != month || date.day != day) {
    return null;
  }
  return PreviewTag(
    version: '${match.group(1)}.${match.group(2)}.${match.group(3)}',
    build: int.parse(digits),
  );
}

int? nextPreviewBuild({
  required String date,
  required int pubspecBuild,
  required Iterable<int> existingBuilds,
}) {
  final match = RegExp(r'^(\d{4})(\d{2})(\d{2})$').firstMatch(date);
  if (match == null) return null;
  final year = int.parse(match.group(1)!);
  final month = int.parse(match.group(2)!);
  final day = int.parse(match.group(3)!);
  final parsedDate = DateTime(year, month, day);
  if (parsedDate.year != year ||
      parsedDate.month != month ||
      parsedDate.day != day) {
    return null;
  }
  final base = int.parse(date) * 100;
  var candidate = base;
  if (pubspecBuild > candidate) candidate = pubspecBuild;
  for (final build in existingBuilds) {
    if (build > candidate) candidate = build;
  }
  candidate += 1;
  if (candidate > base + 99) return null;
  return candidate;
}

final _pubspecVersionPattern = RegExp(
  r'^version:[ \t]*([0-9]+\.[0-9]+\.[0-9]+)\+[0-9]+[ \t]*\r?$',
  multiLine: true,
);

String pinPubspecBuild(String pubspec, String build) {
  if (!_pubspecVersionPattern.hasMatch(pubspec)) {
    throw const FormatException(
      'No version with a build number in pubspec.yaml',
    );
  }
  return pubspec.replaceFirstMapped(
    _pubspecVersionPattern,
    (match) => 'version: ${match.group(1)}+$build',
  );
}
