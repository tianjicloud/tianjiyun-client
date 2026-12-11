import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

var _loaded = false;

/// Loads the Noto Sans CJK SC fixtures (Regular, Medium, Bold) under one family
/// so the manual screenshots render the design's three weights with the
/// narrow middle dot and multiplication sign the design shows.
Future<void> loadFidelityFonts(WidgetTester tester) async {
  if (_loaded) return;
  for (final weight in const ['Regular', 'Medium', 'Bold']) {
    final font = await tester.runAsync(
      () => File(
        'test/manual/assets/NotoSansCJKSC-Fidelity-$weight.ttf',
      ).readAsBytes(),
    );
    if (font == null) throw StateError('Missing fidelity font $weight');
    final loader = FontLoader('Noto Sans CJK SC')
      ..addFont(Future<ByteData>.value(ByteData.sublistView(font)));
    await tester.runAsync(loader.load);
  }
  _loaded = true;
}
