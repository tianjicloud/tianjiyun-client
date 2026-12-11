import 'dart:async';

import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/models/models.dart';
import 'package:fl_clash/providers/providers.dart';
import 'package:fl_clash/state.dart';
import 'package:fl_clash/ui/business_style.dart';
import 'package:fl_clash/ui/tj/tj.dart';
import 'package:fl_clash/widgets/business_dialog.dart';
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

  String _versionLabel() {
    final current = globalState.packageInfo.version;
    final preview = parsePreviewTag(tag);
    final target = preview == null
        ? (tag.startsWith('v') ? tag.substring(1) : tag)
        : '${preview.version}-preview';
    return 'v$current → v$target';
  }

  String _formatMegabytes(int bytes) =>
      '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';

  String _progressText(UpdateDownloading download) {
    final received = _formatMegabytes(download.received);
    if (download.total <= 0) return received;
    final percent = download.received * 100 ~/ download.total;
    return '$percent% · $received / ${_formatMegabytes(download.total)}';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.appLocalizations;
    final download = ref.watch(updateDownloadStateProvider);
    final action = ref.read(commonActionProvider.notifier);
    final isDownloading = download is UpdateDownloading;
    final isReady = download is UpdateReady;
    final version = parseReleaseChangelog(body);
    final groups = version?.visibleGroups ?? const <ChangelogGroup>[];
    final bullets = groups.isEmpty ? parseReleaseBody(body) : const <String>[];
    final isBetaRelease = parsePreviewTag(tag) != null;
    final title = switch ((isReady, isDownloading, isBetaRelease)) {
      (true, _, true) => '${l10n.updateReady} · ${l10n.preview}',
      (true, _, false) => l10n.updateReady,
      (_, true, true) => '${l10n.downloadingUpdate} · ${l10n.preview}',
      (_, true, false) => l10n.downloadingUpdate,
      (_, _, true) => l10n.betaReleaseTitle,
      _ => l10n.discoverNewVersion,
    };
    final width = context.isMobileView ? 330.0 : 420.0;

    return BusinessDialogCard(
      width: width,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 14,
        children: [
          BusinessDialogTitle(title),
          Align(
            alignment: Alignment.center,
            child: _VersionChip(label: _versionLabel()),
          ),
          if (isDownloading) ...[
            _ProgressRail(download: download),
            Text(
              _progressText(download),
              textAlign: TextAlign.center,
              style: TjText.number(TjText.footnote(context)),
            ),
          ] else if (isReady)
            BusinessDialogBody(
              system.isWindows
                  ? '${l10n.updateReadyTip}\n${l10n.updateRestartTip}'
                  : l10n.updateReadyTip,
            )
          else if (groups.isNotEmpty)
            _ChangelogBox(
              groups: [
                for (final group in groups)
                  _ChangelogGroup(
                    title: changelogGroupTitle(l10n, group.type),
                    tone: _toneOf(group.type),
                    entries: [for (final entry in group.entries) entry.text],
                  ),
              ],
            )
          else
            _ChangelogBox(bullets: bullets, body: body),
          if (isDownloading)
            BusinessDialogActions(
              secondary: BusinessDialogButton.secondary(
                label: l10n.cancel,
                onPressed: () {
                  action.cancelUpdateDownload();
                  Navigator.of(context).pop();
                },
              ),
              primary: BusinessDialogButton.secondary(
                label: l10n.close,
                onPressed: () => Navigator.of(context).pop(),
              ),
            )
          else if (isReady)
            BusinessDialogActions(
              secondary: BusinessDialogButton.secondary(
                label: l10n.later,
                onPressed: () => Navigator.of(context).pop(),
              ),
              primary: BusinessDialogButton.primary(
                label: l10n.immediateUpdate,
                onPressed: () {
                  Navigator.of(context).pop();
                  unawaited(action.installUpdate());
                },
              ),
            )
          else
            BusinessDialogActions(
              secondary: BusinessDialogButton.secondary(
                label: l10n.later,
                onPressed: () => Navigator.of(context).pop(),
              ),
              primary: BusinessDialogButton.primary(
                label: selfUpdateSuffix == null ? l10n.goDownload : l10n.update,
                onPressed: () {
                  if (selfUpdateSuffix == null) {
                    Navigator.of(context).pop(true);
                  } else {
                    action.startUpdateDownload(tag);
                  }
                },
              ),
            ),
          if (!isDownloading && !isReady && noLongerRemind)
            _TextLink(
              label: l10n.noLongerRemind,
              onPressed: () => Navigator.of(context).pop(false),
            ),
        ],
      ),
    );
  }
}

class _VersionChip extends StatelessWidget {
  const _VersionChip({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;
    return DecoratedBox(
      decoration: ShapeDecoration(
        color: context.raisedSurfaceLevel.colorOf(scheme),
        shape: AppShape.sm,
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
        child: Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TjText.captionStrong(context),
        ),
      ),
    );
  }
}

class _GroupChip extends StatelessWidget {
  const _GroupChip({required this.label, required this.tone});

  final String label;
  final TjChipTone tone;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;
    final brightness = scheme.brightness;
    final (foreground, background) = switch (tone) {
      TjChipTone.neutral => (
        scheme.onSurfaceVariant,
        context.raisedSurfaceLevel.colorOf(scheme),
      ),
      TjChipTone.brand => (
        scheme.primary,
        scheme.primary.withValues(alpha: 0.12),
      ),
      TjChipTone.ok => _status(BusinessPalette.okForegroundFor(brightness)),
      TjChipTone.warn => _status(
        BusinessPalette.warningForegroundFor(brightness),
      ),
      TjChipTone.danger => _status(
        BusinessPalette.errorForegroundFor(brightness),
      ),
    };
    return DecoratedBox(
      decoration: ShapeDecoration(color: background, shape: AppShape.sm),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
        child: Text(
          label,
          maxLines: 1,
          style: TjText.captionStrong(context).copyWith(color: foreground),
        ),
      ),
    );
  }

  static (Color, Color) _status(Color color) =>
      (color, color.withValues(alpha: 0.12));
}

class _ChangelogGroup {
  const _ChangelogGroup({
    required this.title,
    required this.tone,
    required this.entries,
  });

  final String title;
  final TjChipTone tone;
  final List<String> entries;
}

class _ChangelogBox extends StatelessWidget {
  const _ChangelogBox({
    this.groups = const [],
    this.bullets = const [],
    this.body,
  });

  final List<_ChangelogGroup> groups;
  final List<String> bullets;
  final String? body;

  @override
  Widget build(BuildContext context) {
    final bulletStyle = TjText.footnote(context).copyWith(height: 19 / 13);
    final blocks = <Widget>[
      for (final group in groups)
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 6,
          children: [
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: _GroupChip(label: group.title, tone: group.tone),
            ),
            for (final entry in group.entries)
              Padding(
                padding: const EdgeInsets.only(left: 4),
                child: Text('· $entry', style: bulletStyle),
              ),
          ],
        ),
      if (groups.isEmpty && bullets.isNotEmpty)
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 6,
          children: [
            for (final bullet in bullets)
              Padding(
                padding: const EdgeInsets.only(left: 4),
                child: Text('· $bullet', style: bulletStyle),
              ),
          ],
        ),
      if (groups.isEmpty && bullets.isEmpty && body != null)
        Text(body!, style: bulletStyle),
    ];
    return DecoratedBox(
      decoration: ShapeDecoration(
        color: context.raisedSurfaceLevel.colorOf(context.colorScheme),
        shape: AppShape.md,
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxHeight: 320),
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 10,
            children: blocks,
          ),
        ),
      ),
    );
  }
}

class _ProgressRail extends StatelessWidget {
  const _ProgressRail({required this.download});

  final UpdateDownloading download;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;
    return ClipRSuperellipse(
      borderRadius: AppRadius.full,
      child: SizedBox(
        height: 6,
        child: ColoredBox(
          color: context.raisedSurfaceLevel.colorOf(scheme),
          child: download.total > 0
              ? FractionallySizedBox(
                  alignment: AlignmentDirectional.centerStart,
                  widthFactor: (download.received / download.total).clamp(
                    0.0,
                    1.0,
                  ),
                  child: ColoredBox(color: scheme.primary),
                )
              : const SizedBox.expand(),
        ),
      ),
    );
  }
}

class _TextLink extends StatelessWidget {
  const _TextLink({required this.label, required this.onPressed});

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => PressSurface(
    fill: const Color(0x00000000),
    shape: AppShape.sm,
    look: PressLook.tint,
    onPressed: onPressed,
    padding: const EdgeInsets.symmetric(vertical: 2),
    child: Text(
      label,
      textAlign: TextAlign.center,
      style: TjText.footnote(context),
    ),
  );
}
