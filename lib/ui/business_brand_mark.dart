import 'dart:async';

import 'package:flutter/widgets.dart';

const _brandMarkAsset = 'assets/images/icon.png';

class BusinessBrandMark extends StatelessWidget {
  const BusinessBrandMark({super.key, this.size = 32});

  final double size;

  @override
  Widget build(BuildContext context) {
    final cacheSize = (size * MediaQuery.devicePixelRatioOf(context)).round();
    return Image.asset(
      _brandMarkAsset,
      width: size,
      height: size,
      fit: BoxFit.contain,
      filterQuality: FilterQuality.medium,
      cacheWidth: cacheSize,
      cacheHeight: cacheSize,
    );
  }
}

/// The mark without the empty margin of its square asset, for a page that sets
/// it at a given width and lets its own height follow.
class BusinessBrandMarkTight extends StatelessWidget {
  const BusinessBrandMarkTight({super.key, required this.width});

  final double width;

  // Where the mark sits in the 550 square asset.
  static const _asset = 550.0;
  static const _left = 11.0;
  static const _top = 83.0;
  static const _markWidth = 528.0;
  static const _markHeight = 383.0;

  @override
  Widget build(BuildContext context) {
    final scale = width / _markWidth;
    final side = _asset * scale;
    final cacheSize = (side * MediaQuery.devicePixelRatioOf(context)).round();
    return SizedBox(
      width: width,
      height: _markHeight * scale,
      child: ClipRect(
        child: OverflowBox(
          alignment: Alignment.topLeft,
          minWidth: side,
          maxWidth: side,
          minHeight: side,
          maxHeight: side,
          child: Transform.translate(
            offset: Offset(-_left * scale, -_top * scale),
            child: Image.asset(
              _brandMarkAsset,
              width: side,
              height: side,
              filterQuality: FilterQuality.medium,
              cacheWidth: cacheSize,
              cacheHeight: cacheSize,
            ),
          ),
        ),
      ),
    );
  }
}

void precacheBusinessBrandMarks(BuildContext context) {
  final devicePixelRatio = MediaQuery.devicePixelRatioOf(context);
  for (final size in const [28.0, 30.0, 34.0]) {
    final cacheSize = (size * devicePixelRatio).round();
    unawaited(
      precacheImage(
        ResizeImage(
          const AssetImage(_brandMarkAsset),
          width: cacheSize,
          height: cacheSize,
        ),
        context,
      ),
    );
  }
}
