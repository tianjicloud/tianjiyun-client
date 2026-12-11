import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:prism_ui/prism_ui.dart';
import 'fonts.dart';

abstract final class BusinessPalette {
  /// The one colour for a plan's remaining time, wherever it is shown.
  static Color expiryTone(
    ColorScheme scheme, {
    required bool expired,
    required bool due,
    required Color normal,
  }) => expired
      ? scheme.error
      : due
      ? scheme.brightness == Brightness.dark
            ? warningTextDark
            : warningText
      : normal;

  static const blue = Color(0xFF0A55F5);
  static const onBlue = Color(0xFFFFFFFF);
  static const accent = blue;
  static const page = Color(0xFFF2F2F7);
  static const deep = Color(0xFF0E1726);
  static const secondary = Color(0xFF56616F);
  static const sidebarSecondary = Color(0xFF4A5568);
  static const sidebarDarkSecondary = Color(0xFFB9C0E4);
  static const sidebarDarkSelected = Color(0xFFEDF0FF);
  static const sidebarDarkSelectedBackground = Color(0x2E0A55F5);
  static const sidebarDarkSelectedAccent = activeGlyph;
  static const activeGlyph = Color(0xFFAEB9FF);
  static const sidebarDarkBackground = Color(0xFF1A2330);
  static const sidebarDarkMuted = Color(0xFF8E97C4);
  static const sidebarSelection = Color(0xFFFFFFFF);
  static const sidebarSelectionShadow = Color(0x140E1726);
  static const sidebarLight = Color(0xFFF7F8FA);
  static const themePreviewLightBackground = Color(0xFFEEF1F4);
  static const themePreviewLightSidebar = Color(0xFFE1E5EA);
  static const themePreviewLightContent = Color(0xFFFFFFFF);
  static const themePreviewDarkBackground = Color(0xFF0B0F14);
  static const themePreviewDarkSidebar = Color(0xFF131A22);
  static const themePreviewDarkContent = Color(0xFF1A2330);
  static const timelineLine = Color(0xFFD5E1FA);
  static const hintBackground = Color(0xFFF4F8FF);
  static const listSelectionDark = Color(0xFF1E2B3C);
  static const searchStroke = Color(0x120E1726);
  static const searchShadow = Color(0x0A0E1726);
  static const sidebarDarkOverlay = Color(0x8C0A0F2B);
  static const heroChipText = Color(0xFF2D3748);
  static const connectionAppColors = [
    Color(0xFF2878D0),
    Color(0xFF16866A),
    Color(0xFFB45C3D),
    Color(0xFF7358B5),
    Color(0xFF347F91),
    Color(0xFFB74E69),
  ];
  static const connected = Color(0xFF0E8A5F);
  static const connectedText = Color(0xFF0B6E4B);
  static const connectedBackground = Color(0xFFE7F5EF);
  static const connectedTextDark = Color(0xFF5ADBB1);
  static const connectedBackgroundDark = Color(0xFF17352D);
  static const residentialChip = Color(0xFFE6EEFE);
  static const residentialChipText = Color(0xFF0842C2);
  static const secondaryButtonTop = Color(0xFFFFFFFF);
  static const secondaryButtonBottom = Color(0xFFF6F7F9);
  static const secondaryButtonDarkTop = Color(0xFF27313E);
  static const secondaryButtonDarkBottom = Color(0xFF1A2330);
  static const secondaryButtonStroke = Color(0x240E1726);
  static const secondaryButtonDarkStroke = Color(0x407E8A98);
  static const warning = Color(0xFFA15C00);
  static const exitWarningDark = Color(0xFFF2B44C);
  static const exitWarningInk = Color(0xFF241700);
  static const exitWarningGradientStart = Color(0xFFF7C66A);
  static const exitWarningGradientEnd = Color(0xFFF2B44C);
  static const exitBannerLight = Color(0xFFFFF8EC);
  static const exitBannerDark = Color(0xFF2A2111);
  static const exitBannerStrokeLight = Color(0x40A15C00);
  static const exitBannerStrokeDark = Color(0x59F2B44C);
  static const warningBackground = Color(0xFFFDF1E3);
  static const warningText = Color(0xFF8A4B00);
  static const warningTextDark = Color(0xFFFFCB75);
  static const warningBackgroundDark = Color(0xFF382B19);
  static const expiryBackground = Color(0xFFFFF8EC);
  static const expiryBorder = Color(0xFFF3D9A8);
  static const expiryText = Color(0xFF5C3A00);
  static const expiryBackgroundDark = Color(0xFF30281D);
  static const expiryBorderDark = Color(0xFF55432B);
  static const expiryTextDark = Color(0xFFF0D3A2);
  static const disconnected = Color(0xFF8A94A3);
  static const disconnectedBackground = Color(0xFFEEF1F4);
  static const disconnectedDark = Color(0xFFAAB4C2);
  static const disconnectedBackgroundDark = Color(0xFF242B34);
  static const idleOrbitPlate = Color(0x0A768096);
  static const idleOrbitPlateDark = Color(0x0A768096);
  static const dockLight = Color(0xFFFFFFFF);
  static const dockDark = Color(0xFF131921);
  static const noticeDark = Color(0xFF1C2430);
  static const error = Color(0xFFB42335);
  static const errorBackground = Color(0xFFFCEBED);
  static const errorBackgroundDark = Color(0xFF362126);
  static const errorTextDark = Color(0xFFFF8E98);
  static const errorCodeBackground = Color(0xFFF7F8FA);
  static const errorCodeBackgroundDark = Color(0xFF131A22);
  static const cardRadius = 18.0;
  static const buttonRadius = 16.0;
  static LinearGradient gradient(ColorScheme scheme) => LinearGradient(
    colors: [Color.lerp(scheme.primary, Colors.white, 0.12)!, scheme.primary],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );
  static const navSelection = LinearGradient(
    colors: [Color(0xFFE6EEFE), Color(0xFFE6EEFE)],
  );

  static Color connectedContainerFor(Brightness brightness) =>
      brightness == Brightness.dark
      ? connectedBackgroundDark
      : connectedBackground;

  static Color connectedForegroundFor(Brightness brightness) =>
      brightness == Brightness.dark ? connectedTextDark : connectedText;

  /// The success foreground, named for a state rather than a connection.
  static Color okForegroundFor(Brightness brightness) =>
      connectedForegroundFor(brightness);

  static Color warningContainerFor(Brightness brightness) =>
      brightness == Brightness.dark ? warningBackgroundDark : warningBackground;

  static Color warningForegroundFor(Brightness brightness) =>
      brightness == Brightness.dark ? warningTextDark : warningText;

  static Color exitWarningForegroundFor(Brightness brightness) =>
      brightness == Brightness.dark ? exitWarningDark : warning;

  static Color exitBannerBackgroundFor(Brightness brightness) =>
      brightness == Brightness.dark ? exitBannerDark : exitBannerLight;

  static Color exitBannerStrokeFor(Brightness brightness) =>
      brightness == Brightness.dark
      ? exitBannerStrokeDark
      : exitBannerStrokeLight;

  static Color expiryContainerFor(Brightness brightness) =>
      brightness == Brightness.dark ? expiryBackgroundDark : expiryBackground;

  static Color expiryBorderFor(Brightness brightness) =>
      brightness == Brightness.dark ? expiryBorderDark : expiryBorder;

  static Color expiryForegroundFor(Brightness brightness) =>
      brightness == Brightness.dark ? expiryTextDark : expiryText;

  static Color customEditorCardFor(Brightness brightness) =>
      brightness == Brightness.dark
      ? themePreviewDarkContent
      : themePreviewLightContent;

  static Color disconnectedContainerFor(Brightness brightness) =>
      brightness == Brightness.dark
      ? disconnectedBackgroundDark
      : disconnectedBackground;

  static Color disconnectedForegroundFor(Brightness brightness) =>
      brightness == Brightness.dark ? disconnectedDark : disconnected;

  static Color errorBackgroundFor(Brightness brightness) =>
      brightness == Brightness.dark ? errorBackgroundDark : errorBackground;

  static Color errorForegroundFor(Brightness brightness) =>
      brightness == Brightness.dark ? errorTextDark : error;

  static Color errorCodeBackgroundFor(Brightness brightness) =>
      brightness == Brightness.dark
      ? errorCodeBackgroundDark
      : errorCodeBackground;

  static Color secondaryFor(Brightness brightness) =>
      brightness == Brightness.dark ? sidebarDarkSecondary : secondary;

  static Color idleOrbitPlateFor(Brightness brightness) =>
      brightness == Brightness.dark ? idleOrbitPlateDark : idleOrbitPlate;
}

const _minPrimaryContrast = 4.5;
const _contrastLight = Color(0xFFFFFFFF);
const _contrastDark = Color(0xFF000000);

double _relativeLuminance(Color color) {
  final argb = color.toARGB32();
  double channel(int value) {
    final v = value / 255;
    return v <= 0.03928
        ? v / 12.92
        : math.pow((v + 0.055) / 1.055, 2.4).toDouble();
  }

  return 0.2126 * channel((argb >> 16) & 0xFF) +
      0.7152 * channel((argb >> 8) & 0xFF) +
      0.0722 * channel(argb & 0xFF);
}

double contrastRatio(Color a, Color b) {
  final la = _relativeLuminance(a);
  final lb = _relativeLuminance(b);
  final lighter = math.max(la, lb);
  final darker = math.min(la, lb);
  return (lighter + 0.05) / (darker + 0.05);
}

/// The readable label color for [primary], keeping buttons at 4.5:1 or more.
Color onPrimaryFor(Color primary) {
  final light = contrastRatio(primary, _contrastLight);
  final dark = contrastRatio(primary, _contrastDark);
  if (light >= _minPrimaryContrast && light >= dark) {
    return _contrastLight;
  }
  if (dark >= _minPrimaryContrast) {
    return _contrastDark;
  }
  return light >= dark ? _contrastLight : _contrastDark;
}

/// White stays the label of any accent it nearly reads on, an orange included;
/// below this, deepening would turn a yellow into a brown.
const _minWhiteContrast = 2.75;

/// Every accent ends with a label a filled button can read. A saturated accent
/// keeps a white label and deepens just enough for it, since black on red or
/// blue looks like a mistake; only a light accent, a yellow or a pastel, takes
/// dark ink, its own hue's where that reads.
ColorScheme readablePrimaryScheme(ColorScheme scheme) {
  var primary = scheme.primary;
  if (contrastRatio(primary, _contrastLight) < _minWhiteContrast) {
    final ink = scheme.onPrimary;
    return scheme.copyWith(
      onPrimary: contrastRatio(primary, ink) >= _minPrimaryContrast
          ? ink
          : onPrimaryFor(primary),
    );
  }
  for (
    var step = 1;
    contrastRatio(primary, _contrastLight) < _minPrimaryContrast;
    step++
  ) {
    primary = Color.lerp(scheme.primary, _contrastDark, step / 100)!;
  }
  return scheme.copyWith(
    primary: primary,
    onPrimary: _contrastLight,
    surfaceTint: primary,
  );
}

/// The accent at the weight of a selected row or chip. Dark surfaces need more
/// of it to read as a step from the card.
Color accentSoftOf(ColorScheme scheme) => scheme.primary.withValues(
  alpha: scheme.brightness == Brightness.dark ? 0.16 : 0.08,
);

/// The accent as text or a small icon. A fill deep enough for a white label is
/// too dark to read as text on a dark card, so this moves the accent away from
/// the surface until it reads, its own selection tint included.
Color accentInkOf(ColorScheme scheme) {
  final dark = scheme.brightness == Brightness.dark;
  final surface = Color.alphaBlend(
    scheme.primary.withValues(alpha: dark ? 0.2 : 0.12),
    SurfaceLevel.card.colorOf(scheme),
  );
  final away = dark ? _contrastLight : _contrastDark;
  // On a light card the board sets accent text a step deeper than the fill
  // (0842C2 for 0A55F5), which also reads better at small sizes.
  var ink = dark ? scheme.primary : Color.lerp(scheme.primary, away, 0.2)!;
  for (
    var step = 1;
    step <= 100 && contrastRatio(ink, surface) < _minPrimaryContrast;
    step++
  ) {
    ink = Color.lerp(scheme.primary, away, step / 100)!;
  }
  return ink;
}

abstract final class BusinessShadow {
  static BoxShadow selectedLine(Color color) => BoxShadow(
    color: color.withValues(alpha: 0.35),
    offset: const Offset(0, 12),
    blurRadius: (28 / 2 - 0.5) / 0.57735,
    spreadRadius: -12,
  );
}

Color businessDelayColor(ColorScheme colorScheme, int? delay) {
  final brightness = colorScheme.brightness;
  return switch (delay) {
    null => colorScheme.onSurfaceVariant,
    >= 0 && < 150 => BusinessPalette.connectedForegroundFor(brightness),
    >= 150 && < 300 => BusinessPalette.warningForegroundFor(brightness),
    _ => BusinessPalette.errorForegroundFor(brightness),
  };
}

/// The business home's off-scale type roles. The Dynamic Type steps are close but
/// not the design's: its headline IP, 14 dp card titles and 10.5 dp dock
/// labels sit between steps, so they are named here once instead of repeated
/// as bare sizes at call sites.
abstract final class BusinessText {
  static TextStyle dnsDomain(BuildContext context) => AppTextStyle.custom(
    context,
    size: 13.5,
    leading: 18,
    weight: FontWeight.w500,
  ).toJetBrainsMono;

  static TextStyle dnsPreviewTitle(BuildContext context) => AppTextStyle.custom(
    context,
    size: 13,
    leading: 18,
    weight: FontWeight.w700,
  );

  static const _tabular = [FontFeature.tabularFigures()];

  static TextStyle errorTitle(BuildContext context) => AppTextStyle.custom(
    context,
    size: 20,
    leading: 26,
    weight: FontWeight.w700,
  );

  static TextStyle errorBody(BuildContext context) =>
      AppTextStyle.custom(context, size: 14, leading: 20);

  static TextStyle errorStep(BuildContext context) =>
      AppTextStyle.custom(context, size: 13, leading: 18);

  static TextStyle errorCode(BuildContext context) =>
      AppTextStyle.custom(context, size: 11, leading: 16).toJetBrainsMono;

  static TextStyle pageTitle(BuildContext context) => AppTextStyle.custom(
    context,
    size: 22,
    leading: 28,
    weight: FontWeight.w700,
  ).copyWith(letterSpacing: 0.5);

  static TextStyle customEditorTitle(BuildContext context) =>
      AppTextStyle.custom(
        context,
        size: 18,
        leading: 22,
        weight: FontWeight.w700,
      );

  static TextStyle customEditorTab(
    BuildContext context, {
    required bool selected,
  }) => AppTextStyle.custom(
    context,
    size: 13,
    leading: 18,
    weight: selected ? FontWeight.w600 : FontWeight.w400,
  );

  static TextStyle heroIp(BuildContext context, {required double size}) =>
      AppTextStyle.custom(
        context,
        size: math.min(size, 46),
        leading: math.min(size, 46),
        weight: FontWeight.w600,
      ).copyWith(letterSpacing: 0, fontFeatures: _tabular);

  static TextStyle heroFallbackLabel(
    BuildContext context, {
    required double size,
    required double leading,
  }) => AppTextStyle.custom(
    context,
    size: size,
    leading: leading,
    weight: FontWeight.w600,
  ).copyWith(letterSpacing: 0, fontFeatures: _tabular);

  static TextStyle heroStatus(BuildContext context) => AppTextStyle.custom(
    context,
    size: 12,
    leading: 16,
    weight: FontWeight.w500,
  );

  static TextStyle heroSpeed(BuildContext context) => AppTextStyle.custom(
    context,
    size: 20,
    leading: 24,
    weight: FontWeight.w600,
  ).copyWith(fontFeatures: _tabular);

  static TextStyle countryCode(BuildContext context) => AppTextStyle.custom(
    context,
    size: 11,
    leading: 14,
    weight: FontWeight.w600,
  ).toJetBrainsMono;

  static TextStyle proxyProtocol(BuildContext context) => AppTextStyle.custom(
    context,
    size: 11,
    leading: 14,
    weight: FontWeight.w600,
  ).copyWith(color: context.colorScheme.onSurfaceVariant).toJetBrainsMono;

  static TextStyle customRuleContent(BuildContext context) =>
      AppTextStyle.custom(context, size: 13, leading: 18).toJetBrainsMono;

  static TextStyle metaLabel(BuildContext context) =>
      AppTextStyle.custom(context, size: 12, leading: 16);

  static TextStyle systemServiceTitle(BuildContext context) =>
      AppTextStyle.custom(
        context,
        size: 16,
        leading: 22,
        weight: FontWeight.w700,
      );

  static TextStyle logTimestamp(BuildContext context) => AppTextStyle.custom(
    context,
    size: 12,
    leading: 18,
  ).copyWith(color: context.colorScheme.onSurfaceVariant).toJetBrainsMono;

  static TextStyle logLevel(BuildContext context) => AppTextStyle.custom(
    context,
    size: 11,
    leading: 18,
    weight: FontWeight.w700,
  ).toJetBrainsMono;

  static TextStyle logBody(BuildContext context) =>
      AppTextStyle.custom(context, size: 12.5, leading: 18).toJetBrainsMono;

  static TextStyle metaValue(BuildContext context) => AppTextStyle.custom(
    context,
    size: 15,
    leading: 20,
    weight: FontWeight.w600,
  );

  static TextStyle trafficTotal(BuildContext context) => AppTextStyle.custom(
    context,
    size: 22,
    leading: 26,
    weight: FontWeight.w600,
  ).copyWith(fontFeatures: _tabular);

  static TextStyle actionLabel(
    BuildContext context, {
    bool emphasized = false,
  }) => AppTextStyle.custom(
    context,
    size: 13,
    leading: 18,
    weight: emphasized ? FontWeight.w600 : FontWeight.w500,
  );

  static TextStyle connectionPath(
    BuildContext context, {
    bool emphasized = false,
  }) => AppTextStyle.custom(
    context,
    size: 13,
    leading: 18,
    weight: emphasized ? FontWeight.w700 : FontWeight.w500,
  );

  static TextStyle heroMetaValue(BuildContext context) => AppTextStyle.custom(
    context,
    size: 14,
    leading: 18,
    weight: FontWeight.w600,
  ).copyWith(fontFeatures: _tabular);

  static TextStyle cardTitle(BuildContext context, {bool mobile = false}) =>
      AppTextStyle.custom(
        context,
        size: mobile ? 12.5 : 14,
        leading: mobile ? 18 : 20,
        weight: FontWeight.w600,
      );

  static TextStyle subscriptionTitle(BuildContext context) =>
      AppTextStyle.custom(
        context,
        size: 20,
        leading: 24,
        weight: FontWeight.w700,
      );

  static TextStyle mobileSubscriptionTitle(BuildContext context) =>
      AppTextStyle.custom(
        context,
        size: 16,
        leading: 20,
        weight: FontWeight.w700,
      );

  static TextStyle mobileSubscriptionMetric(BuildContext context) =>
      AppTextStyle.custom(
        context,
        size: 28,
        leading: 34,
        weight: FontWeight.w700,
      ).toJetBrainsMono;

  static TextStyle mobileSubscriptionLargeUnit(BuildContext context) =>
      AppTextStyle.custom(
        context,
        size: 28,
        leading: 34,
        weight: FontWeight.w700,
      );

  static TextStyle mobileSubscriptionUnit(BuildContext context) =>
      AppTextStyle.custom(
        context,
        size: 13,
        leading: 18,
        weight: FontWeight.w700,
      );

  static TextStyle subscriptionMetric(BuildContext context) =>
      AppTextStyle.custom(
        context,
        size: 18,
        leading: 22,
        weight: FontWeight.w600,
      ).toJetBrainsMono;

  static TextStyle subscriptionSecondaryValue(BuildContext context) =>
      AppTextStyle.custom(
        context,
        size: 16,
        leading: 20,
        weight: FontWeight.w700,
      );

  static TextStyle cardDelay(BuildContext context) => AppTextStyle.custom(
    context,
    size: 15,
    leading: 18,
    weight: FontWeight.w600,
  ).copyWith(fontFeatures: _tabular);

  static TextStyle linesNodeTitle(
    BuildContext context, {
    required bool emphasized,
  }) => AppTextStyle.custom(
    context,
    size: 15,
    leading: 19,
    weight: emphasized ? FontWeight.w600 : FontWeight.w400,
  );

  static TextStyle inlineIp(BuildContext context) =>
      AppTextStyle.custom(context, size: 12, leading: 16).toJetBrainsMono;

  static TextStyle quickName(
    BuildContext context, {
    bool mobile = false,
    bool compact = false,
  }) => AppTextStyle.custom(
    context,
    size: mobile
        ? 13.5
        : compact
        ? 14
        : 15.5,
    leading: mobile
        ? 18
        : compact
        ? 20
        : 22,
    weight: FontWeight.w600,
  );

  static TextStyle quickDelay(
    BuildContext context, {
    bool mobile = false,
    bool compact = false,
  }) => AppTextStyle.custom(
    context,
    size: mobile
        ? 16
        : compact
        ? 17
        : 19,
    leading: mobile
        ? 20
        : compact
        ? 20
        : 24,
    weight: FontWeight.w800,
  ).copyWith(fontFeatures: _tabular);

  static TextStyle quickUnit(
    BuildContext context, {
    bool mobile = false,
    bool compact = false,
  }) => AppTextStyle.custom(
    context,
    size: mobile || compact ? 10 : 11,
    leading: mobile || compact ? 12 : 14,
  ).copyWith(fontFeatures: _tabular);

  static TextStyle quickMetaCompact(BuildContext context) =>
      AppTextStyle.custom(context, size: 11.5, leading: 15);

  static TextStyle quickMeta(BuildContext context) =>
      AppTextStyle.custom(context, size: 12.5, leading: 17);

  static TextStyle quickMetaMobile(BuildContext context) =>
      AppTextStyle.custom(context, size: 11.5, leading: 16);

  static TextStyle dataBig(BuildContext context, {bool mobile = false}) =>
      AppTextStyle.custom(
        context,
        size: mobile ? 23 : 30,
        leading: mobile ? 28 : 36,
        weight: FontWeight.w700,
      ).copyWith(fontFeatures: _tabular);

  static TextStyle dataBigUnit(BuildContext context, {bool mobile = false}) =>
      AppTextStyle.custom(
        context,
        size: mobile ? 13 : 15,
        leading: 20,
      ).copyWith(fontFeatures: _tabular);

  static TextStyle residentialExit(
    BuildContext context, {
    bool mobile = false,
  }) => AppTextStyle.custom(
    context,
    size: mobile ? 18 : 22,
    leading: mobile ? 24 : 28,
    weight: FontWeight.w700,
  );

  static TextStyle dataBody(BuildContext context, {bool mobile = false}) =>
      AppTextStyle.custom(
        context,
        size: mobile ? 11.5 : 12.5,
        leading: mobile ? 18 : 20,
      );

  static TextStyle notice(BuildContext context) => AppTextStyle.custom(
    context,
    size: 12,
    leading: 16,
    weight: FontWeight.w500,
  );

  static TextStyle sidebarBrand(BuildContext context) => AppTextStyle.custom(
    context,
    size: 17,
    leading: 22,
    weight: FontWeight.w700,
  ).copyWith(letterSpacing: 0.5);

  static TextStyle sidebarTagline(BuildContext context) =>
      AppTextStyle.custom(context, size: 11, leading: 14);

  static TextStyle sidebarNav(BuildContext context, {bool selected = false}) =>
      AppTextStyle.custom(
        context,
        size: 14,
        leading: 20,
        weight: selected ? FontWeight.w600 : FontWeight.w400,
      );

  static TextStyle sidebarAccount(BuildContext context) => AppTextStyle.custom(
    context,
    size: 13,
    leading: 18,
    weight: FontWeight.w600,
  );

  static TextStyle sidebarAccountSub(BuildContext context) =>
      AppTextStyle.custom(context, size: 11.5, leading: 16);

  static TextStyle dockLabel(BuildContext context, {bool selected = false}) =>
      AppTextStyle.custom(
        context,
        size: 11.5,
        leading: 14,
        weight: selected ? FontWeight.w600 : FontWeight.w500,
      );

  static TextStyle mobileMetric(BuildContext context) => AppTextStyle.custom(
    context,
    size: 15,
    leading: 20,
    weight: FontWeight.w600,
  ).copyWith(fontFeatures: _tabular);

  static TextStyle diagnosticsCount(
    BuildContext context, {
    required bool mobile,
  }) => AppTextStyle.custom(
    context,
    size: mobile ? 22 : 20,
    leading: mobile ? 28 : 24,
    weight: FontWeight.w700,
  ).copyWith(fontFeatures: _tabular);

  static TextStyle diagnosticsCountLabel(
    BuildContext context, {
    required bool mobile,
  }) => AppTextStyle.custom(
    context,
    size: mobile ? 13 : 12,
    leading: mobile ? 18 : 16,
  );

  static TextStyle diagnosticsCheckTitle(
    BuildContext context, {
    required bool mobile,
  }) => AppTextStyle.custom(
    context,
    size: mobile ? 15 : 13,
    leading: mobile ? 20 : 18,
  );

  static TextStyle quickLineDelay(BuildContext context) => AppTextStyle.custom(
    context,
    size: 12,
    leading: 16,
  ).copyWith(fontFeatures: _tabular);

  static TextStyle quickSectionTitle(BuildContext context) =>
      AppTextStyle.custom(
        context,
        size: 15,
        leading: 20,
        weight: FontWeight.w700,
      );

  static TextStyle mobileMetricLabel(BuildContext context) =>
      AppTextStyle.custom(context, size: 12, leading: 16);

  static TextStyle mobileCardHeading(BuildContext context) =>
      AppTextStyle.custom(context, size: 12, leading: 16);

  static TextStyle mobileCardValue(BuildContext context) => AppTextStyle.custom(
    context,
    size: 13,
    leading: 18,
    weight: FontWeight.w600,
  );

  static TextStyle mobileUsageValue(BuildContext context) =>
      AppTextStyle.custom(
        context,
        size: 18,
        leading: 22,
        weight: FontWeight.w700,
      ).copyWith(fontFeatures: _tabular);

  static TextStyle mobileUsageUnit(BuildContext context) => AppTextStyle.custom(
    context,
    size: 12,
    leading: 16,
    weight: FontWeight.w600,
  );

  static TextStyle controlLabel(BuildContext context) =>
      AppTextStyle.custom(context, size: 12, leading: 16);

  static TextStyle sceneNote(BuildContext context) =>
      AppTextStyle.custom(context, size: 12.5, leading: 18);

  static TextStyle toggleTitle(BuildContext context) => AppTextStyle.custom(
    context,
    size: 13.5,
    leading: 18,
    weight: FontWeight.w600,
  );

  static TextStyle toggleSub(BuildContext context) =>
      AppTextStyle.custom(context, size: 11, leading: 15);

  static TextStyle segment(BuildContext context, {bool mobile = false}) =>
      AppTextStyle.custom(
        context,
        size: mobile ? 12.5 : 13.5,
        leading: mobile ? 17 : 18,
        weight: FontWeight.w600,
      );

  static TextStyle startLabel(
    BuildContext context, {
    bool emphasized = false,
  }) => AppTextStyle.custom(
    context,
    size: 13,
    leading: 18,
    weight: emphasized ? FontWeight.w600 : FontWeight.w500,
  );
}

/// The design's per-surface corner values, which one card token cannot carry.
abstract final class BusinessRadius {
  static const linesDesktop = 18.0;
  static const code = 5.0;
  static const brandMobile = 6.0;
  static const heroDesktop = 18.0;
  static const heroMobile = 18.0;
  static const sceneDesktop = 16.0;
  static const sceneMobile = 16.0;
  static const quickDesktop = 16.0;
  static const quickMobile = 16.0;
  static const dataDesktop = 18.0;
  static const dataMobile = 16.0;
  static const control = 16.0;
  static const metricMobile = 16.0;
  static const navItem = 10.0;
  static const account = 14.0;
  static const dock = 24.0;
}
