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
  late Future<String> Function(String id) previousSavedPath;

  setUp(() async {
    directory = await Directory.systemTemp.createTemp('theme-background-');
    previousPath = themeBackgroundPath;
    themeBackgroundPath = () async => '${directory.path}/private.jpg';
    previousSavedPath = savedThemeBackgroundPath;
    savedThemeBackgroundPath = (id) async => '${directory.path}/saved-$id.jpg';
    themeBackgroundPickerOverride = null;
    refreshThemeBackground();
  });

  tearDown(() async {
    themeBackgroundPath = previousPath;
    savedThemeBackgroundPath = previousSavedPath;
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

  test('saved custom backgrounds remain private and can be restored', () async {
    final source = File('${directory.path}/source.png');
    await source.writeAsBytes(
      image.encodePng(image.Image(width: 300, height: 200)),
    );
    final current = await storeThemeBackground(
      source,
      maxWidth: 300,
      maxHeight: 200,
    );

    final saved = await saveThemeBackground('look-1');
    expect(saved, isNotNull);
    expect(saved!.path, '${directory.path}/saved-look-1.jpg');
    expect((await existingThemeBackground(id: 'look-1'))?.path, saved.path);

    await removeThemeBackground();
    expect(await existingThemeBackground(), isNull);
    await restoreSavedThemeBackground('look-1');
    expect((await existingThemeBackground())?.existsSync(), isTrue);
    expect(await current.exists(), isTrue);

    await removeThemeBackground(id: 'look-1');
    expect(await saved.exists(), isFalse);
  });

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

  test(
    'brand backgrounds exist and unknown legacy names fall back to solid',
    () {
      const backgrounds = [
        'starfield',
        'aurora',
        'mist',
        'gold',
        'halo',
        'dusk',
      ];
      for (final background in backgrounds) {
        expect(
          File('assets/images/backgrounds/$background.jpg').existsSync(),
          isTrue,
        );
        expect(AppBackgroundScope.imagePresets, contains(background));
      }
      for (final old in ['orbit', 'planet', 'nebula', 'globe', 'mountains']) {
        expect(AppBackgroundScope.imagePresets, isNot(contains(old)));
      }
    },
  );
}
