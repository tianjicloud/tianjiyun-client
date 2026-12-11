import 'dart:io';

import 'src/preview_release/selection.dart';
import 'src/preview_release/tags.dart';

const _usage = '''
usage: dart tool/preview_release.dart <command> [options]

commands:
  next-build --date YYYYMMDD --pubspec-build N --releases FILE
      Prints the next preview build number, or fails when the day is full.
  select-deletions --keep N --releases FILE
      Prints "<release-id>\\t<tag>" for the preview releases to delete.
  pin-build --build N [--file pubspec.yaml]
      Rewrites the build number of the version line to N.
''';

Future<void> main(List<String> arguments) async {
  if (arguments.isEmpty ||
      arguments.first == '--help' ||
      arguments.first == '-h') {
    stdout.write(_usage);
    return;
  }
  final command = arguments.first;
  final options = _options(arguments.skip(1));
  switch (command) {
    case 'next-build':
      final date = _required(options, 'date');
      final pubspecBuild = int.tryParse(_required(options, 'pubspec-build'));
      if (pubspecBuild == null) {
        _fail('--pubspec-build must be a number');
      }
      final releases = decodeReleases(_read(_required(options, 'releases')));
      final build = nextPreviewBuild(
        date: date,
        pubspecBuild: pubspecBuild,
        existingBuilds: allPreviewBuilds(releases),
      );
      if (build == null) {
        _fail('Cannot allocate a preview build number for $date');
      }
      stdout.writeln(build);
    case 'select-deletions':
      final keep = int.tryParse(_required(options, 'keep'));
      if (keep == null) _fail('--keep must be a number');
      final releases = decodeReleases(_read(_required(options, 'releases')));
      for (final release in selectPreviewDeletions(releases, keep: keep)) {
        stdout.writeln('${release.id}\t${release.tag}');
      }
    case 'pin-build':
      final build = _required(options, 'build');
      if (!RegExp(r'^[0-9]+$').hasMatch(build)) {
        _fail('--build must be a number');
      }
      final file = File(options['file'] ?? 'pubspec.yaml');
      file.writeAsStringSync(pinPubspecBuild(file.readAsStringSync(), build));
    default:
      _fail('Unknown command: $command\n$_usage');
  }
}

Map<String, String> _options(Iterable<String> arguments) {
  final options = <String, String>{};
  final values = arguments.toList();
  for (var index = 0; index < values.length; index++) {
    final value = values[index];
    if (!value.startsWith('--')) _fail('Unexpected argument: $value');
    final name = value.substring(2);
    final equals = name.indexOf('=');
    if (equals >= 0) {
      options[name.substring(0, equals)] = name.substring(equals + 1);
      continue;
    }
    if (index + 1 >= values.length) _fail('Missing value for $value');
    options[name] = values[++index];
  }
  return options;
}

String _required(Map<String, String> options, String name) {
  final value = options[name];
  if (value == null) _fail('Missing --$name');
  return value;
}

String _read(String path) {
  if (path != '-') return File(path).readAsStringSync();
  final buffer = StringBuffer();
  String? line;
  while ((line = stdin.readLineSync()) != null) {
    buffer.writeln(line);
  }
  return buffer.toString();
}

Never _fail(String message) {
  stderr.writeln(message);
  exit(1);
}
