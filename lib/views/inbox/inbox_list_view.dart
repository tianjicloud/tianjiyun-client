import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/core/inbox/inbox_message.dart';
import 'package:fl_clash/providers/providers.dart';
import 'package:fl_clash/ui/icons/icons.dart';
import 'package:fl_clash/ui/tj/tj.dart';
import 'package:fl_clash/views/inbox/inbox_presenter.dart';
import 'package:fl_clash/views/inbox/inbox_style.dart';
import 'package:fl_clash/views/notice/notice_list_view.dart';
import 'package:fl_clash/views/notice/notice_style.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:prism_ui/prism_ui.dart';

/// Which of the merged page's two columns is showing.
enum InboxSection { notifications, notices }

class InboxListView extends ConsumerStatefulWidget {
  const InboxListView({super.key, this.desktopCrumb, this.initialSection});

  final String? desktopCrumb;
  final InboxSection? initialSection;

  @override
  ConsumerState<InboxListView> createState() => _InboxListViewState();
}

class _InboxListViewState extends ConsumerState<InboxListView> {
  InboxSection? _selected;

  @override
  void initState() {
    super.initState();
    _selected = widget.initialSection;
  }

  InboxSection _effectiveSection() {
    final selected = _selected;
    if (selected != null) return selected;
    if (ref.watch(inboxUnreadCountProvider) > 0) {
      return InboxSection.notifications;
    }
    if (ref.watch(remoteUnreadNoticeCountProvider) > 0) {
      return InboxSection.notices;
    }
    return InboxSection.notifications;
  }

  void _select(InboxSection section) {
    setState(() => _selected = section);
  }

  void _markAllRead(InboxSection section) {
    if (_selected == null) setState(() => _selected = section);
    switch (section) {
      case InboxSection.notifications:
        ref.read(inboxProvider.notifier).markAllRead();
      case InboxSection.notices:
        ref.read(remoteNoticeHistoryProvider.notifier).markAllActiveRead();
    }
  }

  Widget _tabs(BuildContext context, InboxSection section) {
    final l10n = context.appLocalizations;
    final unreadMessages = ref.watch(inboxUnreadCountProvider);
    final unreadNotices = ref.watch(remoteUnreadNoticeCountProvider);
    final segmented = TjSegmented<InboxSection>(
      value: section,
      onChanged: _select,
      segments: [
        TjSegment(
          value: InboxSection.notifications,
          label: l10n.messagesNotifications,
          trailing: unreadMessages > 0
              ? const UnreadDot(
                  key: ValueKey('inbox-tab-unread:notifications'),
                  dimension: 7,
                )
              : null,
        ),
        TjSegment(
          value: InboxSection.notices,
          label: l10n.notices,
          trailing: unreadNotices > 0
              ? const UnreadDot(
                  key: ValueKey('inbox-tab-unread:notices'),
                  dimension: 7,
                )
              : null,
        ),
      ],
    );
    if (context.isMobileView) return Center(child: segmented);
    return TjDesktopContent(
      child: Align(
        alignment: AlignmentDirectional.centerStart,
        child: segmented,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.appLocalizations;
    final section = _effectiveSection();
    final unreadMessages = ref.watch(inboxUnreadCountProvider);
    final unreadNotices = ref.watch(remoteUnreadNoticeCountProvider);
    final canMarkAll = section == InboxSection.notifications
        ? unreadMessages > 0
        : unreadNotices > 0;
    return TjSubpageLayout(
      title: l10n.messages,
      desktopCrumb: widget.desktopCrumb,
      actions: [
        if (canMarkAll)
          TjButton.plain(
            label: l10n.messagesAllRead,
            size: TjButtonSize.small,
            onPressed: () => _markAllRead(section),
          ),
      ],
      children: [
        Padding(
          padding: const EdgeInsets.only(top: TjSpace.sm),
          child: _tabs(context, section),
        ),
        const SizedBox(height: TjSpace.sm),
        Expanded(
          child: Listener(
            behavior: HitTestBehavior.translucent,
            onPointerDown: (_) {
              if (_selected == null) setState(() => _selected = section);
            },
            child: switch (section) {
              InboxSection.notifications => const _InboxMessagesView(),
              InboxSection.notices => const NoticeListView(),
            },
          ),
        ),
      ],
    );
  }
}

class _InboxMessagesView extends ConsumerWidget {
  const _InboxMessagesView();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.appLocalizations;
    final messages = ref.watch(inboxItemsProvider);
    final mobile = context.isMobileView;
    final gutter = mobile ? 0.0 : TjSpace.pageGutter(context);
    return messages.isEmpty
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
