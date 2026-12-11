import 'dart:async';

import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/l10n/l10n.dart';
import 'package:fl_clash/models/models.dart';
import 'package:fl_clash/providers/providers.dart';
import 'package:fl_clash/state.dart';
import 'package:fl_clash/ui/business_style.dart';
import 'package:fl_clash/ui/feedback/feedback.dart';
import 'package:fl_clash/ui/icons/icons.dart';
import 'package:fl_clash/ui/tj/tj.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:prism_ui/prism_ui.dart';

class UpdateReleaseDialog extends ConsumerWidget {
  const UpdateReleaseDialog({
    super.key,
    required this.tag,
    this.body,
    this.noLongerRemind = false,
  });

  final String tag;
  final String? body;
  final bool noLongerRemind;

  TjChipTone _toneOf(ChangelogType type) => switch (type) {
    ChangelogType.breaking => TjChipTone.danger,
    ChangelogType.feat => TjChipTone.brand,
    ChangelogType.fix => TjChipTone.ok,
    ChangelogType.perf => TjChipTone.warn,
    ChangelogType.revert || ChangelogType.unknown => TjChipTone.neutral,
  };

  String _versionLabel(AppLocalizations l10n) {
    final current = installedVersionLabel(
      globalState.packageInfo.version,
      isPreview: globalState.isPreview,
      previewBuild: globalState.previewBuild,
      previewLabel: l10n.preview,
    );
    final preview = parsePreviewTag(tag);
    final target = preview == null
        ? (tag.startsWith('v') ? tag.substring(1) : tag)
        : '${appVersionLabel(preview.version)} ${l10n.preview} ${preview.build}';
    return 'v$current → v$target';
  }

  String _progressText(UpdateDownloading download) {
    final received = download.received.traffic.show;
    if (download.total <= 0) return received;
    final percent = download.received * 100 ~/ download.total;
    return '$percent% · $received / ${download.total.traffic.show}';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.appLocalizations;
    final scheme = context.colorScheme;
    final download = ref.watch(updateDownloadStateProvider);
    final action = ref.read(commonActionProvider.notifier);
    final isDownloading = download is UpdateDownloading;
    final isReady = download is UpdateReady;
    final version = parseReleaseChangelog(body);
    final groups = version?.visibleGroups ?? const <ChangelogGroup>[];
    final bullets = groups.isEmpty ? parseReleaseBody(body) : const <String>[];
    final readyAccent = BusinessPalette.okForegroundFor(scheme.brightness);
    final headerColor = isReady ? readyAccent : scheme.primary;
    final headerIcon = isReady
        ? DrawnCheck(circled: true, size: 20, color: headerColor)
        : const GlyphIcon(AppGlyphs.cloudDownload);
    final isBetaRelease = parsePreviewTag(tag) != null;
    final headerTitle = switch ((isReady, isDownloading, isBetaRelease)) {
      (true, _, true) => '${l10n.updateReady} · ${l10n.preview}',
      (true, _, false) => l10n.updateReady,
      (_, true, true) => '${l10n.downloadingUpdate} · ${l10n.preview}',
      (_, true, false) => l10n.downloadingUpdate,
      (_, _, true) => l10n.betaReleaseTitle,
      _ => l10n.discoverNewVersion,
    };

    final content = Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: TjSpace.xl,
          vertical: TjSpace.xl,
        ),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 460),
          child: DecoratedBox(
            decoration: ShapeDecoration(
              color: SurfaceLevel.floatingOf(scheme).colorOf(scheme),
              shape: TjRadius.cardShape,
            ),
            child: Padding(
              padding: const EdgeInsets.all(TjSpace.lg),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      IconTheme(
                        data: IconThemeData(size: 20, color: headerColor),
                        child: headerIcon,
                      ),
                      const SizedBox(width: TjSpace.sm),
                      Expanded(
                        child: Text(
                          headerTitle,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TjText.title2(context),
                        ),
                      ),
                      const SizedBox(width: TjSpace.xs),
                      IconButton(
                        tooltip: l10n.close,
                        iconSize: 18,
                        style: ButtonStyle.from(
                          minimumSize: const Size.square(32),
                          padding: const EdgeInsets.all(TjSpace.xxs),
                          tapTargetSize: TapTargetSize.shrinkWrap,
                        ),
                        onPressed: () => Navigator.of(context).pop(),
                        icon: const GlyphIcon(AppGlyphs.close),
                      ),
                    ],
                  ),
                  const SizedBox(height: TjSpace.sm),
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: TjChip(
                      label: _versionLabel(l10n),
                      tone: isReady ? TjChipTone.ok : TjChipTone.brand,
                      tabular: true,
                    ),
                  ),
                  const SizedBox(height: TjSpace.md),
                  if (isDownloading) ...[
                    ClipRSuperellipse(
                      borderRadius: AppRadius.full,
                      child: SizedBox(
                        height: 6,
                        child: ColoredBox(
                          color: SurfaceLevel.inset.colorOf(scheme),
                          child: download.total > 0
                              ? FractionallySizedBox(
                                  alignment: AlignmentDirectional.centerStart,
                                  widthFactor:
                                      (download.received / download.total)
                                          .clamp(0.0, 1.0),
                                  child: ColoredBox(color: scheme.primary),
                                )
                              : const SizedBox.expand(),
                        ),
                      ),
                    ),
                    const SizedBox(height: TjSpace.sm),
                    Text(
                      _progressText(download),
                      style: TjText.number(TjText.footnote(context)),
                    ),
                  ] else if (isReady)
                    Text(
                      system.isWindows
                          ? '${l10n.updateReadyTip}\n${l10n.updateRestartTip}'
                          : l10n.updateReadyTip,
                      style: TjText.body(context),
                    )
                  else if (groups.isNotEmpty)
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxHeight: 320),
                      child: SingleChildScrollView(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          spacing: TjSpace.sm,
                          children: [
                            for (final group in groups)
                              _ChangelogGroupCard(
                                group: group,
                                title: changelogGroupTitle(l10n, group.type),
                                tone: _toneOf(group.type),
                              ),
                          ],
                        ),
                      ),
                    )
                  else
                    _ReleaseNotes(bullets: bullets, body: body),
                  const SizedBox(height: TjSpace.lg),
                  Row(
                    spacing: TjSpace.xs,
                    children: [
                      if (isDownloading) ...[
                        Expanded(
                          child: TjButton.secondary(
                            label: l10n.cancel,
                            onPressed: () {
                              action.cancelUpdateDownload();
                              Navigator.of(context).pop();
                            },
                          ),
                        ),
                        Expanded(
                          child: TjButton.primary(
                            label: l10n.close,
                            onPressed: () => Navigator.of(context).pop(),
                          ),
                        ),
                      ] else if (isReady) ...[
                        Expanded(
                          child: TjButton.secondary(
                            label: l10n.later,
                            onPressed: () => Navigator.of(context).pop(),
                          ),
                        ),
                        Expanded(
                          child: TjButton.primary(
                            label: l10n.immediateUpdate,
                            onPressed: () {
                              Navigator.of(context).pop();
                              unawaited(action.installUpdate());
                            },
                          ),
                        ),
                      ] else ...[
                        Expanded(
                          child: TjButton.secondary(
                            label: noLongerRemind
                                ? l10n.noLongerRemind
                                : l10n.later,
                            onPressed: () => Navigator.of(context).pop(false),
                          ),
                        ),
                        Expanded(
                          child: TjButton.primary(
                            label: selfUpdateSuffix == null
                                ? l10n.goDownload
                                : l10n.update,
                            onPressed: () {
                              if (selfUpdateSuffix == null) {
                                Navigator.of(context).pop(true);
                              } else {
                                action.startUpdateDownload(tag);
                              }
                            },
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );

    if (context.findAncestorWidgetOfExactType<ViewScope>() != null) {
      return content;
    }
    final size = MediaQuery.sizeOf(context);
    return ViewScope(size: size, isMobile: size.width < 600, child: content);
  }
}

class _ChangelogGroupCard extends StatelessWidget {
  const _ChangelogGroupCard({
    required this.group,
    required this.title,
    required this.tone,
  });

  final ChangelogGroup group;
  final String title;
  final TjChipTone tone;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;
    return DecoratedBox(
      decoration: ShapeDecoration(
        color: SurfaceLevel.block.colorOf(scheme),
        shape: TjRadius.cardShape,
      ),
      child: Padding(
        padding: const EdgeInsets.all(TjSpace.sm),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (title.isNotEmpty)
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: TjChip(label: title, tone: tone),
              ),
            if (title.isNotEmpty) const SizedBox(height: TjSpace.xs),
            for (final entry in group.entries)
              Padding(
                padding: const EdgeInsets.only(bottom: TjSpace.xxs),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('•', style: TjText.caption(context)),
                    const SizedBox(width: TjSpace.xs),
                    Expanded(
                      child: Text(entry.text, style: TjText.footnote(context)),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _ReleaseNotes extends StatelessWidget {
  const _ReleaseNotes({required this.bullets, required this.body});

  final List<String> bullets;
  final String? body;

  @override
  Widget build(BuildContext context) {
    if (bullets.isNotEmpty) {
      return ConstrainedBox(
        constraints: const BoxConstraints(maxHeight: 320),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: TjSpace.xxs,
            children: [
              for (final bullet in bullets)
                Text('- $bullet', style: TjText.footnote(context)),
            ],
          ),
        ),
      );
    }
    final body = this.body;
    if (body == null || body.trim().isEmpty) {
      return const SizedBox.shrink();
    }
    return ConstrainedBox(
      constraints: const BoxConstraints(maxHeight: 320),
      child: SingleChildScrollView(
        child: Text(body, style: TjText.footnote(context)),
      ),
    );
  }
}
