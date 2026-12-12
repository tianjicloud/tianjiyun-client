import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/common/subscription_expiry.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/models/common.dart';
import 'package:fl_clash/models/profile.dart';
import 'package:fl_clash/providers/providers.dart';
import 'package:fl_clash/ui/app_background.dart';
import 'package:fl_clash/ui/business_style.dart';
import 'package:fl_clash/ui/business_brand_mark.dart';
import 'package:fl_clash/ui/icons/icons.dart';
import 'package:fl_clash/ui/macos_style.dart';
import 'package:fl_clash/ui/tj/tj.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:prism_ui/prism_ui.dart';

const _expandedSidebarWidth = 220.0;
const _compactSidebarWidth = 56.0;
const _dockHeight = 64.0;

/// 业务导航字形与设计稿统一：首页=房子、线路=路线、账户/我的=人像、设置=齿轮。
Glyph _businessGlyph(NavigationItem item, {required bool selected}) =>
    switch (item.label) {
      PageLabel.dashboard =>
        selected ? AppGlyphs.businessHomeFilled : AppGlyphs.businessHome,
      PageLabel.proxies => AppGlyphs.route,
      PageLabel.account => selected ? AppGlyphs.userFilled : AppGlyphs.user,
      PageLabel.tools => AppGlyphs.gear,
      _ => item.glyph,
    };

String _navigationLabel(
  BuildContext context,
  PageLabel page, {
  bool mobile = false,
}) {
  final l10n = context.appLocalizations;
  return switch (page) {
    PageLabel.dashboard => l10n.businessHome,
    PageLabel.proxies => l10n.businessLines,
    PageLabel.profiles => l10n.businessSubscriptions,
    PageLabel.requests => l10n.connections,
    PageLabel.logs => l10n.logsAndDiagnostics,
    PageLabel.tools => mobile ? l10n.tools : l10n.settings,
    PageLabel.resources => l10n.resources,
    PageLabel.dns => l10n.dnsResourcesDesktop,
    PageLabel.residential => l10n.residentialTitle,
    PageLabel.account => mobile ? l10n.businessMine : l10n.businessAccount,
  };
}

class BusinessNavigationSidebar extends ConsumerWidget {
  const BusinessNavigationSidebar({
    super.key,
    required this.items,
    required this.currentIndex,
    required this.expanded,
    required this.onSelected,
    required this.windowControls,
  });

  final List<NavigationItem> items;
  final int currentIndex;
  final bool expanded;
  final ValueChanged<int> onSelected;
  final Size windowControls;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(currentProfileProvider);
    final dark = context.colorScheme.brightness == Brightness.dark;
    final macOS = MacOSStyle.of(context);
    final hasWallpaper = AppBackgroundScope.hasImage(context);
    final width = expanded ? _expandedSidebarWidth : _compactSidebarWidth;
    final horizontalInset = expanded ? 12.5 : 8.0;
    void openAccount() {
      final accountIndex = items.indexWhere(
        (item) => item.label == PageLabel.account,
      );
      if (accountIndex >= 0) onSelected(accountIndex);
    }

    return SizedBox(
      width: width,
      child: DecoratedBox(
        decoration: ShapeDecoration(
          color: hasWallpaper || macOS
              ? Colors.transparent
              : dark
              ? context.colorScheme.surfaceContainerLow
              : BusinessPalette.sidebarLight,
          gradient: null,
          shape: const RoundedSuperellipseBorder(),
        ),
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            horizontalInset,
            18,
            horizontalInset,
            18,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(height: macOS ? 38 : windowControls.height),
              if (expanded) ...[
                _BusinessBrand(brandName: context.appLocalizations.brandName),
                const SizedBox(height: 22),
                Expanded(
                  child: FocusTraversalGroup(
                    child: Shortcuts(
                      shortcuts: {
                        const SingleActivator(LogicalKeyboardKey.arrowDown):
                            const NextFocusIntent(),
                        const SingleActivator(LogicalKeyboardKey.arrowUp):
                            const PreviousFocusIntent(),
                      },
                      child: SingleChildScrollView(
                        child: Column(
                          children: [
                            for (final (index, item) in items.indexed)
                              _BusinessSidebarItem(
                                item: item,
                                selected: currentIndex == index,
                                expanded: true,
                                onTap: () => onSelected(index),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                _SubscriptionSummary(
                  profile: profile,
                  expanded: true,
                  onTap: openAccount,
                ),
              ] else ...[
                const Padding(
                  padding: EdgeInsets.only(bottom: 8),
                  child: Center(
                    child: TjBetaLogo(
                      stage: appReleaseStage,
                      logo: BusinessBrandMark(size: 30),
                    ),
                  ),
                ),
                Expanded(
                  child: FocusTraversalGroup(
                    child: Shortcuts(
                      shortcuts: {
                        const SingleActivator(LogicalKeyboardKey.arrowDown):
                            const NextFocusIntent(),
                        const SingleActivator(LogicalKeyboardKey.arrowUp):
                            const PreviousFocusIntent(),
                      },
                      child: SingleChildScrollView(
                        child: Column(
                          children: [
                            for (final (index, item) in items.indexed)
                              _BusinessSidebarItem(
                                item: item,
                                selected: currentIndex == index,
                                expanded: false,
                                onTap: () => onSelected(index),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                _SubscriptionSummary(
                  profile: profile,
                  expanded: false,
                  onTap: openAccount,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _BusinessBrand extends StatelessWidget {
  const _BusinessBrand({required this.brandName});

  final String brandName;

  @override
  Widget build(BuildContext context) {
    final dark = context.colorScheme.brightness == Brightness.dark;
    return Padding(
      padding: const EdgeInsets.fromLTRB(10, 2, 0, 0),
      child: Row(
        children: [
          const TjBetaLogo(
            stage: appReleaseStage,
            logo: BusinessBrandMark(size: 34),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  brandName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: BusinessText.sidebarBrand(context).copyWith(
                    color: dark
                        ? BusinessPalette.sidebarDarkSelected
                        : context.colorScheme.onSurface,
                  ),
                ),
                Text(
                  'TIANJI CLOUD',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: BusinessText.sidebarTagline(context).copyWith(
                    color: dark
                        ? BusinessPalette.sidebarDarkSecondary
                        : context.colorScheme.onSurfaceVariant,
                    letterSpacing: 1.6,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SubscriptionSummary extends StatelessWidget {
  const _SubscriptionSummary({
    required this.profile,
    required this.expanded,
    required this.onTap,
  });

  final Profile? profile;
  final bool expanded;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final profile = this.profile;
    final info = profile?.subscriptionInfo;
    final usage = info?.usage;
    if (profile == null || info == null || info.expire <= 0 || usage == null) {
      return const SizedBox.shrink();
    }
    final l10n = context.appLocalizations;
    final dark = context.colorScheme.brightness == Brightness.dark;
    final status = profileExpiryStatus(profile);
    final due = profileExpiryDue(profile);
    final label = status.expired
        ? '${l10n.expiredStatus} · ${l10n.renew}'
        : '${l10n.profileDaysLeft(status.daysLeft ?? 0)} · '
              '${l10n.businessUsagePercent((usage * 100).round())}';
    final stateColor = BusinessPalette.expiryTone(
      context.colorScheme,
      expired: status.expired,
      due: due,
      normal: dark
          ? BusinessPalette.sidebarDarkSecondary
          : context.colorScheme.onSurfaceVariant,
    );
    final semanticLabel = '${profile.realLabel} · $label';
    if (!expanded) {
      final days = status.daysLeft ?? 0;
      final daysLabel = l10n.profileDaysLeft(days);
      final daysColor = status.expired
          ? BusinessPalette.errorForegroundFor(context.colorScheme.brightness)
          : BusinessPalette.connectedForegroundFor(
              context.colorScheme.brightness,
            );
      return Padding(
        padding: const EdgeInsets.only(top: 4),
        child: Semantics(
          button: true,
          label: '${profile.realLabel} · $daysLabel',
          child: Tooltip(
            message: '${profile.realLabel} · $daysLabel',
            child: FocusRing(
              shape: AppShape.all(12),
              child: PressRegion(
                onTap: onTap,
                shape: AppShape.all(12),
                overlay: PressRegion.hoverOverlay,
                child: Align(
                  alignment: Alignment.center,
                  child: SizedBox(
                    width: 38,
                    height: 38,
                    child: DecoratedBox(
                      decoration: ShapeDecoration(
                        color: dark
                            ? BusinessPalette.sidebarDarkBackground
                            : BusinessPalette.sidebarSelection,
                        shape: AppShape.all(12),
                        shadows: TjElevation.control(context),
                      ),
                      child: Center(
                        child: Text(
                          '$days',
                          maxLines: 1,
                          style: AppTextStyle.custom(
                            context,
                            size: 11,
                            leading: 14,
                            weight: FontWeight.w700,
                          ).copyWith(color: daysColor),
                        ),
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
    final shape = AppShape.all(BusinessPalette.cardRadius);
    final trackColor = context.colorScheme.primary.opacity15;
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Semantics(
        button: true,
        label: semanticLabel,
        child: FocusRing(
          shape: shape,
          child: PressRegion(
            onTap: onTap,
            shape: shape,
            overlay: PressRegion.hoverOverlay,
            child: DecoratedBox(
              decoration: ShapeDecoration(
                color: dark
                    ? BusinessPalette.sidebarDarkBackground
                    : BusinessPalette.sidebarSelection,
                shape: shape,
                shadows: TjElevation.card(context),
              ),
              child: Tooltip(
                message: semanticLabel,
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: 66),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.max,
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          profile.realLabel,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: BusinessText.sidebarAccount(context).copyWith(
                            color: dark
                                ? BusinessPalette.sidebarDarkSelected
                                : context.colorScheme.onSurface,
                          ),
                        ),
                        Text(
                          label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: BusinessText.sidebarAccountSub(
                            context,
                          ).copyWith(color: stateColor),
                        ),
                        SizedBox(
                          height: 8,
                          child: DecoratedBox(
                            decoration: ShapeDecoration(
                              color: trackColor,
                              shape: AppShape.full,
                            ),
                            child: Align(
                              alignment: AlignmentDirectional.centerStart,
                              child: FractionallySizedBox(
                                widthFactor: usage,
                                heightFactor: 1,
                                child: DecoratedBox(
                                  decoration: ShapeDecoration(
                                    color: context.colorScheme.primary,
                                    shape: AppShape.full,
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
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _BusinessSidebarItem extends StatelessWidget {
  const _BusinessSidebarItem({
    required this.item,
    required this.selected,
    required this.expanded,
    required this.onTap,
  });

  final NavigationItem item;
  final bool selected;
  final bool expanded;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final dark = context.colorScheme.brightness == Brightness.dark;
    final macOS = MacOSStyle.of(context);
    final rowShape = expanded ? TjRadius.highlightShape : AppShape.all(10);
    final foreground = selected
        ? context.colorScheme.onSurface
        : context.colorScheme.onSurfaceVariant;
    final child = Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Semantics(
        button: true,
        selected: selected,
        label: _navigationLabel(context, item.label),
        child: Tooltip(
          message: _navigationLabel(context, item.label),
          child: FocusRing(
            shape: rowShape,
            child: PressRegion(
              onTap: onTap,
              shape: rowShape,
              overlay: PressRegion.hoverOverlay,
              mouseCursor: macOS ? SystemMouseCursors.basic : null,
              child: SizedBox(
                key: ValueKey('business-sidebar-${item.label.name}'),
                height: 38,
                width: expanded ? null : 38,
                child: Stack(
                  alignment: AlignmentDirectional.centerStart,
                  children: [
                    Positioned.fill(
                      child: AnimatedContainer(
                        duration: macOS
                            ? context.motionDuration(fadeTabDuration)
                            : Duration.zero,
                        decoration: ShapeDecoration(
                          color: selected
                              ? dark
                                    ? BusinessPalette.sidebarDarkBackground
                                    : BusinessPalette.sidebarSelection
                              : Colors.transparent,
                          shape: rowShape,
                          shadows: selected
                              ? TjElevation.control(context)
                              : const [],
                        ),
                      ),
                    ),
                    Padding(
                      padding: EdgeInsetsDirectional.only(
                        start: expanded ? 10 : 0,
                        end: expanded ? 8 : 0,
                      ),
                      child: Row(
                        mainAxisAlignment: expanded
                            ? MainAxisAlignment.start
                            : MainAxisAlignment.center,
                        children: [
                          IconTheme.merge(
                            data: IconThemeData(
                              size: 17,
                              color: selected
                                  ? accentInkOf(context.colorScheme)
                                  : foreground,
                            ),
                            child: BusinessNavigationGlyph(
                              glyph: _businessGlyph(item, selected: selected),
                              selected: selected,
                              color: selected
                                  ? accentInkOf(context.colorScheme)
                                  : foreground,
                              size: 17,
                            ),
                          ),
                          if (expanded) ...[
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                _navigationLabel(context, item.label),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: BusinessText.sidebarNav(
                                  context,
                                  selected: selected,
                                ).copyWith(color: foreground),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
    return child;
  }
}

class BusinessNavigationDock extends StatelessWidget {
  const BusinessNavigationDock({
    super.key,
    required this.items,
    required this.selectedIndex,
    required this.onSelected,
  });

  final List<NavigationItem> items;
  final int selectedIndex;
  final ValueChanged<int> onSelected;

  static double insetOf(BuildContext context) =>
      100 + MediaQuery.paddingOf(context).bottom;

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.paddingOf(context).bottom;
    final scheme = context.colorScheme;
    final dark = scheme.brightness == Brightness.dark;
    return Padding(
      padding: EdgeInsets.fromLTRB(16, 0, 16, bottom + 20),
      child: SizedBox(
        key: const ValueKey('business-navigation-dock-bar'),
        height: _dockHeight,
        child: DecoratedBox(
          decoration: ShapeDecoration(
            color: dark
                ? const Color.fromRGBO(28, 35, 46, 0.9)
                : const Color.fromRGBO(255, 255, 255, 0.92),
            shape: AppShape.full.copyWith(
              side: BorderSide(
                color: scheme.onSurface.withValues(alpha: dark ? 0.12 : 0.07),
                width: 0.5,
              ),
            ),
            shadows: TjElevation.card(context),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 3),
            child: Row(
              children: [
                for (final (index, item) in items.indexed)
                  Expanded(
                    child: _BusinessDockItem(
                      item: item,
                      selected: selectedIndex == index,
                      onTap: () => onSelected(index),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _BusinessDockItem extends StatelessWidget {
  const _BusinessDockItem({
    required this.item,
    required this.selected,
    required this.onTap,
  });

  final NavigationItem item;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;
    final color = selected ? accentInkOf(scheme) : scheme.onSurfaceVariant;
    return Semantics(
      key: ValueKey('business-navigation-item-${item.label.name}'),
      button: true,
      selected: selected,
      label: _navigationLabel(context, item.label, mobile: true),
      child: FocusRing(
        shape: AppShape.full,
        child: PressRegion(
          onTap: onTap,
          overlay: PressRegion.hoverOverlay,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: SizedBox(
              height: 50,
              child: DecoratedBox(
                key: ValueKey(
                  'business-navigation-item-${item.label.name}-indicator',
                ),
                decoration: ShapeDecoration(
                  color: selected ? accentSoftOf(scheme) : Colors.transparent,
                  shape: AppShape.full,
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    IconTheme.merge(
                      data: IconThemeData(size: 21, color: color),
                      child: BusinessNavigationGlyph(
                        glyph: _businessGlyph(item, selected: selected),
                        selected: selected,
                        color: color,
                        size: 21,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      _navigationLabel(context, item.label, mobile: true),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: BusinessText.dockLabel(
                        context,
                        selected: selected,
                      ).copyWith(color: color),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Draws a navigation glyph in the design's two states: unselected is a
/// 1.9 stroke in the secondary colour with no fill; selected uses an opaque
/// accent fill for closed body shapes and keeps details cut out.
class BusinessNavigationGlyph extends StatelessWidget {
  const BusinessNavigationGlyph({
    super.key,
    required this.glyph,
    required this.selected,
    required this.color,
    required this.size,
  });

  final Glyph glyph;
  final bool selected;
  final Color color;
  final double size;

  double get fill => selected ? 1 : 0;
  Color get fillColor =>
      selected ? color.withValues(alpha: 1) : const Color(0x00000000);

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: size,
    child: CustomPaint(
      painter: _BusinessGlyphPainter(
        glyph: glyph,
        fill: fill,
        color: color,
        fillColor: fillColor,
      ),
    ),
  );
}

class _BusinessGlyphPainter extends CustomPainter {
  const _BusinessGlyphPainter({
    required this.glyph,
    required this.fill,
    required this.color,
    required this.fillColor,
  });

  final Glyph glyph;
  final double fill;
  final Color color;
  final Color fillColor;

  @override
  void paint(Canvas canvas, Size size) {
    final ink = color.withValues(alpha: 1);
    final bodyFill = fillColor;
    final stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..strokeWidth = fill == 1 ? 2.2 : 1.9
      ..color = ink;
    final hasCutouts =
        fill == 1 &&
        glyph.shapes.any((shape) => shape.role == GlyphRole.detail);
    if (hasCutouts) canvas.saveLayer(Offset.zero & size, Paint());
    canvas.save();
    canvas.scale(size.width / Glyph.size);
    if (fill == 1) {
      for (final shape in glyph.shapes) {
        if (shape.role == GlyphRole.body || shape.solid) {
          canvas.drawPath(shape.path, Paint()..color = bodyFill);
        }
      }
      for (final shape in glyph.shapes) {
        if (shape.role == GlyphRole.detail) {
          canvas.drawPath(shape.path, Paint()..blendMode = BlendMode.clear);
        }
      }
    }
    for (final shape in glyph.shapes) {
      if (shape.role != GlyphRole.detail) {
        canvas.drawPath(shape.path, stroke);
      }
    }
    canvas.restore();
    if (hasCutouts) canvas.restore();
  }

  @override
  bool shouldRepaint(_BusinessGlyphPainter oldDelegate) =>
      glyph != oldDelegate.glyph ||
      fill != oldDelegate.fill ||
      color != oldDelegate.color;
}
