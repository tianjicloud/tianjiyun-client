import 'package:fl_clash/core/inbox/inbox_message.dart';
import 'package:fl_clash/core/remote_config/notice_history.dart';
import 'package:fl_clash/core/remote_config/remote_config.dart';
import 'package:fl_clash/providers/inbox.dart';
import 'package:fl_clash/providers/remote_config.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

@immutable
class HomeBannerIntent {
  const HomeBannerIntent.notice(NoticeRecord this.notice) : message = null;

  const HomeBannerIntent.message(InboxMessage this.message) : notice = null;

  final NoticeRecord? notice;
  final InboxMessage? message;

  String get title => notice?.displayTitle ?? message?.displayTitle ?? '';
}

final homeBannerIntentProvider = Provider<HomeBannerIntent?>((ref) {
  final notice = ref.watch(remoteNoticeBannerProvider);
  if (notice != null && notice.levelValue == RemoteNoticeLevel.warning) {
    return HomeBannerIntent.notice(notice);
  }
  final message = ref.watch(inboxBannerMessageProvider);
  if (message != null) return HomeBannerIntent.message(message);
  if (!ref.watch(inboxLoadedProvider)) return null;
  if (notice != null) return HomeBannerIntent.notice(notice);
  return null;
});
