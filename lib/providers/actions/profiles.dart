part of '../action.dart';

typedef ProfileDownloader = Future<Profile> Function(Profile profile);

String sealedProfileErrorMessage(
  SealedProfileException error,
  AppLocalizations l10n,
) {
  return switch (error.kind) {
    SealedProfileErrorKind.auth when error.code == 'device_revoked' =>
      l10n.sealedProfileRevokedError,
    SealedProfileErrorKind.auth => l10n.sealedProfileAuthError,
    SealedProfileErrorKind.clockSkew => l10n.sealedProfileClockError,
    SealedProfileErrorKind.network => l10n.bindNetworkError,
    SealedProfileErrorKind.rateLimited ||
    SealedProfileErrorKind.unavailable ||
    SealedProfileErrorKind.replay ||
    SealedProfileErrorKind.unknown => l10n.sealedProfileBusyError,
  };
}

final profileDownloaderProvider = Provider<ProfileDownloader>((ref) {
  return (profile) async {
    final boundDeviceId = await preferences.getBoundDeviceId();
    final bound = boundDeviceId != null && boundDeviceId.isNotEmpty;
    if (sealedProfileEnabled &&
        isTianjiSubscriptionProfile(profile) &&
        (profile.sealed || bound)) {
      if (!bound) {
        throw const SealedProfileException(
          kind: SealedProfileErrorKind.auth,
          message: 'device is not bound',
        );
      }
      final metadata = await probeSealedProfile(
        profileSealed: profile.sealed,
        fetch: () => ref
            .read(sealedProfileServiceProvider)
            .fetch(profileId: profile.id.toString(), deviceId: boundDeviceId),
      );
      if (metadata != null) {
        final hours = metadata.refreshInterval == null
            ? null
            : ((metadata.refreshInterval!.inSeconds + 3599) ~/ 3600)
                  .clamp(1, 48)
                  .toInt();
        if (hours != null) {
          await preferences.saveSubscriptionUpdateIntervalHours(
            profile.id.toString(),
            hours,
          );
        }
        return profile.copyWith(
          sealed: true,
          subscriptionInfo: SubscriptionInfo.formHString(
            metadata.subscriptionUserinfo,
          ),
          lastUpdateDate: DateTime.now(),
        );
      }
    }
    return profile.update(
      validate: ref.read(coreHandlerProvider).validateProfile,
      userAgent: profile.subscriptionUserAgentValue(
        defaultUserAgent: globalState.ua,
      ),
    );
  };
});

@Riverpod(keepAlive: true)
class ProfilesAction extends _$ProfilesAction {
  CoreController get _core => ref.read(coreHandlerProvider);
  final _autoUpdateBackoff = AutoUpdateBackoff();

  @override
  void build() {}

  ManualSelection? recordManualSelection(String group, String node) {
    final profile = ref.read(currentProfileProvider);
    if (profile == null) return null;
    final selections = profile.overrides.manualSelections;
    final selection = ManualSelection(
      node: node,
      sequence:
          selections.values.fold<int>(
            0,
            (latest, value) =>
                value.sequence > latest ? value.sequence : latest,
          ) +
          1,
      automaticGroup:
          selections[group]?.automaticGroup == true ||
          ref.read(groupsProvider).getGroup(group)?.type.isComputedSelected ==
              true,
    );
    ref
        .read(manualSelectionPendingProvider.notifier)
        .begin(group, selection.sequence);
    ref
        .read(profilesProvider.notifier)
        .put(
          profile.copyWith(
            overrides: profile.overrides.copyWith(
              manualSelections: {...selections, group: selection},
            ),
          ),
        );
    return selection;
  }

  void updateCurrentSelectedMap(String groupName, String proxyName) {
    final currentProfile = ref.read(currentProfileProvider);
    if (currentProfile != null &&
        currentProfile.selectedMap[groupName] != proxyName) {
      final selectedMap = Map<String, String>.from(currentProfile.selectedMap)
        ..[groupName] = proxyName;
      ref
          .read(profilesProvider.notifier)
          .put(currentProfile.copyWith(selectedMap: selectedMap));
    }
  }

  Future<void> deleteProfile(int id) async {
    await ref.read(profilesProvider.notifier).del(id);
    await clearEffect(id);
    final currentProfileId = ref.read(currentProfileIdProvider);
    if (currentProfileId == id) {
      final profiles = ref.read(profilesProvider);
      if (profiles.isNotEmpty) {
        final updateId = profiles.first.id;
        ref.read(currentProfileIdProvider.notifier).value = updateId;
      } else {
        ref.read(currentProfileIdProvider.notifier).value = null;
        unawaited(ref.read(setupActionProvider.notifier).setRunning(false));
      }
    }
  }

  Future<String?> validateConfigWithData(List<int> data) async {
    return _core.validateConfigWithData(data);
  }

  Future<void> autoUpdateProfiles() async {
    final now = DateTime.now();
    for (final id in [
      for (final profile in ref.read(profilesProvider)) profile.id,
    ]) {
      final profile = ref.read(profilesProvider).getProfile(id);
      if (profile == null || !profile.autoUpdate) continue;
      if (!isTianjiSubscriptionProfile(profile)) continue;
      final interval = await _updateInterval(profile);
      final isDue = profile.lastUpdateDate?.add(interval).isBefore(now) ?? true;
      if (!isDue) continue;
      final nextAttempt = _autoUpdateBackoff.nextAttemptAt(id, interval);
      if (nextAttempt != null && now.isBefore(nextAttempt)) continue;
      final isCurrent = id == ref.read(currentProfileIdProvider);
      final ipSince = isCurrent
          ? await preferences.getSubscriptionIpNodesActiveSince(id.toString())
          : null;
      try {
        if (ipSince != null &&
            !ipNodesExpired(
              DateTime.fromMillisecondsSinceEpoch(ipSince),
              now,
            )) {
          await switchCurrentProfileToIpNodes(announce: false);
          continue;
        }
        await updateProfile(profile, showAllEntriesFailedDialog: false);
        if (ipSince != null) {
          await preferences.saveSubscriptionIpNodesActiveSince(
            id.toString(),
            null,
          );
        }
      } catch (e) {
        _autoUpdateBackoff.recordFailure(id, DateTime.now());
        commonPrint.log(compactError(e), logLevel: LogLevel.warning);
      }
    }
  }

  Future<Duration> _updateInterval(Profile profile) async {
    final resolved = TianjiTrafficProfile.resolve(
      profileId: profile.id.toString(),
      url: profile.url,
    );
    if (resolved == null) return profile.autoUpdateDuration;
    final headerHours = await preferences.getSubscriptionUpdateIntervalHours(
      profile.id.toString(),
    );
    final remoteHours = ref.read(remoteConfigProvider)?.profileUpdateHours;
    return resolveSubscriptionUpdateInterval(
      local: profile.autoUpdateDuration,
      headerHours: headerHours,
      remoteHours: remoteHours,
    );
  }

  void putProfile(Profile profile) {
    ref.read(profilesProvider.notifier).put(profile);
    if (ref.read(currentProfileIdProvider) != null) return;
    ref.read(currentProfileIdProvider.notifier).value = profile.id;
  }

  Future<void> _putImportedProfile(Profile profile) async {
    await ref.read(profilesProvider.notifier).putAndWait(profile);
    if (ref.read(currentProfileIdProvider) == null) {
      ref.read(currentProfileIdProvider.notifier).value = profile.id;
    }
  }

  Future<List<Profile>> providerUsers(Profile profile) async {
    if (profile.type == ProfileType.custom) {
      return const [];
    }
    final users = await ref
        .read(clashProvidersActionProvider.notifier)
        .profilesReferencing(ProviderKind.proxy, profile.realLabel);
    return [
      for (final user in users)
        if (user.id != profile.id) user,
    ];
  }

  /// Where a profile's own group takes a name, the name stands for that group.
  Future<List<Profile>> proxyUsers(Set<String> names) async {
    final (ruleTargets, dialerTargets) = await (
      database.rulesDao.targetsNaming(names),
      database.proxyDialersDao.targetsNaming(names),
    ).wait;
    final users = <Profile>[];
    for (final profile in ref.read(profilesProvider)) {
      if (profile.type != ProfileType.custom) {
        continue;
      }
      final groups = await database.proxyGroupsDao.query(profile.id).get();
      final inUse = proxyNamesInUse(
        names.difference({for (final group in groups) group.name}),
        groups: groups,
        ruleTargets: ruleTargets[profile.id] ?? const {},
        dialerTargets: dialerTargets[profile.id] ?? const {},
        overrides: profile.overrides,
      );
      if (inUse.isNotEmpty) {
        users.add(profile);
      }
    }
    return users;
  }

  Future<Set<String>> groupsInUse(int profileId, Set<int> groupIds) async {
    final groups = await database.proxyGroupsDao.query(profileId).get();
    final names = {
      for (final group in groups)
        if (groupIds.contains(group.id)) group.name,
    };
    final (ruleTargets, dialerTargets) = await (
      database.rulesDao.targetsNaming(names),
      database.proxyDialersDao.targetsNaming(names),
    ).wait;
    return proxyNamesInUse(
      names,
      groups: groups.where((group) => !groupIds.contains(group.id)),
      ruleTargets: ruleTargets[profileId] ?? const {},
      dialerTargets: dialerTargets[profileId] ?? const {},
      overrides:
          ref.read(profilesProvider).getProfile(profileId)?.overrides ??
          const ProfileOverrides(),
    );
  }

  Future<void> updateProfiles() async {
    for (final id in [
      for (final profile in ref.read(profilesProvider)) profile.id,
    ]) {
      final profile = ref.read(profilesProvider).getProfile(id);
      if (profile == null || !isTianjiSubscriptionProfile(profile)) continue;
      await updateProfile(profile, showLoading: true);
    }
  }

  Future<void> updateProfile(
    Profile profile, {
    bool showLoading = false,
    bool showAllEntriesFailedDialog = true,
  }) async {
    if (!isTianjiSubscriptionProfile(profile)) {
      dialogs.showBanner(
        currentAppLocalizations.tianjiSubscriptionOnly,
        level: BannerLevel.error,
      );
      return;
    }
    final operation = showLoading
        ? ref.read(updatingKeysProvider.notifier).start(profile.updatingKey)
        : null;
    try {
      ref.read(profilesProvider.notifier).put(profile);
      final updated = await _download(profile);
      _autoUpdateBackoff.recordSuccess(profile.id);
      ref.invalidate(subscriptionUpdateIntervalProvider(profile.id));
      await _storeDownloaded(profile, updated);
    } on SealedProfileException catch (error) {
      // The server's codes are English identifiers; show what to do instead.
      commonPrint.log(
        'sealed profile update failed: ${error.kind.name} ${error.code ?? ''} '
        '${error.message}',
        logLevel: LogLevel.warning,
      );
      throw SealedProfileException(
        kind: error.kind,
        message: sealedProfileErrorMessage(error, currentAppLocalizations),
        statusCode: error.statusCode,
        code: error.code,
      );
    } on SubscriptionAllEntriesFailed {
      commonPrint.log(
        'subscription all entries failed for profile ${profile.id}',
        logLevel: LogLevel.warning,
      );
      if (!showAllEntriesFailedDialog) rethrow;
      presentSubscriptionFailureFeedback();
    } finally {
      if (operation != null) {
        ref
            .read(updatingKeysProvider.notifier)
            .stop(profile.updatingKey, operation);
      }
    }
  }

  Future<Profile> _downloadFrom(Profile profile, Uri target) {
    return profile.update(
      validate: ref.read(coreHandlerProvider).validateProfile,
      userAgent: profile.subscriptionUserAgentValue(
        defaultUserAgent: globalState.ua,
      ),
      fetchUrlOverride: target,
      singleOrigin: true,
    );
  }

  Future<void> _storeDownloaded(Profile profile, Profile updated) async {
    // The download can take minutes; edits and deletes made meanwhile win.
    final latest = ref.read(profilesProvider).getProfile(profile.id);
    if (latest == null) {
      await clearEffect(profile.id);
      return;
    }
    final newProfile = latest.copyWith(
      label: latest.label.takeFirstValid([updated.label]),
      subscriptionInfo: updated.subscriptionInfo,
      lastUpdateDate: updated.lastUpdateDate,
      sealed: latest.sealed || updated.sealed,
    );
    ref.read(profilesProvider.notifier).put(newProfile);
    if (newProfile.sealed) {
      await _removePlaintextProfileFiles(newProfile);
    }
    if (profile.id == ref.read(currentProfileIdProvider)) {
      ref
          .read(setupActionProvider.notifier)
          .applyProfileDebounce(silence: true);
    } else {
      final label = ref
          .read(profilesProvider.notifier)
          .labeled(newProfile)
          .realLabel;
      unawaited(
        ref.read(clashProvidersActionProvider.notifier).applyIfReferenced(
          ProviderKind.proxy,
          {label},
          force: true,
        ),
      );
    }
  }

  /// Once the Core has written the sealed envelope, the public YAML that the
  /// account used before must not stay on disk.
  Future<void> _removePlaintextProfileFiles(Profile profile) async {
    try {
      final yamlFile = File(
        await appPath.getProfilePath(profile.id.toString()),
      );
      if (await yamlFile.exists()) {
        await yamlFile.safeDelete();
      }
      if (profile.id == ref.read(currentProfileIdProvider)) {
        final configFile = File(await appPath.configFilePath);
        if (await configFile.exists()) {
          await configFile.safeDelete();
        }
      }
    } catch (error) {
      commonPrint.log(
        'remove plaintext profile ${profile.id} failed: $error',
        logLevel: LogLevel.warning,
      );
    }
  }

  /// Fetches the first IP-node entry with the profile's own token and applies
  /// it as the current content of that same profile. The saved URL is never
  /// rewritten, so a later update can go back to the domain entries.
  Future<bool> switchCurrentProfileToIpNodes({bool announce = true}) async {
    final profile = ref.read(currentProfileProvider);
    if (profile == null ||
        !isTianjiSubscriptionProfile(profile) ||
        profile.sealed) {
      return false;
    }
    final entry = tianjiIpNodesEntries.firstOrNull;
    if (entry == null) return false;
    final original = Uri.tryParse(profile.url);
    if (original == null) return false;
    final target = original.replace(
      scheme: 'https',
      host: entry.origin.host,
      port: entry.origin.hasPort ? entry.origin.port : 443,
    );
    try {
      final updated = await _downloadFrom(profile, target);
      await preferences.saveSubscriptionIpNodesActiveSince(
        profile.id.toString(),
        DateTime.now(),
      );
      ref.invalidate(subscriptionUpdateIntervalProvider(profile.id));
      await _storeDownloaded(profile, updated);
      if (announce && globalState.navigatorKey.currentContext != null) {
        dialogs.showBanner(currentAppLocalizations.ipNodesSwitchedNotice);
      }
      return true;
    } catch (error) {
      commonPrint.log(
        'switch to ip nodes failed: ${compactError(error)}',
        logLevel: LogLevel.warning,
      );
      return false;
    }
  }

  /// Pulls the domain entries again and, when that works, starts a fresh
  /// observation window instead of waiting for the 24-hour expiry.
  Future<bool> switchBackToRegularLine() async {
    final profile = ref.read(currentProfileProvider);
    if (profile == null || !isTianjiSubscriptionProfile(profile)) return false;
    final profileId = profile.id.toString();
    final activeSince = await preferences.getSubscriptionIpNodesActiveSince(
      profileId,
    );
    if (activeSince == null) return false;
    try {
      final updated = await _download(profile);
      ref.invalidate(subscriptionUpdateIntervalProvider(profile.id));
      await _storeDownloaded(profile, updated);
      await preferences.saveSubscriptionIpNodesActiveSince(profileId, null);
      return true;
    } catch (error) {
      commonPrint.log(
        'switch back to regular line failed: ${compactError(error)}',
        logLevel: LogLevel.warning,
      );
      return false;
    }
  }

  int addCustomProfile(String label) {
    final profile = Profile.custom(label: label);
    putProfile(profile);
    return profile.id;
  }

  void touchProfile(int id) {
    final profile = ref.read(profilesProvider).getProfile(id);
    if (profile == null) return;
    ref
        .read(profilesProvider.notifier)
        .put(profile.copyWith(lastUpdateDate: DateTime.now()));
  }

  Future<CustomProfileImport> readCustomImport(
    int profileId,
    Uint8List bytes,
  ) async {
    final profiles = ref.read(profilesProvider);
    final (ruleProviders, proxies, groupNames) = await (
      database.clashProvidersDao.query().get(),
      database.customProxiesDao.query().get(),
      database.proxyGroupsDao.names(except: profileId).get(),
    ).wait;
    final CustomImportApp app = (
      profileLabels: {
        for (final profile in profiles) ...[profile.label, profile.realLabel],
      },
      profileSources: {
        for (final profile in profiles)
          if (profile.type == ProfileType.url)
            (url: profile.url, ageSecretKey: profile.ageSecretKey):
                profile.realLabel,
      },
      ruleProviderLabels: {
        for (final provider in ruleProviders) provider.label,
      },
      ruleProviderSources: {
        for (final provider in ruleProviders)
          if (provider.isRemote)
            (url: provider.url, ageSecretKey: ''): provider.label,
      },
      proxies: [for (final proxy in proxies) proxy.definition],
      groupNames: groupNames.toSet(),
    );
    try {
      return await compute(readCustomProfileImport, (bytes: bytes, app: app));
    } on CustomImportException catch (error) {
      final appLocalizations = currentAppLocalizations;
      throw MessageException(switch (error.issue) {
        CustomImportIssue.unreadable => appLocalizations.importConfigInvalid,
        CustomImportIssue.ruleType => appLocalizations.failedItem(
          error.item,
          appLocalizations.ruleTextInvalid,
        ),
        CustomImportIssue.entry => appLocalizations.failedItem(
          error.item,
          error.detail,
        ),
      });
    }
  }

  /// [config] replaces what [profileId] holds. The providers it adds are saved
  /// before the groups and rules naming them, and loaded afterwards; the
  /// future completes once they have loaded.
  Future<void> importCustomProfile(int profileId, CustomProfileImport config) {
    final profiles = ref.read(profilesProvider.notifier);
    final clashProviders = ref.read(clashProvidersProvider.notifier);
    final loads = <({String label, Future<void> Function() load})>[];
    for (final (:label, :url, :ageSecretKey, :content)
        in config.proxyProviders) {
      final profile = Profile.normal(
        label: label,
        url: url,
      ).copyWith(ageSecretKey: ageSecretKey);
      profiles.put(profile);
      loads.add((
        label: label,
        load: url.isNotEmpty
            ? () => updateProfile(profile, showLoading: true)
            : () async => profiles.put(
                await profile.saveFile(
                  utf8.encode(content),
                  validate: (path, key) => _core.validateProfile(path, key),
                ),
              ),
      ));
    }
    for (final (:label, :url, ageSecretKey: _, :content)
        in config.ruleProviders) {
      final provider = ClashProvider.create(label: label, url: url);
      clashProviders.put(provider);
      loads.add((
        label: label,
        load: url.isNotEmpty
            ? () => ref
                  .read(resourcesActionProvider.notifier)
                  .updateRuleProvider(provider)
            : () => ref
                  .read(clashProvidersActionProvider.notifier)
                  .putProvider(provider, content: utf8.encode(content)),
      ));
    }
    final customProxies = ref.read(customProxiesProvider.notifier);
    customProxies.putAll([
      for (final definition in config.proxies)
        CustomProxy.fromDefinition(definition),
    ]);
    final proxyIds = {
      for (final proxy in customProxies.value) proxy.name: proxy.id,
    };
    ref.read(proxyGroupsProvider(profileId).notifier).setAll([
      for (final group in config.proxyGroups) group.copyWith(id: snowflake.id),
    ]);
    ref.read(profileRulesProvider(profileId).notifier).setAll([
      for (final rule in config.rules) rule.copyWith(id: snowflake.id),
    ]);
    ref.read(proxyDialersProvider(profileId).notifier).setAll({
      for (final MapEntry(:key, :value) in config.dialers.entries)
        ?proxyIds[key]: value,
    });
    profiles.updateProfile(
      profileId,
      (profile) => profile.copyWith(overrides: config.overrides),
    );
    return globalState.batchRun(
      loads,
      (item) => item.load(),
      label: (item) => item.label,
      concurrency: maxConcurrentImports,
      tag: null,
    );
  }

  void _showProfiles() {
    if (globalState.navigatorKey.currentState?.canPop() ?? false) {
      globalState.navigatorKey.currentState?.popUntil((route) => route.isFirst);
    }
    final business = isTianjiSubscriptionProfile(
      ref.read(currentProfileProvider),
    );
    ref.read(currentPageLabelProvider.notifier).value = business
        ? PageLabel.account
        : PageLabel.profiles;
  }

  Future<String?> addProfileFromLink(
    String link, {
    String? label,
    String ageSecretKey = '',
    Duration? autoUpdateDuration,
    bool keepDialogOpen = false,
    FutureOr<void> Function()? onCancelled,
  }) async {
    final normalizedLink = link.trim();
    if (!isTianjiSubscriptionUrl(normalizedLink)) {
      final message = currentAppLocalizations.tianjiSubscriptionOnly;
      if (!keepDialogOpen) {
        dialogs.showBanner(message, level: BannerLevel.error);
      }
      return message;
    }
    if (!keepDialogOpen) _showProfiles();
    final loading = ref.read(loadingProvider(LoadingTag.profiles).notifier);
    loading.start();
    try {
      final existing = ref
          .read(profilesProvider)
          .where(
            (profile) =>
                profile.type == ProfileType.url &&
                profile.url.trim() == normalizedLink,
          )
          .firstOrNull;
      if (existing != null) {
        await updateProfile(existing, showLoading: true);
        if (ref.read(profilesProvider).getProfile(existing.id)
            case final updated?) {
          await database.profiles.put(updated.toCompanion());
        }
        if (ref.read(currentProfileIdProvider) == null) {
          ref.read(currentProfileIdProvider.notifier).value = existing.id;
        }
        if (!keepDialogOpen) {
          dialogs.showBanner(
            currentAppLocalizations.profileAlreadyExistsUpdated,
          );
        }
        return null;
      }
      final profile = Profile.normal(label: label, url: normalizedLink);
      final updated = await _withAgeSecretKey(
        profile.copyWith(ageSecretKey: ageSecretKey),
        _download,
      );
      final result = autoUpdateDuration == null
          ? updated
          : updated.copyWith(autoUpdateDuration: autoUpdateDuration);
      await _putImportedProfile(result);
      if (!keepDialogOpen) {
        dialogs.showBanner(currentAppLocalizations.profileImportSuccess);
      }
      return null;
    } on AgeSecretKeyRequiredException {
      await onCancelled?.call();
      return null;
    } catch (error) {
      final message = userFacingErrorMessage(error, currentAppLocalizations);
      if (!keepDialogOpen) {
        dialogs.showBanner(message, level: BannerLevel.error);
      }
      return message;
    } finally {
      await loading.stop();
    }
  }

  /// Ids are taken up front so the list keeps the order of [links]; the share
  /// links among them make up one profile, in the place of the first.
  Future<void> addProfilesFromLinks(List<String> links) async {
    _showProfiles();
    var succeeded = 0;
    var updated = 0;
    var failed = 0;
    String? firstFailure;
    for (final link in links) {
      final normalizedLink = link.trim();
      if (!isTianjiSubscriptionUrl(normalizedLink)) {
        failed++;
        firstFailure ??= currentAppLocalizations.tianjiSubscriptionOnly;
        continue;
      }
      final existing = ref
          .read(profilesProvider)
          .where(
            (profile) =>
                profile.type == ProfileType.url &&
                profile.url.trim() == normalizedLink,
          )
          .firstOrNull;
      final loading = ref.read(loadingProvider(LoadingTag.profiles).notifier);
      loading.start();
      try {
        if (existing != null) {
          await updateProfile(existing, showLoading: true);
          if (ref.read(profilesProvider).getProfile(existing.id)
              case final updated?) {
            await database.profiles.put(updated.toCompanion());
          }
          if (ref.read(currentProfileIdProvider) == null) {
            ref.read(currentProfileIdProvider.notifier).value = existing.id;
          }
          updated++;
        } else {
          final profile = await _download(Profile.normal(url: normalizedLink));
          await _putImportedProfile(profile);
          succeeded++;
        }
      } catch (error) {
        failed++;
        firstFailure ??= userFacingErrorMessage(error, currentAppLocalizations);
      } finally {
        await loading.stop();
      }
    }
    dialogs.showBanner(
      currentAppLocalizations.profileBatchImportSummary(
        succeeded,
        updated,
        failed,
        firstFailure ?? currentAppLocalizations.none,
      ),
      level: failed > 0 ? BannerLevel.error : BannerLevel.success,
    );
  }

  /// Downloads and selects a subscription without showing progress, errors or
  /// the profile list, so the onboarding flow owns the whole interaction.
  Future<Profile> importForOnboarding(String url) async {
    final normalized = url.trim();
    if (!isTianjiSubscriptionUrl(normalized)) {
      throw MessageException(currentAppLocalizations.tianjiSubscriptionOnly);
    }
    final profile = await _download(Profile.normal(url: normalized));
    await _putImportedProfile(profile);
    return profile;
  }

  Future<Profile> _download(Profile profile) =>
      ref.read(profileDownloaderProvider)(profile);

  Future<Profile> _withAgeSecretKey(
    Profile profile,
    Future<Profile> Function(Profile profile) save,
  ) async {
    try {
      return await save(profile);
    } on AgeSecretKeyRequiredException {
      final key = (await dialogs.showAgeSecretKeyInput())?.trim();
      if (key == null || key.isEmpty) {
        rethrow;
      }
      return save(profile.copyWith(ageSecretKey: key));
    }
  }

  Future<void> addProfileFormQrCode() async {
    final url = await globalState.safeRun(picker.pickerConfigQRCode);
    if (url == null) return;
    await addProfileFromLink(url);
  }

  Future<void> clearEffect(int profileId) async {
    final sealed = ref.read(profilesProvider).getProfile(profileId)?.sealed;
    final profilePath = sealed == true
        ? await appPath.getSealedProfilePath(profileId.toString())
        : await appPath.getProfilePath(profileId.toString());
    final profileFile = File(profilePath);
    final isExists = await profileFile.exists();
    if (isExists) {
      await profileFile.safeDelete(recursive: true);
    }
    try {
      await _core.clearEffect(profileId);
    } catch (error) {
      commonPrint.log(
        'clearEffect($profileId) failed: $error',
        logLevel: coreFailureLogLevel(error),
      );
    }
  }
}
