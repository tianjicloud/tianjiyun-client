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

  test('a chosen accent is the primary of the generated scheme', () {
    final colorScheme = scheme(curatedAccentColors[1], Brightness.light);
    expect(colorScheme.primary, isNot(const Color(defaultPrimaryColor)));
  });
}
