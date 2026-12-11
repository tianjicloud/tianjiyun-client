import 'dart:convert';
import 'dart:ffi' show Abi;
import 'dart:io';
import 'dart:isolate';

import 'package:crypto/crypto.dart';
import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/plugins/app.dart';
import 'package:flutter/foundation.dart' show visibleForTesting;
import 'package:flutter/services.dart' show PlatformException;
import 'package:path/path.dart';

const releaseChecksumsName = 'SHA256SUMS';

sealed class UpdateDownload {
  const UpdateDownload(this.tag);

  final String tag;
}

final class UpdateDownloading extends UpdateDownload {
  const UpdateDownloading(super.tag, {this.received = 0, this.total = 0});

  final int received;

  /// Zero until the server reports a length.
  final int total;
}

final class UpdateReady extends UpdateDownload {
  const UpdateReady(super.tag, this.path);

  final String path;
}

@visibleForTesting
String? Function() resolveSelfUpdateSuffix = () => selfUpdateAssetSuffix(
  Abi.current(),
  windowsInstalled: system.isWindows && isInstalledWindowsBuild,
  macosInstalled: system.isMacOS && isInstalledMacosBuild,
);

String? get selfUpdateSuffix => resolveSelfUpdateSuffix();

// The names follow the packages .github/workflows/tianjiyun-release.yaml publishes.
String? selfUpdateAssetSuffix(
  Abi abi, {
  required bool windowsInstalled,
  bool macosInstalled = false,
}) {
  return switch (abi) {
    Abi.androidArm64 => 'android-arm64-v8a.apk',
    Abi.androidArm => 'android-armeabi-v7a.apk',
    Abi.androidX64 => 'android-x86_64.apk',
    Abi.windowsX64 when windowsInstalled => 'windows-amd64-setup.exe',
    Abi.windowsArm64 when windowsInstalled => 'windows-arm64-setup.exe',
    Abi.macosArm64 when macosInstalled => 'macos-arm64.dmg',
    Abi.macosX64 when macosInstalled => 'macos-amd64.dmg',
    _ => null,
  };
}

final _previewTagPattern = RegExp(r'^v(\d+)\.(\d+)\.(\d+)-preview\.(\d{10})$');

class PreviewReleaseTag {
  const PreviewReleaseTag({required this.version, required this.build});

  final String version;
  final int build;
}

PreviewReleaseTag? parsePreviewTag(String tag) {
  final match = _previewTagPattern.firstMatch(tag);
  if (match == null) return null;
  final digits = match.group(4)!;
  final year = int.parse(digits.substring(0, 4));
  final month = int.parse(digits.substring(4, 6));
  final day = int.parse(digits.substring(6, 8));
  final date = DateTime(year, month, day);
  if (date.year != year || date.month != month || date.day != day) {
    return null;
  }
  return PreviewReleaseTag(
    version: '${match.group(1)}.${match.group(2)}.${match.group(3)}',
    build: int.parse(digits),
  );
}

int compareReleaseTags(String left, String right) {
  final leftPreview = parsePreviewTag(left);
  final rightPreview = parsePreviewTag(right);
  final versionResult = compareVersions(
    leftPreview?.version ?? left.replaceFirst(RegExp(r'^v'), ''),
    rightPreview?.version ?? right.replaceFirst(RegExp(r'^v'), ''),
  );
  if (versionResult != 0) return versionResult;
  if (leftPreview == null && rightPreview != null) return 1;
  if (leftPreview != null && rightPreview == null) return -1;
  if (leftPreview != null && rightPreview != null) {
    return leftPreview.build.compareTo(rightPreview.build);
  }
  return 0;
}

String releaseAssetName(String tag, String suffix) {
  final preview = parsePreviewTag(tag);
  final version =
      preview?.version ?? (tag.startsWith('v') ? tag.substring(1) : tag);
  return '$appSlug-$version-$suffix';
}

Uri releaseAssetUri(
  String tag,
  String name, {
  String host = releaseMirrorHost,
}) {
  return Uri.https(host, '/v/$tag/$name');
}

final _checksumLine = RegExp(r'^([0-9a-fA-F]{64}) [ *](?:\./)?(.+)$');

String? releaseChecksum(String sums, String name) {
  for (final line in const LineSplitter().convert(sums)) {
    final match = _checksumLine.firstMatch(line.trim());
    if (match != null && match[2] == name) {
      return match[1]!.toLowerCase();
    }
  }
  return null;
}

Future<String> fileSha256(String path) {
  return Isolate.run(() async {
    final digest = await sha256.bind(File(path).openRead()).first;
    return digest.toString();
  });
}

// The installer that relaunched the app may still hold its file open.
Future<void> clearUpdateDownloads() async {
  try {
    await app?.clearDownloads();
    await safeDeletePath(await appPath.updateDirPath);
  } on PlatformException catch (error) {
    commonPrint.log(
      'Clearing system downloads failed: ${compactError(error)}',
      logLevel: LogLevel.warning,
    );
  } on FileSystemException catch (error) {
    commonPrint.log(
      'Clearing update downloads failed: ${compactError(error)}',
      logLevel: LogLevel.warning,
    );
  }
}

// Inno Setup writes unins000.exe beside the app; the portable zip has none.
bool get isInstalledWindowsBuild {
  return File(join(appPath.executableDirPath, 'unins000.exe')).existsSync();
}

// inno_setup.iss waits for `updatefrom` to exit, then relaunches the app.
String windowsUpdateArguments(int pid) {
  return '/SILENT /SUPPRESSMSGBOXES /NORESTART /SP- /updatefrom=$pid';
}

String? macosAppBundlePath([String? executablePath]) {
  final path = executablePath ?? Platform.resolvedExecutable;
  const marker = '.app/Contents/MacOS/';
  final index = path.indexOf(marker);
  if (index <= 0) return null;
  final bundle = path.substring(0, index + 4);
  if (bundle.startsWith('/Volumes/')) return null;
  return bundle;
}

bool get isInstalledMacosBuild => macosAppBundlePath() != null;

Future<bool> launchMacosUpdateInstaller({
  required String dmgPath,
  required String targetAppPath,
  required int hostPid,
}) async {
  try {
    final script = File(
      join(Directory.systemTemp.path, 'tianji_update_$hostPid.sh'),
    );
    await script.writeAsString(_macosUpdateScript);
    await Process.start('/bin/sh', [
      script.path,
      '$hostPid',
      dmgPath,
      targetAppPath,
      appCoreName,
    ], mode: ProcessStartMode.detached);
    return true;
  } catch (error) {
    commonPrint.log(
      'macOS update launch failed: ${compactError(error)}',
      logLevel: LogLevel.warning,
    );
    return false;
  }
}

const _macosUpdateScript = r'''
#!/bin/sh
set -eu
HOST_PID="$1"
DMG="$2"
TARGET="$3"
CORE="$TARGET/Contents/MacOS/$4"
MNT="$(mktemp -d /tmp/tianji_update_mnt.XXXXXX)"
BACKUP="${TARGET}.bak"

cleanup() {
  hdiutil detach "$MNT" -force >/dev/null 2>&1 || true
  rmdir "$MNT" >/dev/null 2>&1 || true
  rm -f "$0" >/dev/null 2>&1 || true
}
trap cleanup EXIT

i=0
while kill -0 "$HOST_PID" 2>/dev/null && [ "$i" -lt 60 ]; do
  sleep 0.5
  i=$((i + 1))
done

hdiutil attach -nobrowse -readonly -mountpoint "$MNT" "$DMG" >/dev/null
SRC="$(find "$MNT" -maxdepth 1 -name '*.app' -print -quit)"
[ -n "$SRC" ] || exit 1

# A copied bundle brings an unprivileged Core, which would silently drop TUN.
KEEP_TUN=0
if [ -u "$CORE" ] && [ "$(stat -f %Su "$CORE" 2>/dev/null)" = root ]; then
  KEEP_TUN=1
fi

PARENT="$(dirname "$TARGET")"
if [ "$KEEP_TUN" = 0 ] && [ -w "$PARENT" ] && [ -w "$TARGET" ]; then
  rm -rf "$BACKUP"
  mv "$TARGET" "$BACKUP"
  if ditto "$SRC" "$TARGET"; then
    rm -rf "$BACKUP"
    xattr -dr com.apple.quarantine "$TARGET" >/dev/null 2>&1 || true
  else
    rm -rf "$TARGET"
    mv "$BACKUP" "$TARGET"
    exit 1
  fi
else
  if ! osascript - "$SRC" "$TARGET" "$BACKUP" "$CORE" "$KEEP_TUN" <<'APPLESCRIPT'
on run argv
  set srcApp to quoted form of (item 1 of argv)
  set dstApp to quoted form of (item 2 of argv)
  set bakApp to quoted form of (item 3 of argv)
  set coreBin to quoted form of (item 4 of argv)
  set cmd to "rm -rf " & bakApp & " && mv " & dstApp & " " & bakApp & " && (ditto " & srcApp & " " & dstApp & " && rm -rf " & bakApp & " && (xattr -dr com.apple.quarantine " & dstApp & " || true) || (rm -rf " & dstApp & " && mv " & bakApp & " " & dstApp & " && exit 1))"
  if (item 5 of argv) is "1" then set cmd to cmd & " && (chown root:admin " & coreBin & " && chmod 4750 " & coreBin & " || true)"
  do shell script cmd with prompt "天机云需要管理员权限以完成版本更新替换" with administrator privileges
end run
APPLESCRIPT
  then
    open -n "$TARGET"
    exit 1
  fi
fi

rm -f "$DMG" >/dev/null 2>&1 || true
open -n "$TARGET"
''';
