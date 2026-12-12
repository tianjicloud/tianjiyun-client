import 'package:flutter/widgets.dart';
import 'package:prism_ui/prism_ui.dart';

/// Copy the quiet components show on their own that [UiLocalizations] does not
/// carry yet. The app implements it alongside its own [UiLocalizations].
abstract interface class TjStrings {
  String get timeout;

  /// The parent a desktop sub page names in its crumb when none is given.
  String get settings;
}

extension TjStringsContext on BuildContext {
  TjStrings get tjStrings => UiLocalizations.of(this) as TjStrings;
}
