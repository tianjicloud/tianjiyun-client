import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('each launcher alias has adaptive, legacy, and round resources', () {
    const variants = {
      'default': 'LauncherIconDefault',
      'midnight': 'LauncherIconMidnight',
      'minimal_white': 'LauncherIconMinimalWhite',
      'blue_white': 'LauncherIconBlueWhite',
      'aurora': 'LauncherIconAurora',
      'warm_gold': 'LauncherIconWarmGold',
    };
    const densities = ['mdpi', 'hdpi', 'xhdpi', 'xxhdpi', 'xxxhdpi'];
    const previews = [
      'default',
      'midnight',
      'minimalWhite',
      'blueWhite',
      'aurora',
      'warmGold',
    ];
    final manifest = File(
      'android/app/src/main/AndroidManifest.xml',
    ).readAsStringSync();
    expect(
      manifest.indexOf('android:name=".MainActivity"') <
          manifest.indexOf('android:name=".LauncherIconDefault"'),
      isTrue,
    );
    for (final preview in previews) {
      expect(
        File('assets/images/launcher_icons/$preview.png').existsSync(),
        isTrue,
      );
    }

    for (final entry in variants.entries) {
      final name = entry.key;
      final icon = name == 'default' ? 'ic_launcher' : 'ic_launcher_$name';
      expect(manifest, contains('android:name=".${entry.value}"'));
      expect(
        File(
          'android/app/src/main/res/mipmap-anydpi-v26/$icon.xml',
        ).existsSync(),
        isTrue,
      );
      expect(
        File(
          'android/app/src/main/res/mipmap-anydpi-v26/${icon}_round.xml',
        ).existsSync(),
        isTrue,
      );
      final alias = RegExp(
        r'android:name="\.' + entry.value + r'"[^>]*>',
      ).firstMatch(manifest)!.group(0)!;
      expect(alias, contains('android:roundIcon="@mipmap/${icon}_round"'));
      for (final density in densities) {
        final extension = name == 'default' ? 'webp' : 'png';
        expect(
          File(
            'android/app/src/main/res/mipmap-$density/$icon.$extension',
          ).existsSync(),
          isTrue,
        );
        expect(
          File(
            'android/app/src/main/res/mipmap-$density/${icon}_round.$extension',
          ).existsSync(),
          isTrue,
        );
        expect(
          File(
            'android/app/src/main/res/drawable-$density/${name == 'default' ? 'ic_launcher_monochrome' : 'ic_launcher_${name}_monochrome'}.png',
          ).existsSync(),
          isTrue,
        );
        if (name != 'default') {
          expect(
            File(
              'android/app/src/main/res/drawable-$density/ic_launcher_${name}_foreground.png',
            ).existsSync(),
            isTrue,
          );
        }
      }
    }
  });
}
