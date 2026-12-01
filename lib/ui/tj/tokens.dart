import 'package:flutter/widgets.dart';
import 'package:prism_ui/prism_ui.dart';

abstract final class TjSpace {
  static const xxs = 4.0;
  static const xs = 8.0;
  static const sm = 12.0;
  static const md = 16.0;
  static const lg = 20.0;
  static const xl = 24.0;
  static const xxl = 32.0;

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

  static TextStyle title2(BuildContext context) => _style(
    context,
    size: 17,
    leading: 22,
    weight: FontWeight.w600,
  ).copyWith(color: context.colorScheme.onSurface);

  static TextStyle body(BuildContext context) => _style(
    context,
    size: 16,
    leading: 22,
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

  static TextStyle caption(BuildContext context) => _style(
    context,
    size: 12,
    leading: 16,
    weight: FontWeight.w500,
  ).copyWith(color: context.colorScheme.onSurfaceVariant);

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
  static const button = 14.0;
  static const chip = AppCorner.sm;
  static const field = 12.0;

  static const cardShape = AppShape.lg;
  static const chipShape = AppShape.sm;

  static RoundedSuperellipseBorder get highlightShape =>
      AppShape.all(highlight);

  static RoundedSuperellipseBorder get buttonShape => AppShape.all(button);

  static RoundedSuperellipseBorder get fieldShape => AppShape.all(field);
}

abstract final class TjMotion {
  static const state = Duration(milliseconds: 200);
  static const curve = Curves.easeOut;

  static Duration stateOf(BuildContext context) =>
      context.motionDuration(state);
}
