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
import 'package:fl_clash/ui/feedback/feedback.dart';
import 'package:fl_clash/ui/icons/icons.dart';
import 'package:fl_clash/ui/tj/tj.dart';
import 'package:fl_clash/ui/app_background.dart';
import 'package:fl_clash/views/font_family.dart';
import 'package:fl_clash/views/dashboard/widgets/segmented.dart';
import 'package:fl_clash/views/theme_preview.dart';
import 'package:fl_clash/views/theme_presets.dart';
import 'package:fl_clash/widgets/palette.dart';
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
const _appearanceAccentColorsLight = [
  0xFF0A55F5,
  0xFF0E9AA7,
  0xFF7A4DF0,
  0xFFE5583F,
  0xFFC98400,
  0xFF4A5160,
  0xFFD9468F,
  0xFF2C8A4B,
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
    if (business) return const _AppearancePage();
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

/// The T2 shell of the appearance page: on a phone the shared back-and-title
/// header, on a desktop the "Settings / title" bar every desktop subpage has,
/// over the content on the page color.
class _AppearancePage extends StatelessWidget {
  const _AppearancePage();

  @override
  Widget build(BuildContext context) {
    final l10n = context.appLocalizations;
    final fill = SurfaceLevel.page.colorOf(context.colorScheme);
    if (!context.isMobileView) {
      return BusinessPageStyle(
        enabled: true,
        child: ColoredBox(
          color: fill,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TjDesktopSubpageBar(
                key: const ValueKey('appearance-header'),
                title: l10n.businessPersonalizationTitle,
                crumb: l10n.settings,
                onBack: () => context.safeNestedPop(),
              ),
              const Expanded(child: _BusinessThemeContent()),
            ],
          ),
        ),
      );
    }
    return BusinessPageStyle(
      enabled: true,
      child: ColoredBox(
        color: fill,
        child: SafeArea(
          bottom: false,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsetsDirectional.only(
                  top: 18,
                  start: TjSpace.sm,
                  end: TjSpace.sm,
                ),
                child: TjSubpageHeader(
                  key: const ValueKey('appearance-header'),
                  title: l10n.businessPersonalizationTitle,
                  onBack: () => context.safeNestedPop(),
                ),
              ),
              const SizedBox(height: TjSpace.xs),
              const Expanded(child: _BusinessThemeContent()),
            ],
          ),
        ),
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
    final gutter = _appearanceGutter(context);
    final mobile = context.isMobileView;
    return ListView(
      padding: EdgeInsets.only(
        top: TjSpace.xs,
        bottom: context.bottomInset + TjSpace.xxl,
      ),
      children: [
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1024),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: system.isMacOS ? 20 : 22,
              children: [
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: gutter),
                  child: const _BusinessPreviewCard(),
                ),
                Column(
                  key: const ValueKey('appearance-theme-section'),
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 10,
                  children: [
                    Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: mobile ? gutter + TjSpace.xxs : gutter,
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.baseline,
                        textBaseline: TextBaseline.alphabetic,
                        children: [
                          Text(
                            l10n.themePresets,
                            style: _sectionTitle(context),
                          ),
                          const SizedBox(width: TjSpace.xs),
                          Expanded(
                            child: Text(
                              mobile
                                  ? l10n.appearanceThemeHelp
                                  : l10n.appearanceThemeHelpDesktop,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              textAlign: TextAlign.end,
                              style: TjText.captionRegular(context),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const _ThemePresetPicker(),
                  ],
                ),
                if (!mobile)
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: gutter),
                    child: IntrinsicHeight(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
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
                                _CompactSidebarItem(inCard: true),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                else ...[
                  _AppearanceSection(
                    key: const ValueKey('appearance-mode-section'),
                    gutter: gutter,
                    l10n: l10n,
                  ),
                  if (system.isAndroid) const _AndroidLauncherIconSection(),
                  _AppearanceCard(
                    key: const ValueKey('appearance-text-section'),
                    gutter: gutter,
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

/// A section's title: the 17 semibold every card title shares.
TextStyle _sectionTitle(BuildContext context) => TjText.title2(context);

const _pageMutedLight = Color(0xFF6B7080);
const _pageMutedDark = Color(0xFF8A93A6);

Color _mutedOf(BuildContext context) =>
    context.colorScheme.brightness == Brightness.dark
    ? _pageMutedDark
    : _pageMutedLight;

/// Whether the background of a theme reads as dark, which picks the light or
/// dark treatment of whatever is laid over it.
bool _backgroundIsDark(String background, Brightness fallback) =>
    switch (background) {
      'starfield' || 'aurora' || 'gold' || 'dusk' => true,
      'mist' || 'halo' => false,
      _ => fallback == Brightness.dark,
    };

class _AppearanceSection extends ConsumerWidget {
  const _AppearanceSection({super.key, required this.l10n, this.gutter});

  final AppLocalizations l10n;
  final double? gutter;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mobile = context.isMobileView;
    final pureBlack = ref.watch(
      themeSettingProvider.select((state) => state.pureBlack),
    );
    void togglePureBlack(bool value) => ref
        .read(themeSettingProvider.notifier)
        .update((state) => state.copyWith(pureBlack: value));
    return _AppearanceCard(
      gutter: gutter,
      title: l10n.businessToolsAppearance,
      children: [
        _AppearanceSelector(showHint: mobile),
        if (mobile) ...[
          const _AppearanceDivider(),
          _AppearanceToggleRow(
            title: l10n.appearancePureBlackBackground,
            subtitle: l10n.pureBlackDesc,
            value: pureBlack,
            onChanged: togglePureBlack,
          ),
        ] else
          _AppearanceToggleRow(
            inline: true,
            title: l10n.appearancePureBlackBackground,
            subtitle: l10n.appearancePureBlackDescriptionDesktop,
            value: pureBlack,
            onChanged: togglePureBlack,
          ),
      ],
    );
  }
}

class _AppearanceDivider extends StatelessWidget {
  const _AppearanceDivider();

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 1,
    child: ColoredBox(
      color: context.colorScheme.brightness == Brightness.dark
          ? Divider.colorOf(context)
          : const Color(0xFFEEF0F4),
    ),
  );
}

/// A settings row inside an appearance card: the text starts at the card's
/// own padding, the switch ends at it.
class _AppearanceToggleRow extends StatelessWidget {
  const _AppearanceToggleRow({
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
    this.inline = false,
  });

  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  /// One line with the subtitle after the title, as on the desktop pages.
  final bool inline;

  @override
  Widget build(BuildContext context) {
    final muted = _mutedOf(context);
    final text = inline
        ? Text.rich(
            TextSpan(
              text: title,
              style: TjText.footnote(
                context,
              ).copyWith(color: context.colorScheme.onSurface),
              children: [
                TextSpan(
                  text: ' $subtitle',
                  style: TjText.captionRegular(context).copyWith(color: muted),
                ),
              ],
            ),
          )
        : Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: TjText.action(context)),
              Text(
                subtitle,
                style: TjText.captionRegular(context).copyWith(color: muted),
              ),
            ],
          );
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => onChanged(!value),
      child: Row(
        spacing: TjSpace.sm,
        children: [
          Expanded(child: text),
          // The design's switch is 48x28 (44x26 on the desktop pages); the
          // shared one is a 52x32 track in a larger touch target.
          SizedBox(
            width: inline ? 44 : 48,
            height: inline ? 26 : 28,
            child: OverflowBox(
              maxWidth: 80,
              maxHeight: 60,
              child: Transform.scale(
                scale: (inline ? 44 : 48) / 52,
                child: TjSwitch(value: value, onChanged: onChanged),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AppearanceSelector extends ConsumerWidget {
  const _AppearanceSelector({required this.showHint});

  final bool showHint;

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
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          spacing: TjSpace.xs,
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
        if (showHint) ...[
          const SizedBox(height: TjSpace.sm + 2),
          Text(
            hint,
            style: TjText.captionRegular(
              context,
            ).copyWith(color: _mutedOf(context), height: 1.5),
          ),
        ],
      ],
    );
  }
}

class _AppearanceCard extends StatelessWidget {
  const _AppearanceCard({
    super.key,
    required this.title,
    required this.children,
    this.header,
    this.gutter,
  });

  final String title;
  final List<Widget> children;

  /// Replaces the plain title, for a header that carries a note beside it.
  final Widget? header;
  final double? gutter;

  @override
  Widget build(BuildContext context) {
    final mobile = context.isMobileView;
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: gutter ?? 0),
      child: DecoratedBox(
        decoration: ShapeDecoration(
          color: context.raisedSurfaceLevel.colorOf(context.colorScheme),
          shape: AppShape.all(mobile ? 24 : 20),
        ),
        child: Padding(
          padding: const EdgeInsets.all(TjSpace.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: mobile ? 14 : TjSpace.sm,
            children: [
              header ?? Text(title, style: _sectionTitle(context)),
              ...children,
            ],
          ),
        ),
      ),
    );
  }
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
  Widget build(BuildContext context) {
    final mobile = context.isMobileView;
    final scheme = context.colorScheme;
    final dark = scheme.brightness == Brightness.dark;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        SizedBox(
          width: double.infinity,
          child: PressSurface(
            fill: switch ((selected, dark)) {
              (true, false) => const Color(0xFFEEF3FF),
              (true, true) => scheme.primary.withValues(alpha: 0.16),
              (false, false) => const Color(0xFFF5F6F9),
              (false, true) => scheme.surfaceContainerHigh,
            },
            shape: AppShape.all(mobile ? 16 : 14),
            onPressed: onPressed,
            child: Padding(
              padding: EdgeInsets.only(top: mobile ? 12 : 10, bottom: 10),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                spacing: 6,
                children: [
                  SizedBox(width: 34, height: 22, child: _swatch(context)),
                  Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style:
                        (selected
                                ? TjText.captionStrong(context)
                                : TjText.captionRegular(context))
                            .copyWith(
                              color: selected || dark
                                  ? scheme.onSurface
                                  : const Color(0xFF4A5060),
                            ),
                  ),
                ],
              ),
            ),
          ),
        ),
        if (selected)
          Positioned(
            top: -5,
            right: -5,
            child: BusinessSelectionBadge(
              outlineColor: context.raisedSurfaceLevel.colorOf(scheme),
            ),
          ),
      ],
    );
  }

  Widget _swatch(BuildContext context) {
    final Widget child = switch (kind) {
      _AppearancePreviewKind.light => const ColoredBox(
        color: Color(0xFFFFFFFF),
      ),
      _AppearancePreviewKind.dark => const ColoredBox(color: Color(0xFF1A1F2B)),
      _AppearancePreviewKind.system => const DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            stops: [0, 0.5, 0.5, 1],
            colors: [
              Color(0xFFFFFFFF),
              Color(0xFFFFFFFF),
              Color(0xFF1A1F2B),
              Color(0xFF1A1F2B),
            ],
          ),
        ),
      ),
      _AppearancePreviewKind.sunriseSunset => const DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFFFD9A0), Color(0xFF3A3F75)],
          ),
        ),
      ),
    };
    return Stack(
      fit: StackFit.expand,
      children: [
        ClipRSuperellipse(borderRadius: AppRadius.all(7), child: child),
        DecoratedBox(
          decoration: ShapeDecoration(
            shape: AppShape.all(
              7,
            ).copyWith(side: const BorderSide(color: Color(0x1A14161B))),
          ),
        ),
      ],
    );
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
    final dark = _backgroundIsDark(theme.background, scheme.brightness);
    final cardColor = dark
        ? Color(mobile ? 0xC7121826 : 0xCC121826)
        : const Color(0xEBFFFFFF);
    final onCard = dark ? const Color(0xFFEEF2FA) : const Color(0xFF14161B);
    final muted = dark ? const Color(0xFFA9B4C8) : const Color(0xFF5A6070);
    final accent = Color(theme.primaryColor ?? defaultPrimaryColor);
    // The rings run past the preview's edges, which clip them.
    Widget ring(double dimension, double opacity) => OverflowBox(
      maxWidth: dimension,
      maxHeight: dimension,
      child: DecoratedBox(
        decoration: ShapeDecoration(
          shape: AppShape.circle.copyWith(
            side: BorderSide(
              color: (dark ? const Color(0xFFAAC8FF) : const Color(0xFF6E82B4))
                  .withValues(alpha: 0.28 * opacity),
            ),
          ),
        ),
        child: SizedBox.square(dimension: dimension),
      ),
    );
    // The design's ring is its stated size plus the stroke on each side.
    Widget powerButton({
      required double ringSize,
      required double dot,
      required double glyph,
      required double glow,
    }) => _PreviewPowerButton(
      color: accent,
      outer: ringSize + 6,
      dot: dot,
      glyph: glyph,
      glow: glow,
    );
    Widget mobileCard() => Row(
      spacing: TjSpace.sm,
      children: [
        Expanded(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 3,
            children: [
              Text(
                l10n.appearancePreviewLineLabel,
                style: TjText.micro(context).copyWith(color: muted),
              ),
              Text(
                currentLine?.displayName ?? '—',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TjText.bodyBold(context).copyWith(color: onCard),
              ),
              Text(
                _businessConnectionSummary(l10n, coreStatus, delay),
                style: TjText.captionRegular(context).copyWith(color: muted),
              ),
            ],
          ),
        ),
        powerButton(ringSize: 56, dot: 40, glyph: 18, glow: 18),
      ],
    );
    Widget desktopCard() => Row(
      children: [
        Expanded(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 3,
            children: [
              Text(
                l10n.appearancePreviewLineLabel,
                style: TjText.micro(context).copyWith(color: muted),
              ),
              Text(
                currentLine?.displayName ?? '—',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TjText.title2Strong(context).copyWith(color: onCard),
              ),
              Text(
                l10n.businessOrdinaryWebExit,
                style: TjText.captionRegular(context).copyWith(color: muted),
              ),
            ],
          ),
        ),
        Expanded(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            spacing: 6,
            children: [
              powerButton(ringSize: 66, dot: 48, glyph: 20, glow: 22),
              Text(
                _coreStatusLabel(l10n, coreStatus),
                style: TjText.micro(context).copyWith(color: accent),
              ),
            ],
          ),
        ),
        Expanded(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.end,
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: TjSpace.sm,
            children: [
              _previewStat(
                context,
                l10n.download,
                latestTraffic == null
                    ? '—'
                    : '${latestTraffic.down.traffic.value} ${latestTraffic.down.traffic.unit}/s',
                muted,
                onCard,
              ),
              _previewStat(
                context,
                l10n.delay,
                delay == null ? '—' : '$delay ms',
                muted,
                onCard,
              ),
            ],
          ),
        ),
      ],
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
        final chipBackground = dark
            ? const Color(0x24FFFFFF)
            : const Color(0x0F14161B);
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
                  ring(system.isMacOS ? 400 : 420, 0.6),
                  ring(260, 1),
                ] else ...[
                  ring(300, 0.7),
                  ring(190, 1),
                ],
                Positioned(
                  top: mobile ? 14 : 16,
                  left: mobile ? 16 : 18,
                  child: DecoratedBox(
                    decoration: ShapeDecoration(
                      color: chipBackground,
                      shape: AppShape.full,
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      child: Text(
                        title,
                        style: TjText.captionRegular(context).copyWith(
                          color: dark
                              ? const Color(0xFFE6ECF8)
                              : const Color(0xFF3B4252),
                        ),
                      ),
                    ),
                  ),
                ),
                SizedBox(
                  width: previewWidth,
                  child: DecoratedBox(
                    decoration: ShapeDecoration(
                      color: cardColor,
                      shape: AppShape.all(22),
                      shadows: [
                        BoxShadow(
                          color: Color(mobile ? 0x1F0A1428 : 0x240A1428),
                          offset: Offset(0, mobile ? 10 : 14),
                          blurRadius: mobile ? 30 : 40,
                        ),
                      ],
                    ),
                    child: Padding(
                      padding: mobile
                          ? const EdgeInsets.symmetric(
                              horizontal: TjSpace.md,
                              vertical: 14,
                            )
                          : const EdgeInsets.symmetric(
                              horizontal: TjSpace.xl,
                              vertical: 18,
                            ),
                      child: mobile ? mobileCard() : desktopCard(),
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

  Widget _previewStat(
    BuildContext context,
    String label,
    String value,
    Color muted,
    Color strong,
  ) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(label, style: TjText.micro(context).copyWith(color: muted)),
      Text(value, style: TjText.footnoteBold(context).copyWith(color: strong)),
    ],
  );
}

/// The preview's power button: a ring, a dot with the power glyph, and a glow
/// outside the ring only.
class _PreviewPowerButton extends StatelessWidget {
  const _PreviewPowerButton({
    required this.color,
    required this.outer,
    required this.dot,
    required this.glyph,
    required this.glow,
  });

  final Color color;
  final double outer;
  final double dot;
  final double glyph;
  final double glow;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: outer,
    child: Stack(
      clipBehavior: Clip.none,
      alignment: Alignment.center,
      children: [
        Positioned.fill(
          child: ClipPath(
            clipper: _OutsideCircleClipper(),
            child: DecoratedBox(
              decoration: ShapeDecoration(
                shape: AppShape.circle,
                shadows: [
                  BoxShadow(
                    color: color.withValues(alpha: 0x55 / 255),
                    blurRadius: glow,
                  ),
                ],
              ),
            ),
          ),
        ),
        Positioned.fill(
          child: DecoratedBox(
            decoration: ShapeDecoration(
              shape: AppShape.circle.copyWith(
                side: BorderSide(color: color, width: 3),
              ),
            ),
          ),
        ),
        DecoratedBox(
          decoration: ShapeDecoration(color: color, shape: AppShape.circle),
          child: SizedBox.square(
            dimension: dot,
            child: Center(
              child: GlyphIcon(
                AppGlyphs.power,
                size: glyph,
                color: const Color(0xFFFFFFFF),
              ),
            ),
          ),
        ),
      ],
    ),
  );
}

/// Everything around a circle that fills the box, so a shadow shows only
/// outside it.
class _OutsideCircleClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) => Path.combine(
    PathOperation.difference,
    Path()..addRect((Offset.zero & size).inflate(80)),
    Path()..addOval(Offset.zero & size),
  );

  @override
  bool shouldReclip(_OutsideCircleClipper oldClipper) => false;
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

Widget _appearanceBackground(
  BuildContext context,
  ThemeProps theme, {
  bool flatSolid = false,
}) {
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
    return _solidBackground(context, flat: flatSolid);
  }
  return Image.asset(
    'assets/images/backgrounds/${theme.background}.jpg',
    fit: BoxFit.cover,
  );
}

/// The plain background: a soft glow on light, flat on dark. [flat] is the
/// quiet tile the custom panel shows for it.
Widget _solidBackground(BuildContext context, {bool flat = false}) {
  final dark = context.colorScheme.brightness == Brightness.dark;
  if (flat) {
    return ColoredBox(
      color: dark ? const Color(0xFF12161E) : const Color(0xFFEEF1F5),
    );
  }
  if (dark) return const ColoredBox(color: Color(0xFF141922));
  return const _RadialBackdrop(
    center: Offset(0.7, 0.25),
    colors: [Color(0xFFFFFFFF), Color(0xFFE3EAF4)],
    stops: [0, 0.75],
  );
}

/// A CSS-style circular gradient reaching the farthest corner.
class _RadialBackdrop extends StatelessWidget {
  const _RadialBackdrop({
    required this.center,
    required this.colors,
    required this.stops,
  });

  final Offset center;
  final List<Color> colors;
  final List<double> stops;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final width = constraints.maxWidth;
      final height = constraints.maxHeight;
      final cx = center.dx * width;
      final cy = center.dy * height;
      final reach = sqrt(
        pow(max(cx, width - cx), 2) + pow(max(cy, height - cy), 2),
      );
      return DecoratedBox(
        decoration: BoxDecoration(
          gradient: RadialGradient(
            center: Alignment(center.dx * 2 - 1, center.dy * 2 - 1),
            radius: reach / min(width, height),
            colors: colors,
            stops: stops,
          ),
        ),
        child: const SizedBox.expand(),
      );
    },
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
            name: saved.name,
            suffix: l10n.appearanceMyThemeSuffix,
            background: saved.background,
            customBackgroundId: saved.customBackgroundId,
            color: Color(saved.primaryColor ?? defaultPrimaryColor),
            selected: selectedSaved?.id == saved.id,
            onPressed: () => ref
                .read(themeSettingProvider.notifier)
                .update(
                  (state) =>
                      applySavedTheme(state, saved, desktop: system.isDesktop),
                ),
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
      final columns = system.isMacOS ? 5 : 7;
      const gap = 12.0;
      return Padding(
        padding: EdgeInsets.symmetric(horizontal: _appearanceGutter(context)),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final cell = (constraints.maxWidth - gap * (columns - 1)) / columns;
            return Wrap(
              spacing: gap,
              runSpacing: gap,
              children: [
                for (final item in items) SizedBox(width: cell, child: item),
              ],
            );
          },
        ),
      );
    }
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.fromLTRB(TjSpace.md, 4, TjSpace.md, 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 10,
        children: items,
      ),
    );
  }
}

class _ThemeSetCard extends StatelessWidget {
  const _ThemeSetCard({
    required this.name,
    this.suffix,
    required this.background,
    this.customBackgroundId,
    required this.color,
    required this.selected,
    required this.onPressed,
  });

  final String name;
  final String? suffix;
  final String background;
  final String? customBackgroundId;
  final Color color;
  final bool selected;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final mobile = context.isMobileView;
    final dark = _backgroundIsDark(background, context.colorScheme.brightness);
    return _ThemeCardFrame(
      name: name,
      suffix: suffix,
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
            child: SizedBox.square(
              dimension: mobile
                  ? 30
                  : system.isMacOS
                  ? 24
                  : 26,
            ),
          ),
          if (mobile)
            Positioned(
              left: TjSpace.sm,
              right: TjSpace.sm,
              bottom: TjSpace.sm,
              child: DecoratedBox(
                decoration: ShapeDecoration(
                  color: dark
                      ? const Color(0x29FFFFFF)
                      : const Color(0x1214161B),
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
    final mobile = context.isMobileView;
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
            spacing: mobile ? 6 : 4,
            children: [
              GlyphIcon(
                AppGlyphs.add,
                size: mobile ? 24 : 22,
                color: dark ? scheme.onSurface : const Color(0xFF3B4252),
              ),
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

/// A tile whose press feedback stays on its [preview]; the [label] below sits
/// outside the pressed surface yet is part of the tap target.
class _PressTile extends StatelessWidget {
  const _PressTile({
    this.surfaceKey,
    required this.preview,
    required this.label,
    required this.shape,
    required this.onPressed,
    this.gap = 0,
    this.previewSize,
  });

  final Key? surfaceKey;

  /// A preview of this size, centered, instead of one as wide as the tile.
  final Size? previewSize;

  final Widget preview;
  final Widget label;
  final OutlinedBorder shape;
  final VoidCallback? onPressed;
  final double gap;

  Widget _surface() {
    final surface = PressSurface(
      key: surfaceKey ?? const ValueKey('press-tile-surface'),
      fill: Colors.transparent,
      shape: shape,
      // The card holds an image, so the press tints it whole; an ink laid
      // under the image would never show.
      look: PressLook.tint,
      onPressed: onPressed,
      child: preview,
    );
    final size = previewSize;
    if (size == null) return surface;
    return Center(
      child: SizedBox.fromSize(size: size, child: surface),
    );
  }

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      _surface(),
      GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onPressed,
        child: ExcludeSemantics(
          child: Padding(
            padding: EdgeInsets.only(top: gap),
            child: label,
          ),
        ),
      ),
    ],
  );
}

/// Shared frame for every theme tile: preview box, name below, unified badge.
class _ThemeCardFrame extends StatelessWidget {
  const _ThemeCardFrame({
    required this.name,
    this.suffix,
    required this.selected,
    required this.onPressed,
    required this.preview,
    this.shadow = true,
  });

  final String name;
  final String? suffix;
  final bool selected;
  final VoidCallback onPressed;
  final Widget preview;
  final bool shadow;

  @override
  Widget build(BuildContext context) {
    final mobile = context.isMobileView;
    final radius = mobile
        ? 20.0
        : system.isMacOS
        ? 14.0
        : 16.0;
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
        SizedBox(
          width: mobile ? 96 : null,
          child: _PressTile(
            shape: AppShape.all(radius),
            onPressed: onPressed,
            gap: 7,
            preview: mobile
                ? SizedBox(width: 96, height: 120, child: box)
                : AspectRatio(aspectRatio: 16 / 10, child: box),
            label: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 2),
              child: Text.rich(
                TextSpan(
                  text: name,
                  style: TjText.footnote(context).copyWith(
                    color: context.colorScheme.onSurface,
                    height: 19 / 13,
                  ),
                  children: [
                    if (suffix != null)
                      TextSpan(
                        text: suffix,
                        style: TjText.micro(
                          context,
                        ).copyWith(color: _mutedOf(context)),
                      ),
                  ],
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ),
        ),
        if (selected)
          Positioned(
            top: -5,
            right: -5,
            child: BusinessSelectionBadge(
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
  if (background == 'solid') return _solidBackground(context);
  return Image.asset(
    'assets/images/backgrounds/$background.jpg',
    fit: BoxFit.cover,
  );
}

void _showAppearanceDiy(BuildContext context) {
  if (context.isMobileView) {
    showSheet<void>(
      context: context,
      props: const SheetProps(detents: [_diyPanelHeight / 844]),
      builder: (_) => const _AppearanceDiyPanel(mobile: true),
    );
    return;
  }
  // A floating panel on the right, 12 off the window, over a 38% scrim. The
  // side sheet supplies the slide and the dismissals; its own surface is
  // clear, and the panel is drawn inside it.
  showModalSideSheet<void>(
    context: context,
    backgroundColor: Colors.transparent,
    barrierColor: const Color(0x61000000),
    builder: (_) => const SheetProvider(
      type: SheetType.sideSheet,
      child: _AppearanceDiyPanel(mobile: false),
    ),
  );
}

const _diyPanelHeight = 720.0;

class _AppearanceDiyPanel extends ConsumerWidget {
  const _AppearanceDiyPanel({required this.mobile});

  final bool mobile;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.appLocalizations;
    final scheme = context.colorScheme;
    final dark = scheme.brightness == Brightness.dark;
    final savedThemeCount = ref.watch(
      themeSettingProvider.select((state) => state.savedThemes.length),
    );
    final panelColor = dark ? const Color(0xFF1B2029) : const Color(0xFFFFFFFF);
    final labelStyle = mobile
        ? TjText.bodySmallStrong(context).copyWith(
            color: dark ? const Color(0xFFC8CFDC) : const Color(0xFF3B4252),
          )
        : TjText.footnoteStrong(context).copyWith(
            color: dark ? const Color(0xFFC8CFDC) : const Color(0xFF3B4252),
          );
    final padding = mobile ? 16.0 : 18.0;
    final gap = mobile ? 16.0 : 18.0;
    final done = PressSurface(
      fill: Colors.transparent,
      shape: AppShape.all(8),
      onPressed: () => Navigator.of(context).maybePop(),
      child: Padding(
        padding: mobile
            ? const EdgeInsets.symmetric(horizontal: 4, vertical: 6)
            : EdgeInsets.zero,
        child: Text(
          l10n.done,
          style: (mobile ? TjText.subheadline(context) : TjText.action(context))
              .copyWith(color: scheme.primary),
        ),
      ),
    );
    final body = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _DiyThemePreview(mobile: mobile),
        SizedBox(height: gap),
        Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Text(l10n.businessAccentColor, style: labelStyle),
        ),
        _AccentColorPicker(mobile: mobile, outline: panelColor),
        SizedBox(height: gap),
        Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Text(l10n.appBackground, style: labelStyle),
        ),
        _BackgroundItem(panel: true, panelColor: panelColor),
      ],
    );
    final save = _DiyPanelButton(
      label: l10n.saveCurrentLook,
      mobile: mobile,
      onPressed: savedThemeCount < 3
          ? () => unawaited(_saveAndCloseDiy(context, ref))
          : null,
    );
    final header = ConstrainedBox(
      constraints: BoxConstraints(minHeight: mobile ? 34 : 25),
      child: Row(
        children: [
          Expanded(
            child: Text(
              l10n.custom,
              // design/appearance: the panel title is 18·700 on both.
              style: TjText.sheetTitle(context),
            ),
          ),
          done,
        ],
      ),
    );
    if (mobile) {
      return ColoredBox(
        color: panelColor,
        child: SizedBox(
          height: _diyPanelHeight,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 10),
              Center(
                child: SizedBox(
                  width: 38,
                  height: 5,
                  child: DecoratedBox(
                    decoration: ShapeDecoration(
                      color: dark
                          ? const Color(0xFF3A4150)
                          : const Color(0xFFD7DBE2),
                      shape: AppShape.full,
                    ),
                  ),
                ),
              ),
              SizedBox(height: gap),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: padding),
                child: header,
              ),
              SizedBox(height: gap),
              Expanded(
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: padding),
                  child: _PanelScroll(child: body),
                ),
              ),
              Padding(
                padding: EdgeInsets.fromLTRB(padding, gap, padding, 24),
                child: save,
              ),
            ],
          ),
        ),
      );
    }
    return LayoutBuilder(
      builder: (context, constraints) => GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => Navigator.of(context).maybePop(),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Align(
            alignment: Alignment.centerRight,
            child: GestureDetector(
              onTap: () {},
              child: SizedBox(
                width: min(380, constraints.maxWidth - 24),
                child: DecoratedBox(
                  decoration: ShapeDecoration(
                    color: panelColor,
                    shape: AppShape.all(22),
                    shadows: const [
                      BoxShadow(
                        color: Color(0x59000000),
                        offset: Offset(-20, 0),
                        blurRadius: 50,
                      ),
                    ],
                  ),
                  child: Padding(
                    padding: EdgeInsets.all(padding),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        header,
                        SizedBox(height: gap),
                        Expanded(child: _PanelScroll(child: body)),
                        SizedBox(height: gap),
                        save,
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The panel's scrolling body. Selection badges sit 5 outside their options,
/// so the scroll view is as much wider and taller than the panel's content,
/// and its padding gives that room back.
class _PanelScroll extends StatelessWidget {
  const _PanelScroll({required this.child});

  static const _bleed = 6.0;

  final Widget child;

  @override
  Widget build(BuildContext context) => Stack(
    clipBehavior: Clip.none,
    children: [
      Positioned(
        left: -_bleed,
        right: -_bleed,
        top: -_bleed,
        bottom: 0,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(_bleed, _bleed, _bleed, 0),
          child: child,
        ),
      ),
    ],
  );
}

class _DiyPanelButton extends StatelessWidget {
  const _DiyPanelButton({
    required this.label,
    required this.mobile,
    required this.onPressed,
  });

  final String label;
  final bool mobile;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => Opacity(
    opacity: onPressed == null ? 0.4 : 1,
    child: PressSurface(
      fill: context.colorScheme.primary,
      shape: AppShape.all(mobile ? 16 : 14),
      onPressed: onPressed,
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: mobile ? 14 : 12),
        child: Center(
          child: Text(
            label,
            style:
                (mobile
                        ? TjText.subheadlineStrong(context)
                        : TjText.bodySmallStrong(context))
                    .copyWith(color: const Color(0xFFFFFFFF)),
          ),
        ),
      ),
    ),
  );
}

class _DiyThemePreview extends ConsumerWidget {
  const _DiyThemePreview({required this.mobile});

  final bool mobile;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = ref.watch(themeSettingProvider);
    final currentLine = currentDashboardLine(ref);
    final accent = context.colorScheme.primary;
    final darkBackground = _backgroundIsDark(
      theme.background,
      context.colorScheme.brightness,
    );
    return SizedBox(
      height: mobile ? 120 : 110,
      child: ClipRSuperellipse(
        borderRadius: AppRadius.all(mobile ? 20 : 16),
        child: Stack(
          alignment: Alignment.center,
          children: [
            Positioned.fill(
              child: _appearanceBackground(context, theme, flatSolid: true),
            ),
            if (mobile) ...[
              Positioned.fill(
                child: ColoredBox(
                  color: darkBackground
                      ? const Color(0x590A0E16)
                      : const Color(0x40FFFFFF),
                ),
              ),
              DecoratedBox(
                decoration: ShapeDecoration(
                  color: const Color(0xE6FFFFFF),
                  shape: AppShape.all(16),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 10,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    spacing: TjSpace.sm,
                    children: [
                      Text(
                        currentLine?.displayName ?? '—',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TjText.bodySmallStrong(
                          context,
                        ).copyWith(color: const Color(0xFF14161B)),
                      ),
                      DecoratedBox(
                        decoration: ShapeDecoration(
                          shape: AppShape.circle.copyWith(
                            side: BorderSide(color: accent, width: 3),
                          ),
                        ),
                        child: SizedBox.square(
                          dimension: 34,
                          child: Center(
                            child: SizedBox.square(
                              dimension: 22,
                              child: DecoratedBox(
                                decoration: ShapeDecoration(
                                  color: accent,
                                  shape: AppShape.circle,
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
            ] else
              DecoratedBox(
                decoration: ShapeDecoration(
                  shape: AppShape.circle.copyWith(
                    side: BorderSide(color: accent, width: 3),
                  ),
                ),
                child: const SizedBox.square(dimension: 44),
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
            lastPresetId:
                matchingThemePreset(state, desktop: system.isDesktop)?.id ??
                state.lastPresetId,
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
  final desktop = system.isDesktop;
  final revert = deletingSavedThemeChangesLook(theme, saved, desktop: desktop);
  ref
      .read(themeSettingProvider.notifier)
      .update(
        (state) => themeAfterDeletingSaved(state, saved, desktop: desktop),
      );
  // The image in use goes with the look it came from.
  if (revert && theme.background == 'custom') await removeThemeBackground();
  if (saved.background == 'custom') {
    await removeThemeBackground(id: saved.id);
  }
}

class _AccentColorPicker extends ConsumerWidget {
  const _AccentColorPicker({required this.mobile, required this.outline});

  final bool mobile;

  /// The panel color, which separates a selection badge from what it marks.
  final Color outline;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.appLocalizations;
    final scheme = context.colorScheme;
    final selected = ref.watch(
      themeSettingProvider.select((state) => state.primaryColor),
    );
    final curated = scheme.brightness == Brightness.dark
        ? _appearanceAccentColors
        : _appearanceAccentColorsLight;
    final selectedIndex = selected == null || selected == defaultPrimaryColor
        ? 0
        : curated.contains(selected)
        ? curated.indexOf(selected)
        : _appearanceAccentColors.contains(selected)
        ? _appearanceAccentColors.indexOf(selected)
        : _appearanceAccentColorsLight.contains(selected)
        ? _appearanceAccentColorsLight.indexOf(selected)
        : -1;
    final customSelected = selectedIndex < 0;
    final custom = customSelected ? Color(selected!) : Color(curated[0]);
    final gap = mobile ? 6.0 : 8.0;
    return LayoutBuilder(
      builder: (context, constraints) {
        final swatchSize =
            (constraints.maxWidth - gap * curated.length) /
            (curated.length + 1);
        return Row(
          spacing: gap,
          children: [
            for (var index = 0; index < curated.length; index++)
              _ColorSwatch(
                key: ValueKey('appearance-accent-$index'),
                color: Color(curated[index]),
                systemColor: scheme.primary,
                businessSelection: true,
                badgeSize: mobile ? 20 : 18,
                badgeOutline: outline,
                size: swatchSize,
                dot: swatchSize,
                isSelected: index == selectedIndex,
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
              gradient: customSelected ? null : _appearanceCustomAccentGradient,
              businessSelection: true,
              badgeSize: mobile ? 20 : 18,
              badgeOutline: outline,
              size: swatchSize,
              dot: swatchSize,
              isSelected: customSelected,
              label: l10n.more,
              onPressed: () => _addCustomAccent(context, ref),
            ),
          ],
        );
      },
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
    final desktop = system.isDesktop;
    final currentLine = desktop ? null : currentDashboardLine(ref);
    final coreStatus = ref.watch(coreStatusProvider);
    final textScale = ref.watch(
      themeSettingProvider.select((state) => state.textScale),
    );
    final scheme = context.colorScheme;
    final dark = scheme.brightness == Brightness.dark;
    final selected = _indexOf(textScale);
    final labels = [
      l10n.businessFollowSystem,
      l10n.standard,
      l10n.large,
      l10n.extraLarge,
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: TjSpace.sm + 2,
      children: [
        DecoratedBox(
          decoration: ShapeDecoration(
            color: dark ? scheme.surfaceContainerHigh : const Color(0xFFF0F2F6),
            shape: AppShape.all(desktop ? 12 : 14),
          ),
          child: Padding(
            padding: const EdgeInsets.all(TjSpace.xxs),
            child: Row(
              spacing: TjSpace.xxs,
              children: [
                for (var index = 0; index < _scales.length; index++)
                  Expanded(
                    child: DecoratedBox(
                      decoration: ShapeDecoration(
                        shape: AppShape.all(desktop ? 9 : 10),
                        shadows: selected == index
                            ? const [
                                BoxShadow(
                                  color: Color(0x1F0A1428),
                                  offset: Offset(0, 1),
                                  blurRadius: 3,
                                ),
                              ]
                            : const [],
                      ),
                      child: PressSurface(
                        fill: selected == index
                            ? (dark
                                  ? scheme.surfaceContainerHighest
                                  : const Color(0xFFFFFFFF))
                            : Colors.transparent,
                        shape: AppShape.all(desktop ? 9 : 10),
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
                          height: desktop ? 34 : 37,
                          child: Center(
                            child: Text(
                              labels[index],
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style:
                                  (selected == index
                                          ? (desktop
                                                ? TjText.captionStrong(context)
                                                : TjText.footnoteStrong(
                                                    context,
                                                  ))
                                          : (desktop
                                                ? TjText.captionRegular(context)
                                                : TjText.footnote(context)))
                                      .copyWith(
                                        color: selected == index
                                            ? scheme.onSurface
                                            : dark
                                            ? scheme.onSurfaceVariant
                                            : const Color(0xFF4A5060),
                                      ),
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
        if (!desktop)
          Padding(
            padding: const EdgeInsets.fromLTRB(2, 2, 2, 0),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              spacing: 10,
              children: [
                Flexible(
                  child: Text(
                    currentLine?.displayName ?? '—',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TjText.bodyBold(context),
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
                  style: TjText.captionRegular(
                    context,
                  ).copyWith(color: _mutedOf(context)),
                ),
              ],
            ),
          ),
      ],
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
    this.badgeSize = 22,
    this.badgeOutline,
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
  final double badgeSize;
  final Color? badgeOutline;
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
              if (!businessSelection && MacOSStyle.of(context)) ...[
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
    // The press surface clips what it holds, and the badge sits outside.
    final marked = businessSelection && selected
        ? Stack(
            clipBehavior: Clip.none,
            children: [
              swatch,
              Positioned(
                top: -5,
                right: -5,
                child: BusinessSelectionBadge(
                  size: badgeSize,
                  outlineColor: badgeOutline,
                ),
              ),
            ],
          )
        : swatch;
    final menuItems = this.menuItems;
    if (menuItems == null) {
      return marked;
    }
    return ContextMenuRegion(menuItems: menuItems, child: marked);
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
  const _CompactSidebarItem({this.inCard = false});

  /// Inside an appearance card, as one line, rather than as a settings row.
  final bool inCard;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.appLocalizations;
    final value = ref.watch(
      appSettingProvider.select((state) => !state.sidebarExpanded),
    );
    void onChanged(bool value) => ref
        .read(appSettingProvider.notifier)
        .update((state) => state.copyWith(sidebarExpanded: !value));
    if (inCard) {
      return _AppearanceToggleRow(
        inline: true,
        title: l10n.compactSidebar,
        subtitle: l10n.appearanceCompactSidebarDescription,
        value: value,
        onChanged: onChanged,
      );
    }
    return TjRow.toggle(
      title: l10n.compactSidebar,
      subtitle: l10n.appearanceCompactSidebarDescription,
      value: value,
      onChanged: onChanged,
    );
  }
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
              BusinessSegmented<bool>(
                expand: true,
                mobile: true,
                height: 32,
                items: [
                  BusinessSegment(
                    value: false,
                    label: appLocalizations.followSystem,
                  ),
                  BusinessSegment(value: true, label: appLocalizations.custom),
                ],
                selected: textScale.enable,
                onSelected: (value) =>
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
  const _BackgroundItem({this.panel = false, this.panelColor});

  /// The grid as the custom panel lays it out, without a section around it.
  final bool panel;
  final Color? panelColor;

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
    final mobile = context.isMobileView;
    final tiles = <Widget>[
      for (final (value, label) in [
        ('solid', strings.backgroundSolid),
        ('starfield', strings.backgroundStarfield),
        ('mist', strings.backgroundMist),
        ('aurora', strings.backgroundAurora),
        ('gold', strings.backgroundGold),
        ('halo', strings.backgroundHalo),
        ('dusk', strings.backgroundDusk),
        ('custom', panel ? strings.backgroundCustomImage : strings.custom),
      ])
        ValueListenableBuilder<int>(
          valueListenable: themeBackgroundRevision,
          builder: (context, _, _) => FutureBuilder<File?>(
            future: value == 'custom'
                ? existingThemeBackground(id: customBackgroundId)
                : Future<File?>.value(null),
            builder: (context, snapshot) {
              final isSelected =
                  background == value ||
                  (value == 'solid' &&
                      !AppBackgroundScope.imagePresets.contains(background) &&
                      background != 'custom');
              final image = _backgroundThumbnail(
                context,
                value,
                file: snapshot.data,
                panel: panel,
              );
              Future<void> select() async {
                if (value == 'custom') {
                  final size = MediaQuery.sizeOf(context);
                  final ratio = MediaQuery.devicePixelRatioOf(context);
                  try {
                    final file = await pickAndStoreThemeBackground(
                      maxWidth: min((size.width * ratio).round(), 2560),
                      maxHeight: min((size.height * ratio).round(), 2560),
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
                  } catch (error, stack) {
                    // The raw exception is for the log, never for the user.
                    commonPrint.log(
                      'pick background ===> ${compactError(error)}, $stack',
                      logLevel: LogLevel.warning,
                    );
                    dialogs.showBanner(
                      strings.photoLibraryOpenFailed,
                      level: BannerLevel.error,
                    );
                  }
                } else {
                  if (background == 'custom' && customBackgroundId == null) {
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
              }

              return _BackgroundChoiceCard(
                label: label,
                selected: isSelected,
                image: image,
                panel: panel,
                outline: panelColor,
                onPressed: select,
              );
            },
          ),
        ),
    ];
    final grid = panel
        ? LayoutBuilder(
            builder: (context, constraints) {
              final cell = (constraints.maxWidth - 10 * 3) / 4;
              return Wrap(
                key: const ValueKey('appearance-background-grid'),
                spacing: 10,
                runSpacing: 10,
                children: [
                  for (final tile in tiles) SizedBox(width: cell, child: tile),
                ],
              );
            },
          )
        : GridView(
            key: const ValueKey('appearance-background-grid'),
            padding: EdgeInsets.zero,
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 4,
              crossAxisSpacing: TjSpace.sm,
              mainAxisSpacing: TjSpace.sm,
              childAspectRatio: mobile ? 0.62 : 1.2,
            ),
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            children: tiles,
          );
    final overlayControl = BusinessSegmented<int>(
      items: [
        BusinessSegment(value: 0, label: strings.backgroundOverlayLight),
        BusinessSegment(value: 1, label: strings.standard),
        BusinessSegment(value: 2, label: strings.backgroundOverlayStrong),
      ],
      selected: overlay,
      onSelected: (value) => ref
          .read(themeSettingProvider.notifier)
          .update((state) => state.copyWith(customBackgroundOverlay: value)),
    );
    if (panel) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          grid,
          if (background == 'custom')
            Padding(
              padding: const EdgeInsets.only(top: TjSpace.sm),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      strings.backgroundOverlay,
                      style: TjText.footnote(context),
                    ),
                  ),
                  overlayControl,
                ],
              ),
            ),
        ],
      );
    }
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
          child: grid,
        ),
        if (background == 'custom')
          TjRow(title: strings.backgroundOverlay, trailing: overlayControl),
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
    this.panel = false,
    this.outline,
  });

  final String label;
  final bool selected;
  final Widget image;
  final VoidCallback onPressed;
  final bool panel;
  final Color? outline;

  @override
  Widget build(BuildContext context) {
    final mobile = context.isMobileView;
    if (panel) {
      final dark = context.colorScheme.brightness == Brightness.dark;
      return _PressTile(
        shape: AppShape.all(mobile ? 14 : 10),
        onPressed: onPressed,
        gap: 5,
        preview: AspectRatio(
          aspectRatio: mobile ? 3 / 4 : 16 / 10,
          child: Stack(
            clipBehavior: Clip.none,
            fit: StackFit.expand,
            children: [
              image,
              if (selected)
                Positioned(
                  top: -5,
                  right: -5,
                  child: BusinessSelectionBadge(
                    size: mobile ? 20 : 18,
                    outlineColor: outline,
                  ),
                ),
            ],
          ),
        ),
        label: Text(
          label,
          textAlign: TextAlign.center,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TjText.micro(context).copyWith(
            color: dark ? const Color(0xFFA9B4C8) : const Color(0xFF4A5060),
          ),
        ),
      );
    }
    return PressSurface(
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
              aspectRatio: mobile ? 3 / 4 : 16 / 10,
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
  }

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

Widget _backgroundThumbnail(
  BuildContext context,
  String value, {
  File? file,
  bool panel = false,
}) {
  final mobile = context.isMobileView;
  final dark = context.colorScheme.brightness == Brightness.dark;
  final radius = panel ? (mobile ? 14.0 : 10.0) : AppCorner.sm;
  Widget content = switch (value) {
    'solid' => ColoredBox(
      color: panel
          ? (dark ? const Color(0xFF12161E) : const Color(0xFFEEF1F5))
          : context.colorScheme.surface,
    ),
    'custom' when file != null => Image.file(file, fit: BoxFit.cover),
    'custom' => ColoredBox(
      color: panel
          ? (dark ? const Color(0xFF252B36) : const Color(0xFFE7EAF0))
          : context.colorScheme.surfaceContainerHighest,
      child: Center(
        child: GlyphIcon(
          AppGlyphs.add,
          size: panel ? (mobile ? 20 : 16) : 24,
          color: panel
              ? (dark ? const Color(0xFFC8CFDC) : const Color(0xFF4A5060))
              : null,
        ),
      ),
    ),
    _ => Image.asset(
      'assets/images/backgrounds/$value.jpg',
      fit: BoxFit.cover,
      cacheHeight: (64 * MediaQuery.devicePixelRatioOf(context)).round(),
    ),
  };
  content = ClipRSuperellipse(
    key: ValueKey('background-thumbnail-$value'),
    borderRadius: AppRadius.all(radius),
    child: content,
  );
  if (panel) {
    content = DecoratedBox(
      decoration: ShapeDecoration(
        shape: AppShape.all(radius),
        shadows: const [
          BoxShadow(
            color: Color(0x1A0A1428),
            offset: Offset(0, 1),
            blurRadius: 4,
          ),
        ],
      ),
      child: content,
    );
  }
  if (panel) return content;
  return AspectRatio(aspectRatio: mobile ? 3 / 4 : 16 / 10, child: content);
}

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
    return _AppearanceCard(
      key: const ValueKey('appearance-icon-section'),
      gutter: _appearanceGutter(context),
      title: l10n.launcherIconTitle,
      header: Row(
        crossAxisAlignment: CrossAxisAlignment.baseline,
        textBaseline: TextBaseline.alphabetic,
        spacing: TjSpace.xs,
        children: [
          Text(l10n.launcherIconTitle, style: _sectionTitle(context)),
          Flexible(
            child: Text(
              l10n.launcherIconRefreshNote,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TjText.captionRegular(
                context,
              ).copyWith(color: _mutedOf(context)),
            ),
          ),
        ],
      ),
      children: [
        GridView.builder(
          key: const ValueKey('appearance-launcher-icon-grid'),
          padding: EdgeInsets.zero,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3,
            crossAxisSpacing: TjSpace.xs,
            mainAxisSpacing: 14,
            mainAxisExtent: 86,
          ),
          itemCount: labels.length,
          itemBuilder: (context, index) {
            final id = labels.keys.elementAt(index);
            return _launcherIconItem(context, id, labels[id]!);
          },
        ),
      ],
    );
  }

  Widget _launcherIconItem(BuildContext context, String id, String label) {
    final selected = !_loading && _selected == id;
    return _PressTile(
      surfaceKey: ValueKey('launcher-icon-$id'),
      shape: AppShape.all(17),
      previewSize: const Size.square(60),
      onPressed: _loading || _changing || _selected == id
          ? null
          : () => _selectIcon(id),
      gap: TjSpace.xs,
      preview: Stack(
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
            Positioned(
              top: -6,
              right: -6,
              child: BusinessSelectionBadge(
                outlineColor: context.raisedSurfaceLevel.colorOf(
                  context.colorScheme,
                ),
              ),
            ),
        ],
      ),
      label: Text(
        label,
        textAlign: TextAlign.center,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TjText.captionRegular(context).copyWith(
          color: context.colorScheme.brightness == Brightness.dark
              ? context.colorScheme.onSurface
              : const Color(0xFF3B4252),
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
