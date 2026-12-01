import 'package:fl_clash/providers/providers.dart';
import 'package:fl_clash/state.dart';
import 'package:fl_clash/views/remote/remote_update_required.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Pushes the blocking update page onto the root navigator when the remote
/// minimum version moves above this build, and takes it away if it later
/// clears. The page itself refuses to pop.
class RemoteUpdateGuard extends ConsumerStatefulWidget {
  const RemoteUpdateGuard({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<RemoteUpdateGuard> createState() => _RemoteUpdateGuardState();
}

class _RemoteUpdateGuardState extends ConsumerState<RemoteUpdateGuard> {
  bool _showing = false;

  void _sync(bool required) {
    final navigator = globalState.navigatorKey.currentState;
    if (navigator == null) return;
    if (required && !_showing) {
      _showing = true;
      navigator.push(
        PageRouteBuilder<void>(
          opaque: true,
          barrierDismissible: false,
          pageBuilder: (_, _, _) => const RemoteUpdateRequiredPage(),
        ),
      );
    } else if (!required && _showing) {
      _showing = false;
      navigator.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final required = ref.watch(remoteUpdateRequiredProvider);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _sync(required);
    });
    return widget.child;
  }
}
