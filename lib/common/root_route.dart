import 'package:fl_clash/common/provider_reader.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/providers/providers.dart';
import 'package:fl_clash/ui/macos_style.dart';
import 'package:fl_clash/views/activity/activity_view.dart';
import 'package:fl_clash/views/diagnostics.dart';
import 'package:flutter/widgets.dart';
import 'package:prism_ui/prism_ui.dart';

bool _rootPageOpen = false;

Future<void> _openRootPage(Widget page) async {
  if (_rootPageOpen) {
    return;
  }
  final context = rootNavigatorKey.currentContext;
  if (context == null || !context.mounted) {
    return;
  }
  _rootPageOpen = true;
  try {
    await Navigator.of(context).push(
      MacOSPagedSheetRoute<void>(
        macOS: MacOSStyle.of(context),
        reducedMotion: MediaQuery.disableAnimationsOf(context),
        builder: (_) => page,
      ),
    );
  } finally {
    _rootPageOpen = false;
  }
}

Future<void> openDiagnostics() => _openRootPage(const DiagnosticsView());

Future<void> openActivityLogs(ProviderReader read) {
  read(activityTabProvider.notifier).select(ActivityTab.logs);
  read(currentPageLabelProvider.notifier).toPage(PageLabel.tools);
  return _openRootPage(const ActivityView());
}
