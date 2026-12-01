import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/providers/providers.dart';
import 'package:fl_clash/ui/icons/icons.dart';
import 'package:fl_clash/ui/ui.dart';
import 'package:fl_clash/views/dashboard/widgets/card.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The full-screen gate shown while the running build is below the server's
/// minimum version. It deliberately cannot be popped.
class RemoteUpdateRequiredPage extends ConsumerWidget {
  const RemoteUpdateRequiredPage({super.key, this.message});

  final String? message;

  Future<void> _update(WidgetRef ref) async {
    try {
      final release = await request.checkForUpdate();
      await ref
          .read(commonActionProvider.notifier)
          .checkUpdateResultHandle(data: release, isUser: true);
    } catch (error) {
      commonPrint.log(
        'remoteUpdateRequired checkForUpdate failed: ${compactError(error)}',
        logLevel: LogLevel.warning,
      );
    }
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
    final text =
        message ??
        config?.minVersionMessage ??
        strings.remoteUpdateRequiredMessage;
    return PopScope(
      canPop: false,
      child: ColoredBox(
        color: context.colorScheme.surface,
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 420),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  spacing: 16,
                  children: [
                    GlyphIcon(
                      AppGlyphs.warning,
                      size: 56,
                      color: context.colorScheme.error,
                    ),
                    Text(
                      strings.remoteUpdateRequiredTitle,
                      textAlign: TextAlign.center,
                      style: AppTextStyle.title2.of(context),
                    ),
                    Text(
                      text,
                      textAlign: TextAlign.center,
                      style: AppTextStyle.subheadline.of(context),
                    ),
                    const SizedBox(height: 4),
                    BusinessPrimaryButton(
                      label: strings.immediateUpdate,
                      width: 200,
                      height: 42,
                      onPressed: () => _update(ref),
                    ),
                    BusinessSecondaryButton(
                      label: strings.businessContactSupport,
                      width: 200,
                      height: 42,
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
