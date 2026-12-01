import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/core/remote_config/remote_config.dart';
import 'package:fl_clash/providers/providers.dart';
import 'package:fl_clash/ui/business_style.dart';
import 'package:fl_clash/ui/icons/icons.dart';
import 'package:fl_clash/views/dashboard/business_theme.dart';
import 'package:fl_clash/views/dashboard/widgets/card.dart';
import 'package:fl_clash/widgets/widgets.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:prism_ui/prism_ui.dart';

/// Shows at most one remote notice, chosen when this widget mounts. A notice
/// that arrives while the dashboard is on screen waits for the next visit.
class RemoteNoticeBanner extends ConsumerStatefulWidget {
  const RemoteNoticeBanner({super.key});

  @override
  ConsumerState<RemoteNoticeBanner> createState() => _RemoteNoticeBannerState();
}

class _RemoteNoticeBannerState extends ConsumerState<RemoteNoticeBanner> {
  RemoteNotice? _notice;

  @override
  void initState() {
    super.initState();
    _notice = ref.read(remoteNoticeBannerProvider);
  }

  Future<void> _dismiss() async {
    final id = _notice?.id;
    setState(() => _notice = null);
    if (id != null) {
      await ref.read(remoteNoticeStateProvider.notifier).dismiss(id);
    }
  }

  @override
  Widget build(BuildContext context) {
    final notice = _notice;
    if (notice == null) return const SizedBox.shrink();
    final title = notice.title;
    final body = notice.body;
    if (title == null && body == null) return const SizedBox.shrink();
    final brightness = context.colorScheme.brightness;
    final (background, foreground) = switch (notice.levelValue) {
      RemoteNoticeLevel.critical => (
        context.colorScheme.errorContainer,
        context.colorScheme.onErrorContainer,
      ),
      RemoteNoticeLevel.warning => (
        BusinessPalette.warningContainerFor(brightness),
        BusinessPalette.warningForegroundFor(brightness),
      ),
      RemoteNoticeLevel.info => (
        context.colorScheme.surfaceContainerHighest,
        context.colorScheme.onSurface,
      ),
    };
    final url = notice.url;
    return Padding(
      padding: const EdgeInsets.only(bottom: 13),
      child: Container(
        padding: const EdgeInsetsDirectional.fromSTEB(14, 10, 10, 10),
        decoration: ShapeDecoration(
          color: background,
          shape: AppShape.all(BusinessRadius.heroDesktop),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 10,
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 1),
              child: GlyphIcon(
                notice.levelValue == RemoteNoticeLevel.info
                    ? AppGlyphs.info
                    : AppGlyphs.warning,
                size: 18,
                color: foreground,
              ),
            ),
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (title != null)
                    Text(
                      title,
                      style: BusinessText.cardTitle(
                        context,
                      ).copyWith(color: foreground),
                    ),
                  if (body != null)
                    Text(
                      body,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: BusinessText.metaLabel(
                        context,
                      ).copyWith(color: foreground),
                    ),
                ],
              ),
            ),
            if (url != null)
              BusinessSecondaryButton(
                label: context.appLocalizations.view,
                width: 56,
                height: 30,
                onPressed: () => dialogs.openUrl(url),
              ),
            if (notice.dismissible == true)
              IconButton(
                tooltip: context.appLocalizations.close,
                onPressed: _dismiss,
                icon: GlyphIcon(AppGlyphs.close, size: 16, color: foreground),
              ),
          ],
        ),
      ),
    );
  }
}
