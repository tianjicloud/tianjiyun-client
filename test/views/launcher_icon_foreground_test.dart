import 'dart:io';
import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as image;

const _variants = {
  'default': 'ic_launcher_foreground.png',
  'midnight': 'ic_launcher_midnight_foreground.png',
  'minimal_white': 'ic_launcher_minimal_white_foreground.png',
  'blue_white': 'ic_launcher_blue_white_foreground.png',
  'aurora': 'ic_launcher_aurora_foreground.png',
  'warm_gold': 'ic_launcher_warm_gold_foreground.png',
};

/// The adaptive aliases whose background must match the preview gradient.
const _aliases = {
  'default': ('ic_launcher', 'ic_launcher_background', 'default'),
  'midnight': (
    'ic_launcher_midnight',
    'ic_launcher_midnight_background',
    'midnight',
  ),
  'minimal_white': (
    'ic_launcher_minimal_white',
    'ic_launcher_minimal_white_background',
    'minimalWhite',
  ),
  'blue_white': (
    'ic_launcher_blue_white',
    'ic_launcher_blue_white_background',
    'blueWhite',
  ),
  'aurora': ('ic_launcher_aurora', 'ic_launcher_aurora_background', 'aurora'),
  'warm_gold': (
    'ic_launcher_warm_gold',
    'ic_launcher_warm_gold_background',
    'warmGold',
  ),
};

const _densities = {
  'mdpi': 1,
  'hdpi': 1.5,
  'xhdpi': 2,
  'xxhdpi': 3,
  'xxxhdpi': 4,
};

/// The adaptive layer is 108dp square but only its middle 72dp is visible.
const _visibleShare = 72 / 108;

/// The SVG's viewBox is 870 x 633, and its visible mark fills it.
const _sourceAspect = 633 / 870;

String _backgroundAttribute(String source) {
  final elementTag = RegExp(
    '<background\\b[^>]*>',
  ).firstMatch(source)!.group(0)!;
  return RegExp('android:drawable="([^"]+)"').firstMatch(elementTag)!.group(1)!;
}

int _channel(num value) => value.round();

void _expectColorNear(
  image.Image actual,
  int actualX,
  int actualY,
  image.Image expected,
  int expectedX,
  int expectedY,
  String reason,
) {
  final a = actual.getPixel(actualX, actualY);
  final b = expected.getPixel(expectedX, expectedY);
  for (final (channel, av, bv) in [
    ('r', a.r, b.r),
    ('g', a.g, b.g),
    ('b', a.b, b.b),
  ]) {
    expect(
      (_channel(av) - _channel(bv)).abs(),
      lessThanOrEqualTo(12),
      reason:
          '$reason: $channel ${_channel(av)} != ${_channel(bv)} '
          'at ($actualX,$actualY) vs ($expectedX,$expectedY)',
    );
  }
}

void main() {
  test('every launcher foreground keeps the mark aspect and safe circle', () {
    for (final MapEntry(key: name, value: file) in _variants.entries) {
      final path = 'android/app/src/main/res/drawable-xxxhdpi/$file';
      final decoded = image.decodePng(File(path).readAsBytesSync())!;
      var left = decoded.width;
      var top = decoded.height;
      var right = 0;
      var bottom = 0;
      for (var y = 0; y < decoded.height; y++) {
        for (var x = 0; x < decoded.width; x++) {
          if (decoded.getPixel(x, y).a <= 8) continue;
          if (x < left) left = x;
          if (x > right) right = x;
          if (y < top) top = y;
          if (y > bottom) bottom = y;
        }
      }
      final width = right - left + 1;
      final height = bottom - top + 1;
      expect(width, greaterThan(0), reason: '$name has no visible mark');
      final aspectError =
          ((height / width) - _sourceAspect).abs() / _sourceAspect;
      expect(
        aspectError,
        lessThan(0.02),
        reason: '$name mark is ${height / width}, not $_sourceAspect',
      );
      final diagonal = math.sqrt(width * width + height * height);
      expect(
        diagonal,
        lessThanOrEqualTo(decoded.width * 66 / 108),
        reason: '$name mark leaves the 66dp safe circle',
      );
      final visibleShare = width / (decoded.width * 72 / 108);
      expect(
        visibleShare,
        inInclusiveRange(0.55, 0.60),
        reason: '$name mark covers $visibleShare of the visible area',
      );
    }
  });

  test('adaptive backgrounds are bitmaps drawn like the preview gradient', () {
    for (final MapEntry(key: name, value: values) in _aliases.entries) {
      final (icon, background, previewName) = values;
      for (final suffix in ['', '_round']) {
        final adaptive = File(
          'android/app/src/main/res/mipmap-anydpi-v26/$icon$suffix.xml',
        ).readAsStringSync();
        expect(
          _backgroundAttribute(adaptive),
          '@drawable/$background',
          reason: '$name$suffix must use the rendered background bitmap',
        );
      }

      final removedXml = File(
        'android/app/src/main/res/drawable/$background.xml',
      );
      expect(
        removedXml.existsSync(),
        isFalse,
        reason: '${removedXml.path} is the reversed @android:angle gradient',
      );

      for (final MapEntry(key: density, value: scale) in _densities.entries) {
        final file = File(
          'android/app/src/main/res/drawable-$density/$background.png',
        );
        expect(file.existsSync(), isTrue, reason: 'missing ${file.path}');
        final decoded = image.decodePng(file.readAsBytesSync())!;
        final expected = (108 * scale).round();
        expect(
          (decoded.width, decoded.height),
          (expected, expected),
          reason: '${file.path} must be 108dp at $density',
        );
      }

      final backgroundImage = image.decodePng(
        File(
          'android/app/src/main/res/drawable-xxxhdpi/$background.png',
        ).readAsBytesSync(),
      )!;
      final preview = image.decodePng(
        File('assets/images/launcher_icons/$previewName.png').readAsBytesSync(),
      )!;
      final margin = (backgroundImage.width * (1 - _visibleShare) / 2).round();
      final previewMargin = (preview.width * (1 - _visibleShare) / 2).round();
      final far = backgroundImage.width - 1 - margin;
      final previewFar = preview.width - 1 - previewMargin;
      _expectColorNear(
        backgroundImage,
        margin,
        margin,
        preview,
        previewMargin,
        previewMargin,
        '$name visible top-left',
      );
      _expectColorNear(
        backgroundImage,
        far,
        far,
        preview,
        previewFar,
        previewFar,
        '$name visible bottom-right',
      );
    }
  });
}
