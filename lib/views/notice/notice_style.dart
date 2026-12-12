import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/core/remote_config/notice_history.dart';
import 'package:fl_clash/core/remote_config/remote_config.dart';
import 'package:fl_clash/ui/business_style.dart';
import 'package:fl_clash/ui/icons/icons.dart';
import 'package:fl_clash/ui/tj/tj.dart';
import 'package:flutter/widgets.dart';
import 'package:prism_ui/prism_ui.dart';

String noticeLevelLabel(BuildContext context, RemoteNoticeLevel level) {
  final l10n = context.appLocalizations;
  return switch (level) {
    RemoteNoticeLevel.info => l10n.noticeLevelInfo,
    RemoteNoticeLevel.warning => l10n.noticeLevelWarning,
    RemoteNoticeLevel.critical => l10n.noticeLevelCritical,
  };
}

TjChipTone noticeLevelTone(RemoteNoticeLevel level) => switch (level) {
  RemoteNoticeLevel.info => TjChipTone.brand,
  RemoteNoticeLevel.warning => TjChipTone.warn,
  RemoteNoticeLevel.critical => TjChipTone.danger,
};

Color noticeLevelInk(ColorScheme scheme, RemoteNoticeLevel level) {
  return switch (level) {
    RemoteNoticeLevel.info => accentInkOf(scheme),
    RemoteNoticeLevel.warning => BusinessPalette.warningForegroundFor(
      scheme.brightness,
    ),
    RemoteNoticeLevel.critical => BusinessPalette.errorForegroundFor(
      scheme.brightness,
    ),
  };
}

Color noticeLevelFill(ColorScheme scheme, RemoteNoticeLevel level) {
  return switch (level) {
    RemoteNoticeLevel.info => accentSoftOf(scheme),
    RemoteNoticeLevel.warning => BusinessPalette.warningContainerFor(
      scheme.brightness,
    ),
    RemoteNoticeLevel.critical => BusinessPalette.errorBackgroundFor(
      scheme.brightness,
    ),
  };
}

Glyph noticeLevelGlyph(RemoteNoticeLevel level) => switch (level) {
  RemoteNoticeLevel.info => AppGlyphs.info,
  RemoteNoticeLevel.warning => AppGlyphs.warning,
  RemoteNoticeLevel.critical => AppGlyphs.error,
};

String _two(int value) => value.toString().padLeft(2, '0');

String noticeDateTimeText(BuildContext context, DateTime time) {
  final local = time.toLocal();
  return context.appLocalizations.noticeDateTime(
    local.month,
    local.day,
    '${_two(local.hour)}:${_two(local.minute)}',
  );
}

DateTime noticePublishedTime(NoticeRecord notice) =>
    notice.startsAtTime ?? notice.firstSeenAt;

String? noticePublishedText(BuildContext context, NoticeRecord notice) {
  return context.appLocalizations.noticePublishedAt(
    noticeDateTimeText(context, noticePublishedTime(notice)),
  );
}

String? noticeValidityText(BuildContext context, NoticeRecord notice) {
  final l10n = context.appLocalizations;
  final startsAt = notice.startsAtTime;
  final endsAt = notice.endsAtTime;
  if (startsAt != null && endsAt != null) {
    return l10n.noticeValidBetween(
      noticeDateTimeText(context, startsAt),
      noticeDateTimeText(context, endsAt),
    );
  }
  if (endsAt != null) {
    return l10n.noticeValidUntil(noticeDateTimeText(context, endsAt));
  }
  if (startsAt != null) {
    return l10n.noticeValidFrom(noticeDateTimeText(context, startsAt));
  }
  return null;
}

String noticeMetaText(BuildContext context, NoticeRecord notice) {
  return context.appLocalizations.noticeMeta(
    noticeLevelLabel(context, notice.levelValue),
    noticeDateTimeText(context, noticePublishedTime(notice)),
  );
}

/// The 30 icon well a notice row leads with, tinted by its level.
class NoticeIconWell extends StatelessWidget {
  const NoticeIconWell({super.key, required this.level, this.dimension = 30});

  final RemoteNoticeLevel level;
  final double dimension;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;
    return SizedBox.square(
      dimension: dimension,
      child: DecoratedBox(
        decoration: ShapeDecoration(
          color: noticeLevelFill(scheme, level),
          shape: AppShape.all(9),
        ),
        child: Center(
          child: IconTheme(
            data: IconThemeData(
              size: dimension * 0.56,
              color: noticeLevelInk(scheme, level),
            ),
            child: GlyphIcon(noticeLevelGlyph(level)),
          ),
        ),
      ),
    );
  }
}

class UnreadDot extends StatelessWidget {
  const UnreadDot({super.key, this.dimension = 8});

  final double dimension;

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: dimension,
      child: DecoratedBox(
        decoration: ShapeDecoration(
          color: context.colorScheme.error,
          shape: AppShape.circle,
        ),
      ),
    );
  }
}
