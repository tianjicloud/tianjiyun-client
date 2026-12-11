import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/models/config.dart';
import 'package:fl_clash/views/theme_presets.dart';
import 'package:prism_ui/prism_ui.dart' show ThemeMode;
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('preset applies its fields and preserves mode except midnight', () {
    const theme = ThemeProps(themeMode: ThemeMode.system);
    final aurora = applyThemePreset(theme, themePresets[2], desktop: true);
    expect(aurora.primaryColor, themePresets[2].primaryColor);
    expect(aurora.background, 'aurora');
    expect(aurora.themeMode, ThemeMode.system);
    expect(aurora.liquidGlass, LiquidGlassMode.standard);

    final midnight = applyThemePreset(theme, themePresets[1], desktop: false);
    expect(midnight.themeMode, ThemeMode.dark);
    expect(midnight.liquidGlass, theme.liquidGlass);
  });

  test('preset becomes custom when one of its fields changes', () {
    final theme = applyThemePreset(
      const ThemeProps(themeMode: ThemeMode.system),
      themePresets.first,
      desktop: true,
    );
    expect(matchingThemePreset(theme, desktop: true)?.id, 'default');
    expect(
      matchingThemePreset(theme.copyWith(background: 'custom'), desktop: true),
      isNull,
    );
    expect(
      matchingThemePreset(
        theme.copyWith(liquidGlass: LiquidGlassMode.ultra),
        desktop: true,
      ),
      isNull,
    );
    expect(
      matchingThemePreset(
        theme.copyWith(liquidGlass: LiquidGlassMode.ultra),
        desktop: false,
      )?.id,
      'default',
    );
  });
}
