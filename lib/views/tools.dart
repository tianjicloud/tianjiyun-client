import 'dart:async';

import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/common/residential.dart';
import 'package:fl_clash/core/traffic/auth.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/features/form/form.dart';
import 'package:fl_clash/l10n/l10n.dart';
import 'package:fl_clash/models/models.dart';
import 'package:fl_clash/providers/providers.dart';
import 'package:fl_clash/state.dart';
import 'package:fl_clash/ui/icons/icons.dart';
import 'package:fl_clash/ui/tj/tj.dart';
import 'package:fl_clash/views/about.dart';
import 'package:fl_clash/views/activity/activity_view.dart';
import 'package:fl_clash/views/access.dart';
import 'package:fl_clash/views/backup_and_restore.dart';
import 'package:fl_clash/views/dashboard/business_dashboard_edit_page.dart';
import 'package:fl_clash/views/config/dns.dart';
import 'package:fl_clash/views/config/filters.dart';
import 'package:fl_clash/views/config/general.dart';
import 'package:fl_clash/views/config/icon_sets.dart';
import 'package:fl_clash/views/config/mitm.dart';
import 'package:fl_clash/views/config/network.dart';
import 'package:fl_clash/views/config/on_demand.dart';
import 'package:fl_clash/views/config/providers.dart';
import 'package:fl_clash/views/config/rules.dart';
import 'package:fl_clash/views/config/scripts.dart';
import 'package:fl_clash/views/config/sniffer.dart';
import 'package:fl_clash/views/config/tun.dart';
import 'package:fl_clash/views/connection/requests.dart';
import 'package:fl_clash/views/dns_queries.dart';
import 'package:fl_clash/views/resources.dart';
import 'package:fl_clash/views/proxies/custom_routing/custom_routing_view.dart';
import 'package:fl_clash/views/system_service.dart';
import 'package:fl_clash/views/config/user_agents.dart';
import 'package:fl_clash/views/dashboard/widgets/service_status.dart';
import 'package:fl_clash/views/hotkey.dart';
import 'package:fl_clash/views/log_records.dart';
import 'package:fl_clash/views/log_upload.dart';
import 'package:fl_clash/views/logs.dart';
import 'package:fl_clash/views/profiles/custom/custom_proxies.dart';
import 'package:fl_clash/widgets/widgets.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'config/advanced.dart';
import 'developer.dart';
import 'theme.dart';

part 'settings/business_settings_part.dart';

class ToolsView extends ConsumerStatefulWidget {
  const ToolsView({super.key});

  @override
  ConsumerState<ToolsView> createState() => _ToolViewState();
}

class _ToolViewState extends ConsumerState<ToolsView> {
  Widget _buildNavigationMenuItem(NavigationItem navigationItem) {
    return ListItem.open(
      leading: GlyphIcon(navigationItem.glyph),
      title: Text(navigationItem.label.label),
      widget: navigationItem.builder(context),
      forceFull: navigationItem.modes.contains(NavigationItemMode.moreFull),
    );
  }

  Widget _getOtherList(bool enableDeveloperMode) {
    return generateSection(
      title: context.appLocalizations.other,
      items: [
        ListItem(
          leading: const GlyphIcon(AppGlyphs.upload),
          title: Text(context.appLocalizations.logUploadFeedbackTitle),
          onTap: () => showLogUploadSheet(context: context, ref: ref),
        ),
        ListItem.open(
          leading: const GlyphIcon(AppGlyphs.logs),
          title: Text(context.appLocalizations.logUploadRecords),
          widget: const LogRecordsView(),
        ),
        if (enableDeveloperMode) const _DeveloperItem(),
        if (system.hasHelperService) const _SystemServiceItem(),
        const _InfoItem(),
      ],
    );
  }

  Widget _getSettingList() {
    return generateSection(
      title: context.appLocalizations.settings,
      items: [
        const _LocaleItem(),
        const _ThemeItem(),
        if (system.isDesktop) const _HotkeyItem(),
        if (system.isAndroid) const _AccessItem(),
        const _AppProxyItem(),
        if (kTianjiCloudBackupEnabled) const _BackupItem(),
        const _AdvancedConfigItem(),
        const _GeneralItem(),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final developerMode = ref.watch(
      appSettingProvider.select((state) => state.developerMode),
    );
    final business = isTianjiSubscriptionProfile(
      ref.watch(currentProfileProvider),
    );
    final isMobile = ref.watch(isMobileViewProvider);
    if (business && isMobile) {
      return BusinessSettingsMobileView(developerMode: developerMode);
    }
    final items = [
      Consumer(
        builder: (_, ref, _) {
          final state = ref.watch(moreToolsSelectorStateProvider);
          if (state.navigationItems.isEmpty) {
            return Container();
          }
          return generateSection(
            items: state.navigationItems.map(_buildNavigationMenuItem),
          );
        },
      ),
      _getSettingList(),
      _getOtherList(developerMode),
    ];
    if (business && !isMobile) {
      return BusinessSettingsDesktopView(developerMode: developerMode);
    }
    return Scaffold(
      title: business && !isMobile
          ? context.appLocalizations.settings
          : context.appLocalizations.tools,
      body: LayoutBuilder(
        builder: (context, constraints) {
          final list = PrismListView(
            key: toolsStoreKey,
            itemCount: items.length,
            itemBuilder: (_, index) => items[index],
            padding: EdgeInsets.only(
              left: business && !isMobile ? 24 : 16,
              right: business && !isMobile ? 24 : 16,
              top: context.sectionsTopPadding,
              bottom: 20 + context.bottomInset,
            ),
          );
          if (!business || isMobile) {
            return list;
          }
          return Align(
            alignment: AlignmentDirectional.topCenter,
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: constraints.maxWidth.clamp(0, 1040).toDouble(),
              ),
              child: list,
            ),
          );
        },
      ),
    );
  }
}

class BusinessMobileSettingsView extends ConsumerWidget {
  const BusinessMobileSettingsView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final developerMode = ref.watch(
      appSettingProvider.select((state) => state.developerMode),
    );
    return BusinessSettingsMobileView(developerMode: developerMode);
  }
}

class _RuleSettingsView extends ConsumerWidget {
  const _RuleSettingsView();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.appLocalizations;
    final rules = ref.watch(globalRulesProvider).value ?? const <Rule>[];
    final scripts = ref.watch(scriptsProvider).value ?? const <Script>[];
    final ruleProviders =
        ref.watch(clashProvidersProvider).value ?? const <ClashProvider>[];
    final filters = ref.watch(
      appSettingProvider.select((state) => state.filters),
    );
    return ListView(
      padding: EdgeInsets.only(
        left: MacOSMetrics.pageMargin(context, fallback: 40),
        right: MacOSMetrics.pageMargin(context, fallback: 40),
        top: context.sectionsTopPadding,
        bottom: context.bottomInset + 20,
      ),
      children: [
        TjSection(
          first: true,
          title: '${l10n.global} ${l10n.addedRules} · ${rules.length}',
          trailing: TjButton.plain(
            label: l10n.add,
            size: TjButtonSize.small,
            icon: const GlyphIcon(AppGlyphs.addCircle),
            onPressed: () async {
              final rule = await showFormSheet<Rule>(
                context: context,
                builder: (_) => const RuleForm(),
              );
              if (rule != null) {
                ref.read(globalRulesProvider.notifier).put(rule);
              }
            },
          ),
          children: [
            for (final rule in rules.take(5)) _RuleSummaryItem(rule: rule),
            if (rules.length > 5)
              TjRow.nav(
                title: '${l10n.viewAll} ${l10n.itemsCount(rules.length)} ›',
                onTap: () => Navigator.of(context).push(
                  MacOSPagedSheetRoute(
                    macOS: MacOSStyle.of(context),
                    reducedMotion: context.disableAnimations,
                    builder: (_) => const AddedRulesView(),
                  ),
                ),
              ),
          ],
        ),
        TjSection(
          title: l10n.businessOverrideSettings,
          children: [
            _BusinessManageRow(
              title: l10n.general,
              page: BaseScaffold(
                title: l10n.general,
                body: const GeneralOverridesView(),
              ),
            ),
          ],
        ),
        TjSection(
          title: l10n.script,
          children: [
            _BusinessManageRow(
              title: l10n.script,
              subtitle: scripts.isEmpty
                  ? null
                  : l10n.itemsCount(scripts.length),
              page: const ScriptsView(),
            ),
          ],
        ),
        TjSection(
          title: l10n.ruleProviders,
          children: [
            _BusinessManageRow(
              title: l10n.ruleProviders,
              subtitle: ruleProviders.isEmpty
                  ? null
                  : l10n.itemsCount(ruleProviders.length),
              page: const ClashProvidersView(),
            ),
          ],
        ),
        TjSection(
          title: l10n.filters,
          children: [
            _BusinessManageRow(
              title: l10n.filters,
              subtitle: filters.isEmpty
                  ? null
                  : l10n.itemsCount(filters.length),
              page: const FiltersView(),
            ),
          ],
        ),
        TjSection(
          title: l10n.other,
          children: [
            _BusinessManageRow(
              title: l10n.proxies,
              page: const CustomProxiesView(),
            ),
          ],
        ),
      ],
    );
  }
}

class _BusinessManageRow extends StatelessWidget {
  const _BusinessManageRow({
    required this.title,
    required this.page,
    this.subtitle,
  });

  final String title;
  final String? subtitle;
  final Widget page;

  @override
  Widget build(BuildContext context) {
    void open() {
      Navigator.of(context).push(
        MacOSPagedSheetRoute(
          macOS: MacOSStyle.of(context),
          reducedMotion: context.disableAnimations,
          builder: (_) => page,
        ),
      );
    }

    return TjRow(
      title: title,
      subtitle: subtitle,
      trailing: TjButton.secondary(
        label: context.appLocalizations.businessManage,
        size: TjButtonSize.small,
        onPressed: open,
      ),
      onTap: open,
    );
  }
}

class _RuleSummaryItem extends StatelessWidget {
  const _RuleSummaryItem({required this.rule});

  final Rule rule;

  @override
  Widget build(BuildContext context) {
    final l10n = context.appLocalizations;
    final type = rule.ruleAction.value;
    final content = rule.content ?? rule.ruleProvider ?? rule.subRule ?? '';
    final target = (rule.ruleTarget ?? '').toUpperCase();
    final colorScheme = context.colorScheme;
    final (background, foreground, label) = switch (target) {
      'DIRECT' => (
        colorScheme.successContainer,
        colorScheme.onSuccessContainer,
        l10n.direct,
      ),
      'REJECT' || 'REJECT-DROP' => (
        colorScheme.errorContainer,
        colorScheme.onErrorContainer,
        l10n.businessIntercept,
      ),
      _ => (
        colorScheme.primaryContainer,
        colorScheme.onPrimaryContainer,
        rule.ruleTarget ?? '',
      ),
    };
    return ListItem(
      title: Row(
        children: [
          DecoratedBox(
            decoration: ShapeDecoration(
              color: colorScheme.surfaceContainerHighest,
              shape: AppShape.sm,
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              child: Text(
                type,
                style: AppTextStyle.caption1
                    .of(context)
                    .toJetBrainsMono
                    .copyWith(color: colorScheme.onSurfaceVariant),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              content,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyle.subheadline.of(context).toJetBrainsMono,
            ),
          ),
        ],
      ),
      trailing: DecoratedBox(
        decoration: ShapeDecoration(color: background, shape: AppShape.full),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          child: Text(
            label,
            style: AppTextStyle.caption1
                .of(context, emphasized: true)
                .copyWith(color: foreground),
          ),
        ),
      ),
    );
  }
}

class _NetworkSettingsView extends ConsumerWidget {
  const _NetworkSettingsView();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.appLocalizations;
    final authentication = ref.watch(
      networkSettingProvider.select((state) => state.authentication.enable),
    );
    final externalController = ref.watch(
      patchClashConfigProvider.select(
        (state) => state.externalController == ExternalControllerStatus.open,
      ),
    );
    return ListView(
      padding: EdgeInsets.only(
        left: MacOSMetrics.pageMargin(context, fallback: 40),
        right: MacOSMetrics.pageMargin(context, fallback: 40),
        top: context.sectionsTopPadding,
        bottom: context.bottomInset + 20,
      ),
      children: [
        TjSection(
          first: true,
          gutter: 0,
          title: l10n.businessLocalPorts,
          children: [
            const PortItem(business: true),
            ConfigToggleItem(
              title: (l) => l.allowLan,
              selector: patchClashConfigProvider.select(
                (state) => state.allowLan,
              ),
              onChanged: (ref, value) => ref
                  .read(patchClashConfigProvider.notifier)
                  .update((state) => state.copyWith(allowLan: value)),
            ),
          ],
        ),
        TjSection(
          gutter: 0,
          title: l10n.systemProxy,
          children: [
            const _BusinessBypassDomainsRow(),
            if (system.isWindows) const LoopbackItem(),
          ],
        ),
        TjSection(
          gutter: 0,
          title: l10n.other,
          children: [
            ConfigToggleItem(
              title: (l) => l.externalController,
              selector: patchClashConfigProvider.select(
                (state) =>
                    state.externalController == ExternalControllerStatus.open,
              ),
              onChanged: (ref, value) => ref
                  .read(patchClashConfigProvider.notifier)
                  .update(
                    (state) => state
                        .copyWith(
                          externalController: value
                              ? ExternalControllerStatus.open
                              : ExternalControllerStatus.close,
                        )
                        .ensureControllerSecret(),
                  ),
            ),
            if (externalController) const ExternalControllerSecretItem(),
            const AuthenticationItem(),
            if (authentication) ...const [
              AuthenticationAccountItem(),
              AuthenticationPasswordItem(),
            ],
          ],
        ),
      ],
    );
  }
}

class _BusinessBypassDomainsRow extends ConsumerWidget {
  const _BusinessBypassDomainsRow();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.appLocalizations;
    final domains = ref.watch(
      networkSettingProvider.select((state) => state.bypassDomain),
    );
    void open() {
      Navigator.of(context)
          .push(
            MacOSPagedSheetRoute(
              macOS: MacOSStyle.of(context),
              reducedMotion: context.disableAnimations,
              builder: (_) => ListEditView(
                title: l10n.bypassDomain,
                description: l10n.bypassDomainDesc,
                items: domains,
                itemMaxLength: TextInputLimits.domain,
                titleBuilder: (item) => Text(item),
              ),
            ),
          )
          .then((result) {
            if (result is List<String>) {
              ref
                  .read(networkSettingProvider.notifier)
                  .update((state) => state.copyWith(bypassDomain: result));
            }
          });
    }

    return ListItem(
      title: Text(l10n.bypassDomain),
      subtitle: domains.isEmpty
          ? Text(l10n.none)
          : Wrap(
              spacing: 6,
              runSpacing: 5,
              children: [
                for (final domain in domains.take(7))
                  DecoratedBox(
                    decoration: ShapeDecoration(
                      color: context.colorScheme.surfaceContainerHighest,
                      shape: AppShape.sm,
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      child: Text(
                        domain,
                        style: AppTextStyle.caption1
                            .of(context)
                            .toJetBrainsMono,
                      ),
                    ),
                  ),
              ],
            ),
      trailing: TjButton.secondary(
        label: '+ ${l10n.add}',
        size: TjButtonSize.small,
        onPressed: open,
      ),
      onTap: open,
    );
  }
}

class _TunSettingsView extends ConsumerWidget {
  const _TunSettingsView();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.appLocalizations;
    final mobile = context.isMobileView;
    final tunEnabled = system.isDesktop
        ? ref.watch(desktopTakeoverProvider) == DesktopTakeover.tun
        : ref.watch(vpnSettingProvider.select((state) => state.enable));
    final authorization = ref.watch(authorizedTunEnableProvider);
    final isUnauthorized =
        system.isDesktop &&
        tunEnabled &&
        authorization != TunAuthorizationState.authorized;
    final isMipsStack = ref.watch(
      patchClashConfigProvider.select(
        (state) => state.tun.stack == TunStack.mips,
      ),
    );
    final customName = ref.watch(
      patchClashConfigProvider.select(
        (state) => state.interfaceNameMode == InterfaceNameMode.custom,
      ),
    );
    final profile = ref.watch(currentProfileProvider);
    final tunOverrideState = ref.watch(
      patchClashConfigProvider.select(
        (state) => (tun: state.tunOverride, keys: state.tunOverrideKeys),
      ),
    );
    final profileTunOverrides = profile == null
        ? null
        : profile.type == ProfileType.custom
        ? profile.overrides.overAppTun(
            tunOverrideState.tun,
            tunOverrideState.keys,
          )
        : ProfileOverrides(
            tun: tunOverrideState.tun,
            tunOverrideKeys: tunOverrideState.keys,
          );
    final excludedRoutes =
        profileTunOverrides?.tunOverrideKeys.contains(
              TunOverrideKey.routeExcludeAddress,
            ) ==
            true
        ? profileTunOverrides!.tun.routeExcludeAddress
        : null;
    final mtuOverride =
        profileTunOverrides?.tunOverrideKeys.contains(TunOverrideKey.mtu) ==
            true
        ? profileTunOverrides!.tun.mtu
        : null;
    final tun = ref.watch(
      patchClashConfigProvider.select((state) => state.tun),
    );
    final tunStartFailed = ref.watch(tunStartFailedProvider);
    final tunStatusLabel = tunEnabled && !tunStartFailed
        ? l10n.enabled
        : l10n.disabled;
    final helperReadiness = system.hasHelperService
        ? ref.watch(systemServiceReadinessProvider)
        : null;
    final serviceStatus = helperReadiness?.when(
      data: (name) => helperServiceStatusForName(name),
      loading: () => null,
      error: (_, _) => HelperServiceStatus.abnormal,
    );
    final serviceLabel = switch (serviceStatus) {
      HelperServiceStatus.running => l10n.systemServiceRunning,
      HelperServiceStatus.notReady => l10n.systemServiceNotInstalled,
      HelperServiceStatus.abnormal => l10n.systemServiceAbnormal,
      null => l10n.loading,
    };
    return ListView(
      padding: EdgeInsets.only(
        left: mobile ? 16 : MacOSMetrics.pageMargin(context, fallback: 40),
        right: mobile ? 16 : MacOSMetrics.pageMargin(context, fallback: 40),
        top: context.sectionsTopPadding,
        bottom: context.bottomInset + 20,
      ),
      children: [
        if (system.hasHelperService) ...[
          PressSurface(
            fill: context.colorScheme.primaryContainer,
            shape: AppShape.all(AppCorner.md),
            onPressed: () => Navigator.of(context).push(
              MacOSPagedSheetRoute(
                macOS: MacOSStyle.of(context),
                reducedMotion: context.disableAnimations,
                builder: (_) => BaseScaffold(
                  title: l10n.systemService,
                  body: const SystemServiceView(),
                ),
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      l10n.businessTunTakeoverDescription,
                      style: TjText.caption(
                        context,
                      ).copyWith(color: context.colorScheme.onPrimaryContainer),
                    ),
                  ),
                  const SizedBox(width: 12),
                  DecoratedBox(
                    decoration: ShapeDecoration(
                      color: context.colorScheme.surface,
                      shape: AppShape.full,
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      child: Text(
                        '${l10n.systemService} · $serviceLabel',
                        style: TjText.caption(context),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
        ],
        Padding(
          padding: const EdgeInsets.only(bottom: 14),
          child: Row(
            children: [
              Expanded(child: Text(l10n.tun, style: TjText.title1(context))),
              SizedBox(
                width: 190,
                child: Align(
                  alignment: AlignmentDirectional.centerEnd,
                  child: Text(tunStatusLabel, style: TjText.body(context)),
                ),
              ),
            ],
          ),
        ),
        _TunUnauthorizedToast(
          key: const ValueKey('tun-unauthorized-slot'),
          active: isUnauthorized,
          onAuthorize: () async {
            try {
              await ref
                  .read(setupActionProvider.notifier)
                  .applyProfile(force: true);
            } catch (error) {
              dialogs.showBanner(error.toString(), level: BannerLevel.error);
            }
          },
        ),
        TjSection(
          first: true,
          gutter: 0,
          title: l10n.businessTunTakeoverMode,
          children: [
            TunStackItem(
              title: (l) => l.businessNetworkStack,
              subtitle: (l) => switch (tun.stack) {
                TunStack.mixed => l.businessTunStackMixedDescription,
                TunStack.system => l.businessTunStackSystemDescription,
                TunStack.gvisor => l.businessTunStackGvisorDescription,
                TunStack.mips => l.businessTunStackMipsDescription,
              },
            ),
            if (system.isDesktop) const InterfaceNameModeItem(),
            if (system.isDesktop && customName) const InterfaceNameItem(),
          ],
        ),
        TjSection(
          gutter: 0,
          children: [
            if (!system.isDesktop)
              ...tunItems(
                isMipsStack: isMipsStack,
                showBypassPrivateRoute: false,
              ),
            if (system.isDesktop) ...[
              ListItem(
                title: Text(l10n.businessTunDevice),
                trailing: Text(
                  tun.device,
                  style: AppTextStyle.footnote.of(context).toJetBrainsMono,
                ),
              ),
              AnimatedSize(
                alignment: Alignment.topCenter,
                duration: context.motionDuration(commonDuration),
                child: mtuOverride == null
                    ? const SizedBox.shrink()
                    : ListItem(
                        title: Text(l10n.businessTunMtu),
                        trailing: Text(
                          '$mtuOverride',
                          style: AppTextStyle.footnote
                              .of(context)
                              .toJetBrainsMono,
                        ),
                      ),
              ),
              AnimatedSize(
                alignment: Alignment.topCenter,
                duration: context.motionDuration(commonDuration),
                child: profile != null && excludedRoutes != null
                    ? ListItem.open(
                        title: Text(l10n.businessTunExcludedRoutes),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              '${excludedRoutes.length} ${l10n.businessTunRouteCount}',
                            ),
                            const SizedBox(width: 4),
                            const DisclosureIndicator(),
                          ],
                        ),
                        widget: TunView(profile.id),
                      )
                    : const SizedBox.shrink(),
              ),
              AnimatedSize(
                alignment: Alignment.topCenter,
                duration: context.motionDuration(commonDuration),
                child: profile != null && excludedRoutes == null
                    ? _BusinessManageRow(
                        title: l10n.businessOverrideSettings,
                        page: TunView(profile.id),
                      )
                    : const SizedBox.shrink(),
              ),
            ],
          ],
        ),
      ],
    );
  }
}

class _IconAndUaSettingsView extends ConsumerWidget {
  const _IconAndUaSettingsView();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.appLocalizations;
    final iconSets = ref.watch(iconSetsProvider).value ?? const <IconSet>[];
    final savedUserAgents = ref.watch(
      appSettingProvider.select((state) => state.userAgents),
    );
    final selectedUserAgent = ref.watch(
      patchClashConfigProvider.select((state) => state.globalUa),
    );
    return ListView(
      padding: EdgeInsets.only(
        left: MacOSMetrics.pageMargin(context, fallback: 40),
        right: MacOSMetrics.pageMargin(context, fallback: 40),
        top: context.sectionsTopPadding,
        bottom: context.bottomInset + 20,
      ),
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 14),
          child: Text(
            l10n.businessSettingsIconsUa,
            style: TjText.title1(context),
          ),
        ),
        TjSection(
          first: true,
          gutter: 0,
          title: l10n.iconSets,
          trailing: TjButton.secondary(
            label: l10n.businessManage,
            size: TjButtonSize.small,
            onPressed: () => BaseNavigator.push(context, const IconSetsView()),
          ),
          children: [
            if (iconSets.isEmpty)
              ListItem(title: Text(l10n.iconSets), subtitle: Text(l10n.none))
            else
              for (final iconSet in iconSets)
                ListItem(
                  title: Text(iconSet.name),
                  subtitle: Text(l10n.itemsCount(iconSet.icons.length)),
                ),
          ],
        ),
        if (iconSets.isNotEmpty)
          _IconSetGalleryPreview(
            label: l10n.preview,
            icons: iconSets.first.icons,
          ),
        TjSection(
          gutter: 0,
          title: l10n.userAgent,
          trailing: TjButton.secondary(
            label: l10n.businessManage,
            size: TjButtonSize.small,
            onPressed: () =>
                BaseNavigator.push(context, const UserAgentsView()),
          ),
          children: [
            ListItem(
              title: Text(selectedUserAgent ?? l10n.defaultText),
              subtitle: Text(
                selectedUserAgent == null
                    ? l10n.defaultText
                    : l10n.itemsCount(savedUserAgents.length),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _IconSetGalleryPreview extends StatelessWidget {
  const _IconSetGalleryPreview({required this.label, required this.icons});

  final String label;
  final List<IconSetIcon> icons;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsetsDirectional.fromSTEB(18, 12, 18, 2),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: TjText.caption(context)),
        const SizedBox(height: 8),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            spacing: 8,
            children: [
              for (final icon in icons.take(8))
                Tooltip(
                  message: icon.label,
                  child: DecoratedBox(
                    decoration: ShapeDecoration(
                      color: context.colorScheme.surfaceContainerLow,
                      shape: AppShape.sm,
                    ),
                    child: SizedBox.square(
                      dimension: 40,
                      child: Padding(
                        padding: const EdgeInsets.all(8),
                        child: CommonTargetIcon(src: icon.url),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ],
    ),
  );
}

class _LocaleItem extends ConsumerWidget {
  const _LocaleItem();

  String _getLocaleString(BuildContext context, Locale? locale) {
    if (locale == null) return context.appLocalizations.defaultText;
    return locale.label;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final locale = ref.watch(
      appSettingProvider.select((state) => state.locale),
    );
    final currentLocale = getLocaleForString(locale);
    return ListItem<Locale?>.options(
      leading: const GlyphIcon(AppGlyphs.language),
      title: Text(context.appLocalizations.language),
      options: [null, ...AppLocalizations.delegate.supportedLocales],
      onChanged: (Locale? locale) {
        ref
            .read(appSettingProvider.notifier)
            .update((state) => state.copyWith(locale: locale?.toString()));
      },
      textBuilder: (locale) => _getLocaleString(context, locale),
      value: currentLocale,
    );
  }
}

class _ThemeItem extends StatelessWidget {
  const _ThemeItem();

  @override
  Widget build(BuildContext context) {
    return ListItem.open(
      leading: const GlyphIcon(AppGlyphs.paintbrush),
      title: Text(context.appLocalizations.theme),
      widget: const ThemeView(),
    );
  }
}

class _BackupItem extends StatelessWidget {
  const _BackupItem();

  @override
  Widget build(BuildContext context) {
    return ListItem.open(
      leading: const GlyphIcon(AppGlyphs.cloudSync),
      title: Text(context.appLocalizations.backupAndRestore),
      widget: const BackupAndRestore(),
    );
  }
}

class _HotkeyItem extends StatelessWidget {
  const _HotkeyItem();

  @override
  Widget build(BuildContext context) {
    return ListItem.open(
      leading: const GlyphIcon(AppGlyphs.keyboard),
      title: Text(context.appLocalizations.hotkeyManagement),
      widget: const HotKeyView(),
    );
  }
}

class _AccessItem extends StatelessWidget {
  const _AccessItem();

  @override
  Widget build(BuildContext context) {
    return ListItem.open(
      leading: const GlyphIcon(AppGlyphs.appsList),
      title: Text(context.appLocalizations.accessControl),
      widget: const AccessView(),
    );
  }
}

class _AppProxyItem extends StatelessWidget {
  const _AppProxyItem();

  @override
  Widget build(BuildContext context) {
    return ListItem.open(
      leading: const GlyphIcon(AppGlyphs.sparkle),
      title: Text(context.appLocalizations.customRoutingTitle),
      subtitle: Text(context.appLocalizations.customRoutingEntryEmpty),
      widget: const CustomRoutingView(),
    );
  }
}

class _GeneralItem extends StatelessWidget {
  const _GeneralItem();

  @override
  Widget build(BuildContext context) {
    final title = context.appLocalizations.general;
    return ListItem.open(
      leading: const GlyphIcon(AppGlyphs.settings),
      title: Text(title),
      widget: context.isMobileView
          ? BaseScaffold(title: title, body: const GeneralView())
          : const GeneralView(),
    );
  }
}

class _AdvancedConfigItem extends StatelessWidget {
  const _AdvancedConfigItem();

  @override
  Widget build(BuildContext context) {
    return ListItem.open(
      leading: const GlyphIcon(AppGlyphs.wrench),
      title: Text(context.appLocalizations.advancedConfig),
      widget: const AdvancedConfigView(),
    );
  }
}

class _InfoItem extends StatelessWidget {
  const _InfoItem();

  @override
  Widget build(BuildContext context) {
    return ListItem.open(
      leading: const GlyphIcon(AppGlyphs.info),
      title: Text(context.appLocalizations.about),
      widget: const AboutView(),
    );
  }
}

class _SystemServiceItem extends StatelessWidget {
  const _SystemServiceItem();

  @override
  Widget build(BuildContext context) {
    final title = context.appLocalizations.systemService;
    return ListItem.open(
      leading: const GlyphIcon(AppGlyphs.settings),
      title: Text(title),
      widget: context.isMobileView
          ? BaseScaffold(title: title, body: const SystemServiceView())
          : const SystemServiceView(),
    );
  }
}

class _DeveloperItem extends StatelessWidget {
  const _DeveloperItem();

  @override
  Widget build(BuildContext context) {
    return ListItem.open(
      leading: const GlyphIcon(AppGlyphs.cpu),
      title: Text(context.appLocalizations.developerMode),
      widget: const DeveloperView(),
    );
  }
}

class _TunUnauthorizedToast extends StatefulWidget {
  const _TunUnauthorizedToast({
    super.key,
    required this.active,
    required this.onAuthorize,
  });

  final bool active;
  final VoidCallback onAuthorize;

  @override
  State<_TunUnauthorizedToast> createState() => _TunUnauthorizedToastState();
}

class _TunUnauthorizedToastState extends State<_TunUnauthorizedToast> {
  bool _shown = false;

  @override
  void initState() {
    super.initState();
    _maybeShow(widget.active);
  }

  @override
  void didUpdateWidget(_TunUnauthorizedToast oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.active != widget.active) {
      _maybeShow(widget.active);
    }
  }

  void _maybeShow(bool active) {
    if (!active) {
      _shown = false;
      return;
    }
    if (_shown) return;
    _shown = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !widget.active) return;
      final text = context.appLocalizations.businessExitMismatch;
      final host = BannerHost.maybeOf(context);
      if (host != null) {
        host.show(text, level: BannerLevel.warning, onTap: widget.onAuthorize);
      } else {
        dialogs.showBanner(
          text,
          level: BannerLevel.warning,
          onTap: widget.onAuthorize,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) => const SizedBox.shrink();
}
