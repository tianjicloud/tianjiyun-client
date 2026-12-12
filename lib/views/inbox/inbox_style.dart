import 'package:fl_clash/core/inbox/inbox_message.dart';
import 'package:fl_clash/ui/business_style.dart';
import 'package:fl_clash/ui/icons/icons.dart';
import 'package:fl_clash/views/notice/notice_style.dart';
import 'package:flutter/widgets.dart';
import 'package:prism_ui/prism_ui.dart';

class InboxIconWell extends StatelessWidget {
  const InboxIconWell({super.key, required this.message, this.dimension = 30});

  final InboxMessage message;
  final double dimension;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;
    final gift = message.isGiftCard;
    return SizedBox.square(
      dimension: dimension,
      child: DecoratedBox(
        decoration: ShapeDecoration(
          color: gift
              ? accentSoftOf(scheme)
              : SurfaceLevel.inset.colorOf(scheme),
          shape: AppShape.all(9),
        ),
        child: Center(
          child: IconTheme(
            data: IconThemeData(
              size: dimension * 0.57,
              color: gift ? accentInkOf(scheme) : scheme.onSurfaceVariant,
            ),
            child: GlyphIcon(
              gift ? AppGlyphs.businessGift : AppGlyphs.messages,
            ),
          ),
        ),
      ),
    );
  }
}

String? inboxTimeText(BuildContext context, InboxMessage message) {
  final time = message.createdAtTime;
  if (time == null) return null;
  return noticeDateTimeText(context, time);
}
