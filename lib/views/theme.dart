import 'dart:async';
import 'dart:io';
import 'dart:math';

import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/common/theme_background.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/l10n/l10n.dart';
import 'package:fl_clash/models/models.dart';
import 'package:fl_clash/plugins/app.dart';
import 'package:fl_clash/providers/app.dart';
import 'package:fl_clash/providers/config.dart';
import 'package:fl_clash/providers/dashboard_lines.dart';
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

const _appearanceAccentColors = [
  0xFF2F7BFF,
  0xFF22B3BF,
  0xFF8F6BFF,
  0xFFFF6B57,
  0xFFE0A021,
  0xFF7A8394,
  0xFFEE5FA6,
  0xFF3DAE63,
];
const _appearanceCustomAccentGradient = SweepGradient(
  colors: [
    Color(0xFF3E7BFA),
    Color(0xFF2BC3A4),
    Color(0xFFF2B33D),
    Color(0xFFE5636C),
    Color(0xFF8E6CF0),
    Color(0xFF3E7BFA),
  ],
);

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
            constraints: const BoxConstraints(maxWidth: 1024),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: system.isDesktop ? 20 : 22,
              children: [
                Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: _appearanceGutter(context),
                  ),
                  child: const _BusinessPreviewCard(),
                ),
                Column(
                  key: const ValueKey('appearance-theme-section'),
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: TjSpace.xs,
                  children: [
                    Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: _appearanceGutter(context) + TjSpace.xxs,
                      ),
                      child: Row(
                        children: [
                          Text(
                            l10n.themePresets,
                            style: TjText.subheadlineStrong(context),
                          ),
                          const SizedBox(width: TjSpace.xs),
                          Expanded(
                            child: Text(
                              l10n.appearanceThemeHelp,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              textAlign: TextAlign.end,
                              style: TjText.caption(context),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const _ThemePresetPicker(),
                  ],
                ),
                if (system.isDesktop)
                  Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: _appearanceGutter(context),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: TjSpace.md,
                      children: [
                        Expanded(
                          child: _AppearanceSection(
                            key: const ValueKey('appearance-mode-section'),
                            gutter: 0,
                            l10n: l10n,
                          ),
                        ),
                        Expanded(
                          child: _AppearanceCard(
                            key: const ValueKey('appearance-text-section'),
                            title: l10n.appearanceTextSize,
                            children: const [
                              _TextSizeSelector(),
                              _CompactSidebarItem(),
                            ],
                          ),
                        ),
                      ],
                    ),
                  )
                else ...[
                  _AppearanceSection(
                    key: const ValueKey('appearance-mode-section'),
                    gutter: _appearanceGutter(context),
                    l10n: l10n,
                  ),
                  if (system.isAndroid) const _AndroidLauncherIconSection(),
                  _AppearanceCard(
                    key: const ValueKey('appearance-text-section'),
                    gutter: _appearanceGutter(context),
                    title: l10n.appearanceTextSize,
                    children: const [_TextSizeSelector()],
                  ),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }
}

double _appearanceGutter(BuildContext context) => context.isMobileView
    ? 16
    : system.isMacOS
    ? 36
    : 40;

class _AppearanceSection extends ConsumerWidget {
  const _AppearanceSection({super.key, required this.l10n, this.gutter});

  final AppLocalizations l10n;
  final double? gutter;

  @override
  Widget build(BuildContext context, WidgetRef ref) => _AppearanceCard(
    gutter: gutter,
    title: l10n.businessToolsAppearance,
    children: [
      const _AppearanceSelector(),
      const TjSectionDivider(startInset: 0),
      TjRow.toggle(
        title: l10n.appearancePureBlackBackground,
        subtitle: system.isDesktop
            ? l10n.appearancePureBlackDescriptionDesktop
            : l10n.pureBlackDesc,
        value: ref.watch(
          themeSettingProvider.select((state) => state.pureBlack),
        ),
        onChanged: (value) => ref
            .read(themeSettingProvider.notifier)
            .update((state) => state.copyWith(pureBlack: value)),
      ),
    ],
  );
}

class _AppearanceSelector extends ConsumerWidget {
  const _AppearanceSelector();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mode = ref.watch(
      themeSettingProvider.select(
        (state) => (state.themeMode, state.followSunriseSunset),
      ),
    );
    final selected = mode.$2
        ? 3
        : switch (mode.$1) {
            ThemeMode.light => 0,
            ThemeMode.dark => 1,
            ThemeMode.system => 2,
          };
    final l10n = context.appLocalizations;
    final choices = [
      (l10n.light, _AppearancePreviewKind.light),
      (l10n.dark, _AppearancePreviewKind.dark),
      (l10n.businessFollowSystem, _AppearancePreviewKind.system),
      (l10n.appearanceSunriseSunset, _AppearancePreviewKind.sunriseSunset),
    ];
    final hint = switch (selected) {
      0 => l10n.appearanceLightHint,
      1 => l10n.appearanceDarkHint,
      2 => l10n.appearanceFollowSystemHint,
      _ => l10n.appearanceSunriseSunsetHint,
    };
    return Padding(
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          Row(
            spacing: TjSpace.xxs,
            children: [
              for (var index = 0; index < choices.length; index++)
                Expanded(
                  child: _AppearanceChoice(
                    label: choices[index].$1,
                    kind: choices[index].$2,
                    selected: index == selected,
                    onPressed: () => ref
                        .read(themeSettingProvider.notifier)
                        .update(
                          (state) => state.copyWith(
                            themeMode: switch (index) {
                              0 => ThemeMode.light,
                              1 => ThemeMode.dark,
                              _ => ThemeMode.system,
                            },
                            followSunriseSunset: index == 3,
                          ),
                        ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: TjSpace.sm),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: Text(hint, style: TjText.caption(context)),
          ),
        ],
      ),
    );
  }
}

class _AppearanceCard extends StatelessWidget {
  const _AppearanceCard({
    super.key,
    required this.title,
    required this.children,
    this.gutter,
  });

  final String title;
  final List<Widget> children;
  final double? gutter;

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.symmetric(horizontal: gutter ?? 0),
    child: DecoratedBox(
      decoration: ShapeDecoration(
        color: context.raisedSurfaceLevel.colorOf(context.colorScheme),
        shape: AppShape.all(24),
      ),
      child: Padding(
        padding: const EdgeInsets.all(TjSpace.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: TjSpace.sm,
          children: [
            Text(title, style: TjText.subheadlineStrong(context)),
            ...children,
          ],
        ),
      ),
    ),
  );
}

enum _AppearancePreviewKind { light, dark, system, sunriseSunset }

class _AppearanceChoice extends StatelessWidget {
  const _AppearanceChoice({
    required this.label,
    required this.kind,
    required this.selected,
    required this.onPressed,
  });

  final String label;
  final _AppearancePreviewKind kind;
  final bool selected;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => Stack(
    clipBehavior: Clip.none,
    children: [
      SizedBox(
        width: double.infinity,
        child: PressSurface(
          fill: switch ((selected, context.colorScheme.brightness)) {
            (true, Brightness.light) => const Color(0xFFEEF3FF),
            (true, _) => context.colorScheme.primary.withValues(alpha: 0.16),
            (false, Brightness.light) => const Color(0xFFF5F6F9),
            (false, _) => context.colorScheme.surfaceContainerHigh,
          },
          shape: AppShape.all(context.isMobileView ? 16 : 14),
          onPressed: onPressed,
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: TjSpace.xxs,
              vertical: TjSpace.sm,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(width: 34, height: 22, child: _swatch(context)),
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
        ),
      ),
      if (selected)
        const Positioned(
          top: TjSpace.xxs,
          right: TjSpace.xxs,
          child: BusinessSelectionBadge(),
        ),
    ],
  );

  Widget _swatch(BuildContext context) {
    final scheme = context.colorScheme;
    final Widget child = switch (kind) {
      _AppearancePreviewKind.light => ColoredBox(color: scheme.surface),
      _AppearancePreviewKind.dark => const ColoredBox(color: Color(0xFF1A1F2B)),
      _AppearancePreviewKind.system => const Row(
        children: [
          Expanded(child: ColoredBox(color: Color(0xFFFFFFFF))),
          Expanded(child: ColoredBox(color: Color(0xFF1A1F2B))),
        ],
      ),
      _AppearancePreviewKind.sunriseSunset => DecoratedBox(
        decoration: ShapeDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFFFD9A0), Color(0xFF3A3F75)],
          ),
          shape: AppShape.all(7),
        ),
      ),
    };
    return ClipRSuperellipse(borderRadius: AppRadius.all(7), child: child);
  }
}

class _BusinessPreviewCard extends ConsumerWidget {
  const _BusinessPreviewCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = ref.watch(themeSettingProvider);
    final l10n = context.appLocalizations;
    final scheme = context.colorScheme;
    final mobile = context.isMobileView;
    final currentLine = currentDashboardLine(ref);
    final coreStatus = ref.watch(coreStatusProvider);
    final trafficSamples = ref.watch(trafficsProvider).list;
    final latestTraffic = trafficSamples.isEmpty ? null : trafficSamples.last;
    final delay = currentLine?.delay;
    final title = _themeDisplayName(theme, l10n);
    final background = _appearanceBackground(context, theme);
    final cardColor = scheme.brightness == Brightness.dark
        ? const Color(0xC7121826)
        : const Color(0xEBFFFFFF);
    final onCard = scheme.brightness == Brightness.dark
        ? const Color(0xFFEEF2FA)
        : scheme.onSurface;
    final muted = scheme.brightness == Brightness.dark
        ? const Color(0xFFA9B4C8)
        : scheme.onSurfaceVariant;
    Widget ring(double dimension, double opacity) => DecoratedBox(
      decoration: ShapeDecoration(
        shape: AppShape.circle.copyWith(
          side: BorderSide(
            color:
                (scheme.brightness == Brightness.dark
                        ? const Color(0xFFAAC8FF)
                        : const Color(0xFF6E82B4))
                    .withValues(alpha: opacity),
          ),
        ),
      ),
      child: SizedBox.square(dimension: dimension),
    );
    Widget powerButton(double dimension) => DecoratedBox(
      decoration: ShapeDecoration(
        shape: AppShape.circle.copyWith(
          side: BorderSide(color: scheme.primary, width: 3),
        ),
        shadows: TjElevation.accent(scheme.primary.withValues(alpha: 0.28)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(6),
        child: DecoratedBox(
          decoration: ShapeDecoration(
            color: scheme.primary,
            shape: AppShape.circle,
          ),
          child: SizedBox.square(
            dimension: dimension,
            child: Center(
              child: GlyphIcon(
                AppGlyphs.power,
                size: 18,
                color: scheme.onPrimary,
              ),
            ),
          ),
        ),
      ),
    );
    return LayoutBuilder(
      builder: (context, constraints) {
        final previewWidth = mobile
            ? min(292.0, constraints.maxWidth)
            : min(560.0, constraints.maxWidth);
        final size = Size(
          constraints.maxWidth,
          mobile
              ? 232
              : system.isMacOS
              ? 200
              : 210,
        );
        return SizedBox.fromSize(
          key: const ValueKey('business-appearance-preview'),
          size: size,
          child: ClipRSuperellipse(
            borderRadius: AppRadius.all(mobile ? 28 : 24),
            child: Stack(
              alignment: Alignment.center,
              children: [
                Positioned.fill(child: background),
                if (!mobile) ...[
                  ring(system.isMacOS ? 400 : 420, 0.28),
                  ring(260, 0.28),
                ] else ...[
                  ring(300, 0.7),
                  ring(190, 0.28),
                ],
                Positioned(
                  top: TjSpace.sm,
                  left: TjSpace.md,
                  child: DecoratedBox(
                    decoration: ShapeDecoration(
                      color: scheme.surface.withValues(alpha: 0.72),
                      shape: AppShape.full,
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: TjSpace.sm,
                        vertical: TjSpace.xxs,
                      ),
                      child: Text(title, style: TjText.caption(context)),
                    ),
                  ),
                ),
                SizedBox(
                  width: previewWidth,
                  child: DecoratedBox(
                    decoration: ShapeDecoration(
                      color: cardColor,
                      shape: AppShape.all(mobile ? 22 : 20),
                      shadows: TjElevation.card(context),
                    ),
                    child: Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: mobile ? TjSpace.md : TjSpace.lg,
                        vertical: TjSpace.sm,
                      ),
                      child: Row(
                        spacing: TjSpace.sm,
                        children: [
                          Expanded(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  l10n.appearancePreviewLineLabel,
                                  style: TjText.caption(
                                    context,
                                  ).copyWith(color: muted),
                                ),
                                Text(
                                  currentLine?.displayName ?? '—',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TjText.bodyStrong(
                                    context,
                                  ).copyWith(color: onCard),
                                ),
                                if (mobile)
                                  Text(
                                    _businessConnectionSummary(
                                      l10n,
                                      coreStatus,
                                      delay,
                                    ),
                                    style: TjText.caption(
                                      context,
                                    ).copyWith(color: muted),
                                  ),
                              ],
                            ),
                          ),
                          if (mobile)
                            powerButton(40)
                          else ...[
                            Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                powerButton(48),
                                Text(
                                  _coreStatusLabel(l10n, coreStatus),
                                  style: TjText.caption(
                                    context,
                                  ).copyWith(color: muted),
                                ),
                              ],
                            ),
                            Column(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  l10n.download,
                                  style: TjText.caption(context),
                                ),
                                Text(
                                  latestTraffic == null
                                      ? '—'
                                      : '${latestTraffic.down.traffic.value} ${latestTraffic.down.traffic.unit}/s',
                                  style: TjText.footnoteStrong(context),
                                ),
                                const SizedBox(height: TjSpace.xxs),
                                Text(
                                  l10n.delay,
                                  style: TjText.caption(context),
                                ),
                                Text(
                                  delay == null ? '—' : '$delay ms',
                                  style: TjText.footnoteStrong(context),
                                ),
                              ],
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

String _coreStatusLabel(AppLocalizations l10n, CoreStatus status) =>
    switch (status) {
      CoreStatus.connected => l10n.connected,
      CoreStatus.connecting => l10n.connecting,
      CoreStatus.disconnected => l10n.disconnected,
    };

String _businessConnectionSummary(
  AppLocalizations l10n,
  CoreStatus status,
  int? delay,
) => status == CoreStatus.connected
    ? '${l10n.connected} · ${delay == null ? '—' : '$delay ms'}'
    : _coreStatusLabel(l10n, status);

Widget _appearanceBackground(BuildContext context, ThemeProps theme) {
  Widget withOverlay(Widget image) {
    if (theme.background != 'custom') return image;
    final opacity = switch (theme.customBackgroundOverlay) {
      0 => 0.12,
      2 => 0.38,
      _ => 0.25,
    };
    return Stack(
      fit: StackFit.expand,
      children: [
        image,
        ColoredBox(color: const Color(0xFF0E1117).withValues(alpha: opacity)),
      ],
    );
  }

  if (theme.background == 'custom') {
    return ValueListenableBuilder<int>(
      valueListenable: themeBackgroundRevision,
      builder: (context, _, _) => FutureBuilder<File?>(
        future: existingThemeBackground(id: theme.customBackgroundId),
        builder: (context, snapshot) => snapshot.data == null
            ? ColoredBox(color: context.colorScheme.surfaceContainerHigh)
            : withOverlay(Image.file(snapshot.data!, fit: BoxFit.cover)),
      ),
    );
  }
  if (theme.background == 'solid') {
    return ColoredBox(color: context.colorScheme.surfaceContainerHigh);
  }
  return Image.asset(
    'assets/images/backgrounds/${theme.background}.jpg',
    fit: BoxFit.cover,
  );
}

String _themeDisplayName(ThemeProps theme, AppLocalizations l10n) {
  final saved = theme.savedThemes
      .where((item) => matchesSavedTheme(item, theme))
      .firstOrNull;
  if (saved != null) return saved.name;
  final preset = matchingThemePreset(theme, desktop: system.isDesktop);
  return switch (preset?.id) {
    'default' => l10n.themePresetDefault,
    'midnight' => l10n.backgroundStarfield,
    'aurora' => l10n.themePresetAurora,
    'minimal' => l10n.themePresetMinimal,
    'warmGold' => l10n.themePresetWarmGold,
    _ => l10n.custom,
  };
}

class _ThemePresetPicker extends ConsumerWidget {
  const _ThemePresetPicker();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = ref.watch(themeSettingProvider);
    final selectedPreset = matchingThemePreset(
      theme,
      desktop: system.isDesktop,
    );
    final selectedSaved = theme.savedThemes
        .where((saved) => matchesSavedTheme(saved, theme))
        .firstOrNull;
    final l10n = context.appLocalizations;
    final names = {
      'default': l10n.themePresetDefault,
      'midnight': l10n.backgroundStarfield,
      'aurora': l10n.themePresetAurora,
      'minimal': l10n.themePresetMinimal,
      'warmGold': l10n.themePresetWarmGold,
    };
    final items = <Widget>[
      for (final preset in themePresets)
        _ThemeSetCard(
          name: names[preset.id]!,
          background: preset.background,
          color: Color(preset.primaryColor),
          selected: selectedPreset?.id == preset.id,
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
        ),
      for (final saved in theme.savedThemes)
        ContextMenuRegion(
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
              onPressed: () => unawaited(_deleteSavedTheme(ref, theme, saved)),
            ),
          ],
          child: _ThemeSetCard(
            name: '${saved.name}${l10n.appearanceMyThemeSuffix}',
            background: saved.background,
            customBackgroundId: saved.customBackgroundId,
            color: Color(saved.primaryColor ?? defaultPrimaryColor),
            selected: selectedSaved?.id == saved.id,
            onPressed: () => ref
                .read(themeSettingProvider.notifier)
                .update((state) => applySavedTheme(state, saved)),
          ),
        ),
      _CustomThemeCard(
        label: l10n.custom,
        description: l10n.appearanceCustomDescription,
        selected: selectedPreset == null && selectedSaved == null,
        onPressed: () => _showAppearanceDiy(context),
      ),
    ];
    if (!context.isMobileView) {
      return Padding(
        padding: const EdgeInsets.all(TjSpace.md),
        child: SizedBox(
          width: min(
            MediaQuery.sizeOf(context).width - 2 * _appearanceGutter(context),
            1024 - 2 * _appearanceGutter(context),
          ),
          child: GridView.count(
            padding: EdgeInsets.zero,
            crossAxisCount: system.isMacOS ? 5 : 7,
            crossAxisSpacing: TjSpace.sm,
            mainAxisSpacing: TjSpace.md,
            childAspectRatio: 0.92,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            children: items,
          ),
        ),
      );
    }
    return SizedBox(
      height: 184,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.all(TjSpace.md),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: TjSpace.sm,
          children: items,
        ),
      ),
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
  Widget build(BuildContext context) {
    final mobile = context.isMobileView;
    return _ThemeCardFrame(
      name: name,
      selected: selected,
      onPressed: onPressed,
      preview: Stack(
        alignment: Alignment.center,
        children: [
          Positioned.fill(
            child: _themeCardBackground(
              context,
              background,
              customBackgroundId,
            ),
          ),
          DecoratedBox(
            decoration: ShapeDecoration(
              shape: AppShape.circle.copyWith(
                side: BorderSide(color: color, width: 3),
              ),
            ),
            child: SizedBox.square(dimension: mobile ? 30 : 26),
          ),
          if (mobile)
            Positioned(
              left: TjSpace.sm,
              right: TjSpace.sm,
              bottom: TjSpace.sm,
              child: DecoratedBox(
                decoration: ShapeDecoration(
                  color: context.colorScheme.onSurface.withValues(alpha: 0.08),
                  shape: AppShape.all(8),
                ),
                child: const SizedBox(height: 18),
              ),
            ),
        ],
      ),
    );
  }
}

class _CustomThemeCard extends StatelessWidget {
  const _CustomThemeCard({
    required this.label,
    required this.description,
    required this.selected,
    required this.onPressed,
  });

  final String label;
  final String description;
  final bool selected;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;
    final dark = scheme.brightness == Brightness.dark;
    return _ThemeCardFrame(
      name: label,
      selected: selected,
      onPressed: onPressed,
      shadow: false,
      preview: ColoredBox(
        color: dark ? scheme.surfaceContainerHigh : const Color(0xFFE7EAF0),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const GlyphIcon(AppGlyphs.add, size: 24),
              const SizedBox(height: 6),
              Text(
                description,
                style: TjText.micro(context).copyWith(
                  color: dark
                      ? scheme.onSurfaceVariant
                      : const Color(0xFF4A5060),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Shared frame for every theme tile: preview box, name below, unified badge.
class _ThemeCardFrame extends StatelessWidget {
  const _ThemeCardFrame({
    required this.name,
    required this.selected,
    required this.onPressed,
    required this.preview,
    this.shadow = true,
  });

  final String name;
  final bool selected;
  final VoidCallback onPressed;
  final Widget preview;
  final bool shadow;

  @override
  Widget build(BuildContext context) {
    final mobile = context.isMobileView;
    final radius = mobile ? 20.0 : 16.0;
    final box = DecoratedBox(
      decoration: ShapeDecoration(
        shape: AppShape.all(radius),
        shadows: shadow
            ? const [
                BoxShadow(
                  color: Color(0x140A1428),
                  offset: Offset(0, 2),
                  blurRadius: 8,
                ),
              ]
            : const [],
      ),
      child: ClipRSuperellipse(
        borderRadius: AppRadius.all(radius),
        child: preview,
      ),
    );
    return Stack(
      clipBehavior: Clip.none,
      children: [
        PressSurface(
          fill: Colors.transparent,
          shape: AppShape.all(radius),
          onPressed: onPressed,
          child: SizedBox(
            width: mobile ? 96 : null,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (mobile)
                  SizedBox(height: 120, child: box)
                else
                  AspectRatio(aspectRatio: 16 / 10, child: box),
                SizedBox(height: mobile ? 7 : TjSpace.xs),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: TjSpace.xxs),
                  child: Text(
                    name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TjText.footnote(context),
                  ),
                ),
              ],
            ),
          ),
        ),
        if (selected)
          Positioned(
            top: -5,
            right: -5,
            child: BusinessSelectionBadge(
              size: mobile ? 22 : 20,
              outlineColor: context.colorScheme.surface,
            ),
          ),
      ],
    );
  }
}

Widget _themeCardBackground(
  BuildContext context,
  String background,
  String? customBackgroundId,
) {
  if (background == 'custom') {
    return ValueListenableBuilder<int>(
      valueListenable: themeBackgroundRevision,
      builder: (context, _, _) => FutureBuilder<File?>(
        future: existingThemeBackground(id: customBackgroundId),
        builder: (context, snapshot) => snapshot.data == null
            ? ColoredBox(color: context.colorScheme.surfaceContainerHigh)
            : Image.file(snapshot.data!, fit: BoxFit.cover),
      ),
    );
  }
  if (background == 'solid') {
    return ColoredBox(color: context.colorScheme.surfaceContainerHigh);
  }
  return Image.asset(
    'assets/images/backgrounds/$background.jpg',
    fit: BoxFit.cover,
  );
}

void _showAppearanceDiy(BuildContext context) {
  showSheet<void>(
    context: context,
    props: const SheetProps(detents: [720 / 844]),
    builder: (_) => const _AppearanceDiySheet(),
  );
}

class _AppearanceDiySheet extends ConsumerWidget {
  const _AppearanceDiySheet();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.appLocalizations;
    final savedThemeCount = ref.watch(
      themeSettingProvider.select((state) => state.savedThemes.length),
    );
    return TjSheet(
      title: l10n.custom,
      primary: TjButton.primary(
        label: l10n.saveCurrentLook,
        onPressed: savedThemeCount < 3
            ? () => unawaited(_saveAndCloseDiy(context, ref))
            : null,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: TjSpace.sm,
        children: [
          const _DiyThemePreview(),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: TjSpace.md),
            child: Text(
              l10n.businessAccentColor,
              style: TjText.footnoteStrong(context),
            ),
          ),
          const _AccentColorPicker(),
          const _BackgroundItem(gutter: 0),
        ],
      ),
    );
  }
}

class _DiyThemePreview extends ConsumerWidget {
  const _DiyThemePreview();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = ref.watch(themeSettingProvider);
    final currentLine = currentDashboardLine(ref);
    final scheme = context.colorScheme;
    return SizedBox(
      height: context.isMobileView ? 120 : 110,
      child: ClipRSuperellipse(
        borderRadius: AppRadius.all(context.isMobileView ? 20 : 16),
        child: Stack(
          alignment: Alignment.center,
          children: [
            Positioned.fill(child: _appearanceBackground(context, theme)),
            Padding(
              padding: const EdgeInsets.all(TjSpace.sm),
              child: DecoratedBox(
                decoration: ShapeDecoration(
                  color: scheme.surface.withValues(alpha: 0.9),
                  shape: AppShape.all(16),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: TjSpace.md,
                    vertical: TjSpace.xs + 2,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    spacing: TjSpace.sm,
                    children: [
                      Flexible(
                        child: Text(
                          currentLine?.displayName ?? '—',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TjText.subheadlineStrong(context),
                        ),
                      ),
                      DecoratedBox(
                        decoration: ShapeDecoration(
                          shape: AppShape.circle.copyWith(
                            side: BorderSide(color: scheme.primary, width: 3),
                          ),
                        ),
                        child: Center(
                          child: SizedBox.square(
                            dimension: 22,
                            child: DecoratedBox(
                              decoration: ShapeDecoration(
                                color: scheme.primary,
                                shape: AppShape.circle,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

Future<bool> _saveCurrentTheme(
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
    return true;
  } catch (_) {
    dialogs.showBanner(l10n.saveLookFailed, level: BannerLevel.error);
    return false;
  }
}

Future<void> _saveAndCloseDiy(BuildContext context, WidgetRef ref) async {
  final saved = await _saveCurrentTheme(
    context,
    ref,
    ref.read(themeSettingProvider),
  );
  if (saved && context.mounted) Navigator.of(context).maybePop();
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

class _AccentColorPicker extends ConsumerWidget {
  const _AccentColorPicker();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.appLocalizations;
    final scheme = context.colorScheme;
    final selected = ref.watch(
      themeSettingProvider.select((state) => state.primaryColor),
    );
    const curated = _appearanceAccentColors;
    final defaultSelected = selected == null || selected == defaultPrimaryColor;
    final customSelected =
        selected != null && !defaultSelected && !curated.contains(selected);
    final custom = customSelected
        ? Color(selected)
        : Color(_appearanceAccentColors[0]);
    return Padding(
      padding: const EdgeInsets.all(TjSpace.md),
      child: LayoutBuilder(
        builder: (context, constraints) {
          const gap = 6.0;
          final swatchSize = min(
            _ColorSwatch._defaultSize,
            (constraints.maxWidth - gap * curated.length) /
                (curated.length + 1),
          );
          return Row(
            spacing: gap,
            children: [
              for (var index = 0; index < curated.length; index++)
                _ColorSwatch(
                  key: ValueKey('appearance-accent-$index'),
                  color: Color(curated[index]),
                  systemColor: scheme.primary,
                  businessSelection: true,
                  size: swatchSize,
                  dot: max(0, swatchSize - 2),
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
              _ColorSwatch(
                key: const ValueKey('appearance-accent-more'),
                color: custom,
                systemColor: custom,
                gradient: customSelected
                    ? null
                    : _appearanceCustomAccentGradient,
                businessSelection: true,
                size: swatchSize,
                dot: max(0, swatchSize - 2),
                isSelected: customSelected,
                label: l10n.more,
                onPressed: () => _addCustomAccent(context, ref),
              ),
            ],
          );
        },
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
    final currentLine = system.isDesktop ? null : currentDashboardLine(ref);
    final coreStatus = ref.watch(coreStatusProvider);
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
          DecoratedBox(
            decoration: ShapeDecoration(
              color: context.colorScheme.surfaceContainerHigh,
              shape: AppShape.all(system.isDesktop ? 12 : 14),
            ),
            child: Padding(
              padding: const EdgeInsets.all(TjSpace.xxs),
              child: Row(
                spacing: TjSpace.xxs,
                children: [
                  for (var index = 0; index < _scales.length; index++)
                    Expanded(
                      child: PressSurface(
                        fill: selected == index
                            ? context.colorScheme.surface
                            : Colors.transparent,
                        shape: AppShape.all(system.isDesktop ? 9 : 10),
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
                          height: system.isDesktop ? 38 : 40,
                          child: Center(
                            child: Text(
                              labels[index],
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTextStyle.caption1
                                  .of(context, emphasized: selected == index)
                                  .copyWith(
                                    color: selected == index
                                        ? context.colorScheme.onSurface
                                        : context.colorScheme.onSurfaceVariant,
                                  ),
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
          if (!system.isDesktop) ...[
            const SizedBox(height: TjSpace.md),
            Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              spacing: TjSpace.xs,
              children: [
                Expanded(
                  child: Text(
                    currentLine?.displayName ?? '—',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TjText.bodyStrong(context),
                  ),
                ),
                Text(
                  _businessConnectionSummary(
                    l10n,
                    coreStatus,
                    currentLine?.delay,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TjText.caption(context),
                ),
              ],
            ),
          ],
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
  static const double _inset =
      16 - (_ColorSwatch._defaultSize - _ColorSwatch._defaultDot) / 2;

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
            const cell = _ColorSwatch._defaultSize;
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
    super.key,
    required this.color,
    required this.systemColor,
    this.gradient,
    this.businessSelection = false,
    this.size = _defaultSize,
    this.dot = _defaultDot,
    required this.isSelected,
    required this.label,
    required this.onPressed,
    this.menuItems,
  });

  static const double _defaultSize = 56;
  static const double _defaultDot = 44;
  static const _duration = Duration(milliseconds: 200);

  static const double _badge = 20;

  /// Null follows the system's accent color, [systemColor].
  final Color? color;
  final Color systemColor;
  final Gradient? gradient;
  final bool businessSelection;
  final double size;
  final double dot;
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
                  decoration: gradient == null
                      ? ShapeDecoration(color: fill, shape: AppShape.circle)
                      : ShapeDecoration(
                          gradient: gradient,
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
        dimension: _ColorSwatch._defaultSize,
        child: PressSurface(
          fill: Colors.transparent,
          shape: AppShape.circle,
          childFills: true,
          onPressed: onPressed,
          child: Center(
            child: Container(
              width: _ColorSwatch._defaultDot,
              height: _ColorSwatch._defaultDot,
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

class _CompactSidebarItem extends ConsumerWidget {
  const _CompactSidebarItem();

  @override
  Widget build(BuildContext context, WidgetRef ref) => TjRow.toggle(
    title: context.appLocalizations.compactSidebar,
    subtitle: context.appLocalizations.appearanceCompactSidebarDescription,
    value: ref.watch(
      appSettingProvider.select((state) => !state.sidebarExpanded),
    ),
    onChanged: (value) => ref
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
  const _BackgroundItem({this.gutter});

  final double? gutter;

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
      gutter: gutter,
      headerTop: gutter == 0 ? TjSpace.xs : TjSpace.xl,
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
            key: const ValueKey('appearance-background-grid'),
            padding: EdgeInsets.zero,
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 4,
              crossAxisSpacing: TjSpace.sm,
              mainAxisSpacing: TjSpace.sm,
              childAspectRatio: context.isMobileView ? 0.62 : 1.2,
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
          AspectRatio(
            aspectRatio: context.isMobileView ? 3 / 4 : 16 / 10,
            child: _thumbnail(selected, image),
          ),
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
        const Positioned(top: -5, right: -5, child: BusinessSelectionBadge()),
    ],
  );
}

Widget _backgroundThumbnail(BuildContext context, String value, {File? file}) =>
    AspectRatio(
      aspectRatio: context.isMobileView ? 3 / 4 : 16 / 10,
      child: ClipRSuperellipse(
        key: ValueKey('background-thumbnail-$value'),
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
      key: const ValueKey('appearance-icon-section'),
      gutter: _appearanceGutter(context),
      title: l10n.launcherIconTitle,
      trailing: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: context.isMobileView ? 118 : double.infinity,
        ),
        child: Text(
          l10n.launcherIconRefreshNote,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TjText.caption(context),
        ),
      ),
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(
            TjSpace.md,
            0,
            TjSpace.md,
            TjSpace.md,
          ),
          child: GridView.builder(
            key: const ValueKey('appearance-launcher-icon-grid'),
            padding: EdgeInsets.zero,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              crossAxisSpacing: TjSpace.xs,
              mainAxisSpacing: TjSpace.sm + 2,
              mainAxisExtent: 92,
            ),
            itemCount: labels.length,
            itemBuilder: (context, index) {
              final id = labels.keys.elementAt(index);
              return _launcherIconItem(context, id, labels[id]!);
            },
          ),
        ),
      ],
    );
  }

  Widget _launcherIconItem(BuildContext context, String id, String label) {
    final selected = !_loading && _selected == id;
    return PressSurface(
      key: ValueKey('launcher-icon-$id'),
      fill: Colors.transparent,
      shape: AppShape.all(AppCorner.sm),
      onPressed: _loading || _changing || _selected == id
          ? null
          : () => _selectIcon(id),
      child: Padding(
        padding: const EdgeInsets.only(top: 6),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                DecoratedBox(
                  decoration: ShapeDecoration(
                    shape: AppShape.all(17),
                    shadows: const [
                      BoxShadow(
                        color: Color(0x1F0A1428),
                        offset: Offset(0, 3),
                        blurRadius: 10,
                      ),
                    ],
                  ),
                  child: ClipRSuperellipse(
                    borderRadius: AppRadius.all(17),
                    child: SizedBox.square(
                      dimension: 60,
                      child: Image.asset(
                        'assets/images/launcher_icons/$id.png',
                        fit: BoxFit.contain,
                      ),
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
            const SizedBox(height: TjSpace.xs),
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
