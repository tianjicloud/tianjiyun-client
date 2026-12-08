import 'package:path/path.dart';

/// Legacy path helpers retained solely for migrating v0 local config files.
abstract final class BackupEntries {
  static String profile(Object id) => 'profiles/$id.yaml';

  static String script(Object id) => 'scripts/$id.js';

  static String resolve(String root, String entry) {
    return joinAll([root, ...posix.split(entry)]);
  }
}
