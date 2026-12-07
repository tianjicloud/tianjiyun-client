import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/providers/providers.dart';
import 'package:fl_clash/state.dart';
import 'package:fl_clash/ui/tj/tj.dart';
import 'package:fl_clash/ui/ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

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
    final config = ref.watch(remoteConfigProvider);
    final loading = ref.watch(loadingProvider(LoadingTag.checkUpdate));
    final text =
        message ??
        config?.minVersionMessage ??
        strings.remoteUpdateRequiredMessage;
    return PopScope(
      canPop: false,
      child: ColoredBox(
        color: SurfaceLevel.page.colorOf(context.colorScheme),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(TjSpace.xl),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 420),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: TjSpace.md,
                  children: [
                    TjNotice(
                      level: TjNoticeLevel.danger,
                      title: strings.remoteUpdateRequiredTitle,
                      message: text,
                    ),
                    TjButton.primary(
                      label: strings.immediateUpdate,
                      busy: loading,
                      onPressed: loading ? null : () => _update(context, ref),
                    ),
                    TjButton.secondary(
                      label: strings.businessContactSupport,
                      onPressed: () => _contactSupport(ref),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
