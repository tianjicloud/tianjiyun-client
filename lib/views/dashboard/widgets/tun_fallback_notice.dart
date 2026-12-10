import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/providers/providers.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:prism_ui/banner.dart';

import '../business_exit_warning_banner.dart';

final showTunFallbackNoticeProvider = Provider<bool>(
  (ref) =>
      system.isDesktop &&
      !ref.watch(safeModeProvider) &&
      ref.watch(desktopTakeoverProvider) == DesktopTakeover.tun &&
      ref.watch(systemProxyActiveProvider),
);

class TunFallbackNotice extends ConsumerWidget {
  const TunFallbackNotice({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final failed =
        !ref.watch(tunAwaitingAuthorizationProvider) &&
        ref.watch(tunStartFailedProvider);
    final active = ref.watch(isStartProvider) && !ref.watch(suspendProvider);
    final pending =
        ref.watch(authorizedTunEnableProvider) ==
        TunAuthorizationState.unauthorized;
    return BusinessExitWarningBanner(
      kind: failed
          ? BusinessExitWarningKind.tunStartFailed
          : BusinessExitWarningKind.tunUnauthorized,
      usingSystemProxy: active,
      onAuthorize: pending
          ? null
          : () async {
              try {
                await ref.read(setupActionProvider.notifier).retryTun();
              } catch (error) {
                dialogs.showBanner(error.toString(), level: BannerLevel.error);
              }
            },
    );
  }
}
