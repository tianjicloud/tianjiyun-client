import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/core/remote_config/remote_config.dart';
import 'package:fl_clash/providers/providers.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fl_clash/ui/banner.dart';
import 'package:prism_ui/prism_ui.dart' hide BannerHost;

/// Surfaces at most one remote notice as a floating banner on mount so dynamic
/// notices never shift the dashboard layout.
class RemoteNoticeBanner extends ConsumerStatefulWidget {
  const RemoteNoticeBanner({super.key});

  @override
  ConsumerState<RemoteNoticeBanner> createState() => _RemoteNoticeBannerState();
}

class _RemoteNoticeBannerState extends ConsumerState<RemoteNoticeBanner> {
  @override
  void initState() {
    super.initState();
    final notice = ref.read(remoteNoticeBannerProvider);
    if (notice == null) return;
    final title = notice.title?.trim();
    final body = notice.body?.trim();
    final text = switch ((title, body)) {
      (final t?, final b?) when t.isNotEmpty && b.isNotEmpty => '$t · $b',
      (final t?, _) when t.isNotEmpty => t,
      (_, final b?) when b.isNotEmpty => b,
      _ => null,
    };
    if (text == null) return;
    final level = switch (notice.levelValue) {
      RemoteNoticeLevel.critical => BannerLevel.error,
      RemoteNoticeLevel.warning => BannerLevel.warning,
      RemoteNoticeLevel.info => BannerLevel.info,
    };
    final url = notice.url;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final onTap = url == null ? null : () => dialogs.openUrl(url);
      final host = BannerHost.maybeOf(context);
      if (host != null) {
        host.show(text, level: level, onTap: onTap);
      } else {
        dialogs.showBanner(text, level: level, onTap: onTap);
      }
      final id = notice.id;
      if (notice.dismissible == true && id != null) {
        ref.read(remoteNoticeStateProvider.notifier).dismiss(id);
      }
    });
  }

  @override
  Widget build(BuildContext context) => const SizedBox.shrink();
}
