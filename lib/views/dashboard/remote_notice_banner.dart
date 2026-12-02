import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/core/remote_config/remote_config.dart';
import 'package:fl_clash/providers/providers.dart';
import 'package:fl_clash/ui/tj/tj.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Shows at most one remote notice, chosen when this widget mounts. A notice
/// that arrives while the dashboard is on screen waits for the next visit.
class RemoteNoticeBanner extends ConsumerStatefulWidget {
  const RemoteNoticeBanner({super.key});

  @override
  ConsumerState<RemoteNoticeBanner> createState() => _RemoteNoticeBannerState();
}

class _RemoteNoticeBannerState extends ConsumerState<RemoteNoticeBanner> {
  RemoteNotice? _notice;

  @override
  void initState() {
    super.initState();
    _notice = ref.read(remoteNoticeBannerProvider);
  }

  Future<void> _dismiss() async {
    final id = _notice?.id;
    setState(() => _notice = null);
    if (id != null) {
      await ref.read(remoteNoticeStateProvider.notifier).dismiss(id);
    }
  }

  @override
  Widget build(BuildContext context) {
    final notice = _notice;
    if (notice == null) return const SizedBox.shrink();
    final title = notice.title;
    final body = notice.body;
    if (title == null && body == null) return const SizedBox.shrink();
    final level = switch (notice.levelValue) {
      RemoteNoticeLevel.critical => TjNoticeLevel.danger,
      RemoteNoticeLevel.warning => TjNoticeLevel.warn,
      RemoteNoticeLevel.info => TjNoticeLevel.info,
    };
    final url = notice.url;
    return Padding(
      padding: const EdgeInsets.only(bottom: 13),
      child: TjNotice(
        level: level,
        title: title ?? body!,
        message: title == null ? null : body,
        actionLabel: url == null ? null : context.appLocalizations.view,
        onAction: url == null ? null : () => dialogs.openUrl(url),
        onClose: notice.dismissible == true ? _dismiss : null,
      ),
    );
  }
}
