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
const _dockHeight = 72.0;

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
    final horizontalInset = macOS && expanded
        ? 10.0
        : expanded
        ? 12.5
        : 8.0;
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
              ? BusinessPalette.sidebarDarkOverlay
              : macOS
              ? null
              : BusinessPalette.sidebarLight,
          gradient: null,
          shape: const RoundedSuperellipseBorder(),
        ),
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            horizontalInset,
            macOS ? 14 : 18,
            horizontalInset,
            18,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(height: macOS ? 38 : windowControls.height),
              if (expanded) ...[
                if (!macOS) ...[
                  _BusinessBrand(brandName: context.appLocalizations.brandName),
                  const SizedBox(height: 22),
                ],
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
                if (macOS) ...[
                  SizedBox(
                    height: MacOSMetrics.sidebarSectionGap(
                      context,
                      fallback: 4,
                    ),
                  ),
                  const _MacSidebarFooter(),
                ],
                _ExpiryHint(
                  profile: profile,
                  expanded: true,
                  onTap: openAccount,
                ),
              ] else ...[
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
                _ExpiryHint(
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
          const BusinessBrandMark(size: 34),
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

class _MacSidebarFooter extends StatelessWidget {
  const _MacSidebarFooter();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        10,
        MacOSMetrics.sidebarSectionGap(context, fallback: 4),
        2,
        0,
      ),
      child: Row(
        children: [
          const BusinessBrandMark(size: 28),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              context.appLocalizations.brandName,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: BusinessText.sidebarBrand(context),
            ),
          ),
        ],
      ),
    );
  }
}

class _ExpiryHint extends StatelessWidget {
  const _ExpiryHint({
    required this.profile,
    required this.expanded,
    required this.onTap,
  });

  final Profile? profile;
  final bool expanded;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final status = profileExpiryStatus(profile);
    final daysLeft = status.daysLeft;
    if (!status.expired && (daysLeft == null || daysLeft > 7)) {
      return const SizedBox.shrink();
    }
    final l10n = context.appLocalizations;
    final label = status.expired
        ? l10n.expiredStatus
        : l10n.profileDaysLeft(daysLeft!);
    final dark = context.colorScheme.brightness == Brightness.dark;
    final color = status.expired
        ? context.colorScheme.error
        : dark
        ? BusinessPalette.warningTextDark
        : BusinessPalette.warningText;
    final shape = TjRadius.highlightShape;
    return Padding(
      padding: const EdgeInsets.only(top: 4),
      child: Semantics(
        button: true,
        label: label,
        child: Tooltip(
          message: label,
          child: FocusRing(
            shape: shape,
            child: PressRegion(
              onTap: onTap,
              shape: shape,
              overlay: PressRegion.hoverOverlay,
              child: SizedBox(
                height: 38,
                child: Padding(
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
                        data: IconThemeData(size: 18, color: color),
                        child: GlyphIcon(
                          status.expired
                              ? AppGlyphs.warningCircle
                              : AppGlyphs.clock,
                        ),
                      ),
                      if (expanded) ...[
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: BusinessText.sidebarAccountSub(
                              context,
                            ).copyWith(color: color),
                          ),
                        ),
                      ],
                    ],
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
    final rowShape = TjRadius.highlightShape;
    final foreground = selected
        ? (dark
              ? BusinessPalette.sidebarDarkSelected
              : context.colorScheme.onSurface)
        : (dark
              ? BusinessPalette.sidebarDarkSecondary
              : context.colorScheme.onSurfaceVariant);
    return Padding(
      padding: EdgeInsets.only(bottom: macOS ? 2 : 4),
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
                height: MacOSMetrics.sidebarRowHeight(
                  context,
                  fallback: macOS ? 32 : 38,
                ),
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
                              ? macOS && !dark
                                    ? context.colorScheme.surfaceContainerLow
                                    : dark
                                    ? BusinessPalette.sidebarDarkBackground
                                    : BusinessPalette.sidebarSelection
                              : Colors.transparent,
                          shape: rowShape,
                          shadows: selected && !dark && !macOS
                              ? const [
                                  BoxShadow(
                                    color:
                                        BusinessPalette.sidebarSelectionShadow,
                                    blurRadius: 8,
                                    offset: Offset(0, 2),
                                  ),
                                ]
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
                              size: MacOSMetrics.sidebarIconSize(
                                context,
                                fallback: 20,
                              ),
                              color: selected
                                  ? context.colorScheme.primary
                                  : foreground,
                            ),
                            child: AnimatedGlyph(
                              glyph: item.glyph,
                              filled: selected,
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
                    if (selected && macOS)
                      PositionedDirectional(
                        start: 2,
                        child: SizedBox(
                          width: 2,
                          height: 14,
                          child: DecoratedBox(
                            decoration: ShapeDecoration(
                              color: context.colorScheme.primary,
                              shape: AppShape.full,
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
    );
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
      _dockHeight + MediaQuery.paddingOf(context).bottom;

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.paddingOf(context).bottom;
    return SizedBox(
      height: _dockHeight + bottom,
      child: Surface(
        color: context.colorScheme.brightness == Brightness.light
            ? BusinessPalette.dockLight
            : BusinessPalette.dockDark,
        shape: Border(top: Divider.createBorderSide(context)),
        child: Padding(
          padding: EdgeInsets.only(bottom: bottom),
          child: SizedBox(
            key: const ValueKey('business-navigation-dock-bar'),
            height: _dockHeight,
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
    final dark = context.colorScheme.brightness == Brightness.dark;
    final color = selected
        ? (dark
              ? BusinessPalette.sidebarDarkSelectedAccent
              : context.colorScheme.primary)
        : (dark
              ? BusinessPalette.sidebarDarkMuted
              : context.colorScheme.onSurfaceVariant);
    return Semantics(
      button: true,
      selected: selected,
      label: _navigationLabel(context, item.label, mobile: true),
      child: FocusRing(
        shape: AppShape.md,
        child: PressRegion(
          onTap: onTap,
          overlay: PressRegion.hoverOverlay,
          child: SizedBox(
            height: _dockHeight,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                IconTheme.merge(
                  data: IconThemeData(
                    size: 20,
                    color: selected
                        ? (dark
                              ? BusinessPalette.sidebarDarkSelectedAccent
                              : context.colorScheme.primary)
                        : color,
                  ),
                  child: Container(
                    width: 56,
                    height: 30,
                    decoration: ShapeDecoration(
                      color: selected
                          ? dark
                                ? BusinessPalette.sidebarDarkSelectedBackground
                                : BusinessPalette.residentialChip
                          : Colors.transparent,
                      shape: AppShape.full,
                    ),
                    child: Center(
                      child: AnimatedGlyph(
                        glyph: item.label == PageLabel.tools
                            ? AppGlyphs.sliders
                            : item.glyph,
                        filled: selected,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 4),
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
    );
  }
}
