import 'dart:async';

import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/core/remote_config/notice_history.dart';
import 'package:fl_clash/providers/providers.dart';
import 'package:fl_clash/ui/alert_dialog.dart';
import 'package:fl_clash/ui/business_style.dart';
import 'package:fl_clash/ui/icons/icons.dart';
import 'package:fl_clash/ui/tj/tj.dart';
import 'package:fl_clash/views/notice/notice_detail_panel.dart';
import 'package:fl_clash/views/notice/notice_list_view.dart';
import 'package:fl_clash/views/notice/notice_style.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:prism_ui/prism_ui.dart' hide AlertDialog;

void openNoticeList(BuildContext context, {String? desktopCrumb}) {
  BaseNavigator.push(context, NoticeListView(desktopCrumb: desktopCrumb));
}

/// The critical notice's centered dialog: a 52 error mark, the title, the whole
/// body and when it was published, with one action or a details action.
Future<void> showCriticalNotice(WidgetRef ref, NoticeRecord notice) {
  void acknowledge(BuildContext dialogContext) {
    unawaited(
      ref.read(remoteNoticeHistoryProvider.notifier).markRead(notice.id),
    );
    Navigator.of(dialogContext).pop();
  }

  return dialogs.showCommonDialog<void>(
    dismissible: false,
    child: Builder(
      builder: (dialogContext) {
        final url = notice.url?.trim();
        return _CriticalNoticeDialog(
          notice: notice,
          onAcknowledge: () => acknowledge(dialogContext),
          onViewDetails: url == null || url.isEmpty
              ? null
              : () {
                  acknowledge(dialogContext);
                  unawaited(dialogs.openUrl(url));
                },
        );
      },
    ),
  );
}

class _CriticalNoticeDialog extends StatelessWidget {
  const _CriticalNoticeDialog({
    required this.notice,
    required this.onAcknowledge,
    this.onViewDetails,
  });

  final NoticeRecord notice;
  final VoidCallback onAcknowledge;
  final VoidCallback? onViewDetails;

  @override
  Widget build(BuildContext context) {
    final l10n = context.appLocalizations;
    final title = notice.displayTitle;
    final body = notice.body?.trim();
    final published = noticePublishedText(context, notice);
    final onViewDetails = this.onViewDetails;
    return AlertDialog(
      title: title.isEmpty ? l10n.notices : title,
      header: const _CriticalMark(),
      maxWidth: context.isMobileView ? TjDialog.width : TjDialog.desktopWidth,
      messageAlign: TextAlign.start,
      actions: [
        TextButton(
          onPressed: onAcknowledge,
          child: Text(l10n.noticeAcknowledge),
        ),
        if (onViewDetails != null)
          TextButton(
            onPressed: onViewDetails,
            child: Text(l10n.noticeViewDetails),
          ),
      ],
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (body != null && body.isNotEmpty)
            Text(body, textAlign: TextAlign.start),
          if (published != null)
            Padding(
              padding: const EdgeInsets.only(top: TjSpace.sm),
              child: Text(
                published,
                textAlign: TextAlign.center,
                style: TjText.caption(context),
              ),
            ),
        ],
      ),
    );
  }
}

Future<void> showNoticeDetail(
  BuildContext context,
  WidgetRef ref,
  NoticeRecord notice, {
  VoidCallback? onOpenAll,
}) async {
  await ref.read(remoteNoticeHistoryProvider.notifier).markRead(notice.id);
  if (!context.mounted) return;
  final count = ref.read(remoteNoticeFeedProvider).all.length;
  final l10n = context.appLocalizations;
  final title = notice.displayTitle;
  final heading = title.isEmpty ? l10n.notices : title;
  final url = notice.url?.trim();
  final hasUrl = url != null && url.isNotEmpty;
  return showDetailPanel(
    context,
    title: heading,
    body: notice.body,
    chip: TjChip(
      label: noticeLevelLabel(context, notice.levelValue),
      tone: noticeLevelTone(notice.levelValue),
    ),
    meta: [
      ?noticePublishedText(context, notice),
      ?noticeValidityText(context, notice),
    ],
    actionLabel: hasUrl ? l10n.noticeViewDetails : null,
    actionUrl: hasUrl ? url : null,
    footerLabel: onOpenAll == null ? null : l10n.noticesAllCount(count),
    onFooter: onOpenAll,
  );
}

class _CriticalMark extends StatelessWidget {
  const _CriticalMark();

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;
    return SizedBox.square(
      dimension: 52,
      child: DecoratedBox(
        decoration: ShapeDecoration(
          color: BusinessPalette.errorBackgroundFor(scheme.brightness),
          shape: AppShape.circle,
        ),
        child: Center(
          child: IconTheme(
            data: IconThemeData(
              size: 26,
              color: BusinessPalette.errorForegroundFor(scheme.brightness),
            ),
            child: const GlyphIcon(AppGlyphs.warning),
          ),
        ),
      ),
    );
  }
}
