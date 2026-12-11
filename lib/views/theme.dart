import 'dart:async';
import 'dart:io';
import 'dart:math';

import 'package:fl_clash/ui/business_style.dart';
import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/common/theme_background.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/l10n/l10n.dart';
import 'package:fl_clash/models/models.dart';
import 'package:fl_clash/plugins/app.dart';
import 'package:fl_clash/providers/config.dart';
import 'package:fl_clash/providers/state.dart';
import 'package:fl_clash/state.dart';
import 'package:fl_clash/ui/feedback/feedback.dart';
import 'package:fl_clash/ui/icons/icons.dart';
import 'package:fl_clash/ui/tj/tj.dart';
import 'package:fl_clash/ui/app_background.dart';
import 'package:fl_clash/views/font_family.dart';
import 'package:fl_clash/views/dashboard/widgets/segmented.dart';
import 'package:fl_clash/views/theme_preview.dart';
import 'package:fl_clash/views/theme_presets.dart';
import 'package:fl_clash/widgets/widgets.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

class ThemeView extends StatelessWidget {
  const ThemeView({super.key, this.business = false});

  final bool business;

  @override
  Widget build(BuildContext context) {
    if (business) {
      return BaseScaffold(
        title: context.appLocalizations.businessPersonalizationTitle,
        body: const _BusinessThemeContent(),
      );
    }
    final appLocalizations = context.appLocalizations;
    return BaseScaffold(
      title: appLocalizations.theme,
      body: ListView(
        padding: EdgeInsets.fromLTRB(
          MacOSMetrics.pageMargin(context, fallback: 0),
          context.appBarInset,
          MacOSMetrics.pageMargin(context, fallback: 0),
          32 + context.bottomInset,
        ),
        children: [
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 960),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const ThemeLivePreview(),
                  const SizedBox(height: 16),
                  const _ThemeModeItem(),
                  const SizedBox(height: 16),
                  const _PrimaryColorItem(),
                  const SizedBox(height: 16),
                  if (MacOSStyle.of(context)) ...[
                    const _FollowSystemAccentItem(),
                    const SizedBox(height: 16),
                  ],
                  const _FontFamilyItem(),
                  const SizedBox(height: 16),
                  const _TextScaleFactorItem(),
                  const SizedBox(height: 16),
                  const _PureBlackItem(),
                  const SizedBox(height: 16),
                  const _NavigationBarItem(),
                  const SizedBox(height: 16),
                  const _TabAnimationItem(),
                  const SizedBox(height: 16),
                  const _LiquidGlassItem(),
                  const SizedBox(height: 16),
                  if (system.isDesktop) ...[
                    const _CompactSidebarItem(),
                    const SizedBox(height: 16),
                  ],
                  if (system.isWindows) ...[
                    const _SidebarBlurItem(),
                    const SizedBox(height: 16),
                  ],
                  const _BackgroundItem(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FollowSystemAccentItem extends StatelessWidget {
  const _FollowSystemAccentItem();

  @override
  Widget build(BuildContext context) => Consumer(
    builder: (context, ref, _) {
      final followsSystem = ref.watch(
        themeSettingProvider.select((state) => state.followSystemAccent),
      );
      final l10n = context.appLocalizations;
      return ListItem(
        title: Text(l10n.followSystemAccent),
        padding: EdgeInsets.zero,
        minVerticalPadding: 4,
        trailing: BusinessSegmented<bool>(
          items: [
            BusinessSegment(value: true, label: l10n.followSystem),
            BusinessSegment(value: false, label: l10n.custom),
          ],
          selected: followsSystem,
          onSelected: (value) => ref
              .read(themeSettingProvider.notifier)
              .update((state) => state.copyWith(followSystemAccent: value)),
        ),
      );
    },
  );
}

class _BusinessThemeContent extends ConsumerWidget {
  const _BusinessThemeContent();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.appLocalizations;
    return ListView(
      padding: EdgeInsets.only(
        top: context.contentTopPadding,
        bottom: context.bottomInset + TjSpace.xxl,
      ),
      children: [
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 920),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const ThemeLivePreview(),
                TjSection(
                  first: true,
                  title: l10n.themePresets,
                  children: const [_ThemePresetPicker()],
                ),
                TjSection(
                  title: l10n.businessToolsAppearance,
                  children: [
                    const _AppearanceSelector(),
                    TjRow.toggle(
                      leading: const GlyphIcon(AppGlyphs.pureBlack),
                      title: l10n.pureBlackMode,
                      subtitle: l10n.pureBlackDesc,
                      value: ref.watch(
                        themeSettingProvider.select((state) => state.pureBlack),
                      ),
                      onChanged: (value) => ref
                          .read(themeSettingProvider.notifier)
                          .update((state) => state.copyWith(pureBlack: value)),
                    ),
                  ],
                ),
                TjSection(
                  title: l10n.businessAccentColor,
                  children: const [_AccentColorPicker()],
                ),
                const _BackgroundItem(),
                if (system.isAndroid) const _AndroidLauncherIconSection(),
                TjSection(
                  title: l10n.textScale,
                  children: const [_TextSizeSelector()],
                ),
                if (system.isDesktop)
                  const TjSection(children: [_CompactSidebarItem()]),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _AppearanceSelector extends ConsumerWidget {
  const _AppearanceSelector();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selected = ref.watch(
      themeSettingProvider.select((state) => state.themeMode),
    );
    return Padding(
      padding: const EdgeInsets.all(TjSpace.md),
      child: Row(
        spacing: TjSpace.xs,
        children: [
          for (final mode in const [
            ThemeMode.system,
            ThemeMode.light,
            ThemeMode.dark,
          ])
            Expanded(
              child: _AppearanceCard(mode: mode, selected: mode == selected),
            ),
        ],
      ),
    );
  }
}

class _ThemePresetPicker extends ConsumerWidget {
  const _ThemePresetPicker();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = ref.watch(themeSettingProvider);
    final selected = matchingThemePreset(theme, desktop: system.isDesktop);
    final selectedSaved = theme.savedThemes
        .where((saved) => matchesSavedTheme(saved, theme))
        .firstOrNull;
    final l10n = context.appLocalizations;
    final names = {
      'default': l10n.themePresetDefault,
      'midnight': l10n.themePresetMidnight,
      'aurora': l10n.themePresetAurora,
      'minimal': l10n.themePresetMinimal,
      'warmGold': l10n.themePresetWarmGold,
    };
    final selectedName =
        selectedSaved?.name ??
        (selected == null ? l10n.custom : names[selected.id]!);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TjRow.value(title: l10n.currentThemeSet, value: selectedName),
        SizedBox(
          height: 142,
          child: PrismListView(
            padding: const EdgeInsets.symmetric(horizontal: TjSpace.md),
            scrollDirection: Axis.horizontal,
            itemCount: themePresets.length + theme.savedThemes.length,
            gap: TjSpace.sm,
            itemBuilder: (context, index) {
              if (index < themePresets.length) {
                final preset = themePresets[index];
                return _ThemeSetCard(
                  name: names[preset.id]!,
                  background: preset.background,
                  color: Color(preset.primaryColor),
                  selected: selected?.id == preset.id,
                  onPressed: () async {
                    if (theme.background == 'custom' &&
                        theme.customBackgroundId == null) {
                      await removeThemeBackground();
                    }
                    ref
                        .read(themeSettingProvider.notifier)
                        .update(
                          (state) => applyThemePreset(
                            state,
                            preset,
                            desktop: system.isDesktop,
                          ),
                        );
                  },
                );
              }
              final saved = theme.savedThemes[index - themePresets.length];
              final card = _ThemeSetCard(
                name: saved.name,
                background: saved.background,
                customBackgroundId: saved.customBackgroundId,
                color: Color(saved.primaryColor ?? defaultPrimaryColor),
                selected: matchesSavedTheme(saved, theme),
                onPressed: () => ref
                    .read(themeSettingProvider.notifier)
                    .update((state) => applySavedTheme(state, saved)),
              );
              return ContextMenuRegion(
                menuItems: [
                  PopupMenuItem(
                    glyph: AppGlyphs.settings,
                    label: l10n.renameLook,
                    onPressed: () =>
                        unawaited(_renameSavedTheme(context, ref, saved)),
                  ),
                  PopupMenuItem(
                    danger: true,
                    glyph: AppGlyphs.delete,
                    label: l10n.deleteLook,
                    onPressed: () =>
                        unawaited(_deleteSavedTheme(ref, theme, saved)),
                  ),
                ],
                child: card,
              );
            },
          ),
        ),
        TjRow.value(
          title: l10n.myThemes,
          value: '${theme.savedThemes.length}/3',
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(
            TjSpace.md,
            0,
            TjSpace.md,
            TjSpace.sm,
          ),
          child: _DashedThemeSaveButton(
            label: l10n.saveCurrentLook,
            enabled: theme.savedThemes.length < 3,
            onPressed: () => unawaited(_saveCurrentTheme(context, ref, theme)),
          ),
        ),
      ],
    );
  }
}

class _ThemeSetCard extends StatelessWidget {
  const _ThemeSetCard({
    required this.name,
    required this.background,
    this.customBackgroundId,
    required this.color,
    required this.selected,
    required this.onPressed,
  });

  final String name;
  final String background;
  final String? customBackgroundId;
  final Color color;
  final bool selected;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => PressSurface(
    fill: context.raisedSurfaceLevel.colorOf(context.colorScheme),
    shape: AppShape.all(AppCorner.md),
    onPressed: onPressed,
    child: SizedBox(
      width: 132,
      child: Padding(
        padding: const EdgeInsets.all(TjSpace.xs),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: ClipRSuperellipse(
                borderRadius: AppRadius.sm,
                child: ColoredBox(
                  color: context.colorScheme.surface,
                  child: Stack(
                    children: [
                      Positioned.fill(
                        child: background == 'solid'
                            ? const SizedBox.shrink()
                            : background == 'custom'
                            ? ValueListenableBuilder<int>(
                                valueListenable: themeBackgroundRevision,
                                builder: (context, _, _) =>
                                    FutureBuilder<File?>(
                                      future: existingThemeBackground(
                                        id: customBackgroundId,
                                      ),
                                      builder: (context, snapshot) =>
                                          snapshot.data == null
                                          ? const SizedBox.shrink()
                                          : Image.file(
                                              snapshot.data!,
                                              fit: BoxFit.cover,
                                            ),
                                    ),
                              )
                            : Image.asset(
                                'assets/images/backgrounds/$background.jpg',
                                fit: BoxFit.cover,
                                cacheHeight:
                                    (80 *
                                            MediaQuery.devicePixelRatioOf(
                                              context,
                                            ))
                                        .round(),
                              ),
                      ),
                      Align(
                        alignment: Alignment.bottomLeft,
                        child: Padding(
                          padding: const EdgeInsets.all(TjSpace.sm),
                          child: DecoratedBox(
                            decoration: ShapeDecoration(
                              color: color,
                              shape: AppShape.full,
                            ),
                            child: const SizedBox(width: 38, height: 8),
                          ),
                        ),
                      ),
                      if (selected)
                        const Positioned(
                          top: -5,
                          right: -5,
                          child: BusinessSelectionBadge(),
                        ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: TjSpace.xs),
            Row(
              children: [
                Expanded(
                  child: Text(
                    name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TjText.footnoteStrong(context),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    ),
  );
}

Future<void> _saveCurrentTheme(
  BuildContext context,
  WidgetRef ref,
  ThemeProps theme,
) async {
  final l10n = context.appLocalizations;
  final id = const Uuid().v4();
  try {
    if (theme.background == 'custom') {
      final image = await saveThemeBackground(
        id,
        sourceId: theme.customBackgroundId,
      );
      if (image == null) throw StateError('Missing custom background');
    }
    final saved = saveThemeProps(
      theme,
      id: id,
      name: '${l10n.myThemeName} ${theme.savedThemes.length + 1}',
    );
    ref
        .read(themeSettingProvider.notifier)
        .update(
          (state) => state.copyWith(
            savedThemes: [...state.savedThemes, saved],
            customBackgroundId: saved.customBackgroundId,
          ),
        );
  } catch (_) {
    dialogs.showBanner(l10n.saveLookFailed, level: BannerLevel.error);
  }
}

Future<void> _renameSavedTheme(
  BuildContext context,
  WidgetRef ref,
  SavedThemeProps saved,
) async {
  final l10n = context.appLocalizations;
  final name = await dialogs.showCommonDialog<String>(
    child: InputDialog(
      title: l10n.renameLook,
      value: saved.name,
      labelText: l10n.name,
      inputFormatters: TextInputLimits.limit(TextInputLimits.name),
      validator: (value) =>
          value?.trim().isNotEmpty == true ? null : l10n.emptyTip(l10n.name),
    ),
  );
  if (name == null) return;
  ref
      .read(themeSettingProvider.notifier)
      .update(
        (state) => state.copyWith(
          savedThemes: [
            for (final item in state.savedThemes)
              if (item.id == saved.id)
                item.copyWith(name: name.trim())
              else
                item,
          ],
        ),
      );
}

Future<void> _deleteSavedTheme(
  WidgetRef ref,
  ThemeProps theme,
  SavedThemeProps saved,
) async {
  final active =
      theme.background == 'custom' &&
      theme.customBackgroundId == saved.customBackgroundId &&
      saved.customBackgroundId != null;
  if (active) await restoreSavedThemeBackground(saved.id);
  ref
      .read(themeSettingProvider.notifier)
      .update(
        (state) => state.copyWith(
          savedThemes: [
            for (final item in state.savedThemes)
              if (item.id != saved.id) item,
          ],
          customBackgroundId: active ? null : state.customBackgroundId,
        ),
      );
  if (saved.background == 'custom') {
    await removeThemeBackground(id: saved.id);
  }
}

class _DashedThemeSaveButton extends StatelessWidget {
  const _DashedThemeSaveButton({
    required this.label,
    required this.enabled,
    required this.onPressed,
  });

  final String label;
  final bool enabled;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => CustomPaint(
    foregroundPainter: _DashedThemeBorder(
      enabled
          ? context.colorScheme.outlineVariant
          : context.colorScheme.surface,
    ),
    child: PressSurface(
      fill: context.raisedSurfaceLevel.colorOf(context.colorScheme),
      shape: AppShape.all(AppCorner.md),
      onPressed: enabled ? onPressed : null,
      child: SizedBox(
        height: 44,
        child: Center(
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const GlyphIcon(AppGlyphs.add, size: 18),
              const SizedBox(width: TjSpace.xs),
              Text(label, style: TjText.footnoteStrong(context)),
            ],
          ),
        ),
      ),
    ),
  );
}

class _DashedThemeBorder extends CustomPainter {
  const _DashedThemeBorder(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = (Offset.zero & size).deflate(0.7);
    final path = AppShape.all(AppCorner.md).getOuterPath(rect);
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4;
    for (final metric in path.computeMetrics()) {
      var distance = 0.0;
      while (distance < metric.length) {
        final end = min(distance + 5, metric.length);
        canvas.drawPath(metric.extractPath(distance, end), paint);
        distance += 9;
      }
    }
  }

  @override
  bool shouldRepaint(_DashedThemeBorder oldDelegate) =>
      color != oldDelegate.color;
}

class _AppearanceCard extends ConsumerWidget {
  const _AppearanceCard({required this.mode, required this.selected});

  final ThemeMode mode;
  final bool selected;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.appLocalizations;
    final scheme = context.colorScheme;
    final level = context.raisedSurfaceLevel;
    return PressSurface(
      fill: level.colorOf(scheme),
      shape: AppShape.all(AppCorner.md).copyWith(
        side: BorderSide(
          color: selected ? scheme.primary : scheme.outlineVariant,
          width: selected ? 2 : 1,
        ),
      ),
      onPressed: () => ref
          .read(themeSettingProvider.notifier)
          .update((state) => state.copyWith(themeMode: mode)),
      child: Padding(
        padding: const EdgeInsets.all(TjSpace.xs),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(height: 44, child: _AppearancePreview(mode: mode)),
            const SizedBox(height: TjSpace.xxs),
            Text(
              switch (mode) {
                ThemeMode.system => l10n.businessFollowSystem,
                ThemeMode.light => l10n.light,
                ThemeMode.dark => l10n.dark,
              },
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TjText.footnote(context).copyWith(
                color: selected ? accentInkOf(scheme) : scheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AppearancePreview extends StatelessWidget {
  const _AppearancePreview({required this.mode});

  final ThemeMode mode;

  @override
  Widget build(BuildContext context) {
    if (mode == ThemeMode.system) {
      return const ClipRSuperellipse(
        borderRadius: AppRadius.sm,
        child: Row(
          children: [
            Expanded(
              child: _MiniAppearanceSurface(brightness: Brightness.light),
            ),
            Expanded(
              child: _MiniAppearanceSurface(brightness: Brightness.dark),
            ),
          ],
        ),
      );
    }
    return ClipRSuperellipse(
      borderRadius: AppRadius.sm,
      child: _MiniAppearanceSurface(
        brightness: mode == ThemeMode.light
            ? Brightness.light
            : Brightness.dark,
      ),
    );
  }
}

class _MiniAppearanceSurface extends ConsumerWidget {
  const _MiniAppearanceSurface({required this.brightness});

  final Brightness brightness;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheme = ref.watch(genColorSchemeProvider(brightness));
    return ColoredBox(
      color: scheme.surface,
      child: Padding(
        padding: const EdgeInsets.all(TjSpace.xs),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            DecoratedBox(
              decoration: ShapeDecoration(
                color: scheme.onSurfaceVariant.withValues(alpha: 0.35),
                shape: AppShape.full,
              ),
              child: const SizedBox(width: 24, height: 5),
            ),
            DecoratedBox(
              decoration: ShapeDecoration(
                color: scheme.primary,
                shape: AppShape.circle,
              ),
              child: const SizedBox.square(dimension: 12),
            ),
          ],
        ),
      ),
    );
  }
}

class _AccentColorPicker extends ConsumerWidget {
  const _AccentColorPicker();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.appLocalizations;
    final scheme = context.colorScheme;
    final selected = ref.watch(
      themeSettingProvider.select((state) => state.primaryColor),
    );
    const curated = curatedAccentColors;
    final defaultSelected = selected == null || selected == defaultPrimaryColor;
    final custom =
        selected != null && !defaultSelected && !curated.contains(selected)
        ? Color(selected)
        : null;
    return Padding(
      padding: const EdgeInsets.all(TjSpace.md),
      child: Wrap(
        spacing: TjSpace.sm,
        runSpacing: TjSpace.sm,
        children: [
          for (var index = 0; index < curated.length; index++)
            _ColorSwatch(
              color: Color(curated[index]),
              systemColor: scheme.primary,
              businessSelection: true,
              isSelected: defaultSelected
                  ? index == 0
                  : selected == curated[index],
              label: _accentLabel(l10n, index),
              onPressed: () => ref
                  .read(themeSettingProvider.notifier)
                  .update(
                    (state) => state.copyWith(primaryColor: curated[index]),
                  ),
            ),
          if (custom != null)
            _ColorSwatch(
              color: custom,
              systemColor: custom,
              businessSelection: true,
              isSelected: true,
              label: l10n.custom,
              onPressed: () => _addCustomAccent(context, ref),
            )
          else
            _AddColorButton(onPressed: () => _addCustomAccent(context, ref)),
        ],
      ),
    );
  }
}

String _accentLabel(AppLocalizations l10n, int index) => switch (index) {
  0 => l10n.accentTianjiBlue,
  1 => l10n.accentTeal,
  2 => l10n.accentViolet,
  3 => l10n.accentCoral,
  4 => l10n.accentAmber,
  5 => l10n.accentGraphite,
  6 => l10n.accentSakura,
  _ => l10n.accentForest,
};

void _showCustomColorSheet(
  BuildContext context,
  Color initialColor,
  ValueChanged<int> onConfirmed,
) {
  showSheet<void>(
    context: context,
    props: const SheetProps(detents: [0.9]),
    builder: (_) => _CustomColorSheet(
      initialColor: initialColor,
      onConfirmed: (color) {
        if (context.mounted) {
          onConfirmed(color);
        }
      },
    ),
  );
}

void _addCustomAccent(BuildContext context, WidgetRef ref) {
  final primaryColor = ref.read(themeSettingProvider).primaryColor;
  _showCustomColorSheet(
    context,
    primaryColor != null
        ? Color(primaryColor)
        : ref.read(dynamicColorProvider).accentColor,
    (color) => ref
        .read(themeSettingProvider.notifier)
        .update(
          (state) => state.copyWith(
            primaryColors: state.primaryColors.contains(color)
                ? state.primaryColors
                : [...state.primaryColors, color],
            primaryColor: color,
          ),
        ),
  );
}

class _TextSizeSelector extends ConsumerWidget {
  const _TextSizeSelector();

  static const _scales = [null, 1.0, 1.1, 1.2];

  int _indexOf(TextScale textScale) {
    if (!textScale.enable) return 0;
    if (textScale.scale < 1.05) return 1;
    if (textScale.scale < 1.15) return 2;
    return 3;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.appLocalizations;
    final scheme = context.colorScheme;
    final textScale = ref.watch(
      themeSettingProvider.select((state) => state.textScale),
    );
    final selected = _indexOf(textScale);
    final labels = [
      l10n.businessFollowSystem,
      l10n.standard,
      l10n.large,
      l10n.extraLarge,
    ];
    return Padding(
      padding: const EdgeInsets.all(TjSpace.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            spacing: TjSpace.xs,
            children: [
              for (var index = 0; index < _scales.length; index++)
                Expanded(
                  child: PressSurface(
                    fill: context.raisedSurfaceLevel.colorOf(scheme),
                    shape: AppShape.all(AppCorner.md).copyWith(
                      side: BorderSide(
                        color: index == selected
                            ? scheme.primary
                            : scheme.outlineVariant,
                        width: index == selected ? 2 : 1,
                      ),
                    ),
                    onPressed: () => ref
                        .read(themeSettingProvider.notifier)
                        .update(
                          (state) => state.copyWith(
                            textScale: _scales[index] == null
                                ? const TextScale(enable: false)
                                : TextScale(
                                    enable: true,
                                    scale: _scales[index]!,
                                  ),
                          ),
                        ),
                    child: SizedBox(
                      height: 52,
                      child: Center(
                        child: Text(
                          labels[index],
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TjText.footnote(context).copyWith(
                            color: index == selected
                                ? scheme.primary
                                : scheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: TjSpace.md),
          DecoratedBox(
            decoration: ShapeDecoration(
              color: context.raisedSurfaceLevel.colorOf(scheme),
              shape: AppShape.all(AppCorner.md),
            ),
            child: Padding(
              padding: const EdgeInsets.all(TjSpace.md),
              child: Text(l10n.textScalePreview, style: TjText.body(context)),
            ),
          ),
        ],
      ),
    );
  }
}

class _ThemeModeItem extends ConsumerWidget {
  const _ThemeModeItem();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final appLocalizations = context.appLocalizations;
    final themeMode = ref.watch(
      themeSettingProvider.select((state) => state.themeMode),
    );
    final floatingBar = ref.watch(_floatingBarProvider);
    final liquidGlass = ref.watch(_liquidGlassProvider);
    final light = MiniScreen(
      colorScheme: ref.watch(genColorSchemeProvider(Brightness.light)),
      floatingBar: floatingBar,
      liquidGlass: liquidGlass,
    );
    final dark = MiniScreen(
      colorScheme: ref.watch(genColorSchemeProvider(Brightness.dark)),
      floatingBar: floatingBar,
      liquidGlass: liquidGlass,
    );
    return PreviewChoiceGroup<ThemeMode>(
      info: Info(label: appLocalizations.themeMode, glyph: AppGlyphs.sun),
      value: themeMode,
      choices: [
        PreviewChoice(
          value: ThemeMode.system,
          label: appLocalizations.auto,
          pictogram: MiniScreenThumb(
            screen: MiniSplitScreen(light: light, dark: dark),
          ),
        ),
        PreviewChoice(
          value: ThemeMode.light,
          label: appLocalizations.light,
          pictogram: MiniScreenThumb(screen: light),
        ),
        PreviewChoice(
          value: ThemeMode.dark,
          label: appLocalizations.dark,
          pictogram: MiniScreenThumb(screen: dark),
        ),
      ],
      onChanged: (value) {
        ref
            .read(themeSettingProvider.notifier)
            .update((state) => state.copyWith(themeMode: value));
      },
    );
  }
}

class _PrimaryColorItem extends ConsumerWidget {
  const _PrimaryColorItem();

  Future<void> _handleReset(BuildContext context, WidgetRef ref) async {
    final res = await dialogs.showMessage(
      message: TextSpan(text: context.appLocalizations.resetTip),
      destructive: true,
      confirmText: context.appLocalizations.reset,
    );
    if (res != true || !context.mounted) {
      return;
    }
    ref.read(themeSettingProvider.notifier).update((state) {
      return state.copyWith(
        primaryColors: defaultPrimaryColors,
        primaryColor: defaultPrimaryColor,
        colorStyle: ColorStyle.vivid,
      );
    });
  }

  Future<void> _handleDelete(
    BuildContext context,
    WidgetRef ref,
    int color,
  ) async {
    final appLocalizations = context.appLocalizations;
    final res = await dialogs.showMessage(
      message: TextSpan(
        text: appLocalizations.deleteTip(appLocalizations.color),
      ),
      destructive: true,
      confirmText: appLocalizations.delete,
    );
    if (res != true || !context.mounted) {
      return;
    }
    ref.read(themeSettingProvider.notifier).update((state) {
      final primaryColors = List<int>.from(state.primaryColors)..remove(color);
      var primaryColor = state.primaryColor;
      if (primaryColor == color) {
        primaryColor = primaryColors.contains(defaultPrimaryColor)
            ? defaultPrimaryColor
            : null;
      }
      return state.copyWith(
        primaryColors: primaryColors,
        primaryColor: primaryColor,
      );
    });
  }

  void _showColorSheet(
    BuildContext context,
    Color initialColor,
    ValueChanged<int> onConfirmed,
  ) {
    showSheet<void>(
      context: context,
      props: const SheetProps(detents: [0.9]),
      builder: (_) => _CustomColorSheet(
        initialColor: initialColor,
        onConfirmed: (color) {
          if (context.mounted) {
            onConfirmed(color);
          }
        },
      ),
    );
  }

  void _handleAdd(BuildContext context, WidgetRef ref) {
    final primaryColor = ref.read(themeSettingProvider).primaryColor;
    _showColorSheet(
      context,
      primaryColor != null
          ? Color(primaryColor)
          : ref.read(dynamicColorProvider).accentColor,
      (color) => _update(
        ref,
        (state) => state.copyWith(
          primaryColors: state.primaryColors.contains(color)
              ? state.primaryColors
              : [...state.primaryColors, color],
          primaryColor: color,
        ),
      ),
    );
  }

  void _handleEdit(BuildContext context, WidgetRef ref, int color) {
    _showColorSheet(
      context,
      Color(color),
      (edited) => _update(ref, (state) {
        final index = state.primaryColors.indexOf(color);
        if (edited == color || index == -1) {
          return state;
        }
        final primaryColors = List<int>.from(state.primaryColors);
        if (primaryColors.contains(edited)) {
          primaryColors.removeAt(index);
        } else {
          primaryColors[index] = edited;
        }
        return state.copyWith(
          primaryColors: primaryColors,
          primaryColor: state.primaryColor == color
              ? edited
              : state.primaryColor,
        );
      }),
    );
  }

  void _update(WidgetRef ref, ThemeProps Function(ThemeProps state) update) {
    ref.read(themeSettingProvider.notifier).update(update);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final appLocalizations = context.appLocalizations;
    final themeColors = ref.watch(
      themeSettingProvider.select(
        (state) => ThemeColorsSelectorState(
          primaryColor: state.primaryColor,
          primaryColors: state.primaryColors,
          colorStyle: state.colorStyle,
          isDefault:
              state.primaryColor == defaultPrimaryColor &&
              intListEquality.equals(
                state.primaryColors,
                defaultPrimaryColors,
              ) &&
              state.colorStyle == ColorStyle.vivid,
        ),
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        InfoHeader(
          info: Info(
            label: appLocalizations.themeColor,
            glyph: AppGlyphs.palette,
          ),
          actions: [
            if (!themeColors.isDefault)
              _ResetButton(onPressed: () => _handleReset(context, ref)),
          ],
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 8,
            children: [
              _ColorSwatches(
                colors: [null, ...themeColors.primaryColors],
                selected: themeColors.primaryColor,
                onSelect: (color) => _update(
                  ref,
                  (state) => state.copyWith(primaryColor: color),
                ),
                onEdit: (color) => _handleEdit(context, ref, color),
                onDelete: (color) => _handleDelete(context, ref, color),
                onAdd: () => _handleAdd(context, ref),
              ),
              generateGroup([
                ListItem<ColorStyle>.options(
                  title: Text(appLocalizations.colorStyle),
                  options: ColorStyle.values,
                  value: themeColors.colorStyle,
                  textBuilder: (style) => style.label,
                  onChanged: (style) => _update(
                    ref,
                    (state) => state.copyWith(colorStyle: style),
                  ),
                ),
              ]),
            ],
          ),
        ),
      ],
    );
  }
}

class _ColorSwatches extends ConsumerWidget {
  const _ColorSwatches({
    required this.colors,
    required this.selected,
    required this.onSelect,
    required this.onEdit,
    required this.onDelete,
    required this.onAdd,
  });

  static const double _minGap = 6;

  // Lines the dots, not their selection rings, up with the rows' text.
  static const double _inset = 16 - (_ColorSwatch.size - _ColorSwatch.dot) / 2;

  final List<int?> colors;
  final int? selected;
  final ValueChanged<int?> onSelect;
  final ValueChanged<int> onEdit;
  final ValueChanged<int> onDelete;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final appLocalizations = context.appLocalizations;
    final colorScheme = context.colorScheme;
    final level = context.raisedSurfaceLevel;
    final systemColor = ref
        .watch(dynamicColorProvider)
        .seedOf(Theme.of(context).brightness);
    return Container(
      padding: const EdgeInsets.all(_inset),
      decoration: ShapeDecoration(
        color: level.colorOf(colorScheme),
        shape: AppShape.xl,
      ),
      child: SurfaceScope(
        level: level,
        child: LayoutBuilder(
          builder: (_, constraints) {
            const cell = _ColorSwatch.size;
            final width = constraints.maxWidth;
            final columns = max(
              1,
              ((width + _minGap) / (cell + _minGap)).floor(),
            );
            final gap = columns > 1
                ? ((width - columns * cell) / (columns - 1)).floorToDouble()
                : 0.0;
            return Wrap(
              spacing: gap,
              runSpacing: gap,
              children: [
                for (final color in colors)
                  _ColorSwatch(
                    color: color == null ? null : Color(color),
                    systemColor: systemColor,
                    isSelected: color == selected,
                    label: color == null
                        ? appLocalizations.followSystem
                        : Color(color).hex,
                    onPressed: () => onSelect(color),
                    menuItems: color == null
                        ? null
                        : [
                            PopupMenuItem(
                              glyph: AppGlyphs.edit,
                              label: appLocalizations.edit,
                              onPressed: () => onEdit(color),
                            ),
                            PopupMenuItem(
                              danger: true,
                              glyph: AppGlyphs.delete,
                              label: appLocalizations.delete,
                              onPressed: () => onDelete(color),
                            ),
                          ],
                  ),
                _AddColorButton(onPressed: onAdd),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _ColorSwatch extends StatelessWidget {
  const _ColorSwatch({
    required this.color,
    required this.systemColor,
    this.businessSelection = false,
    required this.isSelected,
    required this.label,
    required this.onPressed,
    this.menuItems,
  });

  static const double size = 56;
  static const double dot = 44;
  static const _duration = Duration(milliseconds: 200);

  static const double _badge = 20;

  /// Null follows the system's accent color, [systemColor].
  final Color? color;
  final Color systemColor;
  final bool businessSelection;
  final bool isSelected;
  final String label;
  final VoidCallback onPressed;
  final List<PopupMenuItem>? menuItems;

  @override
  Widget build(BuildContext context) {
    final fill = color ?? systemColor;
    final selected = isSelected;
    final swatch = SizedBox.square(
      dimension: size,
      child: PressSurface(
        fill: Colors.transparent,
        shape: AppShape.circle,
        ringStandsOff: selected && !businessSelection,
        selected: selected,
        childFills: true,
        onPressed: onPressed,
        child: Semantics(
          label: label,
          child: Stack(
            alignment: Alignment.center,
            children: [
              if (!businessSelection)
                AnimatedOpacity(
                  opacity: selected ? 1 : 0,
                  duration: _duration,
                  child: DecoratedBox(
                    decoration: ShapeDecoration(
                      shape: AppShape.circle.copyWith(
                        side: BorderSide(
                          color:
                              ThemeData.estimateBrightnessForColor(fill) ==
                                  Brightness.dark
                              ? Colors.white
                              : Colors.black,
                          width: 2.5,
                        ),
                      ),
                    ),
                    child: const SizedBox.expand(),
                  ),
                ),
              SizedBox.square(
                dimension: dot,
                child: DecoratedBox(
                  decoration: ShapeDecoration(
                    color: fill,
                    shape: AppShape.circle,
                  ),
                ),
              ),
              if (color == null && !MacOSStyle.of(context))
                const Positioned(
                  right: 0,
                  bottom: 0,
                  child: _EyedropperBadge(size: _badge),
                ),
              if (businessSelection && selected)
                const Positioned(
                  top: -5,
                  right: -5,
                  child: BusinessSelectionBadge(),
                )
              else if (!businessSelection && MacOSStyle.of(context)) ...[
                if (selected)
                  DrawnCheck(
                    size: 18,
                    color:
                        ThemeData.estimateBrightnessForColor(fill) ==
                            Brightness.dark
                        ? Colors.white
                        : Colors.black,
                  ),
              ] else if (!businessSelection)
                AnimatedScale(
                  scale: selected ? 1 : 0,
                  duration: _duration,
                  curve: Curves.easeOutBack,
                  child: DrawnCheck(
                    size: 18,
                    color:
                        ThemeData.estimateBrightnessForColor(fill) ==
                            Brightness.dark
                        ? Colors.white
                        : Colors.black,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
    final menuItems = this.menuItems;
    if (menuItems == null) {
      return swatch;
    }
    return ContextMenuRegion(menuItems: menuItems, child: swatch);
  }
}

class _EyedropperBadge extends StatelessWidget {
  const _EyedropperBadge({required this.size});

  static const double _gap = 2;

  final double size;

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.colorScheme;
    return Container(
      width: size,
      height: size,
      padding: const EdgeInsets.all(_gap),
      decoration: ShapeDecoration(
        color: context.surfaceLevel.colorOf(colorScheme),
        shape: AppShape.circle,
      ),
      child: DecoratedBox(
        decoration: ShapeDecoration(
          color: context.raisedSurfaceLevel.colorOf(colorScheme),
          shape: AppShape.circle,
        ),
        child: Center(
          child: GlyphIcon(
            AppGlyphs.eyedropper,
            size: size - _gap * 2 - 4,
            color: colorScheme.onSurface,
          ),
        ),
      ),
    );
  }
}

class _AddColorButton extends StatelessWidget {
  const _AddColorButton({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.colorScheme;
    return Tooltip(
      message: context.appLocalizations.add,
      child: SizedBox.square(
        dimension: _ColorSwatch.size,
        child: PressSurface(
          fill: Colors.transparent,
          shape: AppShape.circle,
          childFills: true,
          onPressed: onPressed,
          child: Center(
            child: Container(
              width: _ColorSwatch.dot,
              height: _ColorSwatch.dot,
              decoration: ShapeDecoration(
                color: context.raisedSurfaceLevel.colorOf(colorScheme),
                shape: AppShape.circle,
              ),
              child: GlyphIcon(
                AppGlyphs.add,
                size: 20,
                color: colorScheme.onSurfaceVariant,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

final _floatingBarProvider = appSettingProvider.select(
  (state) => state.floatingNavigationBar,
);

final _liquidGlassProvider = themeSettingProvider.select(
  (state) => state.liquidGlass != LiquidGlassMode.none,
);

class _PureBlackItem extends ConsumerWidget {
  const _PureBlackItem();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final appLocalizations = context.appLocalizations;
    final pureBlack = ref.watch(
      themeSettingProvider.select((state) => state.pureBlack),
    );
    final floatingBar = ref.watch(_floatingBarProvider);
    final liquidGlass = ref.watch(_liquidGlassProvider);
    Widget preview(bool pureBlack) => MiniScreenThumb(
      screen: MiniScreen(
        colorScheme: ref.watch(
          genColorSchemeProvider(Brightness.dark, pureBlack: pureBlack),
        ),
        floatingBar: floatingBar,
        liquidGlass: liquidGlass,
      ),
    );
    return PreviewChoiceGroup<bool>(
      info: Info(
        label: appLocalizations.pureBlackMode,
        glyph: AppGlyphs.pureBlack,
      ),
      value: pureBlack,
      choices: [
        PreviewChoice(
          value: false,
          label: appLocalizations.standard,
          pictogram: preview(false),
        ),
        PreviewChoice(
          value: true,
          label: appLocalizations.pureBlack,
          pictogram: preview(true),
        ),
      ],
      onChanged: (value) {
        ref
            .read(themeSettingProvider.notifier)
            .update((state) => state.copyWith(pureBlack: value));
      },
    );
  }
}

class _NavigationBarItem extends ConsumerWidget {
  const _NavigationBarItem();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final appLocalizations = context.appLocalizations;
    final floatingBar = ref.watch(_floatingBarProvider);
    final liquidGlass = ref.watch(_liquidGlassProvider);
    final colorScheme = context.colorScheme;
    return PreviewChoiceGroup<bool>(
      info: Info(
        label: appLocalizations.navigationBarStyle,
        glyph: AppGlyphs.layers,
      ),
      value: floatingBar,
      choices: [
        PreviewChoice(
          value: true,
          label: appLocalizations.floating,
          pictogram: MiniScreenThumb(
            screen: MiniScreen(
              colorScheme: colorScheme,
              floatingBar: true,
              liquidGlass: liquidGlass,
            ),
          ),
        ),
        PreviewChoice(
          value: false,
          label: appLocalizations.docked,
          pictogram: MiniScreenThumb(
            screen: MiniScreen(colorScheme: colorScheme, floatingBar: false),
          ),
        ),
      ],
      onChanged: (value) {
        ref
            .read(appSettingProvider.notifier)
            .update((state) => state.copyWith(floatingNavigationBar: value));
      },
    );
  }
}

class _TabAnimationItem extends ConsumerWidget {
  const _TabAnimationItem();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final appLocalizations = context.appLocalizations;
    final tabAnimation = ref.watch(
      appSettingProvider.select((state) => state.tabAnimation),
    );
    final floatingBar = ref.watch(_floatingBarProvider);
    final liquidGlass = ref.watch(_liquidGlassProvider);
    final colorScheme = context.colorScheme;
    Widget switching(TabAnimation tabAnimation) => MiniScreenThumb(
      screen: MiniScreen(
        colorScheme: colorScheme,
        floatingBar: floatingBar,
        liquidGlass: liquidGlass,
        selected: 1,
        previous: 0,
        progress: 0.55,
        tabAnimation: tabAnimation,
      ),
    );
    return PreviewChoiceGroup<TabAnimation>(
      info: Info(label: appLocalizations.tabAnimation, glyph: AppGlyphs.motion),
      value: tabAnimation,
      choices: [
        PreviewChoice(
          value: TabAnimation.slide,
          label: appLocalizations.slide,
          pictogram: switching(TabAnimation.slide),
        ),
        PreviewChoice(
          value: TabAnimation.fade,
          label: appLocalizations.fade,
          pictogram: switching(TabAnimation.fade),
        ),
      ],
      onChanged: (value) {
        ref
            .read(appSettingProvider.notifier)
            .update((state) => state.copyWith(tabAnimation: value));
      },
    );
  }
}

class _LiquidGlassItem extends ConsumerWidget {
  const _LiquidGlassItem();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final appLocalizations = context.appLocalizations;
    final mode = ref.watch(
      themeSettingProvider.select((state) => state.liquidGlass),
    );
    final colorScheme = context.colorScheme;
    // Floating either way, as a docked bar stays a fill, over the list page,
    // whose rows run on under the bar where glass shows them.
    Widget preview(bool liquidGlass) => MiniScreenThumb(
      screen: MiniScreen(
        colorScheme: colorScheme,
        floatingBar: true,
        liquidGlass: liquidGlass,
        selected: 1,
      ),
    );
    return PreviewChoiceGroup<LiquidGlassMode>(
      info: Info(
        label: appLocalizations.liquidGlass,
        glyph: AppGlyphs.liquidGlass,
      ),
      value: mode,
      choices: [
        PreviewChoice(
          value: LiquidGlassMode.none,
          label: appLocalizations.none,
          pictogram: preview(false),
        ),
        PreviewChoice(
          value: LiquidGlassMode.standard,
          label: appLocalizations.standard,
          pictogram: preview(true),
        ),
        PreviewChoice(
          value: LiquidGlassMode.ultra,
          label: appLocalizations.ultra,
          pictogram: preview(true),
        ),
      ],
      onChanged: (value) {
        ref
            .read(themeSettingProvider.notifier)
            .update((state) => state.copyWith(liquidGlass: value));
      },
    );
  }
}

class _CompactSidebarItem extends StatelessWidget {
  const _CompactSidebarItem();

  @override
  Widget build(BuildContext context) => ConfigToggleItem(
    title: (l) => l.compactSidebar,
    selector: appSettingProvider.select((state) => !state.sidebarExpanded),
    onChanged: (ref, value) => ref
        .read(appSettingProvider.notifier)
        .update((state) => state.copyWith(sidebarExpanded: !value)),
  );
}

class _SidebarBlurItem extends StatelessWidget {
  const _SidebarBlurItem();

  @override
  Widget build(BuildContext context) {
    final appLocalizations = context.appLocalizations;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        InfoHeader(
          info: Info(label: appLocalizations.sidebar, glyph: AppGlyphs.blur),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
          child: generateGroup([
            ConfigToggleItem(
              title: (l) => l.backgroundBlur,
              selector: themeSettingProvider.select(
                (state) => state.sidebarBlur,
              ),
              onChanged: (ref, value) => ref
                  .read(themeSettingProvider.notifier)
                  .update((state) => state.copyWith(sidebarBlur: value)),
            ),
          ]),
        ),
      ],
    );
  }
}

class _FontFamilyItem extends ConsumerWidget {
  const _FontFamilyItem();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final appLocalizations = context.appLocalizations;
    final colorScheme = context.colorScheme;
    final fontFamily = ref.watch(
      themeSettingProvider.select((state) => state.fontFamily),
    );
    final preview = Padding(
      padding: const EdgeInsets.fromLTRB(16, 14, 12, 14),
      child: Row(
        spacing: 12,
        children: [
          Text(
            'Aa',
            style: AppTextStyle.headline
                .of(context)
                .copyWith(fontFamily: fontFamily),
          ),
          Expanded(
            child: Text(
              fontFamily ?? appLocalizations.defaultText,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyle.subheadline
                  .of(context)
                  .copyWith(
                    fontFamily: fontFamily,
                    color: colorScheme.onSurfaceVariant,
                  ),
            ),
          ),
          GlyphIcon(
            AppGlyphs.chevronForward,
            size: 20,
            color: colorScheme.onSurfaceVariant,
          ),
        ],
      ),
    );
    final cardColor = context.raisedSurfaceLevel.colorOf(colorScheme);
    Widget card(VoidCallback onTap) => PressSurface(
      fill: cardColor,
      shape: AppShape.lg,
      childFills: true,
      clipsChild: true,
      onPressed: onTap,
      child: preview,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        InfoHeader(
          info: Info(label: appLocalizations.fontFamily, glyph: AppGlyphs.font),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
          child: context.isMobileView
              ? OpenContainer<void>(
                  closedShape: AppShape.lg,
                  closedBuilder: (_, open) => card(open),
                  openBuilder: (_, _) => const FontFamilyView(),
                )
              : card(
                  () => showSheet<void>(
                    context: context,
                    builder: (_) => const FontFamilyView(),
                  ),
                ),
        ),
      ],
    );
  }
}

class _TextScaleFactorItem extends ConsumerStatefulWidget {
  const _TextScaleFactorItem();

  static const _step = 0.05;

  @override
  ConsumerState<_TextScaleFactorItem> createState() =>
      _TextScaleFactorItemState();
}

class _TextScaleFactorItemState extends ConsumerState<_TextScaleFactorItem> {
  double? _draft;

  void _update(TextScale Function(TextScale textScale) update) {
    setState(() => _draft = null);
    ref
        .read(themeSettingProvider.notifier)
        .update((state) => state.copyWith(textScale: update(state.textScale)));
  }

  @override
  Widget build(BuildContext context) {
    final appLocalizations = context.appLocalizations;
    final colorScheme = context.colorScheme;
    final textScale = ref.watch(
      themeSettingProvider.select((state) => state.textScale),
    );
    final systemScale = systemTextScaleOf(
      context,
    ).clamp(minTextScale, maxTextScale).toDouble();
    final scale = _draft ?? (textScale.enable ? textScale.scale : systemScale);
    final percent = '${(scale * 100).round()}%';
    final level = context.raisedSurfaceLevel;
    final divisions =
        ((maxTextScale - minTextScale) / _TextScaleFactorItem._step).round();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        InfoHeader(
          info: Info(
            label: appLocalizations.textScale,
            glyph: AppGlyphs.textSize,
          ),
          actions: [
            if (textScale.enable && textScale.scale != 1)
              _ResetButton(
                onPressed: () => _update((state) => state.copyWith(scale: 1)),
              ),
          ],
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
          child: Column(
            spacing: 8,
            children: [
              SegmentedControl<bool>(
                segments: [
                  (false, appLocalizations.followSystem),
                  (true, appLocalizations.custom),
                ],
                value: textScale.enable,
                onChanged: (value) =>
                    _update((state) => state.copyWith(enable: value)),
              ),
              Container(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                decoration: ShapeDecoration(
                  color: level.colorOf(colorScheme),
                  shape: AppShape.lg,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: 12,
                      children: [
                        Expanded(
                          child: AnimatedSize(
                            duration: const Duration(milliseconds: 200),
                            curve: Curves.easeOutCubic,
                            alignment: Alignment.topLeft,
                            child: MediaQuery(
                              data: MediaQuery.of(
                                context,
                              ).copyWith(textScaler: TextScaler.linear(scale)),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                spacing: 4,
                                children: [
                                  Text(
                                    'Aa',
                                    style: AppTextStyle.title3.of(context),
                                  ),
                                  Text(
                                    appLocalizations.textScalePreview,
                                    style: AppTextStyle.subheadline
                                        .of(context)
                                        .copyWith(
                                          color: colorScheme.onSurfaceVariant,
                                        ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: ShapeDecoration(
                            color: level.next.colorOf(colorScheme),
                            shape: AppShape.full,
                          ),
                          child: Text(
                            percent,
                            style: AppTextStyle.subheadline
                                .of(context, emphasized: true)
                                .copyWith(
                                  color: colorScheme.onSurfaceVariant,
                                  fontFeatures: const [
                                    FontFeature.tabularFigures(),
                                  ],
                                ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    MediaQuery.withNoTextScaling(
                      child: Row(
                        spacing: 12,
                        children: [
                          ExcludeSemantics(
                            child: Text(
                              'A',
                              style: AppTextStyle.footnote
                                  .of(context)
                                  .copyWith(
                                    color: colorScheme.onSurfaceVariant,
                                  ),
                            ),
                          ),
                          Expanded(
                            child: Slider(
                              min: minTextScale,
                              max: maxTextScale,
                              divisions: divisions,
                              value: scale,
                              label: percent,
                              onChanged: textScale.enable
                                  ? (value) => setState(() => _draft = value)
                                  : null,
                              onChangeEnd: (value) => _update(
                                (state) => state.copyWith(scale: value),
                              ),
                            ),
                          ),
                          ExcludeSemantics(
                            child: Text(
                              'A',
                              style: AppTextStyle.title2
                                  .of(context)
                                  .copyWith(
                                    color: colorScheme.onSurfaceVariant,
                                  ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ResetButton extends StatelessWidget {
  const _ResetButton({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return TonalButtonTheme(
      size: TonalButtonSize.section,
      child: MacOSPressFeedback(
        child: IconButton(
          tooltip: context.appLocalizations.reset,
          onPressed: onPressed,
          icon: const GlyphIcon(AppGlyphs.reset),
        ),
      ),
    );
  }
}

class _CustomColorSheet extends StatefulWidget {
  const _CustomColorSheet({
    required this.initialColor,
    required this.onConfirmed,
  });

  final Color initialColor;

  /// Runs once the sheet has closed, so retheming every page cannot stall it.
  final ValueChanged<int> onConfirmed;

  @override
  State<_CustomColorSheet> createState() => _CustomColorSheetState();
}

class _CustomColorSheetState extends State<_CustomColorSheet> {
  late final _controller = ValueNotifier<Color>(widget.initialColor);

  void _confirm() {
    final color = _controller.value.toARGB32();
    final onConfirmed = widget.onConfirmed;
    unawaited(
      ModalRoute.of(context)!.completed.whenComplete(() => onConfirmed(color)),
    );
    Navigator.of(context).pop();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final appLocalizations = context.appLocalizations;
    // Clears Android's edge back-swipe zone; exclusion rects stop at 200 dp.
    final gestureInsets = MediaQuery.systemGestureInsetsOf(context);
    return Scaffold(
      title: appLocalizations.customColor,
      confirmationAction: IconButtonData(
        glyph: AppGlyphs.check,
        tooltip: appLocalizations.confirm,
        onPressed: _confirm,
      ),
      body: ListView(
        padding: EdgeInsets.fromLTRB(
          max(16, gestureInsets.left),
          context.contentTopPadding,
          max(16, gestureInsets.right),
          20 + context.bottomInset,
        ),
        children: [
          ValueListenableBuilder(
            valueListenable: _controller,
            builder: (_, color, _) => _CustomColorPreview(
              color: color,
              onChanged: (color) => _controller.value = color,
            ),
          ),
          const SizedBox(height: 16),
          Palette(controller: _controller),
        ],
      ),
    );
  }
}

class _CustomColorPreview extends ConsumerWidget {
  const _CustomColorPreview({required this.color, required this.onChanged});

  static const Size _screenSize = Size(96, 128);
  static const double _scale = 0.75;

  final Color color;
  final ValueChanged<Color> onChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final floatingBar = ref.watch(_floatingBarProvider);
    final liquidGlass = ref.watch(_liquidGlassProvider);
    final level = context.raisedSurfaceLevel;
    Widget screen(Brightness brightness) => ExcludeSemantics(
      child: SizedBox.fromSize(
        size: _screenSize * _scale,
        child: ClipRSuperellipse(
          borderRadius: AppRadius.md,
          child: FittedBox(
            child: SizedBox.fromSize(
              size: _screenSize,
              child: MiniScreen(
                colorScheme: ref.watch(
                  genColorSchemeProvider(brightness, color: color),
                ),
                floatingBar: floatingBar,
                liquidGlass: liquidGlass,
              ),
            ),
          ),
        ),
      ),
    );
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: ShapeDecoration(
        color: level.colorOf(context.colorScheme),
        shape: AppShape.xl,
      ),
      child: SurfaceScope(
        level: level,
        child: Row(
          spacing: 12,
          children: [
            screen(Brightness.light),
            screen(Brightness.dark),
            Expanded(
              child: HexColorField(color: color, onChanged: onChanged),
            ),
          ],
        ),
      ),
    );
  }
}

class _BackgroundItem extends ConsumerWidget {
  const _BackgroundItem();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = context.appLocalizations;
    final background = ref.watch(
      themeSettingProvider.select((state) => state.background),
    );
    final overlay = ref.watch(
      themeSettingProvider.select((state) => state.customBackgroundOverlay),
    );
    final customBackgroundId = ref.watch(
      themeSettingProvider.select((state) => state.customBackgroundId),
    );
    return TjSection(
      title: strings.appBackground,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(
            TjSpace.md,
            0,
            TjSpace.md,
            TjSpace.md,
          ),
          child: GridView(
            padding: EdgeInsets.zero,
            gridDelegate: system.isDesktop
                ? SliverGridDelegateWithMaxCrossAxisExtent(
                    maxCrossAxisExtent: 128,
                    crossAxisSpacing: TjSpace.sm,
                    mainAxisSpacing: TjSpace.sm,
                    // A 16:10 thumbnail of the widest cell plus the label,
                    // which grows with the text scale.
                    mainAxisExtent:
                        84 + MediaQuery.textScalerOf(context).scale(26),
                  )
                : const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 4,
                    crossAxisSpacing: TjSpace.sm,
                    mainAxisSpacing: TjSpace.sm,
                    childAspectRatio: 0.72,
                  ),
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            children: [
              for (final (value, label) in [
                ('solid', strings.backgroundSolid),
                ('starfield', strings.backgroundStarfield),
                ('mist', strings.backgroundMist),
                ('aurora', strings.backgroundAurora),
                ('gold', strings.backgroundGold),
                ('halo', strings.backgroundHalo),
                ('dusk', strings.backgroundDusk),
                ('custom', strings.custom),
              ])
                ValueListenableBuilder<int>(
                  valueListenable: themeBackgroundRevision,
                  builder: (context, _, _) => FutureBuilder<File?>(
                    future: value == 'custom'
                        ? existingThemeBackground(id: customBackgroundId)
                        : Future<File?>.value(null),
                    builder: (context, snapshot) => _BackgroundChoiceCard(
                      label: label,
                      selected:
                          background == value ||
                          (value == 'solid' &&
                              !AppBackgroundScope.imagePresets.contains(
                                background,
                              ) &&
                              background != 'custom'),
                      image: _backgroundThumbnail(
                        context,
                        value,
                        file: snapshot.data,
                      ),
                      onPressed: () async {
                        if (value == 'custom') {
                          final size = MediaQuery.sizeOf(context);
                          final ratio = MediaQuery.devicePixelRatioOf(context);
                          await globalState.safeRun(() async {
                            final file = await pickAndStoreThemeBackground(
                              maxWidth: min((size.width * ratio).round(), 2560),
                              maxHeight: min(
                                (size.height * ratio).round(),
                                2560,
                              ),
                            );
                            if (file != null && context.mounted) {
                              ref
                                  .read(themeSettingProvider.notifier)
                                  .update(
                                    (state) => state.copyWith(
                                      background: 'custom',
                                      customBackgroundId: null,
                                    ),
                                  );
                            }
                          });
                        } else {
                          if (background == 'custom' &&
                              customBackgroundId == null) {
                            await removeThemeBackground();
                          }
                          ref
                              .read(themeSettingProvider.notifier)
                              .update(
                                (state) => state.copyWith(
                                  background: value,
                                  customBackgroundId: null,
                                ),
                              );
                        }
                      },
                    ),
                  ),
                ),
            ],
          ),
        ),
        if (background == 'custom')
          TjRow(
            title: strings.backgroundOverlay,
            trailing: BusinessSegmented<int>(
              items: [
                BusinessSegment(
                  value: 0,
                  label: strings.backgroundOverlayLight,
                ),
                BusinessSegment(value: 1, label: strings.standard),
                BusinessSegment(
                  value: 2,
                  label: strings.backgroundOverlayStrong,
                ),
              ],
              selected: overlay,
              onSelected: (value) => ref
                  .read(themeSettingProvider.notifier)
                  .update(
                    (state) => state.copyWith(customBackgroundOverlay: value),
                  ),
            ),
          ),
      ],
    );
  }
}

class _BackgroundChoiceCard extends StatelessWidget {
  const _BackgroundChoiceCard({
    required this.label,
    required this.selected,
    required this.image,
    required this.onPressed,
  });

  final String label;
  final bool selected;
  final Widget image;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => PressSurface(
    fill: context.raisedSurfaceLevel.colorOf(context.colorScheme),
    shape: AppShape.all(AppCorner.sm),
    onPressed: onPressed,
    child: Padding(
      padding: const EdgeInsets.fromLTRB(
        TjSpace.xxs,
        0,
        TjSpace.xxs,
        TjSpace.xxs,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: _thumbnail(selected, image)),
          const SizedBox(height: TjSpace.xxs),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TjText.caption(context),
          ),
        ],
      ),
    ),
  );

  Widget _thumbnail(bool selected, Widget image) => Stack(
    fit: StackFit.expand,
    children: [
      ClipRSuperellipse(
        borderRadius: AppRadius.xs,
        child: SizedBox.expand(child: image),
      ),
      if (selected)
        const Positioned(
          top: -5,
          right: -5,
          child: BusinessSelectionBadge(),
        ),
    ],
  );
}

Widget _backgroundThumbnail(BuildContext context, String value, {File? file}) =>
    SizedBox(
      width: 96,
      height: 64,
      key: ValueKey('background-thumbnail-$value'),
      child: ClipRSuperellipse(
        borderRadius: AppRadius.sm,
        child: switch (value) {
          'solid' => ColoredBox(color: context.colorScheme.surface),
          'custom' when file != null => Image.file(file, fit: BoxFit.cover),
          'custom' => ColoredBox(
            color: context.colorScheme.surfaceContainerHighest,
            child: const Center(child: GlyphIcon(AppGlyphs.add, size: 24)),
          ),
          _ => Image.asset(
            'assets/images/backgrounds/$value.jpg',
            fit: BoxFit.cover,
            cacheHeight: (64 * MediaQuery.devicePixelRatioOf(context)).round(),
          ),
        },
      ),
    );

class _AndroidLauncherIconSection extends StatefulWidget {
  const _AndroidLauncherIconSection();

  @override
  State<_AndroidLauncherIconSection> createState() =>
      _AndroidLauncherIconSectionState();
}

class _AndroidLauncherIconSectionState
    extends State<_AndroidLauncherIconSection> {
  String? _selected = 'default';
  bool _loading = true;
  bool _changing = false;

  @override
  void initState() {
    super.initState();
    unawaited(_loadSelected());
  }

  Future<void> _loadSelected() async {
    try {
      final selected = await App().getLauncherIcon();
      if (selected == null) throw StateError('No launcher icon returned');
      if (mounted) setState(() => _selected = selected);
    } catch (_) {
      if (mounted) setState(() => _selected = 'default');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.appLocalizations;
    final labels = {
      'default': l10n.launcherIconDefault,
      'midnight': l10n.themePresetMidnight,
      'minimalWhite': l10n.launcherIconMinimalWhite,
      'blueWhite': l10n.launcherIconBlueWhite,
      'aurora': l10n.themePresetAurora,
      'warmGold': l10n.themePresetWarmGold,
    };
    return TjSection(
      title: l10n.launcherIconTitle,
      footer: l10n.launcherIconRefreshNote,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(
            TjSpace.md,
            0,
            TjSpace.md,
            TjSpace.md,
          ),
          child: GridView.count(
            padding: EdgeInsets.zero,
            crossAxisCount: 3,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisSpacing: TjSpace.sm,
            mainAxisSpacing: TjSpace.sm,
            childAspectRatio: 0.78,
            children: [
              for (final entry in labels.entries)
                PressSurface(
                  key: ValueKey('launcher-icon-${entry.key}'),
                  fill: context.raisedSurfaceLevel.colorOf(context.colorScheme),
                  shape: AppShape.all(AppCorner.sm),
                  onPressed: _loading || _changing || _selected == entry.key
                      ? null
                      : () => _selectIcon(entry.key),
                  child: Stack(
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(
                          TjSpace.xxs,
                          0,
                          TjSpace.xxs,
                          TjSpace.xxs,
                        ),
                        child: Align(
                          alignment: Alignment.topCenter,
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              AspectRatio(
                                aspectRatio: 1,
                                child: Center(
                                  child: SizedBox.square(
                                    dimension: 60,
                                    child: ClipRSuperellipse(
                                      borderRadius: AppRadius.sm,
                                      child: Image.asset(
                                        'assets/images/launcher_icons/${entry.key}.png',
                                        fit: BoxFit.contain,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(height: TjSpace.xxs),
                              Text(
                                entry.value,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TjText.footnote(context),
                              ),
                            ],
                          ),
                        ),
                      ),
                      if (!_loading && _selected == entry.key)
                        const Positioned(
                          top: -6,
                          right: -6,
                          child: BusinessSelectionBadge(),
                        ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }

  Future<void> _selectIcon(String id) async {
    setState(() => _changing = true);
    try {
      await App().setLauncherIcon(id);
      if (mounted) setState(() => _selected = id);
    } catch (_) {
      if (mounted) {
        dialogs.showBanner(
          context.appLocalizations.launcherIconChangeFailed,
          level: BannerLevel.error,
        );
      }
    } finally {
      if (mounted) setState(() => _changing = false);
    }
  }
}
