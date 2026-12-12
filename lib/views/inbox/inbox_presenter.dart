import 'dart:async';

import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/core/inbox/inbox_message.dart';
import 'package:fl_clash/providers/inbox.dart';
import 'package:fl_clash/views/inbox/inbox_list_view.dart';
import 'package:fl_clash/views/inbox/inbox_style.dart';
import 'package:fl_clash/views/notice/notice_detail_panel.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:prism_ui/prism_ui.dart';

void openInboxList(
  BuildContext context, {
  String? desktopCrumb,
  InboxSection? initialSection,
}) {
  BaseNavigator.push(
    context,
    InboxListView(desktopCrumb: desktopCrumb, initialSection: initialSection),
  );
}

Future<void> showInboxDetail(
  BuildContext context,
  WidgetRef ref,
  InboxMessage message,
) async {
  unawaited(ref.read(inboxProvider.notifier).markRead(message.id));
  final l10n = context.appLocalizations;
  final title = message.displayTitle;
  final heading = title.isEmpty ? l10n.messages : title;
  final action = message.action;
  final time = inboxTimeText(context, message);
  return showDetailPanel(
    context,
    title: heading,
    body: message.body,
    meta: [?time],
    actionLabel: action?.label,
    actionUrl: action?.url,
  );
}
