import 'dart:async';

import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/l10n/l10n.dart';
import 'package:fl_clash/models/models.dart';
import 'package:fl_clash/providers/providers.dart';
import 'package:fl_clash/ui/business_style.dart';
import 'package:fl_clash/ui/icons/icons.dart';
import 'package:fl_clash/ui/tj/tj.dart';
import 'package:fl_clash/widgets/widgets.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:prism_ui/prism_ui.dart';

String _progressText(UpdateDownloading download) {
  final received = download.received.traffic.show;
  if (download.total <= 0) {
    return received;
  }
  final percent = download.received * 100 ~/ download.total;
  return '$percent% · $received / ${download.total.traffic.show}';
}

String _readyTip(AppLocalizations appLocalizations) => system.isWindows
    ? '${appLocalizations.updateReadyTip}\n${appLocalizations.updateRestartTip}'
    : appLocalizations.updateReadyTip;

/// The phone dashboard's top card while an update downloads or waits. It keeps
/// the last download on screen as it leaves, and takes its own gap so the cards
/// below close up with it.
class UpdateStatusSlot extends ConsumerStatefulWidget {
  const UpdateStatusSlot({super.key, required this.gap, this.topGap = 0});

  final double gap;
  final double topGap;

  @override
  ConsumerState<UpdateStatusSlot> createState() => _UpdateStatusSlotState();
}

class _UpdateStatusSlotState extends ConsumerState<UpdateStatusSlot>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final CurvedAnimation _curve;
  UpdateDownload? _download;

  @override
  void initState() {
    super.initState();
    _download = ref.read(updateDownloadStateProvider);
    _controller = AnimationController(
      vsync: this,
      duration: commonDuration,
      value: _download == null ? 0 : 1,
    );
    _curve = CurvedAnimation(parent: _controller, curve: Curves.easeInOut);
    ref.listenManual(updateDownloadStateProvider, (_, next) => _follow(next));
  }

  @override
  void dispose() {
    _curve.dispose();
    _controller.dispose();
    super.dispose();
  }

  Future<void> _follow(UpdateDownload? next) async {
    if (next != null) {
      setState(() => _download = next);
      if (context.disableAnimations) {
        _controller.value = 1;
      } else {
        unawaited(_controller.forward());
      }
      return;
    }
    if (context.disableAnimations) {
      _controller.value = 0;
    } else {
      await _controller.reverse().orCancel.catchError((_) {});
    }
    if (mounted && _controller.isDismissed) {
      setState(() => _download = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    final download = _download;
    if (download == null) {
      return const SizedBox.shrink();
    }
    // Not SizeTransition: its clip would cut the card's shadow at rest.
    return AnimatedBuilder(
      animation: _curve,
      builder: (_, child) => Align(
        alignment: Alignment.topCenter,
        heightFactor: _curve.value,
        child: child,
      ),
      child: FadeTransition(
        opacity: _curve,
        child: Padding(
          padding: EdgeInsets.only(top: widget.topGap, bottom: widget.gap),
          child: RepaintBoundary(child: _UpdateStatusCard(download)),
        ),
      ),
    );
  }
}

class _UpdateStatusCard extends ConsumerWidget {
  const _UpdateStatusCard(this.download);

  final UpdateDownload download;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final appLocalizations = context.appLocalizations;
    final action = ref.read(commonActionProvider.notifier);
    final scheme = context.colorScheme;
    final ready = download is UpdateReady;
    final accent = ready
        ? BusinessPalette.okForegroundFor(scheme.brightness)
        : scheme.primary;
    final card = PressRegion(
      key: const ValueKey('update-status-card'),
      shape: TjRadius.cardShape,
      fill: SurfaceLevel.card.colorOf(scheme),
      overlay: ready ? PressRegion.hoverOverlay : null,
      onTap: ready ? () => unawaited(action.installUpdate()) : null,
      child: Padding(
        padding: const EdgeInsets.all(TjSpace.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 28),
              child: Row(
                children: [
                  GlyphIcon(
                    ready ? AppGlyphs.checkCircle : AppGlyphs.cloudDownload,
                    size: 18,
                    color: accent,
                  ),
                  const SizedBox(width: TjSpace.xs),
                  Expanded(
                    child: Text(
                      ready
                          ? appLocalizations.updateReady
                          : appLocalizations.downloadingUpdate,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TjText.title2(context),
                    ),
                  ),
                  const SizedBox(width: TjSpace.xs),
                  TjChip(label: download.tag),
                  const SizedBox(width: TjSpace.xxs),
                  IconButton(
                    tooltip: appLocalizations.cancel,
                    iconSize: 16,
                    style: ButtonStyle.from(
                      minimumSize: const Size.square(28),
                      padding: const EdgeInsets.all(TjSpace.xxs),
                      tapTargetSize: TapTargetSize.shrinkWrap,
                    ),
                    onPressed: ready
                        ? () => unawaited(action.discardUpdate())
                        : action.cancelUpdateDownload,
                    icon: const GlyphIcon(AppGlyphs.close),
                  ),
                ],
              ),
            ),
            const SizedBox(height: TjSpace.sm),
            // Lay out both bodies so downloading and ready share one height.
            IndexedStack(
              index: ready ? 1 : 0,
              children: [
                ExcludeSemantics(
                  excluding: ready,
                  child: ExcludeFocus(
                    excluding: ready,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      spacing: TjSpace.xs,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                switch (download) {
                                  final UpdateDownloading progress =>
                                    _progressText(progress),
                                  UpdateReady() => '',
                                },
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TjText.number(TjText.caption(context)),
                              ),
                            ),
                            const SizedBox(width: TjSpace.xs),
                            TjButton.plain(
                              label: appLocalizations.cancel,
                              size: TjButtonSize.small,
                              onPressed: action.cancelUpdateDownload,
                            ),
                          ],
                        ),
                        switch (download) {
                          final UpdateDownloading progress => ClipRSuperellipse(
                            borderRadius: AppRadius.all(4),
                            child: SizedBox(
                              height: 6,
                              child: LinearProgressIndicator(
                                // Indeterminate null blocks pumpAndSettle until total arrives.
                                value: progress.total > 0
                                    ? progress.received / progress.total
                                    : 0,
                                minHeight: 6,
                                backgroundColor: SurfaceLevel.inset.colorOf(
                                  scheme,
                                ),
                              ),
                            ),
                          ),
                          UpdateReady() => const SizedBox(height: 6),
                        },
                      ],
                    ),
                  ),
                ),
                ExcludeSemantics(
                  excluding: !ready,
                  child: ExcludeFocus(
                    excluding: !ready,
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Expanded(
                          child: Text(
                            _readyTip(appLocalizations),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: TjText.caption(context),
                          ),
                        ),
                        const SizedBox(width: TjSpace.xs),
                        TjButton.primary(
                          label: appLocalizations.update,
                          size: TjButtonSize.small,
                          onPressed: () => unawaited(action.installUpdate()),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
    return card;
  }
}

/// The desktop dashboard's bar button while an update downloads or waits.
class UpdateStatusButton extends ConsumerWidget {
  const UpdateStatusButton({super.key});

  Future<void> _handlePressed(UpdateDownload download, WidgetRef ref) async {
    final appLocalizations = currentAppLocalizations;
    final action = ref.read(commonActionProvider.notifier);
    final res = await dialogs.showMessage(
      title: download is UpdateReady
          ? appLocalizations.updateReady
          : appLocalizations.downloadingUpdate,
      message: TextSpan(
        text: download is UpdateReady
            ? _readyTip(appLocalizations)
            : appLocalizations.stopUpdateDownloadTip,
      ),
      confirmText: download is UpdateReady ? appLocalizations.update : null,
      destructive: download is UpdateDownloading,
    );
    if (res != true) return;
    switch (download) {
      case UpdateReady():
        await action.installUpdate();
      case UpdateDownloading():
        action.cancelUpdateDownload();
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final download = ref.watch(updateDownloadStateProvider);
    final appLocalizations = context.appLocalizations;
    final colorScheme = context.colorScheme;
    final ready = download is UpdateReady;
    final readyColor = BusinessPalette.okForegroundFor(colorScheme.brightness);
    final foreground = ready ? readyColor : colorScheme.onSurface;
    final fill = ready
        ? readyColor.withValues(alpha: 0.14)
        : SurfaceLevel.block.colorOf(colorScheme);
    final label = switch (download) {
      null => '',
      UpdateReady() => appLocalizations.updateReady,
      UpdateDownloading(:final received, :final total) =>
        total > 0 ? '${received * 100 ~/ total}%' : received.traffic.show,
    };
    final labelStyle = TjText.number(
      TjText.footnote(context),
    ).copyWith(color: foreground);
    final labelWidth = [appLocalizations.updateReady, '100%', '999.9 PB']
        .map((value) {
          final painter = TextPainter(
            text: TextSpan(text: value, style: labelStyle),
            textDirection: Directionality.of(context),
            textScaler: MediaQuery.textScalerOf(context),
            maxLines: 1,
          )..layout();
          final width = painter.width;
          painter.dispose();
          return width;
        })
        .reduce((a, b) => a > b ? a : b);
    return FadeScaleBox(
      alignment: Alignment.centerRight,
      child: download == null
          ? const SizedBox.shrink()
          : Tooltip(
              key: ValueKey(ready),
              message: ready
                  ? appLocalizations.updateReady
                  : appLocalizations.downloadingUpdate,
              child: PressRegion(
                shape: AppShape.full,
                fill: fill,
                overlay: PressRegion.hoverOverlay,
                onTap: () => unawaited(_handlePressed(download, ref)),
                child: SizedBox(
                  height: 32,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: TjSpace.sm),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconTheme(
                          data: IconThemeData(size: 16, color: foreground),
                          child: GlyphIcon(
                            ready
                                ? AppGlyphs.checkCircle
                                : AppGlyphs.cloudDownload,
                          ),
                        ),
                        const SizedBox(width: TjSpace.xs),
                        SizedBox(
                          width: labelWidth,
                          child: AnimatedSwitcher(
                            duration: context.motionDuration(commonDuration),
                            layoutBuilder: (current, previous) => Stack(
                              alignment: Alignment.center,
                              children: [...previous, ?current],
                            ),
                            child: Text(
                              label,
                              key: ValueKey(label),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              textAlign: TextAlign.center,
                              style: labelStyle,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
    );
  }
}
