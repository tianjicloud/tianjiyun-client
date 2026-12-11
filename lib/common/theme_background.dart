import 'dart:io';
import 'dart:math' show min;
import 'package:fl_clash/common/common.dart';
import 'package:flutter/foundation.dart';
import 'package:image/image.dart' as image;

final themeBackgroundRevision = ValueNotifier(0);
Future<File?>? _themeBackgroundFuture;
final _savedThemeBackgrounds = <String, Future<File?>>{};
@visibleForTesting
Future<String> Function() themeBackgroundPath = () =>
    appPath.customThemeBackgroundPath;
@visibleForTesting
Future<String> Function(String id) savedThemeBackgroundPath = (id) =>
    appPath.savedThemeBackgroundPath(id);
@visibleForTesting
Future<File?> Function()? themeBackgroundPickerOverride;

bool _pickingThemeBackground = false;

/// Picks an image and stores it as the background. Null when the user
/// cancels, or when a pick is already open (the new request is dropped).
Future<File?> pickAndStoreThemeBackground({
  required int maxWidth,
  required int maxHeight,
}) async {
  if (_pickingThemeBackground) return null;
  _pickingThemeBackground = true;
  try {
    final source =
        await (themeBackgroundPickerOverride?.call() ??
            picker.pickBackgroundImage());
    if (source == null) return null;
    return await storeThemeBackground(
      source,
      maxWidth: maxWidth,
      maxHeight: maxHeight,
    );
  } finally {
    _pickingThemeBackground = false;
  }
}

Future<File> storeThemeBackground(
  File source, {
  required int maxWidth,
  required int maxHeight,
}) async {
  final bytes = await compute(_resizeThemeBackground, (
    source.path,
    maxWidth,
    maxHeight,
  ));
  final target = File(await themeBackgroundPath());
  final temporary = File('${target.path}.tmp');
  await target.parent.create(recursive: true);
  await temporary.writeAsBytes(bytes, flush: true);
  await target.safeDelete();
  await temporary.rename(target.path);
  refreshThemeBackground();
  return target;
}

Future<File?> saveThemeBackground(String id, {String? sourceId}) async {
  final source = await existingThemeBackground(id: sourceId);
  if (source == null) return null;
  final target = File(await savedThemeBackgroundPath(id));
  final temporary = File('${target.path}.tmp');
  await target.parent.create(recursive: true);
  await source.copy(temporary.path);
  await target.safeDelete();
  await temporary.rename(target.path);
  refreshThemeBackground();
  return target;
}

Future<void> restoreSavedThemeBackground(String id) async {
  final source = await existingThemeBackground(id: id);
  if (source == null) return;
  final target = File(await themeBackgroundPath());
  final temporary = File('${target.path}.tmp');
  await target.parent.create(recursive: true);
  await source.copy(temporary.path);
  await target.safeDelete();
  await temporary.rename(target.path);
  refreshThemeBackground();
}

Future<void> removeThemeBackground({String? id}) async {
  final path = id == null
      ? await themeBackgroundPath()
      : await savedThemeBackgroundPath(id);
  await File(path).safeDelete();
  refreshThemeBackground();
}

Future<File?> existingThemeBackground({String? id}) {
  if (id == null) {
    return _themeBackgroundFuture ??= _loadThemeBackground();
  }
  return _savedThemeBackgrounds[id] ??= _loadThemeBackground(id: id);
}

void refreshThemeBackground() {
  _themeBackgroundFuture = null;
  _savedThemeBackgrounds.clear();
  themeBackgroundRevision.value++;
}

Future<File?> _loadThemeBackground({String? id}) async {
  final file = File(
    id == null
        ? await themeBackgroundPath()
        : await savedThemeBackgroundPath(id),
  );
  return await file.exists() ? file : null;
}

Uint8List _resizeThemeBackground((String path, int width, int height) input) {
  final decoded = image.decodeImage(File(input.$1).readAsBytesSync());
  if (decoded == null) throw const FormatException('Unsupported image file');
  final scale = min(
    1.0,
    min(input.$2 / decoded.width, input.$3 / decoded.height),
  );
  final width = (decoded.width * scale).round();
  final height = (decoded.height * scale).round();
  final resized = image.copyResize(
    decoded,
    width: width,
    height: height,
    interpolation: image.Interpolation.average,
  );
  return Uint8List.fromList(image.encodeJpg(resized, quality: 88));
}
