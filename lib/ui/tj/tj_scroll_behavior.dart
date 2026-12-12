import 'package:flutter/widgets.dart';
import 'package:prism_ui/scroll_behavior.dart';

/// Keeps the ambient desktop scrollbar inside the content area's right edge.
class TjScrollBehavior extends BaseScrollBehavior {
  const TjScrollBehavior()
    : super(scrollbarPadding: const EdgeInsets.only(right: 4));
}
