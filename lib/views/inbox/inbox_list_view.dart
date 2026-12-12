import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/core/inbox/inbox_message.dart';
import 'package:fl_clash/providers/inbox.dart';
import 'package:fl_clash/ui/icons/icons.dart';
import 'package:fl_clash/ui/tj/tj.dart';
import 'package:fl_clash/views/inbox/inbox_presenter.dart';
import 'package:fl_clash/views/inbox/inbox_style.dart';
import 'package:fl_clash/views/notice/notice_style.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:prism_ui/prism_ui.dart';

class InboxListView extends ConsumerWidget {
  const InboxListView({super.key, this.desktopCrumb});

  final String? desktopCrumb;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.appLocalizations;
    final messages = ref.watch(inboxItemsProvider);
    final unread = ref.watch(inboxUnreadCountProvider);
    final mobile = context.isMobileView;
    final gutter = mobile ? 0.0 : TjSpace.pageGutter(context);
    return TjSubpageLayout(
      title: l10n.messages,
      desktopCrumb: desktopCrumb,
      actions: [
        if (unread > 0)
          TjButton.plain(
            label: l10n.messagesAllRead,
            size: TjButtonSize.small,
            onPressed: () => ref.read(inboxProvider.notifier).markAllRead(),
          ),
      ],
      children: [
        Expanded(
          child: messages.isEmpty
              ? TjEmpty(message: l10n.messagesEmpty, glyph: AppGlyphs.messages)
              : SingleChildScrollView(
                  padding: EdgeInsets.fromLTRB(
                    gutter,
                    0,
                    gutter,
                    MediaQuery.paddingOf(context).bottom + TjSpace.xl,
                  ),
                  child: TjDesktopContent(
                    child: TjSection(
                      first: true,
                      gutter: 0,
                      children: [
                        for (final message in messages)
                          _InboxRow(
                            key: ValueKey('inbox-row:${message.id}'),
                            message: message,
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

class _InboxRow extends ConsumerWidget {
  const _InboxRow({super.key, required this.message});

  final InboxMessage message;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final body = message.body?.trim() ?? '';
    final title = message.displayTitle;
    final time = inboxTimeText(context, message);
    return TjRowContent(
      leading: InboxIconWell(message: message),
      title: Row(
        children: [
          Flexible(
            child: Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TjText.subheadlineStrong(context),
            ),
          ),
          if (!message.read) ...[
            const SizedBox(width: 6),
            UnreadDot(
              key: ValueKey('inbox-row-unread:${message.id}'),
              dimension: 7,
            ),
          ],
        ],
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
          if (time != null) ...[
            const SizedBox(height: 2),
            Text(time, style: TjText.micro(context)),
          ],
        ],
      ),
      onTap: () => showInboxDetail(context, ref, message),
    );
  }
}
