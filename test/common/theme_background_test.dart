import 'dart:io';

import 'package:fl_clash/common/theme_background.dart';
import 'package:fl_clash/ui/app_background.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as image;

import '../helpers/test_app.dart';

void main() {
  late Directory directory;
  late Future<String> Function() previousPath;

  setUp(() async {
    directory = await Directory.systemTemp.createTemp('theme-background-');
    previousPath = themeBackgroundPath;
    themeBackgroundPath = () async => '${directory.path}/private.jpg';
    themeBackgroundPickerOverride = null;
    refreshThemeBackground();
  });

  tearDown(() async {
    themeBackgroundPath = previousPath;
    themeBackgroundPickerOverride = null;
    refreshThemeBackground();
    await directory.delete(recursive: true);
  });

  test(
    'stores a resized private copy and removes replaced or missing files',
    () async {
      final source = File('${directory.path}/source.png');
      await source.writeAsBytes(
        image.encodePng(image.Image(width: 1200, height: 800)),
      );

      themeBackgroundPickerOverride = () async => source;
      final stored = await pickAndStoreThemeBackground(
        maxWidth: 320,
        maxHeight: 240,
      );
      expect(stored, isNotNull);
      final storedFile = stored!;
      final decoded = image.decodeImage(await storedFile.readAsBytes())!;
      expect(decoded.width, 320);
      expect(decoded.height, 213);
      await source.delete();
      expect((await existingThemeBackground())?.path, storedFile.path);

      await storedFile.delete();
      refreshThemeBackground();
      expect(await existingThemeBackground(), isNull);
      await removeThemeBackground();
      expect(await storedFile.exists(), isFalse);
    },
  );

  testWidgets('missing custom image paints the regular page surface', (
    tester,
  ) async {
    await tester.pumpWidget(
      const TestApp(
        child: AppBackgroundScope(
          preset: 'custom',
          child: AppBackground(child: SizedBox.expand()),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(Image), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
