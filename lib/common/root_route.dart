import 'package:fl_clash/common/provider_reader.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/providers/providers.dart';
import 'package:fl_clash/ui/macos_style.dart';
import 'package:fl_clash/views/activity/activity_view.dart';
import 'package:fl_clash/views/diagnostics.dart';
import 'package:flutter/widgets.dart';
import 'package:prism_ui/prism_ui.dart';

enum _RootPage { diagnostics, activity }

_RootPage? _openRootPageKind;
Route<void>? _openRootRoute;

Future<void> _openRootPage(_RootPage kind, Widget page) async {
  if (_openRootPageKind == kind) {
    return;
  }
  final navigator = rootNavigatorKey.currentState;
  final context = rootNavigatorKey.currentContext;
  if (navigator == null || context == null || !context.mounted) {
    return;
  }
  final previous = _openRootRoute;
  _openRootRoute = null;
  _openRootPageKind = kind;
  if (previous != null) {
    navigator.removeRoute(previous);
  }
  final route = MacOSPagedSheetRoute<void>(
    macOS: MacOSStyle.of(context),
    reducedMotion: MediaQuery.disableAnimationsOf(context),
    builder: (_) => page,
  );
  _openRootRoute = route;
  try {
    await navigator.push(route);
  } finally {
    if (identical(_openRootRoute, route)) {
      _openRootRoute = null;
      _openRootPageKind = null;
    }
  }
}

Future<void> openDiagnostics() =>
    _openRootPage(_RootPage.diagnostics, const DiagnosticsView());

Future<void> openActivityLogs(ProviderReader read) {
  read(activityTabProvider.notifier).select(ActivityTab.logs);
  read(currentPageLabelProvider.notifier).toPage(PageLabel.tools);
  return _openRootPage(_RootPage.activity, const ActivityView());
}
