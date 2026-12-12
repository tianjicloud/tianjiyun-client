import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/core/remote_config/notice_history.dart';
import 'package:fl_clash/providers/providers.dart';
import 'package:fl_clash/ui/icons/icons.dart';
import 'package:fl_clash/ui/tj/tj.dart';
import 'package:fl_clash/views/notice/notice_presenter.dart';
import 'package:fl_clash/views/notice/notice_style.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:prism_ui/prism_ui.dart';

class NoticeListView extends ConsumerWidget {
  const NoticeListView({super.key, this.desktopCrumb});

  /// The parent a desktop page's bar names before the title.
  final String? desktopCrumb;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.appLocalizations;
    final feed = ref.watch(remoteNoticeFeedProvider);
    final mobile = context.isMobileView;
    final gutter = mobile ? 0.0 : TjSpace.pageGutter(context);
    return TjSubpageLayout(
      title: l10n.notices,
      desktopCrumb: desktopCrumb,
      children: [
        Expanded(
          child: feed.all.isEmpty
              ? TjEmpty(message: l10n.noticesEmpty, glyph: AppGlyphs.notice)
              : SingleChildScrollView(
                  padding: EdgeInsets.fromLTRB(
                    gutter,
                    0,
                    gutter,
                    MediaQuery.paddingOf(context).bottom + TjSpace.xl,
                  ),
                  child: TjDesktopContent(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (feed.active.isNotEmpty)
                          TjSection(
                            title: l10n.noticesActive,
                            gutter: 0,
                            headerTop: TjSpace.xs,
                            children: [
                              for (final notice in feed.active)
                                _NoticeRow(
                                  key: ValueKey('notice-row:${notice.id}'),
                                  notice: notice,
                                ),
                            ],
                          ),
                        if (feed.ended.isNotEmpty)
                          TjSection(
                            title: l10n.noticesEnded,
                            gutter: 0,
                            children: [
                              for (final notice in feed.ended)
                                _NoticeRow(
                                  key: ValueKey(
                                    'notice-row-ended:${notice.id}',
                                  ),
                                  notice: notice,
                                ),
                            ],
                          ),
                      ],
                    ),
                  ),
                ),
        ),
      ],
    );
  }
}

class _NoticeRow extends ConsumerWidget {
  const _NoticeRow({super.key, required this.notice});

  final NoticeRecord notice;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final body = notice.body?.trim() ?? '';
    final title = notice.displayTitle;
    return TjRowContent(
      leading: NoticeIconWell(level: notice.levelValue),
      title: Text(
        title,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TjText.subheadlineStrong(context),
      ),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (body.isNotEmpty)
            Text(
              body,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TjText.rowSubtitle(context),
            ),
          const SizedBox(height: 2),
          Text(noticeMetaText(context, notice), style: TjText.micro(context)),
        ],
      ),
      onTap: () => showNoticeDetail(context, ref, notice),
    );
  }
}
