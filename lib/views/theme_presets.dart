import 'package:fl_clash/common/constant.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/models/models.dart';
import 'package:prism_ui/prism_ui.dart' show ColorStyle;

class ThemePreset {
  const ThemePreset({
    required this.id,
    required this.primaryColor,
    required this.colorStyle,
    required this.background,
    required this.liquidGlass,
  });

  final String id;
  final int primaryColor;
  final ColorStyle colorStyle;
  final String background;
  final LiquidGlassMode liquidGlass;

  bool matches(ThemeProps theme, {required bool desktop}) =>
      (theme.primaryColor ?? defaultPrimaryColor) == primaryColor &&
      theme.colorStyle == colorStyle &&
      theme.background == background &&
      (!desktop || theme.liquidGlass == liquidGlass) &&
      !theme.followSystemAccent;
}

const themePresets = [
  ThemePreset(
    id: 'default',
    primaryColor: defaultPrimaryColor,
    colorStyle: ColorStyle.vivid,
    background: 'solid',
    liquidGlass: LiquidGlassMode.none,
  ),
  ThemePreset(
    id: 'midnight',
    primaryColor: 0xFF38A7FF,
    colorStyle: ColorStyle.vivid,
    background: 'nebula',
    liquidGlass: LiquidGlassMode.ultra,
  ),
  ThemePreset(
    id: 'aurora',
    primaryColor: 0xFF35C8C0,
    colorStyle: ColorStyle.vivid,
    background: 'aurora',
    liquidGlass: LiquidGlassMode.standard,
  ),
  ThemePreset(
    id: 'minimal',
    primaryColor: 0xFF475569,
    colorStyle: ColorStyle.soft,
    background: 'solid',
    liquidGlass: LiquidGlassMode.none,
  ),
  ThemePreset(
    id: 'warmGold',
    primaryColor: 0xFFC08A2E,
    colorStyle: ColorStyle.vivid,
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
  colorStyle: preset.colorStyle,
  background: preset.background,
  liquidGlass: desktop ? preset.liquidGlass : theme.liquidGlass,
  followSystemAccent: false,
);
