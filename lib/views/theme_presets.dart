import 'package:fl_clash/common/constant.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/models/models.dart';
import 'package:prism_ui/prism_ui.dart' show ThemeMode;

class ThemePreset {
  const ThemePreset({
    required this.id,
    required this.primaryColor,
    required this.background,
    required this.liquidGlass,
    this.dark = false,
  });

  final String id;
  final int primaryColor;
  final String background;
  final LiquidGlassMode liquidGlass;
  final bool dark;

  bool matches(ThemeProps theme, {required bool desktop}) =>
      (theme.primaryColor ?? defaultPrimaryColor) == primaryColor &&
      theme.background == background &&
      (!desktop || theme.liquidGlass == liquidGlass) &&
      !theme.followSystemAccent &&
      (!dark || theme.themeMode == ThemeMode.dark);
}

const themePresets = [
  ThemePreset(
    id: 'default',
    primaryColor: defaultPrimaryColor,
    background: 'solid',
    liquidGlass: LiquidGlassMode.none,
  ),
  ThemePreset(
    id: 'midnight',
    primaryColor: 0xFF38A7FF,
    background: 'nebula',
    liquidGlass: LiquidGlassMode.ultra,
    dark: true,
  ),
  ThemePreset(
    id: 'aurora',
    primaryColor: 0xFF35C8C0,
    background: 'aurora',
    liquidGlass: LiquidGlassMode.standard,
  ),
  ThemePreset(
    id: 'minimal',
    primaryColor: 0xFF475569,
    background: 'solid',
    liquidGlass: LiquidGlassMode.none,
  ),
  ThemePreset(
    id: 'warmGold',
    primaryColor: 0xFFC08A2E,
    background: 'mountains',
    liquidGlass: LiquidGlassMode.standard,
  ),
];

ThemePreset? matchingThemePreset(ThemeProps theme, {required bool desktop}) {
  for (final preset in themePresets) {
    if (preset.matches(theme, desktop: desktop)) return preset;
  }
  return null;
}

ThemeProps applyThemePreset(
  ThemeProps theme,
  ThemePreset preset, {
  required bool desktop,
}) => theme.copyWith(
  primaryColor: preset.primaryColor,
  background: preset.background,
  liquidGlass: desktop ? preset.liquidGlass : theme.liquidGlass,
  followSystemAccent: false,
  themeMode: preset.dark ? ThemeMode.dark : theme.themeMode,
);
