import 'package:flutter/widgets.dart';
import 'package:prism_ui/prism_ui.dart';

abstract final class TjSpace {
  static const contentMaxWidth = 680.0;
  static const xxs = 4.0;
  static const xs = 8.0;
  static const sm = 12.0;
  static const md = 16.0;
  static const lg = 20.0;
  static const xl = 24.0;
  static const xxl = 32.0;

  /// The phone page's left and right margin. A page header's back button and
  /// its body cards both start here.
  static const pageInset = 12.0;

  static double pageGutter(BuildContext context) =>
      context.isMobileView ? 20 : 32;
}

abstract final class TjText {
  static TextStyle display(BuildContext context) => _style(
    context,
    size: 34,
    leading: 40,
    weight: FontWeight.w600,
  ).copyWith(color: context.colorScheme.onSurface);

  static TextStyle title1(BuildContext context) => _style(
    context,
    size: 26,
    leading: 32,
    weight: FontWeight.w700,
  ).copyWith(color: context.colorScheme.onSurface);

  /// A desktop content page's title, and a desktop subpage's "crumb / title"
  /// bar: 22/700.
  static TextStyle desktopTitle(BuildContext context) => _style(
    context,
    size: 22,
    leading: 28,
    weight: FontWeight.w700,
  ).copyWith(color: context.colorScheme.onSurface);

  static TextStyle title2(BuildContext context) => _style(
    context,
    size: 17,
    leading: 22,
    weight: FontWeight.w600,
  ).copyWith(color: context.colorScheme.onSurface);

  static TextStyle title2Strong(BuildContext context) => _style(
    context,
    size: 17,
    leading: 22,
    weight: FontWeight.w700,
  ).copyWith(color: context.colorScheme.onSurface);

  /// The title of a phone sheet that carries a done action beside it.
  static TextStyle sheetTitle(BuildContext context) => _style(
    context,
    size: 18,
    leading: 23,
    weight: FontWeight.w700,
  ).copyWith(color: context.colorScheme.onSurface);

  static TextStyle bodyBold(BuildContext context) => _style(
    context,
    size: 16,
    leading: 22,
    weight: FontWeight.w700,
  ).copyWith(color: context.colorScheme.onSurface);

  static TextStyle footnoteBold(BuildContext context) => _style(
    context,
    size: 13,
    leading: 18,
    weight: FontWeight.w700,
  ).copyWith(color: context.colorScheme.onSurface);

  static TextStyle body(BuildContext context) => _style(
    context,
    size: 16,
    leading: 22,
  ).copyWith(color: context.colorScheme.onSurface);

  static TextStyle subheadline(BuildContext context) => _style(
    context,
    size: 15,
    leading: 22,
  ).copyWith(color: context.colorScheme.onSurfaceVariant);

  static TextStyle action(BuildContext context) => _style(
    context,
    size: 14,
    leading: 20,
  ).copyWith(color: context.colorScheme.onSurface);

  static TextStyle bodyStrong(BuildContext context) => _style(
    context,
    size: 16,
    leading: 22,
    weight: FontWeight.w600,
  ).copyWith(color: context.colorScheme.onSurface);

  static TextStyle footnote(BuildContext context) => _style(
    context,
    size: 13,
    leading: 18,
  ).copyWith(color: context.colorScheme.onSurfaceVariant);

  static TextStyle footnoteStrong(BuildContext context) => _style(
    context,
    size: 13,
    leading: 18,
    weight: FontWeight.w600,
  ).copyWith(color: context.colorScheme.onSurface);

  static TextStyle micro(BuildContext context) => _style(
    context,
    size: 11,
    leading: 14,
  ).copyWith(color: context.colorScheme.onSurfaceVariant);

  /// [micro] at 600, for a figure that reads at a glance, such as a delay.
  static TextStyle microStrong(BuildContext context) => _style(
    context,
    size: 11,
    leading: 14,
    weight: FontWeight.w600,
  ).copyWith(color: context.colorScheme.onSurfaceVariant);

  static TextStyle caption(BuildContext context) => _style(
    context,
    size: 12,
    leading: 16,
    weight: FontWeight.w500,
  ).copyWith(color: context.colorScheme.onSurfaceVariant);

  /// [caption] at regular weight, for the quiet notes beside a section title.
  static TextStyle captionRegular(BuildContext context) => _style(
    context,
    size: 12,
    leading: 16,
  ).copyWith(color: context.colorScheme.onSurfaceVariant);

  static TextStyle captionStrong(BuildContext context) => _style(
    context,
    size: 12,
    leading: 16,
    weight: FontWeight.w600,
  ).copyWith(color: context.colorScheme.onSurfaceVariant);

  static TextStyle subheadlineStrong(BuildContext context) => _style(
    context,
    size: 15,
    leading: 20,
    weight: FontWeight.w600,
  ).copyWith(color: context.colorScheme.onSurface);

  static TextStyle bodySmall(BuildContext context) => _style(
    context,
    size: 14,
    leading: 21,
  ).copyWith(color: context.colorScheme.onSurface);

  static TextStyle bodySmallStrong(BuildContext context) => _style(
    context,
    size: 14,
    leading: 21,
    weight: FontWeight.w600,
  ).copyWith(color: context.colorScheme.onSurface);

  static TextStyle title3(BuildContext context) => _style(
    context,
    size: 20,
    leading: 25,
    weight: FontWeight.w700,
  ).copyWith(color: context.colorScheme.onSurface);

  static TextStyle codeLarge(BuildContext context) => _style(
    context,
    size: 26,
    leading: 32,
    weight: FontWeight.w700,
  ).copyWith(color: context.colorScheme.onSurface, letterSpacing: 2);

  /// What is typed in a field; the field's hint takes it in the secondary
  /// colour.
  static TextStyle field(BuildContext context) => _style(
    context,
    size: 15,
    leading: 22,
  ).copyWith(color: context.colorScheme.onSurface);

  /// A list row's title: 15, one step under [body].
  static TextStyle rowTitle(BuildContext context) => _style(
    context,
    size: 15,
    leading: 22,
  ).copyWith(color: context.colorScheme.onSurface);

  /// A list row's second line: 12 on a 16 line.
  static TextStyle rowSubtitle(BuildContext context) => _style(
    context,
    size: 12,
    leading: 16,
  ).copyWith(color: context.colorScheme.onSurfaceVariant);

  /// What a row shows at its end before the chevron.
  static TextStyle rowValue(BuildContext context) => _style(
    context,
    size: 14,
    leading: 20,
  ).copyWith(color: context.colorScheme.onSurfaceVariant);

  /// An action at the end of a row, such as the switch-back link.
  static TextStyle rowAction(BuildContext context) => _style(
    context,
    size: 14,
    leading: 20,
    weight: FontWeight.w600,
  ).copyWith(color: context.colorScheme.onSurface);

  static TextStyle number(TextStyle style) =>
      style.copyWith(fontFeatures: const [FontFeature.tabularFigures()]);

  static TextStyle _style(
    BuildContext context, {
    required double size,
    required double leading,
    FontWeight weight = FontWeight.w400,
  }) => AppTextStyle.custom(
    context,
    size: size,
    leading: leading,
    weight: weight,
  );
}

abstract final class TjRadius {
  static const card = AppCorner.lg;
  static const highlight = 14.0;

  /// How far a row's fill sits inside its card, and the corner that keeps it
  /// concentric with the card's.
  static const rowInset = 4.0;
  static const row = card - rowInset;
  static const button = 14.0;
  static const chip = AppCorner.sm;
  static const field = 12.0;

  static const cardShape = AppShape.lg;
  static const chipShape = AppShape.sm;

  static RoundedSuperellipseBorder get highlightShape =>
      AppShape.all(highlight);

  static RoundedSuperellipseBorder get rowShape => AppShape.all(row);

  static RoundedSuperellipseBorder get buttonShape => AppShape.all(button);

  static RoundedSuperellipseBorder get fieldShape => AppShape.all(field);
}

/// Depth for what rests on a page. Light mode casts a contact shadow and a soft
/// ambient one over a faint edge; a shadow does not show on a dark page, so
/// dark mode lights the edge instead.
abstract final class TjElevation {
  static List<BoxShadow> card(BuildContext context) =>
      _dark(context) ? _cardDark : _cardLight;

  /// The edge of [card] alone, for what repeats down a scrolling list: a blur
  /// for each item costs raster time on every frame.
  static List<BoxShadow> edge(BuildContext context) =>
      _dark(context) ? _cardDark : _edgeLight;

  /// [edge] with a shadow below only, for the end of a card that runs through
  /// a list: one that showed at the sides would stop short at the row above.
  static List<BoxShadow> runEnd(BuildContext context) =>
      _dark(context) ? _cardDark : _runEndLight;

  /// A small raised control: a selected segment, a chip, a secondary button.
  static List<BoxShadow> control(BuildContext context) =>
      _dark(context) ? _controlDark : _controlLight;

  /// The glow under the one filled action of a page.
  static List<BoxShadow> accent(Color color) => [
    BoxShadow(
      color: color.withValues(alpha: 0.28),
      offset: const Offset(0, 4),
      blurRadius: 12,
      spreadRadius: -4,
    ),
  ];

  static bool _dark(BuildContext context) =>
      context.colorScheme.brightness == Brightness.dark;

  static const _edgeLight = [
    BoxShadow(color: Color(0x0D0E1726), spreadRadius: 0.5),
  ];

  static const _cardLight = [
    ..._edgeLight,
    BoxShadow(color: Color(0x0A0E1726), offset: Offset(0, 1), blurRadius: 2),
    BoxShadow(
      color: Color(0x140E1726),
      offset: Offset(0, 6),
      blurRadius: 18,
      spreadRadius: -8,
    ),
  ];

  static const _runEndLight = [
    ..._edgeLight,
    BoxShadow(
      color: Color(0x1A0E1726),
      offset: Offset(0, 14),
      blurRadius: 14,
      spreadRadius: -16,
    ),
  ];

  static const _cardDark = [
    BoxShadow(color: Color(0x12FFFFFF), spreadRadius: 0.75),
  ];

  static const _controlLight = [
    BoxShadow(color: Color(0x0F0E1726), spreadRadius: 0.5),
    BoxShadow(color: Color(0x1A0E1726), offset: Offset(0, 1), blurRadius: 3),
  ];

  static const _controlDark = [
    BoxShadow(color: Color(0x14FFFFFF), spreadRadius: 0.5),
    BoxShadow(color: Color(0x40000000), offset: Offset(0, 1), blurRadius: 3),
  ];
}

/// One geometry for the alert, the input dialog and the customer dialogs.
abstract final class TjDialog {
  static const corner = AppCorner.alert;
  static const padding = EdgeInsets.fromLTRB(20, 22, 20, 18);
  static const gap = 14.0;
  static const actionHeight = 44.0;
  static const actionGap = 10.0;
  static const width = 330.0;

  static const desktopWidth = 420.0;

  static const screenInset = TjSpace.xl;

  static const shadows = [
    BoxShadow(color: Color(0x40000000), offset: Offset(0, 24), blurRadius: 60),
  ];
}

abstract final class TjMotion {
  static const state = Duration(milliseconds: 200);
  static const curve = Curves.easeOut;

  static Duration stateOf(BuildContext context) =>
      context.motionDuration(state);
}
