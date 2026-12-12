import 'package:fl_clash/core/remote_config/notice_history.dart';
import 'package:fl_clash/providers/providers.dart';
import 'package:fl_clash/views/notice/notice_presenter.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Presents a critical notice's dialog wherever the customer is, once per
/// critical notice in each foreground session. A dismissible one that was
/// acknowledged stays away; one the operator made mandatory comes back when
/// the app returns to the foreground.
class RemoteNoticeGate extends ConsumerStatefulWidget {
  const RemoteNoticeGate({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<RemoteNoticeGate> createState() => _RemoteNoticeGateState();
}

class _RemoteNoticeGateState extends ConsumerState<RemoteNoticeGate>
    with WidgetsBindingObserver {
  final _shownThisSession = <String>{};
  var _presenting = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    switch (state) {
      case AppLifecycleState.paused:
      case AppLifecycleState.hidden:
        _shownThisSession.clear();
      case AppLifecycleState.resumed:
        _maybeShow(ref.read(remoteCriticalNoticeProvider));
      case AppLifecycleState.inactive:
      case AppLifecycleState.detached:
        break;
    }
  }

  void _maybeShow(NoticeRecord? notice) {
    if (notice == null || _presenting) return;
    if (_shownThisSession.contains(notice.id)) return;
    if (notice.dismissible != false && notice.read) return;
    _shownThisSession.add(notice.id);
    _presenting = true;
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) {
        _presenting = false;
        return;
      }
      try {
        await showCriticalNotice(ref, notice);
      } finally {
        _presenting = false;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    _maybeShow(ref.watch(remoteCriticalNoticeProvider));
    return widget.child;
  }
}
