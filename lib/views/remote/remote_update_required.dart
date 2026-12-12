import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/providers/providers.dart';
import 'package:fl_clash/state.dart';
import 'package:fl_clash/ui/tj/tj.dart';
import 'package:fl_clash/widgets/business_dialog.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:prism_ui/prism_ui.dart';

/// The full-screen gate shown while the running build is below the server's
/// minimum version. It deliberately cannot be popped.
class RemoteUpdateRequiredPage extends ConsumerWidget {
  const RemoteUpdateRequiredPage({super.key, this.message});

  final String? message;

  Future<void> _update(BuildContext context, WidgetRef ref) async {
    if (ref.read(loadingProvider(LoadingTag.checkUpdate))) return;
    final commonAction = ref.read(commonActionProvider.notifier);
    final result = await globalState.loadingRun(
      () async => (release: await request.checkForUpdate()),
      title: context.appLocalizations.checkUpdate,
      tag: LoadingTag.checkUpdate,
    );
    if (result == null) return;
    await commonAction.checkUpdateResultHandle(
      data: result.release,
      isUser: true,
    );
  }

  void _contactSupport(WidgetRef ref) {
    final links = ref.read(remoteSupportLinksProvider);
    final telegram = links.telegram;
    dialogs.openUrl(telegram ?? 'mailto:${links.email}');
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = context.appLocalizations;
    final scheme = context.colorScheme;
    final config = ref.watch(remoteConfigProvider);
    final loading = ref.watch(loadingProvider(LoadingTag.checkUpdate));
    final text =
        message ??
        config?.minVersionMessage ??
        strings.remoteUpdateRequiredMessage;
    return PopScope(
      canPop: false,
      child: Stack(
        fit: StackFit.expand,
        children: [
          ColoredBox(color: SurfaceLevel.page.colorOf(scheme)),
          ColoredBox(color: scheme.alertScrim),
          BusinessDialogCard(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: TjDialog.gap,
              children: [
                BusinessDialogTitle(strings.remoteUpdateRequiredTitle),
                BusinessDialogBody(text),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: TjSpace.xs,
                  children: [
                    BusinessDialogButton.primary(
                      label: strings.immediateUpdate,
                      onPressed: loading ? null : () => _update(context, ref),
                    ),
                    BusinessDialogButton.secondary(
                      label: strings.businessContactSupport,
                      onPressed: () => _contactSupport(ref),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
