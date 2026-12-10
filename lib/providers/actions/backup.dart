part of '../action.dart';

const cloudBackupAutoDebounce = Duration(minutes: 5);
const cloudBackupAutoMinInterval = Duration(hours: 24);

final cloudBackupClientProvider = Provider<CloudBackupClient>(
  (ref) => CloudBackupClient(),
);

@Riverpod(keepAlive: true)
class BackupAction extends _$BackupAction {
  Timer? _autoBackupTimer;
  var _inFlight = false;

  @override
  void build() {
    ref.onDispose(() {
      _autoBackupTimer?.cancel();
      _autoBackupTimer = null;
    });
  }

  Future<
    ({
      TianjiTrafficProfile traffic,
      Profile profile,
      String installationId,
      String scopeKey,
      TianjiTrafficAuthenticator authenticator,
    })?
  >
  _resolveAuthContext() async {
    final current = ref.read(currentProfileProvider);
    final trafficProfile = resolveTianjiProfile(current);
    if (current == null || trafficProfile == null) return null;
    final traffic = ref.read(trafficStatsProvider);
    await traffic.start();
    final installationId = traffic.installationId;
    final scopeKey = traffic.scopeKey;
    if (installationId == null ||
        installationId.isEmpty ||
        scopeKey == null ||
        scopeKey.isEmpty) {
      return null;
    }
    final authenticator = ref.read(trafficAuthenticatorFactoryProvider)(
      trafficProfile,
    );
    if (authenticator is! TianjiTrafficAuthenticator) return null;
    return (
      traffic: trafficProfile,
      profile: current,
      installationId: installationId,
      scopeKey: scopeKey,
      authenticator: authenticator,
    );
  }

  Future<Map<String, Object?>> _collectBackupData(Profile profile) async {
    final rules = await database.rulesDao.queryProfileRules(profile.id).get();
    return buildCloudBackupData(
      appSetting: ref.read(appSettingProvider),
      clashConfig: ref.read(patchClashConfigProvider),
      networkSetting: ref.read(networkSettingProvider),
      vpnSetting: ref.read(vpnSettingProvider),
      themeSetting: ref.read(themeSettingProvider),
      tianjiProfile: profile,
      customRules: [for (final rule in rules) rule.rawValue],
    );
  }

  Future<CloudBackupSnapshot?> fetchCloudPreview() async {
    final ctx = await _resolveAuthContext();
    if (ctx == null) {
      throw MessageException(currentAppLocalizations.tianjiSubscriptionOnly);
    }
    final authEndpoint = ctx.traffic.origin.replace(path: cloudBackupPath);
    return ref
        .read(cloudBackupClientProvider)
        .fetch(
          primaryOrigin: ctx.traffic.origin,
          authorization: (_) => ctx.authenticator.authorizationForEndpoint(
            authEndpoint,
            installationId: ctx.installationId,
            scopeKey: ctx.scopeKey,
          ),
          invalidate: (_) => ctx.authenticator.invalidateEndpoint(
            endpoint: authEndpoint,
            installationId: ctx.installationId,
            scopeKey: ctx.scopeKey,
          ),
        );
  }

  Future<CloudBackupPutResult> backupNow({int? baseRevisionOverride}) async {
    final ctx = await _resolveAuthContext();
    if (ctx == null) {
      throw MessageException(currentAppLocalizations.tianjiSubscriptionOnly);
    }
    final baseRevision =
        baseRevisionOverride ?? await preferences.getCloudBackupRevision();
    final data = await _collectBackupData(ctx.profile);
    final authEndpoint = ctx.traffic.origin.replace(path: cloudBackupPath);
    String appVersion = 'unknown';
    try {
      appVersion = globalState.packageInfo.version;
    } catch (_) {}
    final result = await ref
        .read(cloudBackupClientProvider)
        .upload(
          primaryOrigin: ctx.traffic.origin,
          authorization: (_) => ctx.authenticator.authorizationForEndpoint(
            authEndpoint,
            installationId: ctx.installationId,
            scopeKey: ctx.scopeKey,
          ),
          invalidate: (_) => ctx.authenticator.invalidateEndpoint(
            endpoint: authEndpoint,
            installationId: ctx.installationId,
            scopeKey: ctx.scopeKey,
          ),
          baseRevision: baseRevision,
          platform: cloudBackupPlatformName(),
          appVersion: appVersion,
          data: data,
        );
    await preferences.setCloudBackupRevision(result.revision);
    await preferences.setLastBackupAt(result.updatedAt.toLocal());
    return result;
  }

  Future<void> restoreFromSnapshot(CloudBackupSnapshot snapshot) async {
    final data = snapshot.data;
    if (data['app_setting'] case final Map rawApp) {
      ref.read(appSettingProvider.notifier).value = AppSettingProps.fromJson(
        Map<String, dynamic>.from(rawApp),
      );
    }
    if (data['clash_config'] case final Map rawClash) {
      final current = ref.read(patchClashConfigProvider);
      final parsed = PatchClashConfig.fromJson(
        Map<String, dynamic>.from(rawClash),
      );
      ref.read(patchClashConfigProvider.notifier).value = parsed.copyWith(
        secret: current.secret,
        externalController: current.externalController,
      );
    }
    if (data['network_setting'] case final Map rawNetwork) {
      final current = ref.read(networkSettingProvider);
      final parsed = NetworkProps.fromJson(
        Map<String, dynamic>.from(rawNetwork),
      );
      ref.read(networkSettingProvider.notifier).value = parsed.copyWith(
        authentication: current.authentication,
        tunAuthorizationDeclined:
            ref.read(patchClashConfigProvider).tun.enable &&
            current.tunAuthorizationDeclined,
      );
    }
    if (data['vpn_setting'] case final Map rawVpn) {
      final current = ref.read(vpnSettingProvider);
      final parsed = VpnProps.fromJson(Map<String, dynamic>.from(rawVpn));
      final accessControlProps = parsed.accessControlProps.hasPackages
          ? parsed.accessControlProps
          : current.accessControlProps;
      ref.read(vpnSettingProvider.notifier).value = parsed.copyWith(
        accessControlProps: accessControlProps,
      );
    }
    if (data['theme_setting'] case final Map rawTheme) {
      ref.read(themeSettingProvider.notifier).value = ThemeProps.fromJson(
        Map<String, dynamic>.from(rawTheme),
      );
    }
    final currentProfile = ref.read(currentProfileProvider);
    if (currentProfile != null && isTianjiSubscriptionProfile(currentProfile)) {
      if (data['tianji_preferences'] case final Map rawPrefs) {
        final selectedMap = rawPrefs['selected_map'] is Map
            ? Map<String, String>.from(rawPrefs['selected_map'] as Map)
            : currentProfile.selectedMap;
        final currentGroupName = rawPrefs['current_group_name'] is String
            ? rawPrefs['current_group_name'] as String
            : currentProfile.currentGroupName;
        final overrides = rawPrefs['overrides'] is Map
            ? ProfileOverrides.fromJson(
                Map<String, dynamic>.from(rawPrefs['overrides'] as Map),
              )
            : currentProfile.overrides;
        ref
            .read(profilesProvider.notifier)
            .put(
              currentProfile.copyWith(
                selectedMap: selectedMap,
                currentGroupName: currentGroupName,
                overrides: overrides,
              ),
            );
      }
      if (data['custom_rules'] case final List rawRules) {
        final restoredRules = [
          for (final item in rawRules)
            if (item is String && item.trim().isNotEmpty)
              Rule.parse(item.trim()),
        ];
        ref
            .read(profileRulesProvider(currentProfile.id).notifier)
            .setAll(restoredRules);
      }
    }
    await preferences.setCloudBackupRevision(snapshot.revision);
    await preferences.setLastBackupAt(snapshot.updatedAt.toLocal());
  }

  void scheduleAutoBackup({
    Duration debounce = cloudBackupAutoDebounce,
    Duration minInterval = cloudBackupAutoMinInterval,
  }) {
    if (!kTianjiCloudBackupEnabled) return;
    final current = ref.read(currentProfileProvider);
    if (!isTianjiSubscriptionProfile(current)) return;
    _autoBackupTimer?.cancel();
    _autoBackupTimer = Timer(debounce, () {
      unawaited(_runAutoBackup(minInterval: minInterval));
    });
  }

  Future<void> _runAutoBackup({required Duration minInterval}) async {
    if (!kTianjiCloudBackupEnabled || _inFlight || !ref.mounted) return;
    final current = ref.read(currentProfileProvider);
    if (!isTianjiSubscriptionProfile(current)) return;
    final lastAutoMs = await preferences.getLastAutoCloudBackupAt();
    if (lastAutoMs != null) {
      final elapsed = DateTime.now().difference(
        DateTime.fromMillisecondsSinceEpoch(lastAutoMs),
      );
      if (elapsed < minInterval) return;
    }
    _inFlight = true;
    try {
      await backupNow();
      await preferences.setLastAutoCloudBackupAt(DateTime.now());
    } catch (error) {
      commonPrint.log(
        '[BACKUP] auto backup skipped: ${compactError(error)}',
        logLevel: LogLevel.warning,
      );
    } finally {
      _inFlight = false;
    }
  }
}
