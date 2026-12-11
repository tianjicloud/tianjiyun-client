import 'package:fl_clash/ui/business_style.dart';
import 'package:flutter/widgets.dart';
import 'package:prism_ui/context.dart';

/// Every duration, curve, size and color a feedback animation uses. The shared
/// components read only from here, so one feedback type looks the same
/// everywhere and a platform difference has one place to live.
abstract final class FeedbackTokens {
  static const state = Duration(milliseconds: 200);
  static const checkDraw = Duration(milliseconds: 350);
  static const checkHold = Duration(milliseconds: 1200);
  static const busyMin = Duration(milliseconds: 500);
  static const resultHold = Duration(milliseconds: 1100);
  static const boltLoop = Duration(milliseconds: 1000);
  static const numberRoll = Duration(milliseconds: 260);
  static const settle = Duration(milliseconds: 160);

  static const curve = Curves.easeOutCubic;
  static const checkCurve = Curves.easeOutCubic;
  static const numberCurve = Curves.easeOutCubic;
  static const boltCurve = Curves.easeInOut;

  static const checkSize = 20.0;
  static const checkStroke = 2.0;
  static const boltSize = 18.0;
  static const boltLift = 0.14;
  static const boltDip = 0.06;
  static const numberSlide = 8.0;

  static Duration of(BuildContext context, Duration duration) =>
      context.motionDuration(duration);

  static Color success(BuildContext context) =>
      BusinessPalette.connectedForegroundFor(context.colorScheme.brightness);

  static Color failure(BuildContext context) =>
      BusinessPalette.errorForegroundFor(context.colorScheme.brightness);
}
