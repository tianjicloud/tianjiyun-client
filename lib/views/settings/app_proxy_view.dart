import 'dart:async';

import 'package:file_picker/file_picker.dart';
import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/core/app_proxy.dart';
import 'package:fl_clash/core/app_proxy_discovery.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/models/models.dart';
import 'package:fl_clash/plugins/app.dart';
import 'package:fl_clash/providers/providers.dart';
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
  AppProxyPlatform? get _platform =>
      widget.platformOverride ?? currentAppProxyPlatform;

  bool get _isDesktop => switch (_platform) {
    AppProxyPlatform.windows ||
    AppProxyPlatform.macos ||
    AppProxyPlatform.linux => true,
    _ => false,
  };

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
  }

  void _togglePreset(String id) {
    ref.read(networkSettingProvider.notifier).update((state) {
      final next = [...state.appProxyPresetIds];
      if (next.contains(id)) {
        next.remove(id);
      } else {
        next.add(id);
      }
      return state.copyWith(appProxyPresetIds: next);
    });
  }

  void _upsertCustomCandidate(AppProxyCandidate candidate) {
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

  void _removeCustomEntry(String id) {
    ref.read(networkSettingProvider.notifier).update((state) {
      return state.copyWith(
        appProxyCustomEntries: [
          for (final entry in state.appProxyCustomEntries)
            if (entry.id != id) entry,
        ],
      );
    });
  }

  Future<void> _openCandidatePicker() async {
    final platform = _platform;
    if (platform == null) {
      return;
    }
    await BaseNavigator.push<void>(
      context,
      _AppProxyPickerPage(
        platform: platform,
        discoverDesktopCandidates: widget.discoverDesktopCandidates,
      ),
    );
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
      _upsertCustomCandidate(candidate);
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
    _upsertCustomCandidate(
      AppProxyCandidate(
        label: label.isEmpty ? sanitized : label,
        subtitle: sanitized,
        pattern: sanitized,
        matchType: matchType,
        source: AppProxyCandidateSource.installed,
      ),
    );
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
    final presets = appProxyPresetsForPlatform(platform);
    final gutter = TjSpace.pageGutter(context);

    return BaseScaffold(
      title: l10n.appProxyTitle,
      body: ListView(
        padding: EdgeInsets.only(
          top: context.sectionsTopPadding,
          bottom: context.bottomInset + TjSpace.xxl,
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
            ],
          ),
          TjSection(
            title: l10n.appProxyCustomSection,
            children: [
              for (final entry in network.appProxyCustomEntries)
                TjRow(
                  leading: const GlyphIcon(AppGlyphs.appsList),
                  title: entry.label,
                  subtitle: entry.pattern,
                  trailing: IconButton(
                    tooltip: l10n.delete,
                    onPressed: () => _removeCustomEntry(entry.id),
                    icon: const GlyphIcon(AppGlyphs.delete, size: 18),
                  ),
                ),
              TjRow.nav(
                leading: const GlyphIcon(AppGlyphs.add),
                title: platform == AppProxyPlatform.android
                    ? l10n.appProxyAddFromAndroid
                    : l10n.appProxyAddRecentOrRunning,
                onTap: _openCandidatePicker,
              ),
              if (_isDesktop)
                TjRow.nav(
                  leading: const GlyphIcon(AppGlyphs.importFile),
                  title: l10n.appProxyAddFromFile,
                  onTap: _pickLocalExecutable,
                ),
              TjRow.nav(
                leading: const GlyphIcon(AppGlyphs.edit),
                title: l10n.appProxyAddManual,
                onTap: _openManualEntryDialog,
              ),
            ],
          ),
          if (presets.isNotEmpty)
            TjSection(
              title: l10n.appProxyPresetsSection,
              children: [
                for (final preset in presets)
                  TjRow.check(
                    title: preset.name,
                    subtitle: preset
                        .matchersFor(platform!)
                        .map((matcher) => matcher.pattern)
                        .join(' · '),
                    selected: network.appProxyPresetIds.contains(preset.id),
                    onTap: () => _togglePreset(preset.id),
                  ),
              ],
            ),
        ],
      ),
    );
  }
}

class _AppProxyPickerPage extends ConsumerStatefulWidget {
  const _AppProxyPickerPage({
    required this.platform,
    this.discoverDesktopCandidates,
  });

  final AppProxyPlatform platform;
  final Future<List<AppProxyCandidate>> Function(AppProxyPlatform platform)?
  discoverDesktopCandidates;

  @override
  ConsumerState<_AppProxyPickerPage> createState() =>
      _AppProxyPickerPageState();
}

class _AppProxyPickerPageState extends ConsumerState<_AppProxyPickerPage> {
  bool _loading = true;
  bool _androidPermissionGranted = true;
  String _query = '';
  List<AppProxyCandidate> _candidates = const [];

  @override
  void initState() {
    super.initState();
    unawaited(_loadCandidates());
  }

  Future<void> _loadCandidates() async {
    final requestCandidates = candidatesFromRequests(
      ref.read(requestsProvider).list,
      platform: widget.platform,
    );
    var discovered = const <AppProxyCandidate>[];
    var permissionGranted = true;
    if (widget.platform == AppProxyPlatform.android) {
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
          ),
      ];
    } else {
      final loader =
          widget.discoverDesktopCandidates ?? discoverDesktopAppProxyCandidates;
      discovered = await loader(widget.platform);
    }
    if (!mounted) {
      return;
    }
    setState(() {
      _androidPermissionGranted = permissionGranted;
      _candidates = deduplicateAppProxyCandidates([
        ...requestCandidates,
        ...discovered,
      ]);
      _loading = false;
    });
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
    await _loadCandidates();
  }

  void _toggleCandidate(AppProxyCandidate candidate) {
    final pattern = sanitizeAppProxyPattern(candidate.pattern);
    if (pattern == null) {
      return;
    }
    ref.read(networkSettingProvider.notifier).update((state) {
      final existingIndex = state.appProxyCustomEntries.indexWhere(
        (entry) =>
            entry.matchType == candidate.matchType &&
            entry.pattern.toLowerCase() == pattern.toLowerCase(),
      );
      if (existingIndex >= 0) {
        final next = [...state.appProxyCustomEntries]..removeAt(existingIndex);
        return state.copyWith(appProxyCustomEntries: next);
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

  @override
  Widget build(BuildContext context) {
    final l10n = context.appLocalizations;
    final customEntries = ref.watch(
      networkSettingProvider.select((state) => state.appProxyCustomEntries),
    );
    final selectedKeys = {
      for (final entry in customEntries)
        '${entry.matchType.action},${entry.pattern.toLowerCase()}',
    };
    final needle = _query.trim().toLowerCase();
    final filtered = needle.isEmpty
        ? _candidates
        : [
            for (final item in _candidates)
              if (item.label.toLowerCase().contains(needle) ||
                  item.pattern.toLowerCase().contains(needle))
                item,
          ];

    String sourceTag(AppProxyCandidateSource source) => switch (source) {
      AppProxyCandidateSource.recent => l10n.appProxySourceRecent,
      AppProxyCandidateSource.installed => l10n.appProxySourceInstalled,
      AppProxyCandidateSource.running => l10n.appProxySourceRunning,
    };

    return Scaffold(
      title: widget.platform == AppProxyPlatform.android
          ? l10n.appProxyAddFromAndroid
          : l10n.appProxyAddRecentOrRunning,
      isLoading: _loading,
      searchState: AppBarSearchState(
        onSearch: (query) => setState(() => _query = query),
      ),
      body:
          widget.platform == AppProxyPlatform.android &&
              !_androidPermissionGranted &&
              filtered.isEmpty
          ? NullStatus(
              illustration: NullStatusIllustration.permission,
              label: l10n.installedAppsPermissionRequired,
              description: l10n.installedAppsPermissionDesc,
              action: TonalButton(
                size: TonalButtonSize.bar,
                glyph: AppGlyphs.lockOpen,
                label: l10n.authorize,
                onPressed: _grantAndroidInstalledAppsPermission,
              ),
            )
          : filtered.isEmpty
          ? NullStatus(
              illustration: NullStatusIllustration.apps,
              label: _loading
                  ? l10n.appProxyLoadingApps
                  : l10n.appProxyNoCandidates,
            )
          : ListView(
              padding: EdgeInsets.only(
                top: context.sectionsTopPadding,
                bottom: TjSpace.xxl,
              ),
              children: [
                Builder(
                  builder: (bodyContext) => Padding(
                    padding: EdgeInsets.only(bottom: bodyContext.bottomInset),
                    child: TjSection(
                      first: true,
                      children: [
                        for (final item in filtered)
                          TjRow.check(
                            title: item.label,
                            subtitle:
                                '${sourceTag(item.source)} · ${item.pattern}',
                            selected: selectedKeys.contains(item.specKey),
                            onTap: () => _toggleCandidate(item),
                          ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}
