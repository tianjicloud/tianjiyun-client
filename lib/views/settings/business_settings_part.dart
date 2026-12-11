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
    BusinessSettingsCategory.update => AppGlyphs.cloudSync,
    BusinessSettingsCategory.advanced => AppGlyphs.wrench,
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
        TjPageHeader(title: l10n.settings),
        Expanded(
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: TjSpace.pageGutter(context),
            ),
            child: Row(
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
                      TjSection(
                        first: true,
                        gutter: 0,
                        children: [
                          for (final category
                              in BusinessSettingsCategory.values)
                            TjRow.check(
                              leading: GlyphIcon(category.glyph),
                              title: category.label(l10n),
                              selected: category == selected,
                              onTap: () => ref
                                  .read(macOSSettingsSelectionProvider.notifier)
                                  .select(category.name),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: TjSpace.lg),
                Expanded(
                  child: Align(
                    alignment: AlignmentDirectional.topStart,
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 720),
                      child: TjSectionColumn(
                        child: ListView(
                          padding: EdgeInsets.only(
                            top: TjSpace.xs,
                            bottom: context.bottomInset + TjSpace.xxl,
                          ),
                          children: _sectionsFor(
                            context,
                            ref,
                            selected,
                            developerMode,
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
      ],
    );
  }
}

class BusinessSettingsMobileView extends ConsumerWidget {
  const BusinessSettingsMobileView({super.key, required this.developerMode});

  final bool developerMode;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.appLocalizations;
    return _BusinessSettingsSurface(
      title: l10n.settings,
      children: [
        TjSection(
          first: true,
          children: [
            TjRow.nav(
              leading: const GlyphIcon(AppGlyphs.paintbrush),
              title: l10n.businessPersonalizationTitle,
              onTap: () =>
                  BaseNavigator.push(context, const ThemeView(business: true)),
            ),
          ],
        ),
        TjSection(
          children: [
            for (final category in BusinessSettingsCategory.values)
              TjRow.nav(
                leading: GlyphIcon(category.glyph),
                title: category.label(l10n),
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
          TjPageHeader(title: title),
          Expanded(
            child: ListView(
              padding: EdgeInsets.only(
                bottom: context.bottomInset + TjSpace.xxl,
              ),
              children: children,
            ),
          ),
        ],
      ),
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
  final themeMode = ref.watch(
    themeSettingProvider.select((state) => state.themeMode),
  );
  final themeLabel = switch (themeMode) {
    ThemeMode.system => l10n.businessFollowSystem,
    ThemeMode.light => l10n.light,
    ThemeMode.dark => l10n.dark,
  };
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
    TjSection(
      first: true,
      title: l10n.businessToolsAppearanceLanguage,
      children: [
        if (!context.isMobileView)
          TjRow.nav(
            leading: const GlyphIcon(AppGlyphs.paintbrush),
            title: l10n.businessPersonalizationTitle,
            value: themeLabel,
            onTap: () =>
                BaseNavigator.push(context, const ThemeView(business: true)),
          ),
        TjRow.nav(
          leading: const GlyphIcon(AppGlyphs.dashboard),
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
    TjSection(
      title: l10n.businessSettingsReminders,
      children: [
        if (profile != null)
          TjRow.toggle(
            leading: const GlyphIcon(AppGlyphs.clock),
            title: l10n.profileExpiryNotifications,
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
    TjSection(
      title: l10n.businessSettingsPrivacy,
      footer: l10n.antiLeakModeBoundaryNote,
      children: [
        TjRow.toggle(
          leading: const GlyphIcon(AppGlyphs.lock),
          title: l10n.antiLeakMode,
          subtitle: l10n.antiLeakModeDesc,
          subtitleMaxLines: 3,
          value: ref.watch(
            networkSettingProvider.select((state) => state.antiLeakMode),
          ),
          onChanged: (value) => ref
              .read(networkSettingProvider.notifier)
              .update((state) => state.copyWith(antiLeakMode: value)),
        ),
        TjRow.toggle(
          leading: const GlyphIcon(AppGlyphs.dataUsage),
          title: l10n.healthTelemetryTitle,
          subtitle: l10n.healthTelemetryDescription,
          value: ref.watch(
            healthServiceProvider.select((state) => state.enabled),
          ),
          onChanged: (value) =>
              ref.read(healthServiceProvider.notifier).setEnabled(value),
        ),
      ],
    ),
    if (system.isDesktop)
      TjSection(
        title: l10n.businessSettingsStartup,
        children: [
          TjRow.toggle(
            title: l10n.businessAutoLaunchTitle,
            subtitle: MacOSStyle.of(context)
                ? l10n.macosBusinessAutoLaunchDesc
                : l10n.businessAutoLaunchDesc,
            value: ref.watch(
              appSettingProvider.select((state) => state.autoLaunch),
            ),
            onChanged: (value) => ref
                .read(appSettingProvider.notifier)
                .update((state) => state.copyWith(autoLaunch: value)),
          ),
          TjRow.toggle(
            title: l10n.silentLaunch,
            value: ref.watch(
              appSettingProvider.select((state) => state.silentLaunch),
            ),
            onChanged: (value) => ref
                .read(appSettingProvider.notifier)
                .update((state) => state.copyWith(silentLaunch: value)),
          ),
          TjRow.toggle(
            title: l10n.businessAutoRunTitle,
            subtitle: l10n.businessAutoRunDesc,
            value: ref.watch(
              appSettingProvider.select((state) => state.autoRun),
            ),
            onChanged: (value) => ref
                .read(appSettingProvider.notifier)
                .update((state) => state.copyWith(autoRun: value)),
          ),
          TjRow.toggle(
            title: l10n.businessCloseWindow,
            subtitle: minimizeLabel,
            value: minimize,
            onChanged: (value) => ref
                .read(appSettingProvider.notifier)
                .update((state) => state.copyWith(minimizeOnExit: value)),
          ),
        ],
      ),
    TjSection(
      title: l10n.businessToolsGeneral,
      children: [
        if (system.isDesktop)
          TjRow.nav(
            leading: const GlyphIcon(AppGlyphs.keyboard),
            title: l10n.hotkeyManagement,
            onTap: () => _openBody(
              context,
              l10n.hotkeyManagement,
              const HotKeyView(business: true),
            ),
          ),
        TjRow.nav(
          leading: const GlyphIcon(AppGlyphs.sliders),
          title: l10n.serviceManage,
          onTap: () => BaseNavigator.push(context, const ServiceManageView()),
        ),
        TjRow.nav(
          leading: const GlyphIcon(AppGlyphs.wifi),
          title: l10n.businessOnDemandConnection,
          onTap: () => _openBody(
            context,
            l10n.businessOnDemandConnection,
            const OnDemandView(business: true),
          ),
        ),
        if (kTianjiCloudBackupEnabled)
          TjRow.nav(
            leading: const GlyphIcon(AppGlyphs.cloudSync),
            title: l10n.backupAndRestore,
            onTap: () => _openBody(
              context,
              l10n.backupAndRestore,
              const BackupAndRestore(business: true),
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
      TjSection(
        first: !isDesktop,
        title: l10n.businessVpn,
        children: [const AlwaysOnVpnRow()],
      ),
    TjSection(
      title: l10n.network,
      first: !isDesktop && !isAndroid,
      children: [
        TjRow.toggle(
          leading: const GlyphIcon(AppGlyphs.vpn),
          title: 'IPv6',
          subtitle: l10n.ipv6Desc,
          value: ref.watch(vpnSettingProvider.select((state) => state.ipv6)),
          onChanged: (value) => ref
              .read(vpnSettingProvider.notifier)
              .update((state) => state.copyWith(ipv6: value)),
        ),
        TjRow.toggle(
          leading: const GlyphIcon(AppGlyphs.wifi),
          title: l10n.businessToolsLocalDirect,
          value: ref.watch(
            networkSettingProvider.select((state) => state.bypassPrivateRoute),
          ),
          onChanged: (value) => ref
              .read(networkSettingProvider.notifier)
              .update((state) => state.copyWith(bypassPrivateRoute: value)),
        ),
        TjRow.toggle(
          leading: const GlyphIcon(AppGlyphs.residential),
          title: l10n.backgroundResidentialCheck,
          subtitle: l10n.backgroundResidentialCheckDescription,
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
      title: context.isMobileView ? null : l10n.businessSettingsAboutAndUpdate,
      children: [
        TjRow.toggle(
          leading: const GlyphIcon(AppGlyphs.refresh),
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
          leading: const GlyphIcon(AppGlyphs.refresh),
          title: l10n.autoCheckUpdate,
          value: ref.watch(
            appSettingProvider.select((state) => state.autoCheckUpdate),
          ),
          onChanged: (value) => ref
              .read(appSettingProvider.notifier)
              .update((state) => state.copyWith(autoCheckUpdate: value)),
        ),
        const _BusinessVersionRow(),
        if (profile != null)
          TjRow.toggle(
            leading: const GlyphIcon(AppGlyphs.sync),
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
          leading: const GlyphIcon(AppGlyphs.info),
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
    final region = tianjiIpNodesEntries.firstOrNull?.region ?? '';
    return TjSection(
      title: l10n.tianjiLineTitle,
      children: [
        TjRow.value(
          leading: const GlyphIcon(AppGlyphs.link),
          title: l10n.tianjiCurrentLine,
          value: ipLine ? l10n.tianjiLineIp(region) : l10n.tianjiLineRegular,
        ),
        if (ipLine)
          TjRow.nav(
            leading: const GlyphIcon(AppGlyphs.arrowBack),
            title: l10n.tianjiSwitchToRegularLine,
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
    return TjRow(
      leading: const GlyphIcon(AppGlyphs.info),
      title: l10n.businessVersion,
      subtitle: l10n.businessClientVersionDesc,
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 220),
            child: Text(
              installedVersionLabel(
                globalState.packageInfo.version,
                isPreview: globalState.isPreview,
                previewBuild: globalState.previewBuild,
                previewLabel: l10n.preview,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TjText.footnote(context),
            ),
          ),
          const SizedBox(width: TjSpace.xs),
          SizedBox(
            width: 120,
            child: TjButton.plain(
              label: l10n.checkUpdate,
              size: TjButtonSize.small,
              busy: loading,
              onPressed: loading ? null : () => _checkForUpdate(context, ref),
            ),
          ),
        ],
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
  final vpn = ref.watch(vpnSettingProvider);
  final findProcess = ref.watch(
    patchClashConfigProvider.select((state) => state.findProcessMode),
  );
  final gutter = TjSpace.pageGutter(context) + TjSpace.md;
  return [
    if (mobile)
      Padding(
        padding: EdgeInsetsDirectional.fromSTEB(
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
    TjSection(
      first: true,
      footer: mobile ? null : l10n.businessAdvancedFootnote,
      title: l10n.connection,
      children: [
        TjRow.nav(
          leading: const GlyphIcon(AppGlyphs.vpn),
          title: l10n.businessSettingsTun,
          onTap: () => _openBody(
            context,
            l10n.businessSettingsTun,
            const _TunSettingsView(),
          ),
        ),
        if (system.isDesktop)
          TjRow.nav(
            leading: const GlyphIcon(AppGlyphs.importFile),
            title: l10n.businessSettingsInboundPorts,
            onTap: () => _openBody(
              context,
              l10n.businessSettingsInboundPorts,
              const _NetworkSettingsView(),
            ),
          ),
        TjRow.nav(
          leading: const GlyphIcon(AppGlyphs.dns),
          title: 'DNS',
          onTap: () => BaseNavigator.push(context, const DnsView()),
        ),
        if (profile != null)
          TjRow.nav(
            leading: const GlyphIcon(AppGlyphs.target),
            title: l10n.sniffer,
            onTap: () => BaseNavigator.push(context, SnifferView(profile.id)),
          ),
        TjRow.nav(
          leading: const GlyphIcon(AppGlyphs.rules),
          title: l10n.businessSettingsRules,
          onTap: () => _openBody(
            context,
            l10n.businessSettingsRules,
            const _RuleSettingsView(),
          ),
        ),
        if (mitmFeature)
          TjRow.nav(
            leading: const GlyphIcon(AppGlyphs.lockOpen),
            title: l10n.mitm,
            onTap: () => _openBody(
              context,
              l10n.mitm,
              MitmView(isAndroid: system.isAndroid, business: true),
            ),
          ),
        TjRow.nav(
          leading: const GlyphIcon(AppGlyphs.resources),
          title: l10n.resources,
          onTap: () => BaseNavigator.push(context, const ResourcesView()),
        ),
      ],
    ),
    if (system.isAndroid)
      TjSection(
        title: l10n.businessVpn,
        children: [
          TjRow.toggle(
            leading: const GlyphIcon(AppGlyphs.vpn),
            title: l10n.proxyConnectionTitle,
            subtitle: vpn.enable
                ? l10n.proxyConnectionEnabledDesc
                : l10n.proxyConnectionDisabledDesc,
            value: vpn.enable,
            onChanged: (value) => ref
                .read(vpnSettingProvider.notifier)
                .update((state) => state.copyWith(enable: value)),
          ),
          TjRow.toggle(
            title: l10n.dnsHijacking,
            subtitle: l10n.dnsHijackDesc,
            value: vpn.dnsHijacking,
            onChanged: (value) => ref
                .read(vpnSettingProvider.notifier)
                .update((state) => state.copyWith(dnsHijacking: value)),
          ),
          TjRow.toggle(
            title: l10n.allowBypass,
            subtitle: l10n.businessAllowBypassDescription,
            value: vpn.allowBypass,
            onChanged: (value) => ref
                .read(vpnSettingProvider.notifier)
                .update((state) => state.copyWith(allowBypass: value)),
          ),
          TjRow.toggle(
            title: l10n.businessSystemProxyHttp,
            subtitle: l10n.businessSystemProxyDescription,
            value: vpn.systemProxy,
            onChanged: (value) => ref
                .read(vpnSettingProvider.notifier)
                .update((state) => state.copyWith(systemProxy: value)),
          ),
        ],
      ),
    TjSection(
      title: l10n.businessSettingsBehavior,
      children: [
        TjRow.nav(
          leading: const GlyphIcon(AppGlyphs.clock),
          title: l10n.delayTestTimeout,
          value: '$timeout ms',
          onTap: () => _openBody(
            context,
            l10n.delayTestTimeout,
            const _BusinessDelayTestTimeoutPage(),
          ),
        ),
        TjRow.nav(
          leading: const GlyphIcon(AppGlyphs.link),
          title: l10n.testUrl,
          value: testUrl,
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
          leading: const GlyphIcon(AppGlyphs.iconTile),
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
      TjSection(
        title: l10n.businessActivity,
        children: [
          TjRow.nav(
            leading: const GlyphIcon(AppGlyphs.logs),
            title: l10n.businessToolsRuntimeLogs,
            onTap: () => BaseNavigator.push(context, const LogsView()),
          ),
          TjRow.nav(
            leading: const GlyphIcon(AppGlyphs.requests),
            title: l10n.businessToolsConnectionRequests,
            onTap: () => BaseNavigator.push(context, const RequestsView()),
          ),
          TjRow.nav(
            leading: const GlyphIcon(AppGlyphs.dns),
            title: l10n.dnsQueries,
            onTap: () => BaseNavigator.push(context, const DnsQueriesView()),
          ),
        ],
      ),
    TjSection(
      title: l10n.system,
      children: [
        if (!mobile)
          TjRow.nav(
            leading: const GlyphIcon(AppGlyphs.requests),
            title: l10n.businessActivity,
            onTap: () => BaseNavigator.push(context, const ActivityView()),
          ),
        if (system.hasHelperService)
          TjRow.nav(
            leading: const GlyphIcon(AppGlyphs.settings),
            title: l10n.systemService,
            onTap: () => _openBody(
              context,
              l10n.systemService,
              const SystemServiceView(),
            ),
          ),
        if (developerMode)
          TjRow.nav(
            leading: const GlyphIcon(AppGlyphs.cpu),
            title: l10n.developerMode,
            onTap: () => _openBody(
              context,
              l10n.developerMode,
              const DeveloperView(business: true),
            ),
          ),
        TjRow.nav(
          leading: const GlyphIcon(AppGlyphs.wrench),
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
    return TjSection(
      first: true,
      title: l10n.networkTakeover,
      children: [
        TjRow.check(
          leading: const GlyphIcon(AppGlyphs.wifi),
          title: l10n.systemProxy,
          subtitle: l10n.businessSystemProxyDescription,
          selected: takeover == DesktopTakeover.systemProxy,
          onTap: () => select(DesktopTakeover.systemProxy),
        ),
        TjRow.check(
          leading: const GlyphIcon(AppGlyphs.vpn),
          title: l10n.tun,
          subtitle: system.hasHelperService
              ? l10n.businessTunTakeoverDescription
              : l10n.businessTunCaption,
          selected: takeover == DesktopTakeover.tun,
          onTap: () => select(DesktopTakeover.tun),
        ),
      ],
    );
  }
}
