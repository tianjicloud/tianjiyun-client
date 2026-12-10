import 'package:fl_clash/common/constant.dart';
import 'package:fl_clash/models/models.dart';
import 'package:fl_clash/providers/config.dart';
import 'package:fl_clash/providers/state.dart';
import 'package:fl_clash/ui/business_style.dart';
import 'package:flutter/widgets.dart';
import 'package:prism_ui/prism_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late ProviderContainer container;
  late ProviderSubscription<ThemeProps> sub;

  setUp(() {
    container = ProviderContainer();
    sub = container.listen(themeSettingProvider, (_, _) {});
  });

  tearDown(() {
    sub.close();
    container.dispose();
  });

  ColorScheme scheme(int color, Brightness brightness) {
    container
        .read(themeSettingProvider.notifier)
        .update(
          (state) => state.copyWith(
            primaryColor: color,
            colorStyle: ColorStyle.vivid,
            pureBlack: false,
          ),
        );
    return container.read(genColorSchemeProvider(brightness));
  }

  test('the default accent is Tianji blue in light mode', () {
    expect(
      scheme(defaultPrimaryColor, Brightness.light).primary,
      const Color(defaultPrimaryColor),
    );
  });

  test('every curated accent keeps primary text at 4.5:1 or more', () {
    for (final color in curatedAccentColors) {
      for (final brightness in Brightness.values) {
        final colorScheme = scheme(color, brightness);
        expect(
          contrastRatio(colorScheme.primary, colorScheme.onPrimary),
          greaterThanOrEqualTo(4.5),
          reason:
              '0x${color.toRadixString(16)} in ${brightness.name} left '
              '${colorScheme.onPrimary} on ${colorScheme.primary}',
        );
      }
    }
  });

  test('every curated accent takes a white label', () {
    for (final color in curatedAccentColors) {
      for (final brightness in Brightness.values) {
        expect(
          scheme(color, brightness).onPrimary,
          const Color(0xFFFFFFFF),
          reason: '0x${color.toRadixString(16)} in ${brightness.name}',
        );
      }
    }
  });

  test('a yellow keeps its color and takes dark ink', () {
    final yellow = scheme(0xFFFFD60A, Brightness.dark);
    expect(contrastRatio(yellow.primary, const Color(0xFFFFFFFF)), lessThan(3));
    expect(
      contrastRatio(yellow.primary, yellow.onPrimary),
      greaterThanOrEqualTo(4.5),
    );
  });

  test('the accent reads as text on a card and on its own tint', () {
    for (final color in curatedAccentColors) {
      for (final brightness in Brightness.values) {
        final colorScheme = scheme(color, brightness);
        final card = SurfaceLevel.card.colorOf(colorScheme);
        final tint = Color.alphaBlend(
          colorScheme.primary.withValues(alpha: 0.12),
          card,
        );
        for (final surface in [card, tint]) {
          expect(
            contrastRatio(accentInkOf(colorScheme), surface),
            greaterThanOrEqualTo(4.5),
            reason: '0x${color.toRadixString(16)} in ${brightness.name}',
          );
        }
      }
    }
  });

  test('a chosen accent is the primary of the generated scheme', () {
    final colorScheme = scheme(curatedAccentColors[1], Brightness.light);
    expect(colorScheme.primary, isNot(const Color(defaultPrimaryColor)));
  });
}
