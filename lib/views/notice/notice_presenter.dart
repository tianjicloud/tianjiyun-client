import 'dart:async';

import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/core/remote_config/notice_history.dart';
import 'package:fl_clash/providers/providers.dart';
import 'package:fl_clash/ui/alert_dialog.dart';
import 'package:fl_clash/ui/business_style.dart';
import 'package:fl_clash/ui/icons/icons.dart';
import 'package:fl_clash/ui/tj/tj.dart';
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

/// The warning or info notice's panel: a bottom sheet on a phone, a dialog on
/// a desktop, with the level, the whole body, when it runs and the way to the
/// whole list.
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
  if (context.isMobileView) {
    return showTjSheet<void>(
      context,
      title: heading,
      mobileClose: true,
      child: _NoticeDetailBody(
        notice: notice,
        count: count,
        includeChip: true,
        onOpenDetail: hasUrl ? () => unawaited(dialogs.openUrl(url)) : null,
        onOpenAll: onOpenAll,
      ),
    );
  }
  return dialogs.showCommonDialog<void>(
    child: Builder(
      builder: (dialogContext) {
        return AlertDialog(
          title: heading,
          header: TjChip(
            label: noticeLevelLabel(dialogContext, notice.levelValue),
            tone: noticeLevelTone(notice.levelValue),
          ),
          maxWidth: TjDialog.desktopWidth,
          actions: hasUrl
              ? [
                  TextButton(
                    onPressed: () {
                      Navigator.of(dialogContext).pop();
                      unawaited(dialogs.openUrl(url));
                    },
                    child: Text(l10n.noticeViewDetails),
                  ),
                ]
              : null,
          footer: onOpenAll == null
              ? null
              : TjButton.plain(
                  label: l10n.noticesAllCount(count),
                  onPressed: () {
                    Navigator.of(dialogContext).pop();
                    onOpenAll();
                  },
                ),
          child: _NoticeDetailBody(
            notice: notice,
            count: count,
            includeChip: false,
            onOpenDetail: null,
            onOpenAll: null,
          ),
        );
      },
    ),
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

class _NoticeDetailBody extends StatelessWidget {
  const _NoticeDetailBody({
    required this.notice,
    required this.count,
    required this.includeChip,
    required this.onOpenDetail,
    required this.onOpenAll,
  });

  final NoticeRecord notice;
  final int count;
  final bool includeChip;
  final VoidCallback? onOpenDetail;
  final VoidCallback? onOpenAll;

  @override
  Widget build(BuildContext context) {
    final l10n = context.appLocalizations;
    final scheme = context.colorScheme;
    final body = notice.body?.trim();
    final published = noticePublishedText(context, notice);
    final validity = noticeValidityText(context, notice);
    final onOpenDetail = this.onOpenDetail;
    final onOpenAll = this.onOpenAll;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (includeChip)
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: TjChip(
              label: noticeLevelLabel(context, notice.levelValue),
              tone: noticeLevelTone(notice.levelValue),
            ),
          ),
        if (includeChip) const SizedBox(height: TjSpace.sm),
        if (body != null && body.isNotEmpty)
          Text(
            body,
            style: TjText.subheadline(
              context,
            ).copyWith(color: scheme.onSurface),
          ),
        if (published != null) ...[
          const SizedBox(height: TjSpace.md),
          Text(published, style: TjText.captionRegular(context)),
        ],
        if (validity != null) ...[
          const SizedBox(height: TjSpace.xxs),
          Text(validity, style: TjText.captionRegular(context)),
        ],
        if (onOpenDetail != null) ...[
          const SizedBox(height: TjSpace.lg),
          TjButton.primary(
            label: l10n.noticeViewDetails,
            onPressed: onOpenDetail,
          ),
        ],
        if (onOpenAll != null) ...[
          const SizedBox(height: TjSpace.sm),
          Center(
            child: TjButton.plain(
              label: l10n.noticesAllCount(count),
              onPressed: onOpenAll,
            ),
          ),
        ],
      ],
    );
  }
}
