import 'dart:async';

import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/core/remote_config/remote_config.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/providers/providers.dart';
import 'package:fl_clash/ui/banner.dart';
import 'package:fl_clash/ui/business_style.dart';
import 'package:fl_clash/ui/tj/tj.dart';
import 'package:fl_clash/views/inbox/inbox_list_view.dart';
import 'package:fl_clash/views/inbox/inbox_presenter.dart';
import 'package:fl_clash/views/notice/notice_presenter.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:prism_ui/prism_ui.dart' hide BannerHost;

/// Shows the one home banner: warning notice, unread message, then info.
class RemoteNoticeBanner extends ConsumerStatefulWidget {
  const RemoteNoticeBanner({super.key});

  @override
  ConsumerState<RemoteNoticeBanner> createState() => _RemoteNoticeBannerState();
}

class _RemoteNoticeBannerState extends ConsumerState<RemoteNoticeBanner> {
  var _shown = false;

  @override
  void initState() {
    super.initState();
    ref.listenManual(homeBannerIntentProvider, (_, next) {
      _maybeShow(next);
    });
    ref.listenManual(currentPageLabelProvider, (previous, next) {
      if (next == PageLabel.dashboard && previous != PageLabel.dashboard) {
        _shown = false;
        _maybeShow(ref.read(homeBannerIntentProvider));
      }
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _maybeShow(ref.read(homeBannerIntentProvider));
    });
  }

  void _maybeShow(HomeBannerIntent? intent) {
    if (!mounted || _shown || intent == null) return;
    _shown = true;
    final title = intent.title;
    if (title.isEmpty) return;
    final notice = intent.notice;
    final message = intent.message;
    final level = message != null
        ? BannerLevel.info
        : switch (notice!.levelValue) {
            RemoteNoticeLevel.critical => BannerLevel.error,
            RemoteNoticeLevel.warning => BannerLevel.warning,
            RemoteNoticeLevel.info => BannerLevel.info,
          };
    final l10n = context.appLocalizations;
    final crumb = context.isMobileView ? null : l10n.businessHome;
    void openDetail() {
      if (message != null) {
        unawaited(showInboxDetail(context, ref, message));
        return;
      }
      unawaited(
        showNoticeDetail(
          context,
          ref,
          notice!,
          onOpenAll: () => openInboxList(
            context,
            desktopCrumb: crumb,
            initialSection: InboxSection.notices,
          ),
        ),
      );
    }

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final child = _NotificationBannerRow(
        title: title,
        level: level,
        label: l10n.noticeView,
        success: message != null,
      );
      final host = BannerHost.maybeOf(context);
      if (host != null) {
        host.show(title, level: level, onTap: openDetail, child: child);
      } else {
        dialogs.showBanner(title, level: level, onTap: openDetail);
      }
      if (notice?.dismissible == true) {
        unawaited(
          ref.read(remoteNoticeStateProvider.notifier).dismiss(notice!.id),
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) => const SizedBox.shrink();
}

class _NotificationBannerRow extends StatelessWidget {
  const _NotificationBannerRow({
    required this.title,
    required this.level,
    required this.label,
    this.success = false,
  });

  final String title;
  final BannerLevel level;
  final String label;
  final bool success;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;
    final color = success
        ? BusinessPalette.okForegroundFor(scheme.brightness)
        : level.contentOf(scheme);
    final row = Padding(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TjText.footnoteStrong(context).copyWith(color: color),
            ),
          ),
          const SizedBox(width: TjSpace.sm),
          Text(
            label,
            maxLines: 1,
            style: TjText.footnoteStrong(context).copyWith(color: color),
          ),
          const SizedBox(width: TjSpace.xxs),
          TjChevron.inline(
            style: TjText.footnoteStrong(context).copyWith(color: color),
          ),
        ],
      ),
    );
    if (!success) return row;
    return DecoratedBox(
      decoration: ShapeDecoration(
        color: BusinessPalette.connectedContainerFor(scheme.brightness),
        shape: AppShape.xl,
      ),
      child: row,
    );
  }
}
