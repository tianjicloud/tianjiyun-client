import 'dart:async';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/core/app_proxy.dart';
import 'package:fl_clash/core/app_proxy_discovery.dart';
import 'package:fl_clash/core/residential.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/l10n/l10n.dart';
import 'package:fl_clash/models/models.dart';
import 'package:fl_clash/plugins/app.dart';
import 'package:fl_clash/providers/providers.dart';
import 'package:fl_clash/ui/business_style.dart';
import 'package:fl_clash/ui/icons/icons.dart';
import 'package:fl_clash/ui/tj/tj.dart';
import 'package:fl_clash/widgets/widgets.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

int activeAppProxyCount(NetworkProps network, AppProxyPlatform? platform) {
  if (platform == null) {
    return 0;
  }
  final presetIds = {
    for (final preset in appProxyPresetsForPlatform(platform)) preset.id,
  };
  final enabledPresets = network.appProxyPresetIds
      .where(presetIds.contains)
      .toSet();
  return enabledPresets.length + network.appProxyCustomEntries.length;
}

bool hasAndroidAppProxyConflict({
  required AccessControlProps accessControl,
  required List<String> forcedSpecs,
}) {
  if (!accessControl.enable || forcedSpecs.isEmpty) {
    return false;
  }
  final packages = <String>[
    for (final spec in forcedSpecs)
      if (spec.startsWith('${AppProxyMatchType.processName.action},'))
        spec.substring(AppProxyMatchType.processName.action.length + 1),
  ];
  if (packages.isEmpty) {
    return false;
  }
  return switch (accessControl.mode) {
    AccessControlMode.acceptSelected => packages.any(
      (pkg) => !accessControl.acceptList.contains(pkg),
    ),
    AccessControlMode.rejectSelected => packages.any(
      (pkg) => accessControl.rejectList.contains(pkg),
    ),
  };
}

class _AppListEntry {
  const _AppListEntry({
    required this.label,
    required this.pattern,
    required this.matchType,
    required this.selected,
    this.presetId,
    this.customEntryId,
    this.iconPath,
    this.packageName,
  });

  final String label;
  final String pattern;
  final AppProxyMatchType matchType;
  final bool selected;
  final String? presetId;
  final String? customEntryId;
  final String? iconPath;
  final String? packageName;

  String get routeKey => presetId != null
      ? appProxyPresetRouteKey(presetId!)
      : appProxyCustomRouteKey(matchType, pattern);
}

class AppProxyView extends ConsumerStatefulWidget {
  const AppProxyView({
    super.key,
    @visibleForTesting this.platformOverride,
    @visibleForTesting this.discoverDesktopCandidates,
  });

  final AppProxyPlatform? platformOverride;
  final Future<List<AppProxyCandidate>> Function(AppProxyPlatform platform)?
  discoverDesktopCandidates;

  @override
  ConsumerState<AppProxyView> createState() => _AppProxyViewState();
}

class _AppProxyViewState extends ConsumerState<AppProxyView> {
  bool _loading = true;
  bool _androidPermissionGranted = true;
  String _query = '';
  List<AppProxyCandidate> _discovered = const [];
  Set<String> _pinnedSelectedKeys = const {};

  AppProxyPlatform? get _platform =>
      widget.platformOverride ?? currentAppProxyPlatform;

  bool get _isDesktop => switch (_platform) {
    AppProxyPlatform.windows ||
    AppProxyPlatform.macos ||
    AppProxyPlatform.linux => true,
    _ => false,
  };

  @override
  void initState() {
    super.initState();
    _capturePinnedSelection();
    unawaited(_loadApps());
  }

  void _capturePinnedSelection() {
    final platform = _platform;
    final network = ref.read(networkSettingProvider);
    final keys = <String>{
      for (final id in network.appProxyPresetIds) 'preset:$id',
      for (final entry in network.appProxyCustomEntries)
        '${entry.matchType.action},${entry.pattern.toLowerCase()}',
    };
    if (platform != null) {
      for (final preset in appProxyPresetsForPlatform(platform)) {
        if (network.appProxyPresetIds.contains(preset.id)) {
          for (final matcher in preset.matchersFor(platform)) {
            keys.add('${matcher.type.action},${matcher.pattern.toLowerCase()}');
          }
        }
      }
    }
    _pinnedSelectedKeys = keys;
  }

  Future<void> _loadApps() async {
    final platform = _platform;
    if (platform == null) {
      if (mounted) {
        setState(() => _loading = false);
      }
      return;
    }
    final requestCandidates = candidatesFromRequests(
      ref.read(requestsProvider).list,
      platform: platform,
    );
    var discovered = const <AppProxyCandidate>[];
    var permissionGranted = true;
    if (platform == AppProxyPlatform.android) {
      final action = ref.read(systemActionProvider.notifier);
      if (ref.read(packagesProvider).isEmpty) {
        await action.getPackages();
      }
      permissionGranted = await action.isInstalledAppsPermissionGranted();
      final packages = ref.read(packagesProvider);
      discovered = [
        for (final pkg in packages.whereVisible(
          isFilterSystemApp: true,
          isFilterNonInternetApp: true,
        ))
          AppProxyCandidate(
            label: pkg.label,
            subtitle: pkg.packageName,
            pattern: pkg.packageName,
            matchType: AppProxyMatchType.processName,
            source: AppProxyCandidateSource.installed,
            packageName: pkg.packageName,
          ),
      ];
    } else {
      final loader =
          widget.discoverDesktopCandidates ?? discoverDesktopAppProxyCandidates;
      discovered = await loader(platform);
    }
    if (!mounted) {
      return;
    }
    setState(() {
      _androidPermissionGranted = permissionGranted;
      // Prefer installed entries (which carry real icons and localized names)
      // over raw request process names when deduplicating.
      _discovered = deduplicateAppProxyCandidates([
        ...discovered,
        ...requestCandidates,
      ]);
      _loading = false;
    });
  }

  Future<void> _refreshApps() async {
    setState(() => _loading = true);
    if (_platform == AppProxyPlatform.android) {
      await ref.read(systemActionProvider.notifier).getPackages();
    }
    await _loadApps();
  }

  Future<void> _grantAndroidInstalledAppsPermission() async {
    final l10n = context.appLocalizations;
    final granted = await ref
        .read(systemActionProvider.notifier)
        .requestInstalledAppsPermission();
    if (!mounted) {
      return;
    }
    if (!granted) {
      final openSettings = await dialogs.showMessage(
        context: context,
        message: TextSpan(text: l10n.installedAppsPermissionDeniedMessage),
        confirmText: l10n.settings,
      );
      if (openSettings == true) {
        await app?.openAppSettings();
      }
      return;
    }
    setState(() => _loading = true);
    await _loadApps();
  }

  Future<bool> _confirmAndEnableTun() async {
    final l10n = context.appLocalizations;
    final confirmed = await dialogs.showMessage(
      context: context,
      title: l10n.appProxyTunPromptTitle,
      message: TextSpan(text: l10n.appProxyTunPromptMessage),
      confirmText: l10n.appProxyTunPromptConfirm,
      cancelText: l10n.cancel,
    );
    if (confirmed != true || !mounted) {
      return false;
    }
    ref
        .read(patchClashConfigProvider.notifier)
        .update((state) => state.copyWith.tun(enable: true));
    ref
        .read(networkSettingProvider.notifier)
        .update(
          (state) => state.copyWith(appProxyEnabled: true, systemProxy: false),
        );
    return true;
  }

  Future<void> _handleMasterToggle(bool value) async {
    if (!value) {
      ref
          .read(networkSettingProvider.notifier)
          .update((state) => state.copyWith(appProxyEnabled: false));
      _syncAndroidAccessControl();
      return;
    }
    final tunEnabled = ref.read(
      patchClashConfigProvider.select((state) => state.tun.enable),
    );
    if (_isDesktop && !tunEnabled) {
      await _confirmAndEnableTun();
      return;
    }
    ref
        .read(networkSettingProvider.notifier)
        .update((state) => state.copyWith(appProxyEnabled: true));
    _syncAndroidAccessControl();
  }

  void _setAndroidMode(AccessControlMode mode) {
    _syncAndroidAccessControl(modeOverride: mode);
  }

  void _syncAndroidAccessControl({AccessControlMode? modeOverride}) {
    if (_platform != AppProxyPlatform.android) {
      return;
    }
    final network = ref.read(networkSettingProvider);
    final current = ref.read(vpnSettingProvider).accessControlProps;
    final mode = modeOverride ?? current.mode;
    if (!network.appProxyEnabled) {
      if (current.enable) {
        ref
            .read(vpnSettingProvider.notifier)
            .update(
              (state) => state.copyWith(
                accessControlProps: state.accessControlProps.copyWith(
                  enable: false,
                ),
              ),
            );
      }
      return;
    }
    final routes = network.forcedAppRoutesFor(AppProxyPlatform.android);
    final allPackages = <String>{};
    final directPackages = <String>{};
    for (final route in routes) {
      final isDirect =
          route.targets.length == 1 &&
          route.targets.first.toUpperCase() == appProxyDirectTarget;
      for (final spec in route.matchSpecs) {
        if (!spec.startsWith('${AppProxyMatchType.processName.action},')) {
          continue;
        }
        final pkg = spec.substring(
          AppProxyMatchType.processName.action.length + 1,
        );
        if (pkg.isEmpty) continue;
        allPackages.add(pkg);
        if (isDirect) {
          directPackages.add(pkg);
        }
      }
    }
    ref.read(vpnSettingProvider.notifier).update((state) {
      final props = state.accessControlProps;
      return state.copyWith(
        accessControlProps: switch (mode) {
          AccessControlMode.acceptSelected => props.copyWith(
            enable: true,
            mode: AccessControlMode.acceptSelected,
            acceptList: allPackages.toList()..sort(),
          ),
          AccessControlMode.rejectSelected => props.copyWith(
            enable: directPackages.isNotEmpty,
            mode: AccessControlMode.rejectSelected,
            rejectList: directPackages.toList()..sort(),
          ),
        },
      );
    });
  }

  void _toggleEntry(_AppListEntry item) {
    final isBlacklistAndroid =
        _platform == AppProxyPlatform.android &&
        ref.read(vpnSettingProvider).accessControlProps.mode ==
            AccessControlMode.rejectSelected;
    if (item.presetId != null) {
      final presetId = item.presetId!;
      ref.read(networkSettingProvider.notifier).update((state) {
        final next = [...state.appProxyPresetIds];
        final nextTargets = Map<String, List<String>>.from(
          state.appProxyTargets,
        );
        if (next.contains(presetId)) {
          next.remove(presetId);
        } else {
          next.add(presetId);
          if (isBlacklistAndroid && !nextTargets.containsKey(item.routeKey)) {
            nextTargets[item.routeKey] = const [appProxyDirectTarget];
          }
        }
        return state.copyWith(
          appProxyPresetIds: next,
          appProxyTargets: nextTargets,
        );
      });
      _syncAndroidAccessControl();
      return;
    }
    final pattern = sanitizeAppProxyPattern(item.pattern);
    if (pattern == null) {
      return;
    }
    ref.read(networkSettingProvider.notifier).update((state) {
      final existingIndex = state.appProxyCustomEntries.indexWhere(
        (entry) =>
            (item.customEntryId != null && entry.id == item.customEntryId) ||
            (entry.matchType == item.matchType &&
                entry.pattern.toLowerCase() == pattern.toLowerCase()),
      );
      if (existingIndex >= 0) {
        final next = [...state.appProxyCustomEntries]..removeAt(existingIndex);
        return state.copyWith(appProxyCustomEntries: next);
      }
      final nextEntry = AppProxyCustomEntry(
        id: '${item.matchType.name}:${pattern.toLowerCase()}',
        label: item.label,
        pattern: pattern,
        matchType: item.matchType,
      );
      final nextTargets = Map<String, List<String>>.from(state.appProxyTargets);
      if (isBlacklistAndroid && !nextTargets.containsKey(item.routeKey)) {
        nextTargets[item.routeKey] = const [appProxyDirectTarget];
      }
      return state.copyWith(
        appProxyCustomEntries: [...state.appProxyCustomEntries, nextEntry],
        appProxyTargets: nextTargets,
      );
    });
    _syncAndroidAccessControl();
  }

  void _addCandidate(AppProxyCandidate candidate) {
    final platform = _platform;
    if (platform == null) {
      return;
    }
    final presetId = matchPresetIdForCandidate(candidate, platform);
    if (presetId != null) {
      ref.read(networkSettingProvider.notifier).update((state) {
        if (state.appProxyPresetIds.contains(presetId)) {
          return state;
        }
        return state.copyWith(
          appProxyPresetIds: [...state.appProxyPresetIds, presetId],
        );
      });
      return;
    }
    final pattern = sanitizeAppProxyPattern(candidate.pattern);
    if (pattern == null) {
      return;
    }
    ref.read(networkSettingProvider.notifier).update((state) {
      final exists = state.appProxyCustomEntries.any(
        (entry) =>
            entry.matchType == candidate.matchType &&
            entry.pattern.toLowerCase() == pattern.toLowerCase(),
      );
      if (exists) {
        return state;
      }
      final nextEntry = AppProxyCustomEntry(
        id: '${candidate.matchType.name}:${pattern.toLowerCase()}',
        label: candidate.label,
        pattern: pattern,
        matchType: candidate.matchType,
      );
      return state.copyWith(
        appProxyCustomEntries: [...state.appProxyCustomEntries, nextEntry],
      );
    });
  }

  Future<void> _pickLocalExecutable() async {
    final platform = _platform;
    if (platform == null) {
      return;
    }
    String? pickedPath;
    if (platform == AppProxyPlatform.macos) {
      pickedPath = await FilePicker.getDirectoryPath(
        initialDirectory: '/Applications',
      );
    } else if (platform == AppProxyPlatform.windows) {
      final result = await FilePicker.pickFile(
        type: FileType.custom,
        allowedExtensions: const ['exe'],
      );
      pickedPath = result?.path;
    } else {
      final result = await FilePicker.pickFile();
      pickedPath = result?.path;
    }
    if (!mounted || pickedPath == null) {
      return;
    }
    final candidate = candidateFromPickedPath(pickedPath, platform);
    if (candidate != null) {
      _addCandidate(candidate);
    }
  }

  Future<void> _openManualEntryDialog() async {
    final l10n = context.appLocalizations;
    final raw = await dialogs.showCommonDialog<String>(
      context: context,
      child: InputDialog(
        title: l10n.appProxyAddManual,
        value: '',
        labelText: l10n.appProxyPatternLabel,
        hintText: l10n.appProxyManualHint,
        inputFormatters: [
          FilteringTextInputFormatter.singleLineFormatter,
          ...TextInputLimits.limit(TextInputLimits.userAgent),
        ],
        validator: (value) {
          final sanitized = sanitizeAppProxyPattern(value ?? '');
          if (sanitized == null) {
            return l10n.emptyTip(l10n.appProxyPatternLabel);
          }
          return null;
        },
      ),
    );
    if (!mounted || raw == null) {
      return;
    }
    final sanitized = sanitizeAppProxyPattern(raw);
    if (sanitized == null) {
      return;
    }
    final matchType = sanitized.contains('/') || sanitized.contains(r'\')
        ? AppProxyMatchType.processPathWildcard
        : sanitized.contains('*') || sanitized.contains('?')
        ? AppProxyMatchType.processNameWildcard
        : AppProxyMatchType.processName;
    final label = sanitized
        .replaceAll('*/', '')
        .replaceAll('/*', '')
        .replaceAll('*', '');
    _addCandidate(
      AppProxyCandidate(
        label: label.isEmpty ? sanitized : label,
        subtitle: sanitized,
        pattern: sanitized,
        matchType: matchType,
        source: AppProxyCandidateSource.installed,
      ),
    );
  }

  List<_AppListEntry> _buildEntries({
    required NetworkProps network,
    required AppProxyPlatform? platform,
  }) {
    if (platform == null) {
      return const [];
    }
    final entries = <_AppListEntry>[];
    final seenPresetIds = <String>{};
    final seenCustomKeys = <String>{};
    final customByKey = {
      for (final entry in network.appProxyCustomEntries)
        '${entry.matchType.action},${entry.pattern.toLowerCase()}': entry,
    };

    for (final candidate in _discovered) {
      final presetId = matchPresetIdForCandidate(candidate, platform);
      if (presetId != null) {
        if (!seenPresetIds.add(presetId)) {
          continue;
        }
        entries.add(
          _AppListEntry(
            label: candidate.label,
            pattern: candidate.pattern,
            matchType: candidate.matchType,
            selected: network.appProxyPresetIds.contains(presetId),
            presetId: presetId,
            iconPath: candidate.iconPath,
            packageName: candidate.packageName,
          ),
        );
        continue;
      }
      final key = candidate.specKey;
      if (!seenCustomKeys.add(key)) {
        continue;
      }
      final custom = customByKey[key];
      entries.add(
        _AppListEntry(
          label: candidate.label,
          pattern: candidate.pattern,
          matchType: candidate.matchType,
          selected: custom != null,
          customEntryId: custom?.id,
          iconPath: candidate.iconPath,
          packageName: candidate.packageName,
        ),
      );
    }

    for (final custom in network.appProxyCustomEntries) {
      final key = '${custom.matchType.action},${custom.pattern.toLowerCase()}';
      if (!seenCustomKeys.add(key)) {
        continue;
      }
      entries.add(
        _AppListEntry(
          label: custom.label,
          pattern: custom.pattern,
          matchType: custom.matchType,
          selected: true,
          customEntryId: custom.id,
          packageName: platform == AppProxyPlatform.android
              ? custom.pattern
              : null,
        ),
      );
    }

    // Keep AI presets reachable when the host scan returns nothing or for
    // CLI/not-yet-detected presets that the user already has enabled.
    for (final preset in appProxyPresetsForPlatform(platform)) {
      if (seenPresetIds.contains(preset.id)) {
        continue;
      }
      final enabled = network.appProxyPresetIds.contains(preset.id);
      if (_discovered.isNotEmpty && !enabled && preset.id != 'ai_cli') {
        continue;
      }
      final firstMatcher = preset.matchersFor(platform).first;
      entries.add(
        _AppListEntry(
          label: preset.name,
          pattern: firstMatcher.pattern,
          matchType: firstMatcher.type,
          selected: enabled,
          presetId: preset.id,
          packageName: platform == AppProxyPlatform.android
              ? firstMatcher.pattern
              : null,
        ),
      );
    }

    bool isPinned(_AppListEntry item) {
      if (item.presetId != null &&
          _pinnedSelectedKeys.contains('preset:${item.presetId}')) {
        return true;
      }
      final key = '${item.matchType.action},${item.pattern.toLowerCase()}';
      return _pinnedSelectedKeys.contains(key);
    }

    entries.sort((a, b) {
      final aPinned = isPinned(a) ? 0 : 1;
      final bPinned = isPinned(b) ? 0 : 1;
      if (aPinned != bPinned) {
        return aPinned.compareTo(bPinned);
      }
      final aPreset = a.presetId != null ? 0 : 1;
      final bPreset = b.presetId != null ? 0 : 1;
      if (aPreset != bPreset) {
        return aPreset.compareTo(bPreset);
      }
      return a.label.toLowerCase().compareTo(b.label.toLowerCase());
    });
    return entries;
  }

  String _routeSummary(AppLocalizations l10n, List<String> targets) {
    if (targets.isEmpty) return l10n.appProxyRouteDefault;
    if (targets.length == 1) {
      if (targets.first.toUpperCase() == appProxyDirectTarget) {
        return l10n.appProxyRouteDirect;
      }
      return targets.first;
    }
    return l10n.appProxyRouteMultiCount(targets.length);
  }

  Future<void> _openRouteSheet(BuildContext context, _AppListEntry item) async {
    final l10n = context.appLocalizations;
    final initial = List<String>.from(
      ref.read(networkSettingProvider).appProxyTargets[item.routeKey] ??
          const <String>[],
    );
    final draft = ValueNotifier<List<String>>(initial);
    try {
      final saved = await showTjSheet<bool>(
        context,
        title: l10n.appProxyRoutePickerTitle(item.label),
        secondary: Builder(
          builder: (sheetContext) => TjButton.secondary(
            label: l10n.cancel,
            onPressed: () => Navigator.of(sheetContext).pop(false),
          ),
        ),
        primary: Builder(
          builder: (sheetContext) => TjButton.primary(
            label: l10n.save,
            onPressed: () => Navigator.of(sheetContext).pop(true),
          ),
        ),
        child: _AppRoutePickerBody(draft: draft),
      );
      if (saved != true || !mounted) return;
      final selected = draft.value;
      ref.read(networkSettingProvider.notifier).update((state) {
        final next = Map<String, List<String>>.from(state.appProxyTargets);
        if (selected.isEmpty) {
          next.remove(item.routeKey);
        } else {
          next[item.routeKey] = List<String>.unmodifiable(selected);
        }
        return state.copyWith(appProxyTargets: next);
      });
      _syncAndroidAccessControl();
    } finally {
      draft.dispose();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.appLocalizations;
    final platform = _platform;
    final network = ref.watch(networkSettingProvider);
    final tunEnabled = ref.watch(
      patchClashConfigProvider.select((state) => state.tun.enable),
    );
    final accessControl = ref.watch(
      vpnSettingProvider.select((state) => state.accessControlProps),
    );
    final forcedSpecs = network.forcedAppMatchSpecsFor(platform);
    final showDesktopTunWarning =
        _isDesktop && network.appProxyEnabled && !tunEnabled;
    final showAndroidConflict =
        platform == AppProxyPlatform.android &&
        hasAndroidAppProxyConflict(
          accessControl: accessControl,
          forcedSpecs: forcedSpecs,
        );
    final allEntries = _buildEntries(network: network, platform: platform);
    final needle = _query.trim().toLowerCase();
    final filtered = needle.isEmpty
        ? allEntries
        : [
            for (final item in allEntries)
              if (item.label.toLowerCase().contains(needle) ||
                  item.pattern.toLowerCase().contains(needle))
                item,
          ];
    final needsAndroidPermission =
        platform == AppProxyPlatform.android &&
        !_androidPermissionGranted &&
        _discovered.isEmpty;

    return Scaffold(
      title: l10n.businessToolsPerAppProxy,
      isLoading: _loading && _discovered.isEmpty,
      searchState: AppBarSearchState(
        onSearch: (query) => setState(() => _query = query),
      ),
      menuItems: [
        PopupMenuItem(
          glyph: AppGlyphs.refresh,
          label: l10n.systemServiceRefresh,
          onPressed: _refreshApps,
        ),
        if (_isDesktop)
          PopupMenuItem(
            glyph: AppGlyphs.importFile,
            label: l10n.appProxyAddFromFile,
            onPressed: _pickLocalExecutable,
          ),
        PopupMenuItem(
          glyph: AppGlyphs.edit,
          label: l10n.appProxyAddManual,
          onPressed: _openManualEntryDialog,
        ),
      ],
      body: Builder(
        builder: (bodyContext) {
          final gutter = TjSpace.pageGutter(bodyContext);
          return ListView(
            padding: EdgeInsets.only(
              top: bodyContext.sectionsTopPadding,
              bottom: bodyContext.bottomInset + TjSpace.xxl,
            ),
            children: [
              if (showDesktopTunWarning) ...[
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: gutter),
                  child: TjNotice(
                    level: TjNoticeLevel.warn,
                    title: l10n.appProxyTunInactiveBanner,
                    actionLabel: l10n.appProxyTunEnableAction,
                    onAction: _confirmAndEnableTun,
                  ),
                ),
                const SizedBox(height: TjSpace.md),
              ],
              if (showAndroidConflict) ...[
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: gutter),
                  child: TjNotice(
                    level: TjNoticeLevel.warn,
                    title: l10n.appProxyAndroidAccessConflict,
                  ),
                ),
                const SizedBox(height: TjSpace.md),
              ],
              TjSection(
                first: !showDesktopTunWarning && !showAndroidConflict,
                children: [
                  TjRow.toggle(
                    leading: const GlyphIcon(AppGlyphs.appsList),
                    title: l10n.appProxyEnableLabel,
                    subtitle: l10n.appProxyEnableDesc,
                    subtitleMaxLines: 4,
                    value: network.appProxyEnabled,
                    onChanged: _handleMasterToggle,
                  ),
                  if (platform == AppProxyPlatform.android &&
                      network.appProxyEnabled) ...[
                    TjRow.check(
                      title: l10n.whitelistMode,
                      subtitle: l10n.accessControlAllowDesc,
                      selected:
                          accessControl.mode ==
                          AccessControlMode.acceptSelected,
                      onTap: () =>
                          _setAndroidMode(AccessControlMode.acceptSelected),
                    ),
                    TjRow.check(
                      title: l10n.blacklistMode,
                      subtitle: l10n.accessControlNotAllowDesc,
                      selected:
                          accessControl.mode ==
                          AccessControlMode.rejectSelected,
                      onTap: () =>
                          _setAndroidMode(AccessControlMode.rejectSelected),
                    ),
                  ],
                ],
              ),
              if (needsAndroidPermission)
                Padding(
                  padding: const EdgeInsets.only(top: TjSpace.xl),
                  child: NullStatus(
                    illustration: NullStatusIllustration.permission,
                    label: l10n.installedAppsPermissionRequired,
                    description: l10n.installedAppsPermissionDesc,
                    action: TonalButton(
                      size: TonalButtonSize.bar,
                      glyph: AppGlyphs.lockOpen,
                      label: l10n.authorize,
                      onPressed: _grantAndroidInstalledAppsPermission,
                    ),
                  ),
                )
              else if (filtered.isEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: TjSpace.xl),
                  child: NullStatus(
                    illustration: NullStatusIllustration.apps,
                    label: _loading
                        ? l10n.appProxyLoadingApps
                        : l10n.appProxyNoCandidates,
                  ),
                )
              else
                TjSection(
                  title: l10n.appProxyAppsSection,
                  children: [
                    for (final item in filtered)
                      Builder(
                        builder: (rowContext) {
                          final targets =
                              network.appProxyTargets[item.routeKey] ??
                              const <String>[];
                          return TjRow(
                            leading: _AppProxyIcon(
                              label: item.label,
                              seed: item.packageName ?? item.pattern,
                              iconPath: item.iconPath,
                              packageName: item.packageName,
                            ),
                            title: item.label,
                            highlighted: item.selected,
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              spacing: TjSpace.xs,
                              children: [
                                if (item.selected)
                                  _AppRouteChip(
                                    label: _routeSummary(l10n, targets),
                                    customized: targets.isNotEmpty,
                                    onTap: () => unawaited(
                                      _openRouteSheet(rowContext, item),
                                    ),
                                  ),
                                if (item.selected)
                                  const SelectionCheck()
                                else
                                  const SizedBox(width: SelectionCheck.size),
                              ],
                            ),
                            onTap: () => _toggleEntry(item),
                          );
                        },
                      ),
                  ],
                ),
            ],
          );
        },
      ),
    );
  }
}

class _AppProxyIcon extends StatelessWidget {
  const _AppProxyIcon({
    required this.label,
    required this.seed,
    this.iconPath,
    this.packageName,
  });

  final String label;
  final String seed;
  final String? iconPath;
  final String? packageName;

  @override
  Widget build(BuildContext context) {
    if (packageName != null && packageName!.isNotEmpty) {
      return BusinessPackageIcon(
        packageName: packageName!,
        label: label,
        size: 36,
      );
    }
    final initial = label.isEmpty
        ? '?'
        : String.fromCharCode(label.runes.first).toUpperCase();
    final hash = _iconSeedHash(seed);
    final color = BusinessPalette
        .connectionAppColors[hash % BusinessPalette.connectionAppColors.length];
    final path = iconPath;
    return SizedBox.square(
      dimension: 36,
      child: ClipRSuperellipse(
        borderRadius: AppRadius.all(10),
        child: Stack(
          fit: StackFit.expand,
          children: [
            ColoredBox(
              color: color,
              child: Center(
                child: Text(
                  initial,
                  style: AppTextStyle.body
                      .of(context, emphasized: true)
                      .copyWith(color: BusinessPalette.onBlue),
                ),
              ),
            ),
            if (path != null && path.isNotEmpty)
              Image(
                image: ResizeImage(
                  FileImage(File(path)),
                  width: 72,
                  height: 72,
                ),
                fit: BoxFit.contain,
                gaplessPlayback: true,
                errorBuilder: (_, _, _) => const SizedBox.shrink(),
              ),
          ],
        ),
      ),
    );
  }
}

int _iconSeedHash(String value) {
  var hash = 0x811c9dc5;
  for (final rune in value.runes) {
    hash = ((hash ^ rune) * 0x01000193) & 0xffffffff;
  }
  return hash;
}

class _AppRouteChip extends StatelessWidget {
  const _AppRouteChip({
    required this.label,
    required this.customized,
    required this.onTap,
  });

  final String label;
  final bool customized;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.colorScheme;
    final fill = customized
        ? colorScheme.primary.withValues(alpha: 0.14)
        : SurfaceLevel.inset.colorOf(colorScheme);
    final fg = customized ? colorScheme.primary : colorScheme.onSurfaceVariant;
    return PressRegion(
      onTap: onTap,
      shape: AppShape.full,
      fill: fill,
      overlay: PressRegion.pressOverlay,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 150),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            spacing: 4,
            children: [
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyle.caption1
                      .of(context, emphasized: customized)
                      .copyWith(color: fg),
                ),
              ),
              GlyphIcon(AppGlyphs.chevronForward, size: 12, color: fg),
            ],
          ),
        ),
      ),
    );
  }
}

class _AppRoutePickerBody extends ConsumerWidget {
  const _AppRoutePickerBody({required this.draft});

  final ValueNotifier<List<String>> draft;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.appLocalizations;
    final groups = ref.watch(groupsProvider);
    final residentialNames = <String>[];
    final groupOptions = <String>[];
    final proxyOptions = <String>[];
    final seen = <String>{};
    const skipNames = {'DIRECT', 'REJECT', 'REJECT-DROP', 'PASS', 'COMPATIBLE'};

    bool isInternal(String name) =>
        name.startsWith('__tj_app_route_') ||
        name == tianjiResidentialLockedGroupName ||
        skipNames.contains(name.toUpperCase());

    for (final group in groups) {
      if (group.name == tianjiResidentialRootName) {
        for (final proxy in group.all) {
          if (!isInternal(proxy.name) && seen.add(proxy.name)) {
            residentialNames.add(proxy.name);
          }
        }
      }
    }
    for (final group in groups) {
      if (group.hidden == true || isInternal(group.name)) continue;
      if ((group.type == GroupType.Selector ||
              group.type == GroupType.URLTest ||
              group.type == GroupType.Fallback) &&
          seen.add(group.name)) {
        groupOptions.add(group.name);
      }
    }
    for (final group in groups) {
      if (group.hidden == true) continue;
      for (final proxy in group.all) {
        if (!isInternal(proxy.name) && seen.add(proxy.name)) {
          proxyOptions.add(proxy.name);
        }
      }
    }

    return ValueListenableBuilder<List<String>>(
      valueListenable: draft,
      builder: (context, selected, _) {
        final isDefault = selected.isEmpty;
        final isDirect =
            selected.length == 1 &&
            selected.first.toUpperCase() == appProxyDirectTarget;
        final selectedSet = isDirect ? const <String>{} : selected.toSet();

        void toggleTarget(String name) {
          final next = List<String>.from(
            isDirect ? const <String>[] : selected,
          );
          if (next.contains(name)) {
            next.remove(name);
          } else {
            next.add(name);
          }
          draft.value = next;
        }

        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.only(bottom: TjSpace.sm),
              child: Text(
                l10n.appProxyRoutePickerHint,
                style: TjText.footnote(context),
              ),
            ),
            TjSection(
              first: true,
              gutter: 0,
              children: [
                TjRow.check(
                  title: l10n.appProxyRouteDefault,
                  selected: isDefault,
                  onTap: () => draft.value = const [],
                ),
                TjRow.check(
                  title: l10n.appProxyRouteDirect,
                  selected: isDirect,
                  onTap: () => draft.value = const [appProxyDirectTarget],
                ),
              ],
            ),
            if (residentialNames.isNotEmpty)
              TjSection(
                gutter: 0,
                title: l10n.residentialTitle,
                children: [
                  for (final name in residentialNames)
                    TjRow.check(
                      title: name,
                      selected: selectedSet.contains(name),
                      onTap: () => toggleTarget(name),
                    ),
                ],
              ),
            if (groupOptions.isNotEmpty)
              TjSection(
                gutter: 0,
                title: l10n.businessGroupHeader,
                children: [
                  for (final name in groupOptions)
                    TjRow.check(
                      title: name,
                      selected: selectedSet.contains(name),
                      onTap: () => toggleTarget(name),
                    ),
                ],
              ),
            if (proxyOptions.isNotEmpty)
              TjSection(
                gutter: 0,
                title: l10n.businessLines,
                children: [
                  for (final name in proxyOptions)
                    TjRow.check(
                      title: name,
                      selected: selectedSet.contains(name),
                      onTap: () => toggleTarget(name),
                    ),
                ],
              ),
          ],
        );
      },
    );
  }
}
