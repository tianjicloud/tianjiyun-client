import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/models/config.dart';
import 'package:fl_clash/views/theme_presets.dart';
import 'package:prism_ui/prism_ui.dart' show ColorStyle, ThemeMode;
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('preset applies its fields and always preserves appearance mode', () {
    const theme = ThemeProps(themeMode: ThemeMode.dark);
    final aurora = applyThemePreset(theme, themePresets[2], desktop: true);
    expect(aurora.primaryColor, themePresets[2].primaryColor);
    expect(aurora.colorStyle, ColorStyle.vivid);
    expect(aurora.background, 'aurora');
    expect(aurora.themeMode, ThemeMode.dark);
    expect(aurora.liquidGlass, LiquidGlassMode.standard);

    final midnight = applyThemePreset(
      theme.copyWith(themeMode: ThemeMode.light),
      themePresets[1],
      desktop: false,
    );
    expect(midnight.themeMode, ThemeMode.light);
    expect(midnight.liquidGlass, theme.liquidGlass);

    final minimal = applyThemePreset(theme, themePresets[3], desktop: true);
    expect(minimal.colorStyle, ColorStyle.soft);
  });

  test('preset becomes custom when one of its fields changes', () {
    final theme = applyThemePreset(
      const ThemeProps(themeMode: ThemeMode.system),
      themePresets.first,
      desktop: true,
    );
    expect(matchingThemePreset(theme, desktop: true)?.id, 'default');
    expect(
      matchingThemePreset(
        theme.copyWith(themeMode: ThemeMode.dark),
        desktop: true,
      )?.id,
      'default',
    );
    expect(
      matchingThemePreset(
        theme.copyWith(colorStyle: ColorStyle.soft),
        desktop: true,
      ),
      isNull,
    );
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

  test('saved looks snapshot and restore accent, background, and overlay', () {
    const theme = ThemeProps(
      primaryColor: 0xFF112233,
      background: 'custom',
      customBackgroundOverlay: 2,
      customBackgroundId: 'current-image',
    );
    final saved = saveThemeProps(theme, id: 'look-1', name: 'Warm room');
    expect(saved.customBackgroundId, 'look-1');
    expect(matchesSavedTheme(saved, theme), isFalse);

    final applied = applySavedTheme(theme, saved);
    expect(matchesSavedTheme(saved, applied), isTrue);
    expect(applied.primaryColor, 0xFF112233);
    expect(applied.background, 'custom');
    expect(applied.customBackgroundOverlay, 2);
    expect(applied.customBackgroundId, 'look-1');
  });
}
