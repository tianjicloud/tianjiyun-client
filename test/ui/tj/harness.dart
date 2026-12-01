import 'package:fl_clash/common/app_localizations.dart';
import 'package:fl_clash/l10n/l10n.dart';
import 'package:fl_clash/ui/business_style.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:prism_ui/prism_ui.dart';

Widget tjHarness(
  Widget child, {
  Brightness brightness = Brightness.light,
  bool mobile = true,
  double width = 390,
}) {
  final size = Size(width, 2000);
  return ViewScope(
    size: size,
    isMobile: mobile,
    child: Localizations(
      locale: const Locale('en'),
      delegates: const [
        AppLocalizations.delegate,
        AppUiLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ],
      child: Theme(
        data: ThemeData(
          platform: TargetPlatform.iOS,
          colorScheme: seededColorScheme(
            seedColor: BusinessPalette.blue,
            brightness: brightness,
          ),
        ),
        child: MediaQuery(
          data: MediaQueryData(size: size, devicePixelRatio: 1),
          child: Directionality(textDirection: TextDirection.ltr, child: child),
        ),
      ),
    ),
  );
}
