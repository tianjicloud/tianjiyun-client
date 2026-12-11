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
    required this.sidebarBlur,
  });

  final String id;
  final int primaryColor;
  final ColorStyle colorStyle;
  final String background;
  final LiquidGlassMode liquidGlass;
  final bool sidebarBlur;

  bool matches(ThemeProps theme, {required bool desktop}) =>
      (theme.primaryColor ?? defaultPrimaryColor) == primaryColor &&
      theme.colorStyle == colorStyle &&
      theme.background == background &&
      theme.sidebarBlur == sidebarBlur &&
      !theme.followSunriseSunset &&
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
    sidebarBlur: false,
  ),
  ThemePreset(
    id: 'midnight',
    primaryColor: 0xFF38A7FF,
    colorStyle: ColorStyle.vivid,
    background: 'starfield',
    liquidGlass: LiquidGlassMode.ultra,
    sidebarBlur: true,
  ),
  ThemePreset(
    id: 'aurora',
    primaryColor: 0xFF35D0C6,
    colorStyle: ColorStyle.vivid,
    background: 'aurora',
    liquidGlass: LiquidGlassMode.standard,
    sidebarBlur: true,
  ),
  ThemePreset(
    id: 'minimal',
    primaryColor: 0xFF475569,
    colorStyle: ColorStyle.soft,
    background: 'solid',
    liquidGlass: LiquidGlassMode.none,
    sidebarBlur: false,
  ),
  ThemePreset(
    id: 'warmGold',
    primaryColor: 0xFFD29A3A,
    colorStyle: ColorStyle.vivid,
    background: 'gold',
    liquidGlass: LiquidGlassMode.standard,
    sidebarBlur: true,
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
  customBackgroundId: null,
  followSunriseSunset: false,
  liquidGlass: desktop ? preset.liquidGlass : theme.liquidGlass,
  sidebarBlur: preset.sidebarBlur,
  followSystemAccent: false,
);

SavedThemeProps saveThemeProps(
  ThemeProps theme, {
  required String id,
  required String name,
}) => SavedThemeProps(
  id: id,
  name: name,
  primaryColor: theme.primaryColor ?? defaultPrimaryColor,
  background: theme.background,
  customBackgroundOverlay: theme.customBackgroundOverlay,
  customBackgroundId: theme.background == 'custom' ? id : null,
);

bool matchesSavedTheme(SavedThemeProps saved, ThemeProps theme) =>
    (theme.primaryColor ?? defaultPrimaryColor) == saved.primaryColor &&
    theme.background == saved.background &&
    (saved.background != 'custom' ||
        theme.customBackgroundOverlay == saved.customBackgroundOverlay) &&
    (saved.background != 'custom' ||
        theme.customBackgroundId == saved.customBackgroundId);

ThemeProps applySavedTheme(ThemeProps theme, SavedThemeProps saved) =>
    theme.copyWith(
      primaryColor: saved.primaryColor,
      background: saved.background,
      customBackgroundOverlay: saved.customBackgroundOverlay,
      customBackgroundId: saved.customBackgroundId,
    );
