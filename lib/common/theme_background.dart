import 'dart:io';
import 'dart:math' show min;
import 'package:fl_clash/common/common.dart';
import 'package:flutter/foundation.dart';
import 'package:image/image.dart' as image;

final themeBackgroundRevision = ValueNotifier(0);
Future<File?>? _themeBackgroundFuture;
@visibleForTesting
Future<String> Function() themeBackgroundPath = () =>
    appPath.customThemeBackgroundPath;
@visibleForTesting
Future<File?> Function()? themeBackgroundPickerOverride;

Future<File?> pickAndStoreThemeBackground({
  required int maxWidth,
  required int maxHeight,
}) async {
  final source =
      await (themeBackgroundPickerOverride?.call() ??
          picker.pickBackgroundImage());
  if (source == null) return null;
  return storeThemeBackground(source, maxWidth: maxWidth, maxHeight: maxHeight);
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

Future<void> removeThemeBackground() async {
  await File(await themeBackgroundPath()).safeDelete();
  refreshThemeBackground();
}

Future<File?> existingThemeBackground() {
  return _themeBackgroundFuture ??= _loadThemeBackground();
}

void refreshThemeBackground() {
  _themeBackgroundFuture = null;
  themeBackgroundRevision.value++;
}

Future<File?> _loadThemeBackground() async {
  final file = File(await themeBackgroundPath());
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
