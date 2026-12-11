part of '../tools.dart';

enum BusinessSettingsCategory { general, network, update, advanced }

extension BusinessSettingsCategoryLabels on BusinessSettingsCategory {
  String label(AppLocalizations l10n) => switch (this) {
    BusinessSettingsCategory.general => l10n.businessToolsGeneral,
    BusinessSettingsCategory.network => l10n.network,
    BusinessSettingsCategory.update => l10n.businessSettingsAboutAndUpdate,
    BusinessSettingsCategory.advanced => l10n.businessSettingsAdvanced,
  };

  Glyph get glyph => switch (this) {
    BusinessSettingsCategory.general => AppGlyphs.settings,
    BusinessSettingsCategory.network => AppGlyphs.vpn,
    BusinessSettingsCategory.update => AppGlyphs.refresh,
    BusinessSettingsCategory.advanced => AppGlyphs.iconTile,
  };

  String summary(AppLocalizations l10n) => switch (this) {
    BusinessSettingsCategory.general => l10n.businessSettingsGeneralSummary,
    BusinessSettingsCategory.network => l10n.businessSettingsNetworkSummary,
    BusinessSettingsCategory.update => l10n.businessSettingsUpdateSummary,
    BusinessSettingsCategory.advanced => l10n.businessSettingsAdvancedSummary,
  };
}

void _openBody(BuildContext context, String title, Widget body) {
  BaseNavigator.push(context, BaseScaffold(title: title, body: body));
}

Future<void> _showLanguageSheet(BuildContext context, WidgetRef ref) {
  final l10n = context.appLocalizations;
  final current = ref.read(appSettingProvider).locale;
  String labelOf(Locale? locale) => switch (locale?.toString()) {
    null => l10n.businessFollowSystem,
    'zh_CN' => l10n.businessToolsSimplifiedChinese,
    _ => locale!.label,
  };
  final options = <Locale?>[
    null,
    ...AppLocalizations.delegate.supportedLocales,
  ];
  return showTjSheet<void>(
    context,
    title: l10n.language,
    child: Builder(
      builder: (sheetContext) => TjSection(
        first: true,
        gutter: 0,
        children: [
          for (final option in options)
            TjRow.check(
              title: labelOf(option),
              selected: current == option?.toString(),
              onTap: () {
                ref
                    .read(appSettingProvider.notifier)
                    .update(
                      (state) => state.copyWith(locale: option?.toString()),
                    );
                Navigator.of(sheetContext).pop();
              },
            ),
        ],
      ),
    ),
  );
}

Future<void> _showCloseWindowSheet(
  BuildContext context,
  WidgetRef ref,
  bool minimize,
) {
  final l10n = context.appLocalizations;
  final minimizeLabel = MacOSStyle.of(context)
      ? l10n.macosBusinessMinimizeToMenuBar
      : l10n.businessMinimizeToTray;
  void select(bool value) {
    ref
        .read(appSettingProvider.notifier)
        .update((state) => state.copyWith(minimizeOnExit: value));
  }

  return showTjSheet<void>(
    context,
    title: l10n.businessCloseWindow,
    child: Builder(
      builder: (sheetContext) => TjSection(
        first: true,
        gutter: 0,
        children: [
          TjRow(
            title: minimizeLabel,
            trailing: _BusinessSelectionTrailing(selected: minimize),
            onTap: () {
              select(true);
              Navigator.of(sheetContext).pop();
            },
          ),
          TjRow(
            title: l10n.exit,
            trailing: _BusinessSelectionTrailing(selected: !minimize),
            onTap: () {
              select(false);
              Navigator.of(sheetContext).pop();
            },
          ),
        ],
      ),
    ),
  );
}

class BusinessSettingsDesktopView extends ConsumerWidget {
  const BusinessSettingsDesktopView({super.key, required this.developerMode});

  final bool developerMode;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.appLocalizations;
    final selectedKey = ref.watch(macOSSettingsSelectionProvider);
    final selected = BusinessSettingsCategory.values.firstWhere(
      (category) => category.name == selectedKey,
      orElse: () => BusinessSettingsCategory.general,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TjPageToolbar(
          leading: null,
          title: Text(
            l10n.settings,
            style: AppTextStyle.custom(
              context,
              size: 22,
              leading: 28,
              weight: FontWeight.w700,
            ).copyWith(color: context.colorScheme.onSurface),
          ),
          actions: const [],
          top: TjPageToolbar.topOf(context),
        ),
        Expanded(
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: TjSpace.pageGutter(context),
            ),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final contentWidth = (constraints.maxWidth - 220 - 24)
                    .clamp(0.0, 680.0)
                    .toDouble();
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SizedBox(
                      width: 220,
                      child: ListView(
                        padding: EdgeInsets.only(
                          top: TjSpace.xs,
                          bottom: context.bottomInset + TjSpace.xl,
                        ),
                        children: [
                          _BusinessSettingsCategoryColumn(
                            selected: selected,
                            onSelected: (category) => ref
                                .read(macOSSettingsSelectionProvider.notifier)
                                .select(category.name),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: TjSpace.xl),
                    SizedBox(
                      width: contentWidth,
                      child: TjSectionColumn(
                        child: ListView(
                          padding: EdgeInsets.only(
                            top: TjSpace.xs,
                            bottom: context.bottomInset + TjSpace.xxl,
                          ),
                          children: _spaced(
                            _sectionsFor(context, ref, selected, developerMode),
                            18,
                          ),
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ],
    );
  }
}

class _BusinessSettingsCategoryColumn extends StatelessWidget {
  const _BusinessSettingsCategoryColumn({
    required this.selected,
    required this.onSelected,
  });

  final BusinessSettingsCategory selected;
  final ValueChanged<BusinessSettingsCategory> onSelected;

  @override
  Widget build(BuildContext context) {
    final l10n = context.appLocalizations;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 4,
      children: [
        for (final category in BusinessSettingsCategory.values)
          _BusinessSettingsCategoryItem(
            category: category,
            selected: category == selected,
            onTap: () => onSelected(category),
            label: category.label(l10n),
          ),
      ],
    );
  }
}

class _BusinessSettingsCategoryItem extends StatelessWidget {
  const _BusinessSettingsCategoryItem({
    required this.category,
    required this.selected,
    required this.onTap,
    required this.label,
  });

  final BusinessSettingsCategory category;
  final bool selected;
  final VoidCallback onTap;
  final String label;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;
    final shape = AppShape.all(10);
    return SizedBox(
      height: 38,
      child: DecoratedBox(
        decoration: ShapeDecoration(
          shape: shape,
          shadows: selected ? TjElevation.card(context) : null,
        ),
        child: PressSurface(
          fill: selected
              ? context.raisedSurfaceLevel.colorOf(scheme)
              : Colors.transparent,
          shape: shape,
          foreground: selected ? scheme.onSurface : scheme.onSurfaceVariant,
          padding: const EdgeInsets.symmetric(horizontal: TjSpace.sm),
          onPressed: onTap,
          child: Row(
            children: [
              GlyphIcon(category.glyph, size: 16),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style:
                      AppTextStyle.custom(
                        context,
                        size: 13.5,
                        leading: 18,
                        weight: selected ? FontWeight.w600 : FontWeight.w400,
                      ).copyWith(
                        color: selected
                            ? scheme.onSurface
                            : scheme.onSurfaceVariant,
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

List<Widget> _spaced(List<Widget> children, double gap) => [
  for (var index = 0; index < children.length; index++) ...[
    children[index],
    if (index < children.length - 1) SizedBox(height: gap),
  ],
];

class BusinessSettingsMobileView extends ConsumerWidget {
  const BusinessSettingsMobileView({super.key, required this.developerMode});

  final bool developerMode;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.appLocalizations;
    final themeName = _themeDisplayNameForSettings(
      ref.watch(themeSettingProvider),
      l10n,
    );
    final channel = ref.watch(
      appSettingProvider.select((state) => state.updateChannel),
    );
    return _BusinessSettingsSurface(
      title: l10n.settings,
      children: [
        TjSection(
          first: true,
          gutter: 0,
          children: [
            TjRow.nav(
              leading: const GlyphIcon(AppGlyphs.paintbrush),
              title: l10n.businessPersonalizationTitle,
              value: themeName,
              onTap: () =>
                  BaseNavigator.push(context, const ThemeView(business: true)),
            ),
          ],
        ),
        TjSection(
          first: true,
          gutter: 0,
          children: [
            for (final category in BusinessSettingsCategory.values)
              TjRow.nav(
                leading: GlyphIcon(category.glyph),
                title: category.label(l10n),
                subtitle: category.summary(l10n),
                onTap: () => BaseNavigator.push(
                  context,
                  BusinessSettingsCategoryView(
                    category: category,
                    developerMode: developerMode,
                  ),
                ),
              ),
          ],
        ),
        Padding(
          padding: const EdgeInsets.only(top: 6),
          child: Text(
            '$appName ${globalState.packageInfo.version} · '
            '${channel == UpdateChannel.beta ? l10n.businessSettingsChannelBeta : l10n.businessSettingsChannelStable}',
            textAlign: TextAlign.center,
            style: TjText.caption(context),
          ),
        ),
      ],
    );
  }
}

class BusinessSettingsCategoryView extends ConsumerWidget {
  const BusinessSettingsCategoryView({
    super.key,
    required this.category,
    required this.developerMode,
  });

  final BusinessSettingsCategory category;
  final bool developerMode;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return _BusinessSettingsSurface(
      title: category.label(context.appLocalizations),
      children: _sectionsFor(context, ref, category, developerMode),
    );
  }
}

class _BusinessSettingsSurface extends StatelessWidget {
  const _BusinessSettingsSurface({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: SurfaceLevel.page.colorOf(context.colorScheme),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _BusinessSettingsHeader(title: title),
          Expanded(
            child: ListView(
              padding: EdgeInsets.fromLTRB(
                TjSpace.sm,
                10,
                TjSpace.sm,
                context.bottomInset + TjSpace.xxl,
              ),
              children: _spaced(children, 10),
            ),
          ),
        ],
      ),
    );
  }
}

class _BusinessSettingsHeader extends StatelessWidget {
  const _BusinessSettingsHeader({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    final canPop = Navigator.maybeOf(context)?.canPop() ?? false;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        TjSpace.sm,
        MediaQuery.paddingOf(context).top + 18,
        TjSpace.sm,
        6,
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 40),
        child: Row(
          children: [
            if (canPop) ...[
              const _BusinessSettingsBackButton(),
              const SizedBox(width: 10),
            ],
            Expanded(
              child: Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyle.custom(
                  context,
                  size: 17,
                  leading: 22,
                  weight: FontWeight.w600,
                ).copyWith(color: context.colorScheme.onSurface),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BusinessSettingsBackButton extends StatelessWidget {
  const _BusinessSettingsBackButton();

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;
    return SizedBox.square(
      dimension: 36,
      child: DecoratedBox(
        decoration: ShapeDecoration(
          color: context.raisedSurfaceLevel.colorOf(scheme),
          shape: AppShape.all(12),
        ),
        child: IconButton(
          padding: EdgeInsets.zero,
          tooltip: context.appLocalizations.back,
          onPressed: () => context.safeNestedPop(),
          icon: const GlyphIcon(AppGlyphs.arrowBack, size: 20),
        ),
      ),
    );
  }
}

String _themeDisplayNameForSettings(ThemeProps theme, AppLocalizations l10n) {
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

class _BusinessSettingsGroup extends StatelessWidget {
  const _BusinessSettingsGroup({
    required this.title,
    required this.children,
    this.footer,
  });

  final String title;
  final String? footer;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(TjSpace.md, 0, TjSpace.md, 6),
          child: Text(title, style: TjText.caption(context)),
        ),
        TjSection(first: true, gutter: 0, footer: footer, children: children),
      ],
    );
  }
}

List<Widget> _sectionsFor(
  BuildContext context,
  WidgetRef ref,
  BusinessSettingsCategory category,
  bool developerMode,
) => switch (category) {
  BusinessSettingsCategory.general => _generalSections(context, ref),
  BusinessSettingsCategory.network => _networkSections(context, ref),
  BusinessSettingsCategory.update => _updateSections(context, ref),
  BusinessSettingsCategory.advanced => _advancedSections(
    context,
    ref,
    developerMode,
  ),
};

List<Widget> _generalSections(BuildContext context, WidgetRef ref) {
  final l10n = context.appLocalizations;
  final profile = ref.watch(currentProfileProvider);
  final themeLabel = _themeDisplayNameForSettings(
    ref.watch(themeSettingProvider),
    l10n,
  );
  final mobile = context.isMobileView;
  final viewHotKey = ref.watch(getHotKeyActionProvider(HotAction.view));
  final hotKeyLabel = viewHotKey.key == null
      ? l10n.hotkeyNotSet
      : ShortcutLabels.host()
            .parts(viewHotKey.modifiers, viewHotKey.key!)
            .join(' + ');
  final locale = getLocaleForString(
    ref.watch(appSettingProvider.select((state) => state.locale)),
  );
  final localeLabel = switch (locale?.toString()) {
    null => l10n.businessFollowSystem,
    'zh_CN' => l10n.businessToolsSimplifiedChinese,
    _ => locale!.label,
  };
  final minimize = ref.watch(
    appSettingProvider.select((state) => state.minimizeOnExit),
  );
  final minimizeLabel = MacOSStyle.of(context)
      ? minimize
            ? l10n.macosBusinessMinimizeToMenuBar
            : l10n.exit
      : minimize
      ? l10n.businessMinimizeToTray
      : l10n.exit;
  return [
    _BusinessSettingsGroup(
      title: l10n.businessToolsAppearanceLanguage,
      children: [
        if (!mobile)
          TjRow.nav(
            leading: const GlyphIcon(AppGlyphs.paintbrush),
            title: l10n.businessPersonalizationTitle,
            value: themeLabel,
            onTap: () =>
                BaseNavigator.push(context, const ThemeView(business: true)),
          ),
        TjRow.nav(
          leading: const GlyphIcon(AppGlyphs.iconTile),
          title: l10n.dashboardCardsTitle,
          subtitle: l10n.adjustDashboardCardsDescription,
          onTap: () =>
              BaseNavigator.push(context, const BusinessDashboardEditPage()),
        ),
        TjRow.nav(
          leading: const GlyphIcon(AppGlyphs.language),
          title: l10n.language,
          value: localeLabel,
          onTap: () => unawaited(_showLanguageSheet(context, ref)),
        ),
      ],
    ),
    _BusinessSettingsGroup(
      title: l10n.businessSettingsReminders,
      children: [
        if (profile != null)
          TjRow.toggle(
            leading: mobile ? const GlyphIcon(AppGlyphs.info) : null,
            title: l10n.profileExpiryNotifications,
            subtitle: l10n.profileExpiryNotificationsDesc,
            value: profile.subscriptionExpiryNotifications,
            onChanged: (value) => ref
                .read(profilesProvider.notifier)
                .updateProfile(
                  profile.id,
                  (state) =>
                      state.copyWith(subscriptionExpiryNotifications: value),
                ),
          ),
      ],
    ),
    if (system.isDesktop)
      _BusinessSettingsGroup(
        title: l10n.businessSettingsStartup,
        children: [
          TjRow.toggle(
            title: l10n.businessAutoLaunchTitle,
            value: ref.watch(
              appSettingProvider.select((state) => state.autoLaunch),
            ),
            onChanged: (value) => ref
                .read(appSettingProvider.notifier)
                .update((state) => state.copyWith(autoLaunch: value)),
          ),
          TjRow.toggle(
            title: l10n.silentLaunch,
            subtitle: l10n.businessSilentLaunchDesc,
            value: ref.watch(
              appSettingProvider.select((state) => state.silentLaunch),
            ),
            onChanged: (value) => ref
                .read(appSettingProvider.notifier)
                .update((state) => state.copyWith(silentLaunch: value)),
          ),
          TjRow.toggle(
            title: l10n.businessAutoRunTitle,
            value: ref.watch(
              appSettingProvider.select((state) => state.autoRun),
            ),
            onChanged: (value) => ref
                .read(appSettingProvider.notifier)
                .update((state) => state.copyWith(autoRun: value)),
          ),
          TjRow.nav(
            title: l10n.businessCloseWindow,
            value: minimizeLabel,
            onTap: () =>
                unawaited(_showCloseWindowSheet(context, ref, minimize)),
          ),
        ],
      ),
    _BusinessSettingsGroup(
      title: l10n.businessSettingsPrivacy,
      footer: l10n.antiLeakModeBusinessNote,
      children: [
        TjRow.toggle(
          leading: mobile ? const GlyphIcon(AppGlyphs.vpn) : null,
          title: l10n.antiLeakMode,
          subtitle: system.isDesktop
              ? l10n.antiLeakModeBusinessDescDesktop
              : l10n.antiLeakModeBusinessDesc,
          subtitleMaxLines: 3,
          value: ref.watch(
            networkSettingProvider.select((state) => state.antiLeakMode),
          ),
          onChanged: (value) => ref
              .read(networkSettingProvider.notifier)
              .update((state) => state.copyWith(antiLeakMode: value)),
        ),
        TjRow.toggle(
          leading: mobile ? const GlyphIcon(AppGlyphs.dataUsage) : null,
          title: l10n.healthTelemetryTitle,
          subtitle: l10n.healthTelemetryBusinessDesc,
          value: ref.watch(
            healthServiceProvider.select((state) => state.enabled),
          ),
          onChanged: (value) =>
              ref.read(healthServiceProvider.notifier).setEnabled(value),
        ),
      ],
    ),
    _BusinessSettingsGroup(
      title: l10n.businessToolsGeneral,
      children: [
        if (system.isDesktop)
          TjRow.nav(
            title: l10n.hotkeyManagement,
            value: hotKeyLabel,
            onTap: () => _openBody(
              context,
              l10n.hotkeyManagement,
              const HotKeyView(business: true),
            ),
          ),
        TjRow.nav(
          leading: mobile ? const GlyphIcon(AppGlyphs.target) : null,
          title: l10n.serviceManage,
          onTap: () => BaseNavigator.push(context, const ServiceManageView()),
        ),
        TjRow.nav(
          leading: mobile ? const GlyphIcon(AppGlyphs.link) : null,
          title: l10n.businessOnDemandConnection,
          subtitle: l10n.businessOnDemandConnectionDesc,
          onTap: () => _openBody(
            context,
            l10n.businessOnDemandConnection,
            const OnDemandView(business: true),
          ),
        ),
      ],
    ),
  ];
}

List<Widget> _networkSections(BuildContext context, WidgetRef ref) {
  final l10n = context.appLocalizations;
  final isDesktop = system.isDesktop;
  final isAndroid = system.isAndroid;
  final profile = ref.watch(currentProfileProvider);
  return [
    if (isDesktop) const _BusinessTakeoverSection(),
    if (isAndroid)
      _BusinessSettingsGroup(
        title: l10n.businessVpn,
        children: [const AlwaysOnVpnRow()],
      ),
    _BusinessSettingsGroup(
      title: l10n.network,
      children: [
        TjRow.toggle(
          title: 'IPv6',
          value: ref.watch(vpnSettingProvider.select((state) => state.ipv6)),
          onChanged: (value) => ref
              .read(vpnSettingProvider.notifier)
              .update((state) => state.copyWith(ipv6: value)),
        ),
        TjRow.toggle(
          title: l10n.businessToolsLocalDirect,
          subtitle: l10n.businessLocalDirectDesc,
          value: ref.watch(
            networkSettingProvider.select((state) => state.bypassPrivateRoute),
          ),
          onChanged: (value) => ref
              .read(networkSettingProvider.notifier)
              .update((state) => state.copyWith(bypassPrivateRoute: value)),
        ),
        TjRow.toggle(
          title: l10n.backgroundResidentialCheck,
          subtitle: l10n.businessResidentialCheckDesc,
          value: ref.watch(
            appSettingProvider.select(
              (state) => state.backgroundResidentialCheck,
            ),
          ),
          onChanged: (value) => ref
              .read(appSettingProvider.notifier)
              .update(
                (state) => state.copyWith(backgroundResidentialCheck: value),
              ),
        ),
      ],
    ),
    if (profile != null && isTianjiSubscriptionProfile(profile))
      _TianjiLineSection(profile: profile, onlyWhenBackup: true),
  ];
}

List<Widget> _updateSections(BuildContext context, WidgetRef ref) {
  final l10n = context.appLocalizations;
  final profile = ref.watch(currentProfileProvider);
  final serverHours = profile != null && isTianjiSubscriptionProfile(profile)
      ? ref.watch(subscriptionUpdateIntervalProvider(profile.id)).value
      : null;
  final duration = profile?.autoUpdateDuration ?? defaultUpdateDuration;
  final intervalLabel = serverHours != null
      ? l10n.tianjiSubscriptionUpdateInterval(serverHours)
      : switch (duration.inHours) {
          1 => l10n.businessUpdateHour1,
          6 => l10n.businessUpdateHour6,
          12 => l10n.businessUpdateHour12,
          _ => l10n.businessUpdateDaily,
        };
  return [
    TjSection(
      first: true,
      gutter: 0,
      children: [
        TjRow.toggle(
          title: l10n.betaChannel,
          subtitle: l10n.betaChannelDesc,
          value: ref.watch(
            appSettingProvider.select(
              (state) => state.updateChannel == UpdateChannel.beta,
            ),
          ),
          onChanged: (value) => _changeUpdateChannel(context, ref, value),
        ),
        TjRow.toggle(
          title: l10n.autoCheckUpdate,
          value: ref.watch(
            appSettingProvider.select((state) => state.autoCheckUpdate),
          ),
          onChanged: (value) => ref
              .read(appSettingProvider.notifier)
              .update((state) => state.copyWith(autoCheckUpdate: value)),
        ),
        const _BusinessVersionRow(),
      ],
    ),
    TjSection(
      first: true,
      gutter: 0,
      children: [
        if (profile != null)
          TjRow.toggle(
            title: l10n.businessSubscriptionAutoUpdate,
            subtitle: intervalLabel,
            value: profile.autoUpdate,
            onChanged: (value) => ref
                .read(profilesProvider.notifier)
                .updateProfile(
                  profile.id,
                  (state) => state.copyWith(autoUpdate: value),
                ),
          ),
        TjRow.nav(
          title: l10n.about,
          onTap: () => BaseNavigator.push(
            context,
            const AboutView(business: true, showCheckUpdate: false),
          ),
        ),
      ],
    ),
  ];
}

class _TianjiLineSection extends ConsumerWidget {
  const _TianjiLineSection({
    required this.profile,
    this.onlyWhenBackup = false,
  });

  final Profile profile;
  final bool onlyWhenBackup;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.appLocalizations;
    final activeSince = ref
        .watch(tianjiIpNodesActiveSinceProvider(profile.id))
        .value;
    final ipLine = activeSince != null;
    if (onlyWhenBackup && !ipLine) {
      return const SizedBox.shrink();
    }
    return _BusinessSettingsGroup(
      title: l10n.tianjiBackupLineGroup,
      children: [
        TjRow.value(
          title: l10n.tianjiCurrentLine,
          value: ipLine ? l10n.tianjiBackupLineActive : l10n.tianjiLineRegular,
        ),
        if (ipLine)
          TjRow(
            title: l10n.tianjiSwitchToRegularLine,
            trailing: Text(
              l10n.tianjiSwitchBackAction,
              style: TjText.footnoteStrong(
                context,
              ).copyWith(color: accentInkOf(context.colorScheme)),
            ),
            onTap: () async {
              final switched = await ref
                  .read(profilesActionProvider.notifier)
                  .switchBackToRegularLine();
              if (switched) {
                ref.invalidate(tianjiIpNodesActiveSinceProvider(profile.id));
              }
            },
          ),
      ],
    );
  }
}

class _BusinessVersionRow extends ConsumerWidget {
  const _BusinessVersionRow();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.appLocalizations;
    final loading = ref.watch(loadingProvider(LoadingTag.checkUpdate));
    final versionLabel = businessVersionLabel(
      globalState.packageInfo.version,
      isPreview: globalState.isPreview,
      previewBuild: globalState.previewBuild,
    );
    return TjRow(
      title: l10n.businessVersion,
      subtitle: versionLabel,
      subtitleMaxLines: 1,
      trailing: _CheckUpdatePill(
        label: l10n.checkUpdate,
        loading: loading,
        onPressed: () => _checkForUpdate(context, ref),
      ),
    );
  }
}

class _CheckUpdatePill extends StatelessWidget {
  const _CheckUpdatePill({
    required this.label,
    required this.loading,
    required this.onPressed,
  });

  final String label;
  final bool loading;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;
    final foreground = accentInkOf(scheme);
    final style = TjText.footnoteStrong(context).copyWith(color: foreground);
    final shape = AppShape.all(AppCorner.full);
    return SizedBox(
      height: 30,
      child: DecoratedBox(
        decoration: ShapeDecoration(shape: shape),
        child: PressSurface(
          fill: SurfaceLevel.inset.colorOf(scheme),
          shape: shape,
          foreground: foreground,
          textStyle: style,
          padding: const EdgeInsets.symmetric(horizontal: TjSpace.sm),
          onPressed: loading ? null : onPressed,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Visibility(
                visible: !loading,
                maintainSize: true,
                maintainAnimation: true,
                maintainState: true,
                child: Text(label, maxLines: 1, style: style),
              ),
              if (loading)
                BusyIcon(phase: BusyPhase.busy, size: 16, color: foreground),
            ],
          ),
        ),
      ),
    );
  }
}

Future<void> _changeUpdateChannel(
  BuildContext context,
  WidgetRef ref,
  bool joinBeta,
) async {
  if (joinBeta) {
    final accepted = await dialogs.showMessage(
      context: context,
      title: context.appLocalizations.betaChannelConfirmTitle,
      message: TextSpan(text: context.appLocalizations.betaChannelConfirmDesc),
    );
    if (accepted != true) return;
  }
  ref
      .read(appSettingProvider.notifier)
      .update(
        (state) => state.copyWith(
          updateChannel: joinBeta ? UpdateChannel.beta : UpdateChannel.stable,
        ),
      );
  try {
    final release = await request.checkForUpdate();
    await ref
        .read(commonActionProvider.notifier)
        .checkUpdateResultHandle(data: release);
  } catch (error) {
    commonPrint.log(
      'update channel check failed: ${compactError(error)}',
      logLevel: LogLevel.warning,
    );
  }
}

Future<void> _checkForUpdate(BuildContext context, WidgetRef ref) async {
  if (ref.read(loadingProvider(LoadingTag.checkUpdate))) {
    return;
  }
  final commonAction = ref.read(commonActionProvider.notifier);
  final result = await globalState.loadingRun(
    () async => (release: await request.checkForUpdate()),
    title: context.appLocalizations.checkUpdate,
    tag: LoadingTag.checkUpdate,
  );
  if (result == null) {
    return;
  }
  ref.read(updateCheckResultProvider.notifier).record(result.release == null);
  unawaited(
    commonAction.checkUpdateResultHandle(data: result.release, isUser: true),
  );
}

List<Widget> _advancedSections(
  BuildContext context,
  WidgetRef ref,
  bool developerMode,
) {
  final l10n = context.appLocalizations;
  final mobile = context.isMobileView;
  final profile = ref.watch(currentProfileProvider);
  final timeout = ref.watch(
    appSettingProvider.select((state) => state.delayTestTimeout),
  );
  final testUrl = ref.watch(
    patchClashConfigProvider.select((state) => state.testUrl),
  );
  final mixedPort = ref.watch(
    patchClashConfigProvider.select((state) => state.mixedPort),
  );
  final vpn = ref.watch(vpnSettingProvider);
  final findProcess = ref.watch(
    patchClashConfigProvider.select((state) => state.findProcessMode),
  );
  const gutter = TjSpace.md;
  final timeoutLabel = timeout % 1000 == 0
      ? l10n.secondsCount(timeout ~/ 1000)
      : '$timeout ms';
  final testUrlLabel = testUrl == defaultTestUrl ? l10n.defaultText : testUrl;
  return [
    Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(
        gutter,
        TjSpace.md,
        gutter,
        TjSpace.xs,
      ),
      child: Text(
        l10n.businessAdvancedFootnote,
        style: TjText.footnote(context),
      ),
    ),
    _BusinessSettingsGroup(
      title: l10n.connection,
      children: [
        TjRow.nav(
          title: l10n.businessSettingsTun,
          onTap: () => _openBody(
            context,
            l10n.businessSettingsTun,
            const _TunSettingsView(),
          ),
        ),
        if (system.isDesktop)
          TjRow.nav(
            title: l10n.businessSettingsInboundPorts,
            value: '$mixedPort',
            onTap: () => _openBody(
              context,
              l10n.businessSettingsInboundPorts,
              const _NetworkSettingsView(),
            ),
          ),
        TjRow.nav(
          title: 'DNS',
          onTap: () => BaseNavigator.push(context, const DnsView()),
        ),
        if (profile != null)
          TjRow.nav(
            title: l10n.sniffer,
            onTap: () => BaseNavigator.push(context, SnifferView(profile.id)),
          ),
        TjRow.nav(
          title: l10n.businessSettingsRules,
          onTap: () => _openBody(
            context,
            l10n.businessSettingsRules,
            const _RuleSettingsView(),
          ),
        ),
        if (mitmFeature)
          TjRow.nav(
            title: l10n.mitm,
            onTap: () => _openBody(
              context,
              l10n.mitm,
              MitmView(isAndroid: system.isAndroid, business: true),
            ),
          ),
        TjRow.nav(
          title: l10n.resources,
          onTap: () => BaseNavigator.push(context, const ResourcesView()),
        ),
      ],
    ),
    if (system.isAndroid)
      _BusinessSettingsGroup(
        title: l10n.businessVpn,
        children: [
          TjRow.toggle(
            title: l10n.proxyConnectionTitle,
            value: vpn.enable,
            onChanged: (value) => ref
                .read(vpnSettingProvider.notifier)
                .update((state) => state.copyWith(enable: value)),
          ),
          TjRow.toggle(
            title: l10n.dnsHijacking,
            value: vpn.dnsHijacking,
            onChanged: (value) => ref
                .read(vpnSettingProvider.notifier)
                .update((state) => state.copyWith(dnsHijacking: value)),
          ),
          TjRow.toggle(
            title: l10n.allowBypass,
            value: vpn.allowBypass,
            onChanged: (value) => ref
                .read(vpnSettingProvider.notifier)
                .update((state) => state.copyWith(allowBypass: value)),
          ),
          TjRow.toggle(
            title: l10n.businessSystemProxyHttp,
            value: vpn.systemProxy,
            onChanged: (value) => ref
                .read(vpnSettingProvider.notifier)
                .update((state) => state.copyWith(systemProxy: value)),
          ),
        ],
      ),
    _BusinessSettingsGroup(
      title: l10n.businessSettingsBehavior,
      children: [
        TjRow.nav(
          title: l10n.delayTestTimeout,
          value: timeoutLabel,
          onTap: () => _openBody(
            context,
            l10n.delayTestTimeout,
            const _BusinessDelayTestTimeoutPage(),
          ),
        ),
        TjRow.nav(
          title: l10n.testUrl,
          value: testUrlLabel,
          onTap: () =>
              _openBody(context, l10n.testUrl, const GeneralOverridesView()),
        ),
        TjRow.toggle(
          title: l10n.checkCertificate,
          value: ref.watch(
            appSettingProvider.select((state) => state.checkCertificate),
          ),
          onChanged: (value) => ref
              .read(appSettingProvider.notifier)
              .update((state) => state.copyWith(checkCertificate: value)),
        ),
        TjRow.toggle(
          title: l10n.findProcessMode,
          value: findProcess == FindProcessMode.always,
          onChanged: (value) => ref
              .read(patchClashConfigProvider.notifier)
              .update(
                (state) => state.copyWith(
                  findProcessMode: value
                      ? FindProcessMode.always
                      : FindProcessMode.off,
                ),
              ),
        ),
        TjRow.toggle(
          title: l10n.autoCloseConnections,
          value: ref.watch(
            appSettingProvider.select((state) => state.closeConnections),
          ),
          onChanged: (value) => ref
              .read(appSettingProvider.notifier)
              .update((state) => state.copyWith(closeConnections: value)),
        ),
        TjRow.toggle(
          title: l10n.onlyStatisticsProxy,
          value: ref.watch(
            appSettingProvider.select((state) => state.onlyStatisticsProxy),
          ),
          onChanged: (value) => ref
              .read(appSettingProvider.notifier)
              .update((state) => state.copyWith(onlyStatisticsProxy: value)),
        ),
        TjRow.nav(
          title: l10n.businessSettingsIcons,
          onTap: () => _openBody(
            context,
            l10n.businessSettingsIcons,
            const _IconSettingsView(),
          ),
        ),
      ],
    ),
    if (mobile)
      _BusinessSettingsGroup(
        title: l10n.businessActivity,
        children: [
          TjRow.nav(
            title: l10n.businessToolsRuntimeLogs,
            onTap: () => BaseNavigator.push(context, const LogsView()),
          ),
          TjRow.nav(
            title: l10n.businessToolsConnectionRequests,
            onTap: () => BaseNavigator.push(context, const RequestsView()),
          ),
          TjRow.nav(
            title: l10n.dnsQueries,
            onTap: () => BaseNavigator.push(context, const DnsQueriesView()),
          ),
        ],
      ),
    _BusinessSettingsGroup(
      title: l10n.system,
      children: [
        if (!mobile)
          TjRow.nav(
            title: l10n.businessActivity,
            subtitle: l10n.businessActivityDesc,
            onTap: () => BaseNavigator.push(context, const ActivityView()),
          ),
        if (system.hasHelperService)
          TjRow.nav(
            title: l10n.systemService,
            value: system.hasHelperService
                ? l10n.businessInstalled
                : l10n.businessNotInstalled,
            onTap: () => _openBody(
              context,
              l10n.systemService,
              const SystemServiceView(),
            ),
          ),
        if (developerMode)
          TjRow.nav(
            title: l10n.developerMode,
            onTap: () => _openBody(
              context,
              l10n.developerMode,
              const DeveloperView(business: true),
            ),
          ),
        TjRow.nav(
          title: l10n.advancedConfig,
          onTap: () => _openBody(
            context,
            l10n.advancedConfig,
            const GeneralView(advancedOnly: true),
          ),
        ),
      ],
    ),
  ];
}

class _BusinessDelayTestTimeoutPage extends StatelessWidget {
  const _BusinessDelayTestTimeoutPage();

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: EdgeInsets.only(
        top: context.sectionsTopPadding,
        bottom: context.bottomInset + TjSpace.xxl,
      ),
      children: const [
        TjSection(first: true, children: [DelayTestTimeoutItem()]),
      ],
    );
  }
}

class _BusinessTakeoverSection extends ConsumerWidget {
  const _BusinessTakeoverSection();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.appLocalizations;
    final takeover = ref.watch(desktopTakeoverProvider);
    void select(DesktopTakeover value) =>
        ref.read(systemActionProvider.notifier).setTakeover(value);
    return _BusinessSettingsGroup(
      title: l10n.networkTakeover,
      children: [
        TjRow(
          leading: const GlyphIcon(AppGlyphs.vpn),
          title: l10n.tun,
          subtitle: l10n.businessTunTakeoverRecommended,
          trailing: _BusinessSelectionTrailing(
            selected: takeover == DesktopTakeover.tun,
          ),
          onTap: () => select(DesktopTakeover.tun),
        ),
        TjRow(
          leading: const GlyphIcon(AppGlyphs.wifi),
          title: l10n.systemProxy,
          subtitle: l10n.businessSystemProxyTakeoverDesc,
          trailing: _BusinessSelectionTrailing(
            selected: takeover == DesktopTakeover.systemProxy,
          ),
          onTap: () => select(DesktopTakeover.systemProxy),
        ),
      ],
    );
  }
}

class _BusinessSelectionTrailing extends StatelessWidget {
  const _BusinessSelectionTrailing({required this.selected});

  final bool selected;

  @override
  Widget build(BuildContext context) {
    if (selected) {
      return BusinessSelectionBadge(
        outlineColor: context.surfaceLevel.colorOf(context.colorScheme),
      );
    }
    return SizedBox.square(
      dimension: 22,
      child: DecoratedBox(
        decoration: ShapeDecoration(
          shape: AppShape.circle.copyWith(
            side: BorderSide(
              color: context.colorScheme.onSurfaceVariant.withValues(
                alpha: 0.55,
              ),
              width: 2,
            ),
          ),
        ),
      ),
    );
  }
}
