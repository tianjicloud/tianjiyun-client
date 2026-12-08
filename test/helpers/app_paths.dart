import 'dart:async';
import 'dart:io';

import 'package:fl_clash/common/path.dart';
import 'package:flutter_test/flutter_test.dart';

/// Resolves every directory [appPath] hands out to [root] until the enclosing
/// test, or group when called from setUpAll, ends; a shared test isolate must
/// not hand the next file a real, writable app directory it never asked for.
Future<void> useAppPaths(Directory root) {
  final support = AppPath.supportDirectory;
  final temporary = AppPath.temporaryDirectory;
  final cache = AppPath.cacheDirectory;
  final download = AppPath.downloadDirectory;
  addTearDown(() {
    AppPath.supportDirectory = support;
    AppPath.temporaryDirectory = temporary;
    AppPath.cacheDirectory = cache;
    AppPath.downloadDirectory = download;
    // Without a platform behind path_provider the real resolvers fail, as
    // they do in a fresh test process.
    return runZonedGuarded(
      () => appPath.rebind().catchError((Object _) {}),
      (_, _) {},
    );
  });
  Future<Directory> resolve() async => root;
  AppPath.supportDirectory = resolve;
  AppPath.temporaryDirectory = resolve;
  AppPath.cacheDirectory = resolve;
  AppPath.downloadDirectory = resolve;
  return appPath.rebind();
}
