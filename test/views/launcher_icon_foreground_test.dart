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

/// The SVG's viewBox is 870 x 633, and its visible mark fills it.
const _sourceAspect = 633 / 870;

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
}
