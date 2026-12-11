import 'dart:async';

import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/common/residential.dart';
import 'package:fl_clash/common/window_drag_area.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/models/models.dart';
import 'package:fl_clash/providers/providers.dart';
import 'package:fl_clash/state.dart';
import 'package:fl_clash/ui/feedback/feedback.dart';
import 'package:fl_clash/ui/icons/icons.dart';
import 'package:fl_clash/views/profiles/custom/custom.dart';
import 'package:fl_clash/views/profiles/extend/extend.dart';
import 'package:fl_clash/providers/device_binding.dart';
import 'package:fl_clash/views/profiles/add.dart'
    show AddProfileMenu, showBindCodeDialog;
import 'package:fl_clash/ui/business_style.dart';
import 'package:fl_clash/ui/tj/tj.dart';
import 'package:fl_clash/views/dashboard/business_theme.dart';
import 'package:fl_clash/widgets/widgets.dart';
import 'package:fl_clash/widgets/marquee_text.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'edit.dart';
import 'preview.dart';

const _infoGap = 4.0;

double get _profileItemHeight {
  final measure = globalState.measure;
  return measure.textHeight(AppTextStyle.headline) +
      _infoGap +
      measure.textHeight(AppTextStyle.footnote) +
      2 * listRowVerticalPadding;
}

class ProfilesView extends ConsumerStatefulWidget {
  const ProfilesView({super.key, this.picker = false, this.desktopCrumb});

  /// Clears the bar and opens at the top, for switching profiles from a sheet.
  final bool picker;

  /// The parent a pushed desktop page's bar names before the title.
  final String? desktopCrumb;

  @override
  ConsumerState<ProfilesView> createState() => _ProfilesViewState();
}

class _ProfilesViewState extends ConsumerState<ProfilesView> {
  bool _isUpdating = false;

  Future<bool> _updateProfiles(List<Profile> profiles) async {
    if (_isUpdating) return false;
    setState(() => _isUpdating = true);
    final appLocalizations = context.appLocalizations;
    final profilesAction = ref.read(profilesActionProvider.notifier);
    final List<UpdatingMessage> messages = [];
    final updateProfiles = profiles.map<Future>((profile) async {
      if (profile.type != ProfileType.url) return;
      try {
        await profilesAction.updateProfile(profile, showLoading: true);
      } catch (e) {
        messages.add(
          UpdatingMessage(
            label: profile.realLabel,
            message: userFacingErrorMessage(e, appLocalizations),
          ),
        );
      }
    });
    try {
      await Future.wait(updateProfiles);
      dialogs.showFailures(messages);
      return messages.isEmpty;
    } finally {
      if (mounted) {
        setState(() => _isUpdating = false);
      }
    }
  }

  List<IconButtonData> _buildActions(
    List<Profile> profiles, {
    required bool business,
  }) {
    return profiles.isNotEmpty
        ? [
            if (!business)
              IconButtonData(
                glyph: AppGlyphs.sync,
                onPressed: () {
                  _updateProfiles(profiles);
                },
                tooltip: context.appLocalizations.update,
                isLoading: _isUpdating,
              ),
            if (!business)
              IconButtonData(
                glyph: AppGlyphs.sort,
                onPressed: () => _showProfileSort(context, profiles),
                tooltip: context.appLocalizations.profilesSort,
              ),
          ]
        : [];
  }

  @override
  Widget build(BuildContext context) {
    return Consumer(
      builder: (_, ref, _) {
        final appLocalizations = context.appLocalizations;
        final isLoading = ref.watch(loadingProvider(LoadingTag.profiles));
        final state = ref.watch(profilesStateProvider);
        final unreadableRows =
            ref.watch(unreadableProfileRowsProvider).value ?? 0;
        final business = isTianjiSubscriptionProfile(
          ref.watch(currentProfileProvider),
        );
        final spacing = cardSpacingOf(context, ref.watch(viewModeProvider));
        final picker = widget.picker;
        if (business && !picker && state.profiles.isNotEmpty) {
          return _BusinessProfilesPage(
            desktopCrumb: widget.desktopCrumb,
            profiles: state.profiles,
            currentProfileId: state.currentProfileId,
            unreadableRows: unreadableRows,
          );
        }
        return Scaffold(
          businessTitleInset: business,
          isLoading: isLoading,
          title: business && !picker
              ? appLocalizations.businessSubscriptions
              : appLocalizations.profiles,
          iconActions: picker
              ? const []
              : _buildActions(state.profiles, business: business),
          actions: state.profiles.isEmpty || picker
              ? null
              : [
                  AddProfileMenu(
                    builder: (open) => IconButton(
                      tooltip: appLocalizations.addProfile,
                      onPressed: open,
                      icon: const GlyphIcon(AppGlyphs.addCircle),
                    ),
                  ),
                ],
          body: Column(
            children: [
              if (unreadableRows > 0)
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    TjSpace.md,
                    TjSpace.sm,
                    TjSpace.md,
                    0,
                  ),
                  child: TjNotice(
                    level: TjNoticeLevel.danger,
                    title: appLocalizations.unreadableProfileRows(
                      unreadableRows,
                    ),
                  ),
                ),
              Expanded(
                child: NullStatusSwitcher(
                  isEmpty: state.profiles.isEmpty,
                  nullStatus: NullStatus(
                    label: appLocalizations.nullTip(appLocalizations.profiles),
                    description: appLocalizations.nullProfileDesc,
                    illustration: NullStatusIllustration.profile,
                    action: AddProfileMenu(
                      builder: (open) => TonalButton(
                        size: TonalButtonSize.bar,
                        glyph: AppGlyphs.addCircle,
                        label: appLocalizations.addProfile,
                        onPressed: open,
                      ),
                    ),
                  ),
                  child: _ProfilesGrid(
                    profiles: state.profiles,
                    currentProfileId: state.currentProfileId,
                    spacing: spacing,
                    revealsSelected: !picker,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

void _showProfileSort(BuildContext context, List<Profile> profiles) {
  showSheet(
    context: context,
    builder: (_) => ReorderableProfilesSheet(
      profiles: profiles,
      business: system.isDesktop && BusinessTheme.of(context),
    ),
  );
}

class _ProfilesGrid extends ConsumerStatefulWidget {
  const _ProfilesGrid({
    required this.profiles,
    required this.currentProfileId,
    required this.spacing,
    required this.revealsSelected,
  });

  final List<Profile> profiles;
  final int? currentProfileId;
  final double spacing;
  final bool revealsSelected;

  @override
  ConsumerState<_ProfilesGrid> createState() => _ProfilesGridState();
}

class _ProfilesGridState extends ConsumerState<_ProfilesGrid> {
  static const _horizontalPadding = 16.0;

  late final ScrollController _controller;
  var _revealed = false;

  @override
  void initState() {
    super.initState();
    _controller = sheetScrollController(context);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_revealed ||
        !widget.revealsSelected ||
        !PageActivityScope.isActiveOf(context)) {
      return;
    }
    _revealed = true;
    WidgetsBinding.instance.addPostFrameCallback((_) => _revealSelected());
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  EdgeInsets get _padding => EdgeInsets.only(
    left: _horizontalPadding,
    right: _horizontalPadding,
    top: context.contentTopPadding,
    bottom: 16 + context.bottomInset,
  );

  int _columnsFor(double width) => getProfilesColumns(
    width - _horizontalPadding * 2,
    spacing: widget.spacing,
    minItemWidth: profileItemMinWidth.ap(context),
  );

  void _revealSelected() {
    if (!mounted || !_controller.hasClients) {
      return;
    }
    final index = widget.profiles.indexWhere(
      (profile) => profile.id == widget.currentProfileId,
    );
    if (index == -1) {
      return;
    }
    final position = _controller.position;
    final padding = _padding;
    final height = _profileItemHeight;
    final row = index ~/ _columnsFor(context.size!.width);
    final atTop = row * (height + widget.spacing);
    final atBottom =
        atTop + padding.vertical + height - position.viewportDimension;
    if (position.pixels >= atBottom && position.pixels <= atTop) {
      return;
    }
    _controller.jumpTo(
      ((atTop + atBottom) / 2).clamp(
        position.minScrollExtent,
        position.maxScrollExtent,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final profiles = widget.profiles;
    return WidthBuilder(
      builder: (_, width) {
        return GridView.builder(
          key: profilesStoreKey,
          controller: _controller,
          padding: _padding,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: _columnsFor(width),
            mainAxisSpacing: widget.spacing,
            crossAxisSpacing: widget.spacing,
            mainAxisExtent: _profileItemHeight,
          ),
          itemCount: profiles.length,
          itemBuilder: (context, index) {
            final profile = profiles[index];
            return ProfileItem(
              key: ValueKey(profile.id),
              profile: profile,
              groupValue: widget.currentProfileId,
              onChanged: (profileId) {
                ref.read(currentProfileIdProvider.notifier).value = profileId;
              },
            );
          },
        );
      },
    );
  }
}

const _subsMobileGutter = 12.0;
const _subsDesktopGutter = 32.0;
const _subsContentTop = 10.0;
const _subsHeaderBottom = 6.0;
const _subsCardRadius = 20.0;
const _subsCardPaddingMobile = 18.0;
const _subsCardPaddingDesktop = 22.0;
const _subsCardGap = 12.0;
const _subsDesktopCardGap = 14.0;
const _subsBlockGap = 10.0;
const _subsDesktopGap = 16.0;
const _subsActionHeightMobile = 44.0;
const _subsTitleActionHeight = 36.0;

class _BusinessProfilesPage extends ConsumerWidget {
  const _BusinessProfilesPage({
    this.desktopCrumb,
    required this.profiles,
    required this.currentProfileId,
    required this.unreadableRows,
  });

  final String? desktopCrumb;

  final List<Profile> profiles;
  final int? currentProfileId;
  final int unreadableRows;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final current = profiles.getProfile(currentProfileId) ?? profiles.first;
    final others = [
      for (final profile in profiles)
        if (profile.id != current.id) profile,
    ];
    final mobile = ref.watch(isMobileViewProvider);
    final l10n = context.appLocalizations;
    final header = _BusinessHeader(
      mobile: mobile,
      desktopCrumb: desktopCrumb,
      actions: mobile
          ? [
              AddProfileMenu(
                builder: (open) => _BusinessBarAction(
                  label: l10n.import,
                  glyph: AppGlyphs.businessPlus,
                  onPressed: open,
                ),
              ),
            ]
          : [
              BusyAction(
                action: () => _updateAllProfiles(context, ref, profiles),
                builder: (context, phase, onPressed) => _BusinessBarAction(
                  label: l10n.updateAll,
                  glyph: AppGlyphs.businessUpdate,
                  phase: phase,
                  onPressed: onPressed,
                ),
              ),
              AddProfileMenu(
                builder: (open) => _BusinessBarAction(
                  label: l10n.importSubscription,
                  glyph: AppGlyphs.businessPlus,
                  onPressed: open,
                ),
              ),
            ],
    );
    final children = <Widget>[
      if (unreadableRows > 0) ...[
        TjNotice(
          level: TjNoticeLevel.danger,
          title: l10n.unreadableProfileRows(unreadableRows),
        ),
        const SizedBox(height: _subsBlockGap),
      ],
      if (mobile) ...[
        _BusinessCurrentCard(profile: current, mobile: true),
        if (others.isNotEmpty) ...[
          const SizedBox(height: _subsBlockGap),
          _BusinessOtherProfilesGroup(
            profiles: others,
            onSwitch: (profile) =>
                ref.read(currentProfileIdProvider.notifier).value = profile.id,
          ),
        ],
      ] else ...[
        _BusinessCurrentCard(profile: current, mobile: false),
        if (others.isNotEmpty) ...[
          const SizedBox(height: _subsDesktopGap),
          _BusinessOtherProfilesGroup(
            profiles: others,
            onSwitch: (profile) => _showProfileSwitchPanel(
              context,
              profiles,
              currentProfileId,
              profile.id,
              (id) => ref.read(currentProfileIdProvider.notifier).value = id,
            ),
          ),
        ],
        const SizedBox(height: _subsDesktopGap),
        const _BusinessImportHint(),
      ],
    ];
    return ColoredBox(
      color: SurfaceLevel.page.colorOf(context.colorScheme),
      child: Column(
        children: [
          header,
          Expanded(
            child: ListView(
              key: profilesStoreKey,
              padding: EdgeInsets.fromLTRB(
                mobile ? _subsMobileGutter : _subsDesktopGutter,
                _subsContentTop,
                mobile ? _subsMobileGutter : _subsDesktopGutter,
                (mobile ? 20 : 28) + context.bottomInset,
              ),
              children: children,
            ),
          ),
        ],
      ),
    );
  }
}

Future<bool> _updateAllProfiles(
  BuildContext context,
  WidgetRef ref,
  List<Profile> profiles,
) async {
  final l10n = context.appLocalizations;
  final action = ref.read(profilesActionProvider.notifier);
  final messages = <UpdatingMessage>[];
  await Future.wait([
    for (final profile in profiles)
      if (profile.type == ProfileType.url)
        () async {
          try {
            await action.updateProfile(profile, showLoading: true);
          } catch (e) {
            messages.add(
              UpdatingMessage(
                label: profile.realLabel,
                message: userFacingErrorMessage(e, l10n),
              ),
            );
          }
        }(),
  ]);
  dialogs.showFailures(messages);
  return messages.isEmpty;
}

class _BusinessHeader extends StatelessWidget {
  const _BusinessHeader({
    required this.mobile,
    required this.actions,
    this.desktopCrumb,
  });

  final bool mobile;
  final List<Widget> actions;
  final String? desktopCrumb;

  @override
  Widget build(BuildContext context) {
    final gutter = mobile ? 16.0 : _subsDesktopGutter;
    final style = mobile
        ? TjText.title2(context)
        : TjText.desktopTitle(context);
    final canPop = Navigator.of(context).canPop();
    if (canPop && !mobile) {
      // A pushed desktop page: the "crumb / title" bar at 22/700.
      return TjDesktopSubpageBar(
        title: context.appLocalizations.businessSubscriptions,
        crumb: desktopCrumb,
        onBack: () => context.safeNestedPop(),
        actions: actions,
      );
    }
    if (canPop) {
      return MacOSWindowDragArea(
        enabled: MacOSStyle.of(context),
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            gutter,
            context.isMobileView
                ? MediaQuery.paddingOf(context).top + 18
                : TjPageToolbar.topOf(context),
            gutter,
            0,
          ),
          child: TjSubpageHeader(
            title: context.appLocalizations.businessSubscriptions,
            onBack: () => context.safeNestedPop(),
            actions: actions,
          ),
        ),
      );
    }
    return MacOSWindowDragArea(
      enabled: MacOSStyle.of(context),
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          gutter,
          context.isMobileView
              ? MediaQuery.paddingOf(context).top + 18
              : TjPageToolbar.topOf(context),
          gutter,
          _subsHeaderBottom,
        ),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 40),
          child: Row(
            children: [
              Expanded(
                child: DefaultTextStyle(
                  style: style,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  child: Text(context.appLocalizations.businessSubscriptions),
                ),
              ),
              for (final action in actions) ...[
                const SizedBox(width: TjSpace.xs),
                action,
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _BusinessBarAction extends StatelessWidget {
  const _BusinessBarAction({
    required this.label,
    required this.glyph,
    this.phase = BusyPhase.idle,
    this.onPressed,
  });

  final String label;
  final Glyph glyph;
  final BusyPhase phase;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;
    final fill = context.raisedSurfaceLevel.colorOf(scheme);
    final foreground = scheme.onSurface;
    final style = AppTextStyle.custom(
      context,
      size: 13,
      leading: 18,
    ).copyWith(color: foreground);
    return SizedBox(
      height: 36,
      child: DecoratedBox(
        decoration: ShapeDecoration(
          shape: AppShape.all(12),
          shadows: TjElevation.card(context),
        ),
        child: PressSurface(
          fill: fill,
          shape: AppShape.all(12),
          foreground: foreground,
          textStyle: style,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          onPressed: onPressed,
          look: PressLook.tint,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              BusyIcon(
                phase: phase,
                glyph: glyph,
                size: 16,
                color: scheme.onSurfaceVariant,
              ),
              const SizedBox(width: TjSpace.xxs + 2),
              Text(label, maxLines: 1, style: style),
            ],
          ),
        ),
      ),
    );
  }
}

class _BusinessImportHint extends StatelessWidget {
  const _BusinessImportHint();

  @override
  Widget build(BuildContext context) {
    final hint = context.appLocalizations.zzProfileImportHint(
      '$tianjiUriScheme://',
    );
    final style = AppTextStyle.custom(
      context,
      size: 12,
      leading: 16,
    ).copyWith(color: context.colorScheme.onSurfaceVariant);
    return Text(
      hint,
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
      style: style,
    );
  }
}

bool _profileExpired(Profile profile) {
  final expiry = profile.subscriptionInfo?.expireDate;
  return profile.type == ProfileType.url &&
      expiry != null &&
      expiry.isBefore(DateTime.now());
}

String _businessProfileSubtitle(BuildContext context, Profile profile) {
  final l10n = context.appLocalizations;
  if (!isTianjiSubscriptionProfile(profile)) {
    return l10n.tianjiSubscriptionOnly;
  }
  if (profile.type == ProfileType.url && _profileExpired(profile)) {
    return l10n.zzProfileExpiredDays(
      DateTime.now().difference(profile.subscriptionInfo!.expireDate!).inDays,
    );
  }
  return switch (profile.type) {
    ProfileType.url => l10n.subscriptionLink,
    ProfileType.file => l10n.zzProfileImportedOn(
      profile.lastUpdateDate?.show ?? '',
    ),
    ProfileType.custom => l10n.zzProfileBasedOnOverrides(
      profile.overrides.proxyProviders.length,
    ),
  };
}

String _businessOtherSubtitle(BuildContext context, Profile profile) {
  final l10n = context.appLocalizations;
  if (!isTianjiSubscriptionProfile(profile)) {
    return _businessProfileSubtitle(context, profile);
  }
  final expire = profile.subscriptionInfo?.expireDate;
  if (expire != null && expire.isBefore(DateTime.now())) {
    return l10n.zzExpiryDate(expire.show);
  }
  final updated = profile.lastUpdateDate;
  if (updated != null) {
    return l10n.profileUpdatedAt(updated.getLastUpdateTimeDesc(context));
  }
  return l10n.subscriptionLink;
}

class _BusinessOtherProfilesGroup extends StatelessWidget {
  const _BusinessOtherProfilesGroup({
    required this.profiles,
    required this.onSwitch,
  });

  final List<Profile> profiles;
  final ValueChanged<Profile> onSwitch;

  @override
  Widget build(BuildContext context) {
    final l10n = context.appLocalizations;
    void edit(Profile profile) {
      ProfileItem(
        profile: profile,
        groupValue: null,
        onChanged: (_) {},
      )._handleEdit(context);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsetsDirectional.only(
            start: TjSpace.md,
            bottom: _subsHeaderBottom,
          ),
          child: Text(
            l10n.otherProfilesTitle,
            style: _subsGroupLabelStyle(context),
          ),
        ),
        _SubsCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final (index, profile) in profiles.indexed) ...[
                if (index > 0) const _SubsDivider(),
                _BusinessOtherProfileRow(
                  profile: profile,
                  onTap: () => profile.type == ProfileType.custom
                      ? edit(profile)
                      : onSwitch(profile),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _BusinessOtherProfileRow extends StatelessWidget {
  const _BusinessOtherProfileRow({required this.profile, required this.onTap});

  final Profile profile;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.appLocalizations;
    final expired = _profileExpired(profile);
    final custom = profile.type == ProfileType.custom;
    return PressSurface(
      fill: Colors.transparent,
      shape: AppShape.none,
      onPressed: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: TjSpace.md,
          vertical: 12,
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 2,
                children: [
                  Text(
                    profile.realLabel,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: _subsRowTitleStyle(context),
                  ),
                  Text(
                    _businessOtherSubtitle(context, profile),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: _subsRowSubtitleStyle(context),
                  ),
                ],
              ),
            ),
            if (expired) ...[
              const SizedBox(width: 10),
              _SubsTag(label: l10n.expiredStatus, tone: _SubsTagTone.danger),
            ],
            const SizedBox(width: 10),
            _SubsPill(label: custom ? l10n.edit : l10n.switchProfileShort),
          ],
        ),
      ),
    );
  }
}

void _showProfileSwitchPanel(
  BuildContext context,
  List<Profile> profiles,
  int? currentProfileId,
  int? selectedId,
  ValueChanged<int> onConfirm,
) {
  Navigator.of(context).push<void>(
    PageRouteBuilder<void>(
      opaque: false,
      barrierDismissible: true,
      barrierColor: const Color(0x52000000),
      pageBuilder: (context, animation, secondaryAnimation) =>
          _ProfileSwitchPanel(
            profiles: profiles,
            currentProfileId: currentProfileId,
            initialProfileId: selectedId,
            onConfirm: onConfirm,
          ),
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        if (context.disableAnimations) return child;
        final curve = CurvedAnimation(
          parent: animation,
          curve: Curves.easeOutCubic,
        );
        return FadeTransition(
          opacity: curve,
          child: SlideTransition(
            position: Tween(
              begin: const Offset(0.12, 0),
              end: Offset.zero,
            ).animate(curve),
            child: child,
          ),
        );
      },
      transitionDuration: const Duration(milliseconds: 220),
      reverseTransitionDuration: const Duration(milliseconds: 160),
    ),
  );
}

class _ProfileSwitchPanel extends StatefulWidget {
  const _ProfileSwitchPanel({
    required this.profiles,
    required this.currentProfileId,
    required this.initialProfileId,
    required this.onConfirm,
  });

  final List<Profile> profiles;
  final int? currentProfileId;
  final int? initialProfileId;
  final ValueChanged<int> onConfirm;

  @override
  State<_ProfileSwitchPanel> createState() => _ProfileSwitchPanelState();
}

class _ProfileSwitchPanelState extends State<_ProfileSwitchPanel> {
  late int? selectedId = widget.initialProfileId;

  @override
  Widget build(BuildContext context) {
    final l10n = context.appLocalizations;
    final ordered = [
      ...widget.profiles.where(
        (profile) => profile.id == widget.currentProfileId,
      ),
      ...widget.profiles.where(
        (profile) => profile.id != widget.currentProfileId,
      ),
    ];
    final width = (MediaQuery.sizeOf(context).width - 24).clamp(0.0, 390.0);
    final surfaceLevel = SurfaceLevel.floatingOf(context.colorScheme);
    return Focus(
      autofocus: true,
      child: Shortcuts(
        shortcuts: const {
          SingleActivator(LogicalKeyboardKey.escape): _DismissPanelIntent(),
        },
        child: Actions(
          actions: {
            _DismissPanelIntent: CallbackAction<_DismissPanelIntent>(
              onInvoke: (_) {
                Navigator.of(context).pop();
                return null;
              },
            ),
          },
          child: Stack(
            children: [
              Positioned.fill(
                child: GestureDetector(
                  onTap: Navigator.of(context).pop,
                  child: const SizedBox.expand(),
                ),
              ),
              Positioned.fill(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Align(
                    alignment: Alignment.centerRight,
                    child: SurfaceScope(
                      level: surfaceLevel,
                      child: Surface(
                        color: surfaceLevel.colorOf(context.colorScheme),
                        shape: AppShape.all(AppCorner.xxl),
                        clipBehavior: Clip.antiAlias,
                        elevation: 3,
                        shadowColor: context.colorScheme.shadow.withValues(
                          alpha: 0.16,
                        ),
                        child: SizedBox(
                          width: width,
                          height: double.infinity,
                          child: SafeArea(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Padding(
                                  padding: const EdgeInsets.fromLTRB(
                                    24,
                                    20,
                                    16,
                                    16,
                                  ),
                                  child: Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          l10n.switchProfile,
                                          style: TjText.title2(context),
                                        ),
                                      ),
                                      IconButton(
                                        tooltip: l10n.close,
                                        onPressed: Navigator.of(context).pop,
                                        icon: const GlyphIcon(AppGlyphs.close),
                                      ),
                                    ],
                                  ),
                                ),
                                Expanded(
                                  child: PrismListView(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 16,
                                    ),
                                    itemCount: ordered.length,
                                    gap: 4,
                                    estimatedItemExtent: 72,
                                    itemBuilder: (context, index) {
                                      final profile = ordered[index];
                                      final isCurrent =
                                          profile.id == widget.currentProfileId;
                                      final expired = _profileExpired(profile);
                                      final selected = selectedId == profile.id;
                                      final row = ListItem(
                                        minTileHeight: 68,
                                        leading: isCurrent
                                            ? const SizedBox.square(
                                                dimension: 20,
                                              )
                                            : _ProfileSwitchRadio(
                                                selected: selected,
                                              ),
                                        title: Text(
                                          profile.realLabel,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                        subtitle: Text(
                                          _businessProfileSubtitle(
                                            context,
                                            profile,
                                          ),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                        trailing: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          spacing: TjSpace.xs,
                                          children: [
                                            if (expired)
                                              TjChip(
                                                label: l10n.expiredStatus,
                                                tone: TjChipTone.warn,
                                              ),
                                            if (isCurrent)
                                              Text(
                                                l10n.currentProfileLabel,
                                                style: TjText.footnote(context),
                                              ),
                                          ],
                                        ),
                                        onTap: isCurrent
                                            ? null
                                            : () => setState(
                                                () => selectedId = profile.id,
                                              ),
                                      );
                                      return isCurrent
                                          ? Semantics(
                                              enabled: false,
                                              child: Opacity(
                                                opacity: 0.55,
                                                child: row,
                                              ),
                                            )
                                          : row;
                                    },
                                  ),
                                ),
                                Padding(
                                  padding: const EdgeInsets.all(20),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.stretch,
                                    children: [
                                      Text(
                                        l10n.profileSwitchNote,
                                        style: TjText.footnote(context),
                                      ),
                                      const SizedBox(height: TjSpace.md),
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.end,
                                        children: [
                                          SizedBox(
                                            width: 84,
                                            child: TjButton.secondary(
                                              label: l10n.cancel,
                                              onPressed: Navigator.of(
                                                context,
                                              ).pop,
                                            ),
                                          ),
                                          const SizedBox(width: TjSpace.xs),
                                          SizedBox(
                                            width: 84,
                                            child: TjButton.primary(
                                              label: l10n.switchProfileShort,
                                              onPressed:
                                                  selectedId == null ||
                                                      selectedId ==
                                                          widget
                                                              .currentProfileId
                                                  ? null
                                                  : () {
                                                      widget.onConfirm(
                                                        selectedId!,
                                                      );
                                                      dialogs.showBanner(
                                                        l10n.applied,
                                                        level:
                                                            BannerLevel.success,
                                                      );
                                                      Navigator.of(
                                                        context,
                                                      ).pop();
                                                    },
                                            ),
                                          ),
                                        ],
                                      ),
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
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ProfileSwitchRadio extends StatelessWidget {
  const _ProfileSwitchRadio({required this.selected});

  final bool selected;

  @override
  Widget build(BuildContext context) => Semantics(
    selected: selected,
    child: SizedBox.square(
      dimension: 20,
      child: DecoratedBox(
        decoration: ShapeDecoration(
          color: selected ? context.colorScheme.primary : null,
          shape: AppShape.full.copyWith(
            side: selected
                ? BorderSide.none
                : BorderSide(color: context.colorScheme.outline),
          ),
        ),
      ),
    ),
  );
}

class _DismissPanelIntent extends Intent {
  const _DismissPanelIntent();
}

class _BusinessCurrentCard extends ConsumerWidget {
  const _BusinessCurrentCard({required this.profile, required this.mobile});

  final Profile profile;
  final bool mobile;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final info = profile.type == ProfileType.url
        ? profile.subscriptionInfo
        : null;
    final usage = info?.usage;
    final used = info == null ? null : info.upload + info.download;
    final isUpdating = ref.watch(isUpdatingProvider(profile.updatingKey));
    final serverHours = isTianjiSubscriptionProfile(profile)
        ? ref.watch(subscriptionUpdateIntervalProvider(profile.id)).value
        : null;
    final updateInterval = serverHours == null
        ? profile.autoUpdateDuration
        : Duration(hours: serverHours);
    final item = ProfileItem(
      profile: profile,
      groupValue: profile.id,
      onChanged: (_) {},
    );
    final maskedUrl = _businessMaskedUrl(profile);
    return mobile
        ? _buildMobile(
            context,
            ref,
            item: item,
            info: info,
            usage: usage,
            used: used,
            isUpdating: isUpdating,
            updateInterval: updateInterval,
            serverHours: serverHours,
          )
        : _buildDesktop(
            context,
            ref,
            item: item,
            info: info,
            usage: usage,
            used: used,
            isUpdating: isUpdating,
            updateInterval: updateInterval,
            serverHours: serverHours,
            maskedUrl: maskedUrl,
          );
  }

  Widget _buildMobile(
    BuildContext context,
    WidgetRef ref, {
    required ProfileItem item,
    required SubscriptionInfo? info,
    required double? usage,
    required int? used,
    required bool isUpdating,
    required Duration updateInterval,
    required int? serverHours,
  }) {
    final l10n = context.appLocalizations;
    final expire = info?.expireDate;
    final daysLeft = expire
        ?.difference(DateTime.now())
        .inDays
        .clamp(0, 999999)
        .toInt();
    final total = info?.total;
    final hasQuota = total != null && total > 0;
    final residential = isResidentialPolicyActive(item.profile);
    final intervalLabel = _subsUpdateIntervalLabel(
      context,
      item.profile,
      updateInterval,
      serverHours,
      withSource: true,
    );
    final usedText = used == null
        ? '—'
        : '${used.traffic.value} ${used.traffic.unit}';
    return _SubsCard(
      child: Padding(
        padding: const EdgeInsets.all(_subsCardPaddingMobile),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: _subsCardGap,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    item.profile.realLabel,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: _subsPlanStyle(context),
                  ),
                ),
                const SizedBox(width: 8),
                _SubsTag(label: l10n.inUse, tone: _SubsTagTone.inUse),
                const SizedBox(width: 8),
                _SubscriptionMenuButton(
                  items: _subscriptionMenuItems(context, ref, item),
                ),
              ],
            ),
            if (hasQuota || residential)
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  if (hasQuota)
                    _SubsTag(
                      label: l10n.businessTrafficPerMonth(
                        '${total.traffic.value} ${total.traffic.unit}',
                      ),
                      tone: _SubsTagTone.neutral,
                    ),
                  if (residential)
                    _SubsTag(
                      label: l10n.residentialOutbound,
                      tone: _SubsTagTone.success,
                    ),
                ],
              ),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 8,
              children: [
                Expanded(
                  child: _SubsMetric(
                    label: l10n.zzRemaining,
                    value: Text(
                      daysLeft == null
                          ? '—'
                          : '$daysLeft ${l10n.zzRemainingDayUnit}',
                      style: _subsValueStyle(context),
                    ),
                    footnote: expire == null
                        ? null
                        : l10n.zzExpiryDate(expire.show),
                  ),
                ),
                Expanded(
                  child: _SubsMetric(
                    label: l10n.currentUsage,
                    value: Text(usedText, style: _subsValueStyle(context)),
                    footnote: hasQuota
                        ? l10n.zzTotalQuota(
                            '${total.traffic.value} ${total.traffic.unit}',
                          )
                        : null,
                  ),
                ),
              ],
            ),
            if (usage != null)
              _SubsProgress(
                fraction: usage,
                color: context.colorScheme.primary,
              ),
            _SubsUpdateLine(
              lastUpdateDate: item.profile.lastUpdateDate,
              intervalLabel: intervalLabel,
              style: _subsUpdateLineStyle(context),
            ),
            Row(
              spacing: 10,
              children: [
                Expanded(
                  child: BusyAction(
                    busy: isUpdating,
                    action: () => item.updateProfile(ref),
                    builder: (context, phase, onPressed) =>
                        _SubsActionButton.secondary(
                          label: l10n.immediateUpdate,
                          height: _subsActionHeightMobile,
                          phase: phase,
                          onPressed: onPressed,
                        ),
                  ),
                ),
                Expanded(
                  child: _SubsActionButton.primary(
                    label: l10n.zzRenewUpgradeShort,
                    height: _subsActionHeightMobile,
                    onPressed: () => dialogs.openUrl(
                      ref.read(remoteSupportLinksProvider).renewUrl,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDesktop(
    BuildContext context,
    WidgetRef ref, {
    required ProfileItem item,
    required SubscriptionInfo? info,
    required double? usage,
    required int? used,
    required bool isUpdating,
    required Duration updateInterval,
    required int? serverHours,
    required String? maskedUrl,
  }) {
    final l10n = context.appLocalizations;
    final scheme = context.colorScheme;
    final profile = item.profile;
    final expire = info?.expireDate;
    final daysLeft = expire
        ?.difference(DateTime.now())
        .inDays
        .clamp(0, 999999)
        .toInt();
    final residential = isResidentialPolicyActive(profile);
    final intervalLabel = _subsUpdateIntervalLabel(
      context,
      profile,
      updateInterval,
      serverHours,
      withSource: true,
    );
    final usedText = info == null || used == null
        ? '—'
        : formatTianjiTrafficUsage(used.traffic, info.total.traffic);
    final valueStyle = _subsDesktopValueStyle(context);
    final footnoteStyle = _subsRowSubtitleStyle(context);
    return _SubsCard(
      child: Padding(
        padding: const EdgeInsets.all(_subsCardPaddingDesktop),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: _subsDesktopCardGap,
          children: [
            Row(
              spacing: 10,
              children: [
                Flexible(
                  child: Text(
                    profile.realLabel,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: _subsPlanDesktopStyle(context),
                  ),
                ),
                _SubsTag(label: l10n.inUse, tone: _SubsTagTone.inUse),
                if (residential)
                  _SubsTag(
                    label: l10n.residentialOutbound,
                    tone: _SubsTagTone.success,
                  ),
                const Spacer(),
                BusyAction(
                  busy: isUpdating,
                  action: () => item.updateProfile(ref),
                  builder: (context, phase, onPressed) =>
                      _SubsActionButton.secondary(
                        label: l10n.immediateUpdate,
                        height: _subsTitleActionHeight,
                        phase: phase,
                        onPressed: onPressed,
                      ),
                ),
                _SubsActionButton.primary(
                  label: l10n.renewUpgrade,
                  height: _subsTitleActionHeight,
                  onPressed: () => dialogs.openUrl(
                    ref.read(remoteSupportLinksProvider).renewUrl,
                  ),
                ),
                _SubscriptionMenuButton(
                  items: _subscriptionMenuItems(context, ref, item),
                ),
              ],
            ),
            if (maskedUrl != null)
              Row(
                spacing: 8,
                children: [
                  Flexible(
                    child: Text(
                      maskedUrl,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: _subsMaskedUrlStyle(context),
                    ),
                  ),
                  if (!profile.sealed)
                    _SubsCopyLinkButton(
                      onPressed: () => item._handleCopyLink(context),
                    ),
                ],
              ),
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 16,
                children: [
                  Expanded(
                    child: _SubsMetric(
                      label: l10n.currentUsage,
                      value: Text(usedText, style: valueStyle),
                      footnote: usage == null
                          ? null
                          : l10n.businessUsagePercent((usage * 100).round()),
                      footnoteStyle: footnoteStyle,
                    ),
                  ),
                  Expanded(
                    child: _SubsMetric(
                      label: l10n.currentExpiry,
                      value: Text(
                        expire?.show ?? '—',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: valueStyle,
                      ),
                      footnote: daysLeft == null
                          ? null
                          : l10n.profileDaysLeft(daysLeft),
                      footnoteStyle: footnoteStyle,
                    ),
                  ),
                  Expanded(
                    child: _SubsMetric(
                      label: l10n.lastUpdated,
                      value: profile.lastUpdateDate == null
                          ? Text('—', style: valueStyle)
                          : LastUpdateTimeText(
                              lastUpdateDate: profile.lastUpdateDate,
                              compact: true,
                              style: valueStyle,
                            ),
                      footnote: intervalLabel,
                      footnoteStyle: footnoteStyle,
                    ),
                  ),
                ],
              ),
            ),
            if (usage != null)
              _SubsProgress(fraction: usage, color: scheme.primary),
          ],
        ),
      ),
    );
  }
}

String? _businessMaskedUrl(Profile profile) {
  final url = Uri.tryParse(profile.url);
  if (url == null || !url.hasAuthority) return null;
  if (isTianjiSubscriptionProfile(profile)) {
    return maskTianjiSubscriptionUrl(profile.url);
  }
  return '${url.scheme}://${url.host}/••••••••';
}

String? _subsUpdateIntervalLabel(
  BuildContext context,
  Profile profile,
  Duration updateInterval,
  int? serverHours, {
  required bool withSource,
}) {
  final l10n = context.appLocalizations;
  if (!profile.autoUpdate) return null;
  if (!isTianjiSubscriptionProfile(profile)) {
    return updateInterval.inHours >= 1
        ? l10n.zzAutoUpdateHours(updateInterval.inHours)
        : l10n.zzAutoUpdateIntervalLabel(
            updateInterval.inMinutes,
            l10n.minutes,
          );
  }
  final hours = serverHours ?? updateInterval.inHours;
  return withSource
      ? l10n.tianjiSubscriptionUpdateInterval(hours)
      : l10n.businessEveryHours(hours);
}

class _SubsCard extends StatelessWidget {
  const _SubsCard({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final level = context.raisedSurfaceLevel;
    return DecoratedBox(
      decoration: ShapeDecoration(
        color: level.colorOf(context.colorScheme),
        shape: AppShape.all(_subsCardRadius),
        shadows: TjElevation.card(context),
      ),
      child: ClipRSuperellipse(
        borderRadius: AppRadius.all(_subsCardRadius),
        child: SurfaceScope(level: level, child: child),
      ),
    );
  }
}

class _SubsDivider extends StatelessWidget {
  const _SubsDivider();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 0.5 / MediaQuery.devicePixelRatioOf(context),
      child: ColoredBox(color: _subsDividerColor(context)),
    );
  }
}

Color _subsDividerColor(BuildContext context) {
  final scheme = context.colorScheme;
  final alpha = scheme.brightness == Brightness.dark ? 0.06 : 0.08;
  return scheme.onSurface.withValues(alpha: alpha);
}

enum _SubsTagTone { neutral, inUse, success, danger }

class _SubsTag extends StatelessWidget {
  const _SubsTag({required this.label, required this.tone});

  final String label;
  final _SubsTagTone tone;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;
    final brightness = scheme.brightness;
    final (foreground, background) = switch (tone) {
      _SubsTagTone.neutral => (
        scheme.onSurfaceVariant,
        SurfaceLevel.block.colorOf(scheme),
      ),
      _SubsTagTone.inUse => (
        accentInkOf(scheme),
        scheme.primary.withValues(
          alpha: brightness == Brightness.dark ? 0.16 : 0.08,
        ),
      ),
      _SubsTagTone.success => (
        BusinessPalette.connectedForegroundFor(brightness),
        BusinessPalette.connectedForegroundFor(
          brightness,
        ).withValues(alpha: 0.12),
      ),
      _SubsTagTone.danger => (
        BusinessPalette.errorForegroundFor(brightness),
        BusinessPalette.errorForegroundFor(brightness).withValues(alpha: 0.12),
      ),
    };
    return DecoratedBox(
      decoration: ShapeDecoration(color: background, shape: AppShape.sm),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
        child: Text(
          label,
          maxLines: 1,
          style: _subsTagStyle(context).copyWith(color: foreground),
        ),
      ),
    );
  }
}

class _SubsPill extends StatelessWidget {
  const _SubsPill({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;
    return DecoratedBox(
      decoration: ShapeDecoration(
        color: SurfaceLevel.block.colorOf(scheme),
        shape: AppShape.full,
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        child: Text(
          label,
          maxLines: 1,
          style: _subsPillStyle(context).copyWith(color: accentInkOf(scheme)),
        ),
      ),
    );
  }
}

class _SubsMetric extends StatelessWidget {
  const _SubsMetric({
    required this.label,
    required this.value,
    this.footnote,
    this.footnoteStyle,
  });

  final String label;
  final Widget value;
  final String? footnote;
  final TextStyle? footnoteStyle;

  @override
  Widget build(BuildContext context) {
    final footnote = this.footnote;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 2,
      children: [
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: _subsMetricLabelStyle(context),
        ),
        value,
        if (footnote != null)
          Text(
            footnote,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: footnoteStyle ?? _subsFootnoteStyle(context),
          ),
      ],
    );
  }
}

class _SubsProgress extends StatelessWidget {
  const _SubsProgress({required this.fraction, required this.color});

  final double fraction;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 6,
      child: DecoratedBox(
        decoration: ShapeDecoration(
          color: SurfaceLevel.block.colorOf(context.colorScheme),
          shape: AppShape.full,
        ),
        child: Align(
          alignment: AlignmentDirectional.centerStart,
          child: FractionallySizedBox(
            widthFactor: fraction.clamp(0.0, 1.0),
            heightFactor: 1,
            child: DecoratedBox(
              decoration: ShapeDecoration(color: color, shape: AppShape.full),
            ),
          ),
        ),
      ),
    );
  }
}

class _SubsUpdateLine extends StatelessWidget {
  const _SubsUpdateLine({
    required this.lastUpdateDate,
    required this.intervalLabel,
    required this.style,
  });

  final DateTime? lastUpdateDate;
  final String? intervalLabel;
  final TextStyle style;

  @override
  Widget build(BuildContext context) {
    final l10n = context.appLocalizations;
    return TickBuilder(
      duration: const Duration(minutes: 1),
      builder: (context, _) {
        final updated =
            lastUpdateDate?.getLastUpdateTimeDesc(context, compact: true) ?? '';
        final interval = intervalLabel;
        final text = interval == null
            ? '${l10n.lastUpdated} $updated'
            : '${l10n.lastUpdated} $updated · $interval';
        return Text(
          text,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: style,
        );
      },
    );
  }
}

class _SubsCopyLinkButton extends StatelessWidget {
  const _SubsCopyLinkButton({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;
    final foreground = accentInkOf(scheme);
    return SizedBox(
      height: 26,
      child: PressSurface(
        fill: SurfaceLevel.block.colorOf(scheme),
        shape: AppShape.sm,
        onPressed: onPressed,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              GlyphIcon(AppGlyphs.businessReceipt, size: 13, color: foreground),
              const SizedBox(width: 4),
              Text(
                context.appLocalizations.copyLink,
                maxLines: 1,
                style: AppTextStyle.custom(
                  context,
                  size: 12,
                  leading: 16,
                ).copyWith(color: foreground),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SubsActionButton extends StatelessWidget {
  const _SubsActionButton._({
    required this.label,
    required this.isPrimary,
    required this.height,
    required this.phase,
    this.onPressed,
  });

  const _SubsActionButton.primary({
    required String label,
    required double height,
    VoidCallback? onPressed,
  }) : this._(
         label: label,
         isPrimary: true,
         height: height,
         phase: BusyPhase.idle,
         onPressed: onPressed,
       );

  const _SubsActionButton.secondary({
    required String label,
    required double height,
    VoidCallback? onPressed,
    BusyPhase phase = BusyPhase.idle,
  }) : this._(
         label: label,
         isPrimary: false,
         height: height,
         phase: phase,
         onPressed: onPressed,
       );

  final String label;
  final bool isPrimary;
  final double height;
  final BusyPhase phase;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;
    final foreground = isPrimary ? scheme.onPrimary : scheme.onSurface;
    final fill = isPrimary
        ? scheme.primary
        : SurfaceLevel.block.colorOf(scheme);
    final style = _subsButtonStyle(context).copyWith(color: foreground);
    final busy = phase != BusyPhase.idle;
    return SizedBox(
      height: height,
      child: DecoratedBox(
        decoration: ShapeDecoration(
          shape: AppShape.all(14),
          shadows: isPrimary && onPressed != null
              ? TjElevation.accent(scheme.primary)
              : null,
        ),
        child: PressSurface(
          fill: fill,
          shape: AppShape.all(14),
          foreground: foreground,
          textStyle: style,
          padding: const EdgeInsets.symmetric(horizontal: TjSpace.lg),
          onPressed: busy ? null : onPressed,
          look: PressLook.tint,
          childFills: true,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Visibility(
                visible: !busy,
                maintainSize: true,
                maintainAnimation: true,
                maintainState: true,
                child: Text(
                  label,
                  maxLines: 1,
                  softWrap: false,
                  overflow: TextOverflow.ellipsis,
                  style: style,
                ),
              ),
              if (busy) BusyIcon(phase: phase, size: 16, color: foreground),
            ],
          ),
        ),
      ),
    );
  }
}

class _SubscriptionMenuButton extends StatelessWidget {
  const _SubscriptionMenuButton({required this.items});

  final List<TjMenuItem> items;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;
    final l10n = context.appLocalizations;
    return TjMenuAnchor(
      barrierLabel: l10n.close,
      targetBuilder: (context, open, isOpen) => Tooltip(
        message: l10n.more,
        child: PressSurface(
          fill: isOpen
              ? accentSoftOf(scheme)
              : SurfaceLevel.block.colorOf(scheme),
          shape: AppShape.circle,
          onPressed: open,
          child: SizedBox.square(
            dimension: 30,
            child: Center(
              child: GlyphIcon(
                AppGlyphs.moreHorizontal,
                size: 18,
                color: isOpen ? accentInkOf(scheme) : scheme.onSurfaceVariant,
              ),
            ),
          ),
        ),
      ),
      menuBuilder: (_) => TjMenu(items: items),
    );
  }
}

List<TjMenuItem> _subscriptionMenuItems(
  BuildContext context,
  WidgetRef ref,
  ProfileItem item,
) {
  final l10n = context.appLocalizations;
  final profile = item.profile;
  final sealed = profile.sealed;
  return [
    if (!sealed)
      TjMenuItem(
        glyph: AppGlyphs.businessEdit,
        label: l10n.edit,
        onPressed: () => item._handleEdit(context),
      ),
    if (!sealed && profile.type == ProfileType.url)
      TjMenuItem(
        glyph: AppGlyphs.businessReceipt,
        label: l10n.copySubscriptionLink,
        onPressed: () => item._handleCopyLink(context),
      ),
    if (!sealed && profile.type == ProfileType.url)
      TjMenuItem(
        glyph: AppGlyphs.businessApps,
        label: l10n.qrcode,
        onPressed: () => dialogs.showQrCode(
          title: profile.realLabel,
          data: profile.url,
          message: l10n.shareQrcodeTip,
        ),
      ),
    if (!sealed)
      TjMenuItem(
        glyph: AppGlyphs.businessUpload,
        label: l10n.exportFile,
        onPressed: () => item._handleExportFile(context),
      ),
    if (profile.type == ProfileType.url)
      TjMenuItem(
        glyph: AppGlyphs.businessUpdate,
        label: l10n.sync,
        onPressed: () => item.updateProfile(ref),
      ),
    TjMenuItem(
      glyph: AppGlyphs.businessTrash,
      label: l10n.delete,
      danger: true,
      startsSection: true,
      onPressed: () => _confirmDeleteSubscription(context, ref, profile),
    ),
  ];
}

Future<void> _confirmDeleteSubscription(
  BuildContext context,
  WidgetRef ref,
  Profile profile,
) async {
  final l10n = context.appLocalizations;
  final confirmed = await dialogs.showMessage(
    title: l10n.tip,
    message: TextSpan(text: l10n.businessDeleteSubscriptionConfirm),
    destructive: true,
    confirmText: l10n.delete,
  );
  if (confirmed != true) return;
  await ref.read(profilesActionProvider.notifier).deleteProfile(profile.id);
}

TextStyle _subsPlanStyle(BuildContext context) => AppTextStyle.custom(
  context,
  size: 17,
  leading: 25,
  weight: FontWeight.w700,
).copyWith(color: context.colorScheme.onSurface);

TextStyle _subsPlanDesktopStyle(BuildContext context) => AppTextStyle.custom(
  context,
  size: 20,
  leading: 29,
  weight: FontWeight.w700,
).copyWith(color: context.colorScheme.onSurface);

TextStyle _subsGroupLabelStyle(BuildContext context) => AppTextStyle.custom(
  context,
  size: 12,
  leading: 17,
).copyWith(color: context.colorScheme.onSurfaceVariant);

TextStyle _subsRowTitleStyle(BuildContext context) => AppTextStyle.custom(
  context,
  size: 15,
  leading: 22,
).copyWith(color: context.colorScheme.onSurface);

TextStyle _subsRowSubtitleStyle(BuildContext context) => AppTextStyle.custom(
  context,
  size: 12,
  leading: 17,
).copyWith(color: context.colorScheme.onSurfaceVariant);

TextStyle _subsTagStyle(BuildContext context) => AppTextStyle.custom(
  context,
  size: 12,
  leading: 17,
  weight: FontWeight.w600,
);

TextStyle _subsPillStyle(BuildContext context) => AppTextStyle.custom(
  context,
  size: 13,
  leading: 18,
  weight: FontWeight.w600,
);

TextStyle _subsMetricLabelStyle(BuildContext context) => AppTextStyle.custom(
  context,
  size: 12,
  leading: 17,
).copyWith(color: context.colorScheme.onSurfaceVariant);

TextStyle _subsValueStyle(BuildContext context) => TjText.number(
  AppTextStyle.custom(
    context,
    size: 17,
    leading: 25,
    weight: FontWeight.w600,
  ).copyWith(color: context.colorScheme.onSurface),
);

TextStyle _subsDesktopValueStyle(BuildContext context) => TjText.number(
  AppTextStyle.custom(
    context,
    size: 20,
    leading: 29,
    weight: FontWeight.w700,
  ).copyWith(color: context.colorScheme.onSurface),
);

TextStyle _subsFootnoteStyle(BuildContext context) => AppTextStyle.custom(
  context,
  size: 11,
  leading: 15,
).copyWith(color: context.colorScheme.onSurfaceVariant);

TextStyle _subsUpdateLineStyle(BuildContext context) => AppTextStyle.custom(
  context,
  size: 12,
  leading: 17,
).copyWith(color: context.colorScheme.onSurfaceVariant);

TextStyle _subsButtonStyle(BuildContext context) => AppTextStyle.custom(
  context,
  size: 15,
  leading: 20,
  weight: FontWeight.w600,
);

TextStyle _subsMaskedUrlStyle(BuildContext context) => AppTextStyle.custom(
  context,
  size: 12.5,
  leading: 16,
).copyWith(color: context.colorScheme.onSurfaceVariant).toJetBrainsMono;

class ProfileItem extends ConsumerWidget {
  final Profile profile;
  final int? groupValue;
  final void Function(int? value) onChanged;
  final bool businessCompact;

  const ProfileItem({
    super.key,
    required this.profile,
    required this.groupValue,
    required this.onChanged,
    this.businessCompact = false,
  });

  Future<void> _handleDeleteProfile(BuildContext context, WidgetRef ref) async {
    final profilesAction = ref.read(profilesActionProvider.notifier);
    final appLocalizations = context.appLocalizations;
    final users = await profilesAction.providerUsers(profile);
    final res = await dialogs.showMessage(
      title: appLocalizations.tip,
      message: TextSpan(
        text: users.isEmpty
            ? appLocalizations.deleteTip(appLocalizations.profile)
            : appLocalizations.providerInUse(
                profile.realLabel,
                users.map((item) => item.realLabel).join(', '),
              ),
      ),
      destructive: true,
      confirmText: appLocalizations.delete,
    );
    if (res != true) {
      return;
    }
    await profilesAction.deleteProfile(profile.id);
  }

  Future<void> _handlePreview(BuildContext context) async {
    if (!profile.allowsSourceAccess) return;
    unawaited(
      BaseNavigator.push<String>(context, PreviewProfileView(profile: profile)),
    );
  }

  Future<bool> updateProfile(WidgetRef ref) async {
    if (profile.type != ProfileType.url) return false;
    final result = await globalState.loadingRun<bool>(() async {
      await ref
          .read(profilesActionProvider.notifier)
          .updateProfile(profile, showLoading: true);
      return true;
    }, tag: LoadingTag.profiles);
    return result == true;
  }

  void _handleShowEditExtendPage(BuildContext context) {
    if (isTianjiSubscriptionProfile(profile) && !context.isMobileView) {
      unawaited(BaseNavigator.push(context, EditProfileView(profile: profile)));
      return;
    }
    showExtend(
      context,
      builder: (context) => EditProfileView(profile: profile),
    );
  }

  SubscriptionInfo? get _subscriptionInfo =>
      profile.type == ProfileType.url ? profile.subscriptionInfo : null;

  String _subtitle(BuildContext context) {
    final appLocalizations = context.appLocalizations;
    if (!isTianjiSubscriptionProfile(profile)) {
      return appLocalizations.tianjiSubscriptionOnly;
    }
    final info = _subscriptionInfo;
    if (info != null && info.usage != null) {
      final used = info.upload + info.download;
      return '${used.traffic.show} / ${info.total.traffic.show}';
    }
    return switch (profile.type) {
      ProfileType.url => appLocalizations.remote,
      ProfileType.file => appLocalizations.local,
      ProfileType.custom => appLocalizations.custom,
    };
  }

  Widget _buildTrailing(BuildContext context, {required bool isUpdating}) {
    return AnimatedSwitcher(
      duration: context.motionDuration(commonDuration),
      layoutBuilder: (currentChild, previousChildren) => Stack(
        alignment: AlignmentDirectional.centerEnd,
        children: [...previousChildren, ?currentChild],
      ),
      child: isUpdating
          ? const ActivityIndicator(key: ValueKey('updating'), size: 24)
          : LastUpdateTimeText(
              key: const ValueKey('lastUpdate'),
              lastUpdateDate: profile.lastUpdateDate,
              style: AppTextStyle.footnote.of(context).toLighter,
              compact: true,
            ),
    );
  }

  Future<void> _handleCopyLink(BuildContext context) async {
    if (!profile.allowsSourceAccess) return;
    await Clipboard.setData(ClipboardData(text: profile.url));
    if (context.mounted) {
      dialogs.showBanner(
        context.appLocalizations.copySuccess,
        level: BannerLevel.success,
      );
    }
  }

  Future<void> _handleExportFile(BuildContext context) async {
    if (!profile.allowsSourceAccess) return;
    final appLocalizations = context.appLocalizations;
    final res = await globalState.safeRun<bool>(() async {
      final mFile = await profile.file;
      final value = await picker.saveFile(
        profile.exportFileName,
        mFile.readAsBytesSync(),
      );
      if (value == null) return false;
      return true;
    }, title: appLocalizations.tip);
    if (res == true && context.mounted) {
      dialogs.showBanner(
        appLocalizations.exportSuccess,
        level: BannerLevel.success,
      );
    }
  }

  void _handlePushGenProfilePage(BuildContext context, int id) {
    BaseNavigator.push(context, ExtendView(profileId: id));
  }

  void _handlePushCustomProfilePage(BuildContext context, int id) {
    BaseNavigator.push(context, CustomProfileView(profileId: id));
  }

  void _handleEdit(BuildContext context) {
    if (profile.type == ProfileType.custom) {
      _handlePushCustomProfilePage(context, profile.id);
    } else {
      _handleShowEditExtendPage(context);
    }
  }

  List<PopupMenuItem> _menuItems(BuildContext context, WidgetRef ref) {
    final appLocalizations = context.appLocalizations;
    final isUrl = profile.type == ProfileType.url;
    final isTianji = isTianjiSubscriptionProfile(profile);
    final isBound = ref.read(boundDeviceIdProvider).value != null;
    final sealed = profile.sealed;
    return [
      if (isTianji && !isBound)
        PopupMenuItem(
          glyph: AppGlyphs.key,
          label: appLocalizations.bindDevice,
          onPressed: () => showBindCodeDialog(context, ref),
        ),
      if (isTianji && !sealed)
        PopupMenuItem(
          glyph: AppGlyphs.edit,
          label: appLocalizations.edit,
          onPressed: () => _handleEdit(context),
        ),
      if (isTianji)
        PopupMenuItem(
          glyph: AppGlyphs.puzzle,
          label: appLocalizations.extend,
          onPressed: () {
            _handlePushGenProfilePage(context, profile.id);
          },
        ),
      if (isUrl && isTianji)
        PopupMenuItem(
          glyph: AppGlyphs.sync,
          label: appLocalizations.sync,
          onPressed: () {
            updateProfile(ref);
          },
        ),
      if (isTianji && !sealed)
        PopupMenuItem(
          glyph: AppGlyphs.moreCircle,
          label: appLocalizations.more,
          subItems: [
            PopupMenuItem(
              glyph: AppGlyphs.eye,
              label: appLocalizations.runtimeConfig,
              onPressed: () {
                _handlePreview(context);
              },
            ),
            if (isUrl)
              PopupMenuItem(
                glyph: AppGlyphs.copy,
                label: appLocalizations.copyLink,
                onPressed: () {
                  _handleCopyLink(context);
                },
              ),
            if (isUrl)
              PopupMenuItem(
                glyph: AppGlyphs.qrCode,
                label: appLocalizations.qrcode,
                onPressed: () {
                  dialogs.showQrCode(
                    title: profile.realLabel,
                    data: profile.url,
                    message: appLocalizations.shareQrcodeTip,
                  );
                },
              ),
            PopupMenuItem(
              glyph: AppGlyphs.export,
              label: appLocalizations.exportFile,
              onPressed: () {
                _handleExportFile(context);
              },
            ),
          ],
        ),
      PopupMenuItem(
        danger: true,
        glyph: AppGlyphs.delete,
        label: appLocalizations.delete,
        onPressed: () {
          _handleDeleteProfile(context, ref);
        },
      ),
    ];
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isUpdating = ref.watch(isUpdatingProvider(profile.updatingKey));
    final subscriptionInfo = _subscriptionInfo;
    final isSelected = profile.id == groupValue;
    return ContextMenuRegion(
      menuItems: isUpdating ? null : _menuItems(context, ref),
      child: Card(
        enterActionsOnRight: true,
        radius: MacOSMetrics.cardRadius(
          context,
          fallback: businessCompact ? TjRadius.card : AppCorner.xl,
        ),
        isSelected: isSelected,
        onPressed: () {
          onChanged(profile.id);
        },
        child: ListItem(
          key: Key(profile.id.toString()),
          minTileHeight: _profileItemHeight,
          minVerticalPadding: listRowVerticalPadding,
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            spacing: 8,
            children: [
              if (profile.type == ProfileType.custom)
                _GroupsCountChip(profileId: profile.id)
              else
                _buildTrailing(context, isUpdating: isUpdating),
              if (isSelected) const SelectionBadge(size: 24),
            ],
          ),
          title: _ProfileCardTitle(
            profile: profile,
            expire: subscriptionInfo?.expireDate,
            subtitle: _subtitle(context),
          ),
        ),
      ),
    );
  }
}

class _ProfileCardTitle extends StatelessWidget {
  const _ProfileCardTitle({
    required this.profile,
    required this.expire,
    required this.subtitle,
  });

  final Profile profile;
  final DateTime? expire;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ChipTitle(
          title: profile.realLabel,
          expire: expire,
          style: AppTextStyle.headline.of(context),
        ),
        const SizedBox(height: _infoGap),
        Text(
          subtitle,
          style: AppTextStyle.footnote.of(context).toLighter,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }
}

/// Square-cornered so a lone digit never reads as a second [SelectionBadge].
class _GroupsCountChip extends ConsumerWidget {
  const _GroupsCountChip({required this.profileId});

  final int profileId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final count = ref.watch(profileGroupsCountProvider(profileId)).value;
    if (count == null) {
      return const SizedBox.shrink();
    }
    final colorScheme = context.colorScheme;
    return Tooltip(
      message: context.appLocalizations.proxyGroupsCount(count, count.compact),
      child: TonalChip(
        label: count.compact,
        color: colorScheme.primary.opacity15,
        foregroundColor: colorScheme.primary,
      ),
    );
  }
}

class ReorderableProfilesSheet extends ConsumerStatefulWidget {
  final List<Profile> profiles;
  final bool business;

  const ReorderableProfilesSheet({
    super.key,
    required this.profiles,
    this.business = false,
  });

  @override
  ConsumerState<ReorderableProfilesSheet> createState() =>
      _ReorderableProfilesSheetState();
}

class _ReorderableProfilesSheetState
    extends ConsumerState<ReorderableProfilesSheet> {
  late List<Profile> profiles;

  @override
  void initState() {
    super.initState();
    profiles = List.from(widget.profiles);
  }

  Widget _buildItem(int index) {
    final position = ItemPosition.get(index, profiles.length);
    final profile = profiles[index];
    return ReorderDragStartListener(
      key: Key(profile.id.toString()),
      index: index,
      child: ItemPositionProvider(
        position: position,
        child: DecorationListItem(
          contentPadding: const EdgeInsets.only(left: 16),
          trailing: SortHandle(index: index),
          title: Text(profile.realLabel),
        ),
      ),
    );
  }

  Widget _buildBusinessItem(int index, int? currentProfileId) {
    final position = ItemPosition.get(index, profiles.length);
    final profile = profiles[index];
    final l = context.appLocalizations;
    final (glyph, subtitle) = switch (profile.type) {
      ProfileType.url => (AppGlyphs.link, l.subscriptionLink),
      ProfileType.file => (AppGlyphs.importFile, l.localFile),
      ProfileType.custom => (AppGlyphs.sliders, l.custom),
    };
    final isCurrent = profile.id == currentProfileId;
    final mobile = ref.read(isMobileViewProvider);
    return ReorderDragStartListener(
      key: Key(profile.id.toString()),
      index: index,
      child: ItemPositionProvider(
        position: position,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: DecoratedBox(
            decoration: ShapeDecoration(
              color: context.raisedSurfaceLevel.colorOf(context.colorScheme),
              shape: TjRadius.cardShape,
              shadows: TjElevation.card(context),
            ),
            child: SizedBox(
              height: 56,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 14),
                child: Row(
                  spacing: TjSpace.sm,
                  children: [
                    SortHandle(index: index),
                    DecoratedBox(
                      decoration: ShapeDecoration(
                        color: SurfaceLevel.inset.colorOf(context.colorScheme),
                        shape: AppShape.all(TjRadius.chip),
                      ),
                      child: SizedBox.square(
                        dimension: 32,
                        child: Center(
                          child: GlyphIcon(
                            glyph,
                            color: context.colorScheme.onSurfaceVariant,
                            size: 16,
                          ),
                        ),
                      ),
                    ),
                    Expanded(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          MarqueeText(
                            profile.realLabel,
                            scrollWhen: !mobile,
                            hoverToScroll: !mobile,
                            style: TjText.bodyStrong(context),
                          ),
                          Text(subtitle, style: TjText.caption(context)),
                        ],
                      ),
                    ),
                    if (isCurrent) TjChip(label: l.inUse, tone: TjChipTone.ok),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _handleSave() {
    Navigator.of(context).pop();
    final latest = ref.read(profilesProvider);
    final ids = {for (final profile in profiles) profile.id};
    ref.read(profilesProvider.notifier).reorder([
      for (final profile in profiles) ?latest.getProfile(profile.id),
      for (final profile in latest)
        if (!ids.contains(profile.id)) profile,
    ]);
  }

  @override
  Widget build(BuildContext context) {
    final appLocalizations = context.appLocalizations;
    final business =
        widget.business || system.isDesktop && BusinessTheme.of(context);
    final currentProfileId = ref.watch(currentProfileIdProvider);
    if (business) {
      return Scaffold(
        title: appLocalizations.businessProfilesSortTitle,
        body: Column(
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(
                MacOSMetrics.pageMargin(context, fallback: 24),
                context.contentTopPadding,
                MacOSMetrics.pageMargin(context, fallback: 24),
                12,
              ),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  appLocalizations.businessProfilesSortDescription,
                  style: TjText.footnote(context),
                ),
              ),
            ),
            Expanded(
              child: PrismReorderableListView(
                padding: EdgeInsets.symmetric(
                  horizontal: MacOSMetrics.pageMargin(context, fallback: 24),
                ),
                proxyDecorator: (child, index, animation) =>
                    commonProxyDecorator(
                      _buildBusinessItem(index, currentProfileId),
                      index,
                      animation,
                    ),
                onReorderItem: (oldIndex, newIndex) {
                  setState(() {
                    profiles = profiles.copyAndReorder(oldIndex, newIndex);
                  });
                },
                itemBuilder: (_, index) =>
                    _buildBusinessItem(index, currentProfileId),
                itemCount: profiles.length,
              ),
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(
                MacOSMetrics.pageMargin(context, fallback: 24),
                12,
                MacOSMetrics.pageMargin(context, fallback: 24),
                20 + context.bottomInset,
              ),
              child: Align(
                alignment: Alignment.centerRight,
                child: SizedBox(
                  width: 100,
                  child: TjButton.primary(
                    label: appLocalizations.done,
                    onPressed: _handleSave,
                  ),
                ),
              ),
            ),
          ],
        ),
      );
    }
    return Scaffold(
      confirmationAction: IconButtonData(
        glyph: AppGlyphs.check,
        onPressed: _handleSave,
        tooltip: context.appLocalizations.save,
      ),
      body: PrismReorderableListView(
        padding: const EdgeInsets.symmetric(horizontal: 16).copyWith(
          top: context.contentTopPadding,
          bottom: 32 + context.bottomInset,
        ),
        proxyDecorator: (child, index, animation) {
          return commonProxyDecorator(_buildItem(index), index, animation);
        },
        onReorderItem: (oldIndex, newIndex) {
          setState(() {
            profiles = profiles.copyAndReorder(oldIndex, newIndex);
          });
        },
        itemBuilder: (_, index) {
          return _buildItem(index);
        },
        itemCount: profiles.length,
      ),
      title: appLocalizations.profilesSort,
    );
  }
}
