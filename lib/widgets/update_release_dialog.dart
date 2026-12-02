import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/models/models.dart';
import 'package:fl_clash/state.dart';
import 'package:fl_clash/ui/icons/icons.dart';
import 'package:fl_clash/ui/tj/tj.dart';
import 'package:flutter/widgets.dart';
import 'package:prism_ui/prism_ui.dart';

class UpdateReleaseDialog extends StatelessWidget {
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
    final target = tag.startsWith('v') ? tag.substring(1) : tag;
    return 'v$current → v$target';
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.appLocalizations;
    final scheme = context.colorScheme;
    final version = parseReleaseChangelog(body);
    final groups = version?.visibleGroups ?? const <ChangelogGroup>[];
    final bullets = groups.isEmpty ? parseReleaseBody(body) : const <String>[];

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
                        data: IconThemeData(size: 20, color: scheme.primary),
                        child: const GlyphIcon(AppGlyphs.cloudDownload),
                      ),
                      const SizedBox(width: TjSpace.sm),
                      Expanded(
                        child: Text(
                          l10n.discoverNewVersion,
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
                      label: _versionLabel(),
                      tone: TjChipTone.brand,
                      tabular: true,
                    ),
                  ),
                  const SizedBox(height: TjSpace.md),
                  if (groups.isNotEmpty)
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
                          onPressed: () => Navigator.of(context).pop(true),
                        ),
                      ),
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
