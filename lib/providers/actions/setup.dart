part of '../action.dart';

enum _SetupTaskResult { completed, handoffToCoreRestart, failed }

typedef _SetupInputs = (
  SetupState,
  PatchClashConfig,
  NetworkProps,
  SetupParams,
);

typedef BuiltProfile = ({
  String yaml,
  String md5,
  ConfigCounts counts,
  bool sceneUnconfirmed,
  SetupBase? base,
});

(
  int?,
  ProfileType?,
  String?,
  DateTime?,
  String?,
  String?,
  Map<String, ManualSelection>?,
)
_profileBuildKey(Profile? profile) => (
  profile?.id,
  profile?.type,
  profile?.url,
  profile?.lastUpdateDate,
  profile?.overrides.residentialExit,
  profile?.overrides.residentialSubscriptionFingerprint,
  profile?.overrides.manualSelections,
);

const _closestBeats = Duration(milliseconds: 500);

// The gateway certificate lives 24 hours and renews inside its last 8.
/// Checks the gateway certificate often enough that a missed renewal (sleep,
/// a network that was down) is retried within minutes; a check that finds a
/// valid certificate only reads a file.
const deviceAuthRefreshInterval = Duration(minutes: 5);

/// After the server refuses a certificate for policy (key protection, an
/// unverified device, a blocked account), do not ask again sooner than this.
const gatewayCertificateRefusalCooldown = Duration(minutes: 30);

/// Refusals that stay true until the device or account changes; a paused
/// line (assured_disabled, risk hold) is asked about again next time.
const _lastingCertificateRefusals = {
  'key_protection_required',
  'attestation_required',
  'csr_key_mismatch',
  'device_key_invalid',
  'entitlement_required',
};

/// Refusals the user can fix by binding this device again (a key from a
/// build that kept it in a plain file).
const _rebindCertificateRefusals = {
  'key_protection_required',
  'csr_key_mismatch',
  'device_key_invalid',
};

/// Posts a desktop system notification; set by the tray manager so the
/// providers layer does not import the platform tray package.
Future<bool> Function(String title, String body, String route)? desktopNotifier;

/// On desktop every window focus counts as a foreground; retry a gateway
/// that gave up at most this often from focus alone.
const assuredForegroundRetryThrottle = Duration(minutes: 10);

int _nextRunTime(int? shown, Duration elapsed) {
  final rounded = (elapsed.inMilliseconds / 1000).round() * 1000;
  if (shown == null) {
    return rounded;
  }
  final next = shown + 1000;
  return (next - elapsed.inMilliseconds).abs() > 1000 ? rounded : next;
}

class _RunRequest {
  final bool running;
  final bool initialize;

  /// Adopts a run the Android service has, config and groups alike.
  final bool resume;
  final DateTime? previousStartTime;

  const _RunRequest({
    required this.running,
    required this.initialize,
    required this.resume,
    required this.previousStartTime,
  });
}

@Riverpod(keepAlive: true)
class SetupAction extends _$SetupAction {
  CoreController get _core => ref.read(coreHandlerProvider);

  Timer? _runtimeTimer;
  Timer? _deviceAuthTimer;
  ({String deviceId, DateTime until})? _certificateRefused;
  String? _pushedDeviceAuthChain;
  DateTime? _lastForegroundAssuredRetry;
  String? _lastCertificateOutcome;
  bool _rebindNoticeShown = false;
  final _setupScheduler = SerialTaskScheduler();
  final _listenerScheduler = SerialTaskScheduler();
  _RunRequest? _latestRunRequest;
  DateTime? _startTime;
  DateTime? _runTimeMovedAt;
  var _resumeOnRestart = false;
  _SetupInputs? _appliedInputs;
  var _lastPushDuration = Duration.zero;
  var _pendingForceApply = false;
  final Set<int> _sealedRefreshed = {};
  Timer? _sealedRetryTimer;
  var _sealedRetryDelay = _sealedRetryMin;
  String? _sealedRefreshError;

  static const _sealedRetryMin = Duration(seconds: 2);
  static const _sealedRetryMax = Duration(seconds: 15);

  Duration get lastPushDuration => _lastPushDuration;

  bool _resetBackoffOnNextPush = false;

  bool get _isRunning => _startTime != null && _startTime!.isBeforeNow;

  @override
  void build() {
    ref.onDispose(_stopRuntimeTicker);
    ref.onDispose(() => _syncDeviceAuthTimer(false));
    ref.onDispose(() => _sealedRetryTimer?.cancel());
    ref.listen(appVisibleProvider, (_, _) => _syncRuntimeTicker());
    ref.listen(
      appSettingProvider.select((state) => state.showTrayTitle),
      (_, _) => _syncRuntimeTicker(),
    );
  }

  bool get _isTrafficShown =>
      ref.read(appVisibleProvider) ||
      (system.isMacOS &&
          !ref.read(safeModeProvider) &&
          ref.read(appSettingProvider).showTrayTitle);

  SetupParams get _setupParams {
    final profile = ref.read(currentProfileProvider);
    return SetupParams(
      selectedMap: {
        ...ref.read(selectedMapProvider),
        if (!isResidentialPolicyActive(profile))
          for (final entry
              in profile?.overrides.manualSelections.entries ??
                  const <MapEntry<String, ManualSelection>>[])
            entry.key: entry.value.node,
      },
      options: ref.read(coreOptionsProvider),
    );
  }

  // Manual overrides are already tracked by SetupState; RPC-only picks are not.
  SetupParams get _appliedParams =>
      _setupParams.copyWith(selectedMap: const {});

  Future<bool> fullSetup() async {
    if (!ref.read(initProvider)) return true;
    ref.read(proxiesActionProvider.notifier).cancelDelayTests();
    ref.read(delayDataSourceProvider.notifier).value = {};
    final setupResult = applyProfile(force: true);
    ref.read(logsProvider.notifier).value = FixedList(maxLogsLength);
    ref.read(requestsProvider.notifier).value = FixedList(maxRequestsLength);
    ref.read(dnsQueriesProvider.notifier).value = FixedList(
      maxDnsQueriesLength,
    );
    ref.read(dnsQueryCountProvider.notifier).value = 0;
    ref.read(requestCountProvider.notifier).value = 0;
    try {
      return await setupResult;
    } catch (e, s) {
      commonPrint.log('fullSetup ===> ${compactError(e)}, $s');
      return false;
    }
  }

  void _setLocalRunning(bool running) {
    _stopRuntimeTicker();
    if (running != (_deviceAuthTimer != null)) {
      _syncDeviceAuthTimer(running);
      // Turning the connection on is the user asking to use it: a gateway
      // the core gave up on earlier is tried again at once. The core
      // process can outlive a stop/start, and with it the give-up state.
      // The next device-auth push (the start's config push) carries it.
      if (running) _resetBackoffOnNextPush = true;
    }
    if (!running) {
      _startTime = null;
      debouncer.cancel(FunctionTag.applyProfile);
      _pendingForceApply = false;
      _updateRunTime();
      return;
    }

    _startTime ??= DateTime.now();
    _updateRunTime();
    _syncRuntimeTicker();
  }

  void _syncRuntimeTicker() {
    if (_startTime == null || !_isTrafficShown) {
      _stopRuntimeTicker();
      return;
    }
    if (_runtimeTimer != null) {
      return;
    }
    _refreshRunningState();
    _runtimeTimer = Timer.periodic(
      const Duration(seconds: 1),
      (_) => _refreshRunningState(),
    );
  }

  void _stopRuntimeTicker() {
    _runtimeTimer?.cancel();
    _runtimeTimer = null;
  }

  // The runtime waits for its tick's traffic, so both redraw in one frame.
  void _refreshRunningState() {
    unawaited(
      ref
          .read(commonActionProvider.notifier)
          .updateTraffic()
          .whenComplete(_updateRunTime),
    );
  }

  void _updateRunTime() {
    final startTime = _startTime;
    final runTime = ref.read(runTimeProvider.notifier);
    if (startTime == null) {
      _runTimeMovedAt = null;
      runTime.value = null;
      return;
    }
    final now = DateTime.now();
    final movedAt = _runTimeMovedAt;
    // Starting sets it just before the first tick's read returns.
    if (movedAt != null && now.difference(movedAt) < _closestBeats) {
      return;
    }
    _runTimeMovedAt = now;
    runTime.value = _nextRunTime(runTime.value, now.difference(startTime));
  }

  @protected
  Future<DateTime?> serviceStartTime() async => service?.getRunTime();

  Future<void> initStatus() async {
    if (!globalState.needInitStatus) {
      return;
    }
    _startTime = await serviceStartTime();
    final autoRun = ref.read(appSettingProvider).autoRun;
    commonPrint.log(
      '[SETUP] initStatus begin (serviceRunning=$_isRunning, autoRun=$autoRun)',
    );
    if (_isRunning) {
      globalState.lastConfigMd5 = await preferences.getAppliedConfigMd5();
      await _run(true, initialize: true, resume: true);
    } else if (autoRun) {
      await setRunning(true, initialize: true);
    } else {
      await globalState.safeRun(() => applyProfile(force: true));
    }
  }

  bool get wantsRunning => ref.read(isStartProvider) || _resumeOnRestart;

  /// The lost session gets no stop; work begun for the old run stops counting.
  void onCoreLost() {
    if (_startTime == null) {
      return;
    }
    _resumeOnRestart = true;
    _latestRunRequest = null;
    _setLocalRunning(false);
    ref.read(runningVpnOptionsProvider.notifier).value = null;
  }

  void resumeOnRestart() {
    _resumeOnRestart = true;
  }

  Future<bool> setRunning(bool running, {bool initialize = false}) {
    if (running && !initialize && !ref.read(initProvider)) {
      return Future.value(true);
    }
    return _run(running, initialize: running && initialize);
  }

  Future<bool> _run(
    bool running, {
    required bool initialize,
    bool resume = false,
  }) {
    final request = _RunRequest(
      running: running,
      initialize: initialize,
      resume: resume,
      previousStartTime: _startTime,
    );
    _latestRunRequest = request;
    _resumeOnRestart = false;
    _setLocalRunning(running);
    if (request.initialize) {
      globalState.needInitStatus = false;
    }
    return running ? _start(request) : _stop(request);
  }

  Future<bool> _start(_RunRequest request) async {
    if (request.initialize) {
      var applied = false;
      try {
        applied = await applyProfile(
          force: false,
          preloadInvoke: () => _startCoreRunning(request),
        );
      } catch (_) {
        applied = false;
      }
      if (!applied && _isCurrent(request)) {
        await globalState.safeRun(() => setRunning(false));
      }
      return applied;
    }

    try {
      await _startCoreRunning(request);
    } catch (_) {
      _rollbackRunning(request);
      rethrow;
    }
    final applied = await inputsApplied();
    if (_isCurrent(request) && !applied) {
      applyProfileDebounce(force: true, silence: true);
    }
    return true;
  }

  Future<void> _startCoreRunning(_RunRequest request) async {
    try {
      await _setCoreRunning(request);
    } catch (error) {
      if (_isCurrent(request) || !_isUnanswered(error)) {
        rethrow;
      }
    }
  }

  Future<bool> _stop(_RunRequest request) async {
    (Object, StackTrace)? unanswered;
    try {
      await _setCoreRunning(request);
    } catch (error, stackTrace) {
      if (!_isUnanswered(error)) {
        _rollbackRunning(request);
        rethrow;
      }
      unanswered = (error, stackTrace);
    }
    if (!_isCurrent(request)) {
      return true;
    }
    resetCoreTraffic();
    ref.read(trafficsProvider.notifier).clear();
    ref.read(totalTrafficProvider.notifier).value = const Traffic();
    // A silent Core is gone or hung; running again would proxy traffic to it.
    if (unanswered case (final error, final stackTrace)) {
      Error.throwWithStackTrace(error, stackTrace);
    }
    return true;
  }

  Future<void> _setCoreRunning(_RunRequest request) {
    return _listenerScheduler.run(() async {
      if (!_isCurrent(request) ||
          request.running && ref.read(suspendProvider) ||
          ref.read(safeModeProvider)) {
        return;
      }
      await _setListening(request.running);
    });
  }

  Future<void> _setListening(bool running) async {
    final watch = Stopwatch()..start();
    final vpnOptions = await ref.read(vpnOptionsProvider.future);
    try {
      await setCoreRunning(running);
    } catch (error) {
      commonPrint.log(
        '[SETUP] setCoreRunning($running) failed '
        '(${watch.elapsedMilliseconds}ms): ${compactError(error)}',
        logLevel: LogLevel.warning,
      );
      if (_isUnanswered(error)) {
        ref.read(runningVpnOptionsProvider.notifier).value = null;
      }
      rethrow;
    }
    commonPrint.log(
      '[SETUP] setCoreRunning($running) done (${watch.elapsedMilliseconds}ms)',
    );
    ref.read(runningVpnOptionsProvider.notifier).value = running
        ? vpnOptions
        : null;
  }

  bool _isUnanswered(Object error) =>
      isUnansweredCoreError(error) ||
      error is CoreMethodException && error.code == 'service_refused';

  /// An excluded SSID parks the listener without ending the run.
  void syncSuspend() {
    debouncer.call(FunctionTag.suspend, () {
      return _listenerScheduler.run(() async {
        if (!ref.read(isStartProvider) || ref.read(safeModeProvider)) {
          return;
        }
        try {
          await _setListening(!ref.read(suspendProvider));
        } catch (error) {
          if (!_isUnanswered(error)) {
            rethrow;
          }
        }
      });
    });
  }

  Future<void> restartVpn() async {
    if (!ref.read(isStartProvider)) {
      return;
    }
    await setRunning(false);
    await setRunning(true);
  }

  void _rollbackRunning(_RunRequest request) {
    if (!_isCurrent(request)) {
      return;
    }
    _startTime = request.previousStartTime;
    _setLocalRunning(!request.running);
  }

  bool _isCurrent(_RunRequest request) => identical(_latestRunRequest, request);

  Future<void> updateConfigDebounce() async {
    debouncer.call(FunctionTag.updateConfig, updateConfig);
  }

  @protected
  Future<void> setCoreRunning(bool running) {
    return running ? _core.startListener() : _core.stopListener();
  }

  @protected
  void resetCoreTraffic() {
    _core.resetTraffic();
  }

  @visibleForTesting
  Future<void> updateConfig() async {
    await globalState.safeRun(() async {
      final profile = ref.read(currentProfileProvider);
      final profileId = profile?.id;
      final identity = resolveTianjiProfile(profile)?.fingerprint;
      final patchConfig = ref.read(patchClashConfigProvider);
      final shouldContinueSetup = await requestAdmin(patchConfig.tun.enable);
      if (!shouldContinueSetup) {
        await _restartCoreAfterAuthorization();
        return;
      }
      final latest = ref.read(currentProfileProvider);
      if (latest?.id != profileId ||
          resolveTianjiProfile(latest)?.fingerprint != identity) {
        return;
      }
      final networkSetting = ref.read(networkSettingProvider);
      await _core.updateConfig(
        _effectivePatchConfig(
          patchConfig,
          residentialActive: isResidentialPolicyActive(latest),
          forceFindProcess: networkSetting
              .forcedAppMatchSpecsFor(currentAppProxyPlatform)
              .isNotEmpty,
        ).toUpdateParams(
          authentication: networkSetting.authentication.credentials,
          options: ref.read(coreOptionsProvider),
        ),
      );
    });
  }

  @protected
  Duration get minApplyDebounce => const Duration(seconds: 2);

  /// A push held up by a rule-set download or a Core timeout says little
  /// about the load, yet would hold back every apply after it.
  @protected
  Duration get maxApplyDebounce => const Duration(seconds: 10);

  void applyProfileDebounce({bool silence = false, bool force = false}) {
    _pendingForceApply |= force;
    debouncer.call(
      FunctionTag.applyProfile,
      (silence) {
        final force = _pendingForceApply;
        _pendingForceApply = false;
        applyProfile(silence: silence, force: force);
      },
      args: [silence],
      duration: Duration(
        microseconds: _lastPushDuration.inMicroseconds.clamp(
          minApplyDebounce.inMicroseconds,
          maxApplyDebounce.inMicroseconds,
        ),
      ),
    );
  }

  void changeMode(Mode mode) {
    ref
        .read(patchClashConfigProvider.notifier)
        .update((state) => state.copyWith(mode: mode));
    if (mode == Mode.global) {
      ref
          .read(proxiesActionProvider.notifier)
          .updateCurrentGroupName(GroupName.GLOBAL.name);
    }
  }

  /// For leaving an editor: a profile whose inputs match the config the Core
  /// already runs is not rebuilt, which on a large profile takes a while.
  void autoApplyProfile() {
    runAfterFrame(() async {
      if (!await inputsApplied()) {
        await applyProfile();
      }
    });
  }

  void applyIfGlobalRulesUsed() {
    final profile = ref.read(currentProfileProvider);
    if (profile == null ||
        profile.type == ProfileType.custom ||
        profile.extendType != ExtendType.standard) {
      return;
    }
    applyProfileDebounce(silence: true);
  }

  /// Whether the Core runs what the current profile and settings make now.
  Future<bool> inputsApplied() async {
    final applied = _appliedInputs;
    if (applied == null) {
      return false;
    }
    final profileId = ref.read(currentProfileIdProvider);
    final profile = ref.read(currentProfileProvider);
    final SetupState setupState;
    try {
      setupState = await ref.read(setupStateProvider(profileId).future);
    } catch (_) {
      return false;
    }
    return applied ==
        (
          setupState,
          _effectivePatchConfig(
            ref.read(patchClashConfigProvider),
            residentialActive: isResidentialPolicyActive(profile),
          ),
          ref.read(networkSettingProvider),
          _appliedParams,
        );
  }

  // False means building the profile, the config write, or the Core setup
  // step failed; a profile that fails to build is still pushed to the Core
  // as the empty config so it never keeps serving the previous one.
  // authorizeCore failures still throw.
  Future<bool> applyProfile({
    bool silence = false,
    bool force = false,
    Future<void> Function()? preloadInvoke,
  }) async {
    final result = await _runSetup(
      force: force,
      silence: silence,
      preloadInvoke: preloadInvoke,
    );
    return result != _SetupTaskResult.failed;
  }

  Future<_SetupTaskResult> _runSetup({
    bool silence = false,
    bool force = false,
    Future<void> Function()? preloadInvoke,
  }) async {
    final result = await _setupScheduler.run(() {
      return _setupConfig(
        force: force,
        silence: silence,
        preloadInvoke: preloadInvoke,
        onUpdated: () async {
          await ref.read(proxiesActionProvider.notifier).updateGroups();
          await ref.read(providersProvider.notifier).syncProviders();
        },
      );
    });
    if (result != _SetupTaskResult.handoffToCoreRestart) {
      return result;
    }
    // Release the current serial task before restartCore reapplies the profile.
    final restarted = await _restartCoreAfterAuthorization();
    return restarted ? _SetupTaskResult.completed : _SetupTaskResult.failed;
  }

  Future<bool> _restartCoreAfterAuthorization() async {
    try {
      return await ref.read(coreActionProvider.notifier).restartCore();
    } catch (_) {
      _forgetTunAuthorization();
      rethrow;
    }
  }

  /// A restart asks first, as [_setupConfig] would before handing off to it:
  /// the apply inside the restart must not hand off to the restart it runs in.
  /// Returns whether it was granted now.
  Future<bool> _authorizeTunBeforeRestart() async {
    return !await requestAdmin(ref.read(patchClashConfigProvider).tun.enable);
  }

  void _forgetTunAuthorization() {
    ref.read(authorizedTunEnableProvider.notifier).value =
        TunAuthorizationState.none;
  }

  /// With a base, [BuiltProfile.yaml] is only the overlay the Core applies.
  Future<BuiltProfile> getProfile({
    required SetupState setupState,
    required PatchClashConfig patchConfig,
  }) async {
    final residentialEnabled = setupState.residentialActive;
    final selectedResidentialExit = residentialEnabled
        ? setupState.residentialExit
        : null;
    final profileId = setupState.profileId;
    if (profileId == null) {
      return (
        yaml: '',
        md5: '',
        counts: configCountsOf(const {}),
        sceneUnconfirmed: false,
        base: null,
      );
    }
    final defaultUA = globalState.packageInfo.ua;
    final networkSetting = ref.read(networkSettingProvider);
    final appendSystemDns = networkSetting.appendSystemDns;
    final forcedAppMatchSpecs = networkSetting.forcedAppMatchSpecsFor(
      currentAppProxyPlatform,
    );
    final forcedAppRoutes = networkSetting.forcedAppRoutesFor(
      currentAppProxyPlatform,
    );
    final hasExtraAppGroups = forcedAppRoutes.any(
      (route) => route.targets.length >= 2,
    );
    final isCustom = setupState.profileType == ProfileType.custom;
    final sealed =
        ref.read(profilesProvider).getProfile(profileId)?.sealed ?? false;
    final scriptContent =
        !isCustom && setupState.extendType == ExtendType.script
        ? await setupState.script?.content
        : null;
    final hasScript = scriptContent?.isNotEmpty == true;
    final profileBase =
        !sealed &&
            !isCustom &&
            !hasScript &&
            !residentialEnabled &&
            !hasExtraAppGroups &&
            sceneKindOfSelection(setupState.scene) == null &&
            !setupState.manualSelections.values.any(
              (pick) => pick.automaticGroup && pick.node.isNotEmpty,
            )
        ? await _core.getProfileBase(profileId)
        : null;
    Map<String, dynamic> rawConfig = isCustom
        ? {
            'proxies': appProxiesPayload(
              setupState.appProxies,
              dialers: setupState.proxyDialers,
              groups: setupState.proxyGroups,
            ),
          }
        : sealed
        ? await _readSealedSkeleton(profileId)
        : profileBase?.base.config ?? await _core.readConfig(profileId);
    final proxyGroups = isCustom ? setupState.proxyGroups : <ProxyGroup>[];
    final rules = isCustom ? setupState.rules : <Rule>[];
    if (hasScript) {
      rawConfig = await handleEvaluate(scriptContent!, rawConfig);
    }
    final directory = await appPath.profilesPath;
    final injected = await _resolveInjectedProviders(
      setupState,
      proxyGroups: proxyGroups,
      rules: rules,
    );
    final res = await makeRealProfileTask(
      MakeRealProfileState(
        rules: rules,
        proxyGroups: proxyGroups,
        injectedProxyProviders: injected.proxies,
        injectedRuleProviders: injected.rules,
        profilesPath: directory,
        profileId: profileId,
        rawConfig: rawConfig,
        realPatchConfig: patchConfig,
        overrides: setupState.overrides,
        bypassPrivateRoute: networkSetting.bypassPrivateRoute,
        antiLeakMode: networkSetting.antiLeakMode,
        keepEmptyDnsOverrides: setupState.profileType != ProfileType.custom,
        appendSystemDns: appendSystemDns,
        addedRules: setupState.addedRules,
        defaultUA: defaultUA,
        authentication: networkSetting.authentication.credentials,
        matchTarget:
            profileBase == null ||
                setupState.matchTarget?.trim().isNotEmpty == true
            ? setupState.matchTarget
            : lastMatchTarget(profileBase.base.matchRules),
        safeMode: ref.read(safeModeProvider),
        forcedAppMatchSpecs: forcedAppMatchSpecs,
        forcedAppRoutes: forcedAppRoutes,
        hasAppProxyRules: networkSetting.hasAppProxyRules,
        mitmModules: setupState.mitmModules,
        residentialExit: selectedResidentialExit,
        scene: setupState.scene,
        manualSelections: setupState.manualSelections,
      ),
    );
    if (profileBase == null) {
      return (
        yaml: res.yaml,
        md5: res.md5,
        counts: res.counts,
        sceneUnconfirmed: res.sceneUnconfirmed,
        base: null,
      );
    }
    final (:base, :path) = profileBase;
    return (
      yaml: res.yaml,
      md5: '${res.md5}${base.digest}'.toMd5(),
      counts: (
        groups: res.counts.groups + base.proxyGroups,
        proxies: res.counts.proxies + base.proxies,
        rules: res.counts.rules + base.rules,
      ),
      sceneUnconfirmed: res.sceneUnconfirmed,
      base: SetupBase(path: path, overlay: res.yaml),
    );
  }

  /// The Core's reason is for the log; what stopped the fetch is for the user.
  Future<Map<String, dynamic>> _readSealedSkeleton(int profileId) async {
    try {
      return await _core.getProfileSkeleton(profileId);
    } on CoreMethodException {
      // A Core that restarted since the last check has no key yet.
    }
    try {
      await ref.read(sealedProfileServiceProvider).ensureCacheKey();
      return await _core.getProfileSkeleton(profileId);
    } on CoreMethodException catch (error) {
      commonPrint.log(
        'sealed profile $profileId is unreadable: ${error.message}',
        logLevel: LogLevel.warning,
      );
      throw MessageException(
        _sealedRefreshError ?? currentAppLocalizations.bindNetworkError,
      );
    }
  }

  /// Only what the custom profile actually references is injected, so an
  /// app-level provider costs nothing in the profiles that never name it.
  Future<({Map<String, dynamic> proxies, Map<String, dynamic> rules})>
  _resolveInjectedProviders(
    SetupState setupState, {
    required List<ProxyGroup> proxyGroups,
    required List<Rule> rules,
  }) async {
    final usedProxyProviders = <String>{
      for (final proxyGroup in proxyGroups) ...?proxyGroup.use,
    };
    final usedRuleProviders = <String>{
      for (final rule in rules) ...rule.ruleSets,
      if (setupState.profileType == ProfileType.custom)
        ...setupState.overrides.ruleSets,
    };
    if (usedProxyProviders.isEmpty && usedRuleProviders.isEmpty) {
      return (
        proxies: const <String, dynamic>{},
        rules: const <String, dynamic>{},
      );
    }
    final options = setupState.overrides.proxyProviders;
    final proxies = <String, dynamic>{};
    for (final entry in setupState.profileProviders.entries) {
      if (!usedProxyProviders.contains(entry.key)) {
        continue;
      }
      proxies[entry.key] = {
        'type': 'file',
        'path': await appPath.getProfilePath(entry.value.toString()),
        ...?options[entry.key]?.definition,
      };
    }
    final clashProvidersAction = ref.read(
      clashProvidersActionProvider.notifier,
    );
    final ruleProviders = <String, dynamic>{};
    for (final provider in setupState.clashProviders) {
      if (!usedRuleProviders.contains(provider.label)) {
        continue;
      }
      final prepared = await clashProvidersAction.prepare(provider);
      ruleProviders[prepared.label] = prepared.definition(
        await prepared.corePath,
      );
    }
    return (proxies: proxies, rules: ruleProviders);
  }

  Future<String> getProfileWithId(int profileId) async {
    try {
      final setupState = await ref.read(setupStateProvider(profileId).future);
      final patchClashConfig = ref.read(patchClashConfigProvider);
      final res = await getProfile(
        setupState: setupState,
        patchConfig: patchClashConfig,
      );
      return switch (res.base) {
        final base? => await _core.buildProfile(base),
        null => res.yaml,
      };
    } catch (e) {
      dialogs.showBanner(e.toString(), level: BannerLevel.error);
    }
    return '';
  }

  PatchClashConfig _effectivePatchConfig(
    PatchClashConfig patchConfig, {
    bool residentialActive = false,
    bool forceFindProcess = false,
  }) {
    final PatchClashConfig effective;
    if (ref.read(safeModeProvider)) {
      effective = patchConfig.copyWith(
        tun: patchConfig.tun.copyWith(enable: false),
        externalController: ExternalControllerStatus.close,
      );
    } else {
      final authorized =
          ref.read(authorizedTunEnableProvider) ==
          TunAuthorizationState.authorized;
      effective = patchConfig.copyWith(
        tun: patchConfig.tun.copyWith(
          enable: patchConfig.tun.enable && authorized,
        ),
        externalController: patchConfig.secret.isEmpty
            ? ExternalControllerStatus.close
            : patchConfig.externalController,
      );
    }
    final withMode = residentialActive
        ? effective.copyWith(mode: Mode.rule)
        : effective;
    return forceFindProcess
        ? withMode.copyWith(findProcessMode: FindProcessMode.always)
        : withMode;
  }

  /// A business policy that cannot be built must not leave the previous
  /// config serving traffic, and the Core's default config is direct.
  Future<void> _failClosedResidential() async {
    _appliedInputs = null;
    globalState.lastConfigMd5 = null;
    globalState.lastConfigCounts = null;
    if (system.isAndroid) {
      await preferences.saveAppliedConfigMd5(null);
    }
    await setRunning(false);
  }

  @protected
  Future<AuthorizeCode> authorizeCore() {
    return system.authorizeCore();
  }

  @visibleForTesting
  Future<bool> requestAdmin(bool enableTun) async {
    if (!enableTun || ref.read(safeModeProvider)) {
      return true;
    }
    final authorizationState = ref.read(authorizedTunEnableProvider);
    if (authorizationState != TunAuthorizationState.none) {
      return true;
    }

    final authorizationNotifier = ref.read(
      authorizedTunEnableProvider.notifier,
    );
    authorizationNotifier.value = TunAuthorizationState.unauthorized;

    final code = await authorizeCore();

    switch (code) {
      case AuthorizeCode.success:
        authorizationNotifier.value = TunAuthorizationState.authorized;
        return false;
      case AuthorizeCode.none:
        authorizationNotifier.value = TunAuthorizationState.authorized;
        return true;
      case AuthorizeCode.error:
        authorizationNotifier.value = TunAuthorizationState.none;
        ref
            .read(patchClashConfigProvider.notifier)
            .update((state) => state.copyWith.tun(enable: false));
        dialogs.showBanner(
          currentAppLocalizations.tunAuthorizationFailed,
          level: BannerLevel.error,
        );
        return true;
    }
  }

  /// An empty profile list is left alone: it is the first-run state, and it is
  /// what the profile stream holds before its first emission.
  @visibleForTesting
  Profile? recoverMissingProfile() {
    final profileId = ref.read(currentProfileIdProvider);
    if (profileId == null) return null;
    final profiles = ref.read(profilesProvider);
    if (profiles.isEmpty) return null;
    final fallback = profiles.first;
    commonPrint.log(
      'profile $profileId is missing, falling back to ${fallback.id}',
      logLevel: LogLevel.warning,
    );
    ref.read(currentProfileIdProvider.notifier).value = fallback.id;
    return fallback;
  }

  /// A cached sealed profile that opens is used as it is, online or not. One
  /// that does not (its key is gone) is fetched again, and an update that
  /// succeeds applies the profile itself.
  Future<void> _ensureSealedProfileOpens(Profile? profile) async {
    if (profile == null || !profile.sealed || system.isAndroid) return;
    try {
      await ref.read(sealedProfileServiceProvider).ensureCacheKey();
      await _core.getProfileSkeleton(profile.id);
      return;
    } catch (error) {
      commonPrint.log(
        'sealed profile ${profile.id} does not open, fetching it: '
        '${compactError(error)}',
        logLevel: LogLevel.warning,
      );
    }
    await _refreshSealedProfile(profile);
  }

  Future<void> _refreshSealedProfile(Profile profile) async {
    if (!ref.mounted || !_sealedRefreshed.add(profile.id)) return;
    _sealedRetryTimer?.cancel();
    try {
      await ref.read(profilesActionProvider.notifier).updateProfile(profile);
      _sealedRetryDelay = _sealedRetryMin;
      _sealedRefreshError = null;
    } catch (error) {
      _sealedRefreshed.remove(profile.id);
      _sealedRefreshError = error is SealedProfileException
          ? error.message
          : null;
      commonPrint.log(
        'sealed profile ${profile.id} refresh failed: $error',
        logLevel: LogLevel.warning,
      );
      if (error is SealedProfileException &&
          error.kind == SealedProfileErrorKind.auth) {
        return;
      }
      _retrySealedRefresh(profile.id);
    }
  }

  /// At login the app can be up before the network is.
  void _retrySealedRefresh(int profileId) {
    if (!ref.mounted) return;
    _sealedRetryTimer = Timer(_sealedRetryDelay, () {
      if (!ref.mounted) return;
      final profile = ref.read(currentProfileProvider);
      if (profile?.id != profileId || !profile!.sealed) return;
      unawaited(_refreshSealedProfile(profile));
    });
    final next = _sealedRetryDelay * 2;
    _sealedRetryDelay = next > _sealedRetryMax ? _sealedRetryMax : next;
  }

  /// On app foreground: if an assured line stopped retrying while the app was
  /// away, say so before trying it once more.
  Future<void> checkAssuredLineOnForeground() async {
    if (!_isRunning) return;
    final profile = ref.read(currentProfileProvider);
    if (profile?.sealed != true) return;
    var unavailable = false;
    try {
      unavailable = await _core.deviceAuthUnavailable();
    } catch (error) {
      commonPrint.log('[ASSURED] status failed: $error');
    }
    if (unavailable) showAssuredUnavailableBanner();
    final now = DateTime.now();
    final last = _lastForegroundAssuredRetry;
    if (system.isDesktop &&
        last != null &&
        now.difference(last) < assuredForegroundRetryThrottle) {
      return;
    }
    _lastForegroundAssuredRetry = now;
    await refreshDeviceAuth(resetBackoff: true);
  }

  /// One line for the log bundle, the same fields on every platform: device
  /// binding, the gateway certificate and the assured line's state.
  Future<String> assuredDiagnostics() async {
    final parts = <String>[];
    try {
      final deviceId = await preferences.getBoundDeviceId();
      final bound = deviceId != null && deviceId.isNotEmpty;
      parts.add('bound=$bound');
      if (bound) parts.add('device=$deviceId');
      final provider = ref.read(deviceKeyProvider);
      parts.add('keyProvider=${provider.runtimeType}');
      if (provider is WindowsDeviceKeyProvider) {
        parts.add('keyMode=${provider.modeLabel}');
      }
      final cert = await ref.read(gatewayCertificateServiceProvider).current();
      if (cert == null) {
        parts.add('cert=none');
      } else {
        parts.add('cert=${cert.deviceId == deviceId ? 'current' : 'stale'}');
        parts.add('certNotAfter=${cert.notAfter.toUtc().toIso8601String()}');
      }
      parts.add('lastObtain=${_lastCertificateOutcome ?? 'none'}');
      final refused = _certificateRefused;
      if (refused != null) {
        parts.add('refusedUntil=${refused.until.toUtc().toIso8601String()}');
      }
      parts.add('pushed=${_pushedDeviceAuthChain != null}');
      if (_isRunning) {
        parts.add('unavailable=${await _core.deviceAuthUnavailable()}');
      }
    } catch (error) {
      parts.add('error=${compactError(error)}');
    }
    return parts.join(' ');
  }

  /// Tells the user an assured line stopped retrying: an in-app banner, and
  /// a system notification when the app is not in front (Android
  /// notification shade; tray notification on Windows, macOS and Linux).
  void showAssuredUnavailableBanner() {
    final inFront =
        WidgetsBinding.instance.lifecycleState == AppLifecycleState.resumed;
    commonPrint.log(
      '[ASSURED] unavailable, prompting to switch node (inFront=$inFront)',
    );
    if (!inFront) unawaited(_postAssuredNotification());
    throttler.call(
      FunctionTag.deviceAuthNotifier,
      () => dialogs.showBanner(
        currentAppLocalizations.assuredLineUnavailable,
        level: BannerLevel.error,
        onTap: () => ref
            .read(currentPageLabelProvider.notifier)
            .toPage(PageLabel.proxies),
      ),
      duration: const Duration(seconds: 30),
      fire: true,
    );
  }

  Future<void> _postAssuredNotification() async {
    final l10n = currentAppLocalizations;
    bool? sent;
    try {
      if (system.isAndroid) {
        sent = await app?.sendEventNotification(
          kind: 'assuredUnavailable',
          title: l10n.assuredNoticeTitle,
          body: l10n.assuredNoticeBody,
          channelName: l10n.eventAlerts,
          route: 'lines',
        );
      } else if (system.isDesktop) {
        sent = await desktopNotifier?.call(
          l10n.assuredNoticeTitle,
          l10n.assuredNoticeBody,
          'lines',
        );
      }
    } catch (error) {
      commonPrint.log('[ASSURED] notification failed: $error');
      return;
    }
    commonPrint.log('[ASSURED] system notification sent=$sent');
  }

  /// Renews the gateway certificate when due and hands it to the core; the
  /// running config is not reapplied. Safe to call at any time.
  /// [resetBackoff] lets a gateway that refused this device be tried again at
  /// once: pass it for network changes, app foreground and manual node use.
  Future<void> refreshDeviceAuth({bool resetBackoff = false}) async {
    if (!_isRunning) return;
    final profile = ref.read(currentProfileProvider);
    if (profile?.sealed != true) return;
    await _applyDeviceAuth(resetBackoff: resetBackoff);
  }

  void _syncDeviceAuthTimer(bool running) {
    _deviceAuthTimer?.cancel();
    _deviceAuthTimer = null;
    if (!running) return;
    _deviceAuthTimer = Timer.periodic(
      deviceAuthRefreshInterval,
      (_) => unawaited(refreshDeviceAuth()),
    );
  }

  Future<GatewayCertificate?> _ensureGatewayCertificate() async {
    final service = ref.read(gatewayCertificateServiceProvider);
    final deviceId = await preferences.getBoundDeviceId();
    if (deviceId == null || deviceId.isEmpty) return null;
    final stored = await service.current();
    // A certificate from before a rebind names the old device: never use it.
    final current = stored?.deviceId == deviceId ? stored : null;
    if (current != null && !current.needsRenewal()) return current;
    final now = DateTime.now();
    final usable = current != null && current.notAfter.isAfter(now)
        ? current
        : null;
    final refused = _certificateRefused;
    if (refused != null &&
        refused.deviceId == deviceId &&
        now.isBefore(refused.until)) {
      return usable;
    }
    final result = await service.obtain(deviceId: deviceId);
    _lastCertificateOutcome =
        '${result.outcome.name}${result.code == null ? '' : '/${result.code}'}';
    if (result.outcome == GatewayCertificateOutcome.issued) {
      _certificateRefused = null;
      return result.certificate;
    }
    if (result.outcome == GatewayCertificateOutcome.notConfigured &&
        _lastingCertificateRefusals.contains(result.code)) {
      _certificateRefused = (
        deviceId: deviceId,
        until: now.add(gatewayCertificateRefusalCooldown),
      );
      if (_rebindCertificateRefusals.contains(result.code) &&
          !_rebindNoticeShown) {
        _rebindNoticeShown = true;
        dialogs.showBanner(
          currentAppLocalizations.assuredDeviceRebind,
          level: BannerLevel.warning,
        );
      }
    }
    commonPrint.log(
      'gateway certificate not issued: ${result.outcome.name} '
      '${result.code ?? ''}',
      logLevel: LogLevel.warning,
    );
    return usable;
  }

  /// [force] pushes even an unchanged certificate: the config push uses it,
  /// since a restarted core has lost what it was given.
  Future<void> _applyDeviceAuth({
    bool resetBackoff = false,
    bool force = false,
  }) async {
    final reset = resetBackoff || _resetBackoffOnNextPush;
    _resetBackoffOnNextPush = false;
    try {
      final certificate = await _ensureGatewayCertificate();
      if (certificate == null) return;
      final chain = [
        certificate.pem.trim(),
        for (final ca in certificate.ca) ca.trim(),
      ].join('\n');
      if (!force && !reset && chain == _pushedDeviceAuthChain) return;
      final keyProvider = ref.read(deviceKeyProvider);
      // A hardware keystore cannot export its scalar: the core signs through
      // the platform signer registered for this alias. Windows returns no
      // alias while it still signs with a legacy file key.
      final alias = keyProvider is AliasSignedDeviceKey
          ? await (keyProvider as AliasSignedDeviceKey).platformKeyAlias()
          : null;
      if (alias != null && alias.isNotEmpty) {
        await _core.setDeviceAuth(
          certChainPem: chain,
          keyAlias: alias,
          resetBackoff: reset,
        );
        _pushedDeviceAuthChain = chain;
        return;
      }
      if (keyProvider is! ExportableDeviceKey) return;
      final scalar = await (keyProvider as ExportableDeviceKey)
          .exportPrivateScalar();
      if (scalar == null) return;
      await _core.setDeviceAuth(
        certChainPem: chain,
        privateKey: base64Encode(scalar),
        resetBackoff: reset,
      );
      _pushedDeviceAuthChain = chain;
    } catch (error) {
      commonPrint.log(
        'device-auth setup skipped: ${compactError(error)}',
        logLevel: LogLevel.warning,
      );
    }
  }

  Future<_SetupTaskResult> _setupConfig({
    bool force = false,
    bool silence = false,
    Future<void> Function()? preloadInvoke,
    FutureOr Function()? onUpdated,
  }) async {
    Future<_SetupTaskResult> rebuildLatest() => _setupConfig(
      force: force,
      silence: silence,
      preloadInvoke: preloadInvoke,
      onUpdated: onUpdated,
    );
    if (!force &&
        preloadInvoke != null &&
        globalState.lastConfigCounts != null &&
        await inputsApplied()) {
      await preloadInvoke();
      return _SetupTaskResult.completed;
    }
    var profile = ref.read(currentProfileProvider) ?? recoverMissingProfile();
    await _ensureSealedProfileOpens(profile);
    if (!ref.mounted) return _SetupTaskResult.failed;
    profile = ref.read(currentProfileProvider) ?? profile;
    final refreshKey = _profileBuildKey(profile);
    // A refresh failure is surfaced by safeRun; setup keeps the old profile.
    final nextProfile = await globalState.safeRun(
      () => profile?.checkAndUpdateAndCopy(
        validate: (path, key) => _core.validateProfile(path, key),
      ),
    );
    if (!ref.mounted) return _SetupTaskResult.failed;
    final refreshedProfile = ref.read(currentProfileProvider);
    if (_profileBuildKey(refreshedProfile) != refreshKey) {
      return rebuildLatest();
    }
    if (nextProfile != null) {
      profile = (refreshedProfile ?? nextProfile).copyWith(
        label:
            refreshedProfile?.label.takeFirstValid([nextProfile.label]) ??
            nextProfile.label,
        subscriptionInfo: nextProfile.subscriptionInfo,
        lastUpdateDate: nextProfile.lastUpdateDate,
      );
      ref.read(profilesProvider.notifier).put(profile);
    }
    final buildKey = _profileBuildKey(profile);
    final patchConfig = ref.read(patchClashConfigProvider);
    commonPrint.log(
      '[SETUP] _setupConfig start (force=$force, profile=${profile?.realLabel}, '
      'tun=${patchConfig.tun.enable}, '
      'tunPerm=${ref.read(authorizedTunEnableProvider).name})',
    );
    final shouldContinueSetup = await requestAdmin(patchConfig.tun.enable);
    if (!shouldContinueSetup) {
      commonPrint.log('[SETUP] _setupConfig handoffToCoreRestart (tun auth)');
      return _SetupTaskResult.handoffToCoreRestart;
    }
    final pushWatch = Stopwatch()..start();
    final residentialActive = isResidentialPolicyActive(profile);
    final realPatchConfig = _effectivePatchConfig(
      patchConfig,
      residentialActive: residentialActive,
    );
    final networkSetting = ref.read(networkSettingProvider);
    SetupState? setupState;
    final buildWatch = Stopwatch()..start();
    final realProfile = await globalState.safeRun(() async {
      final state = await ref.read(setupStateProvider(profile?.id).future);
      setupState = state;
      return getProfile(setupState: state, patchConfig: realPatchConfig);
    }, title: 'build profile');
    final buildMs = buildWatch.elapsedMilliseconds;
    if (!ref.mounted) return _SetupTaskResult.failed;
    if (_profileBuildKey(ref.read(currentProfileProvider)) != buildKey) {
      return rebuildLatest();
    }
    final profileFailed = realProfile == null;
    ref
        .read(sceneUnconfirmedProvider.notifier)
        .set(
          profileId: profile?.id,
          unconfirmed: realProfile?.sceneUnconfirmed ?? false,
        );
    if (profileFailed && residentialActive) {
      await _failClosedResidential();
      return _SetupTaskResult.failed;
    }
    // The Core would refuse the same unreadable cache and keep what it runs.
    if (profileFailed && profile?.sealed == true && preloadInvoke == null) {
      return _SetupTaskResult.failed;
    }
    final setupParams = _setupParams.copyWith(
      base: realProfile?.base,
      sealedSource: profile?.sealed == true
          ? await appPath.getSealedProfilePath(profile!.id.toString())
          : null,
    );
    final inputs = switch (setupState) {
      final state? when !profileFailed => (
        state,
        realPatchConfig,
        networkSetting,
        _appliedParams,
      ),
      _ => null,
    };
    final yamlString = realProfile?.yaml ?? '';
    final yamlMd5 = realProfile?.md5 ?? '';
    if (!profileFailed && yamlMd5 == globalState.lastConfigMd5 && !force) {
      _appliedInputs = inputs;
      globalState.lastConfigCounts = realProfile.counts;
      await preloadInvoke?.call();
      return _SetupTaskResult.completed;
    }
    // Go answers a config it rejects by running its built-in default, which
    // has no proxies, so until this push succeeds no applied config is known.
    _appliedInputs = null;
    globalState.lastConfigMd5 = null;
    globalState.lastConfigCounts = null;
    if (system.isAndroid) {
      await ref.read(vpnOptionsProvider.future);
      final sharedState = ref.read(sharedStateProvider);
      // The native service starts from this, so a protected run must hand it
      // the .tjs source it has to backfill config.yaml from.
      final nativeState = profile?.sealed == true
          ? sharedState.copyWith(setupParams: setupParams)
          : sharedState;
      await preferences.saveShareState(nativeState);
      if (profile?.sealed == true) {
        await _core.syncSharedState(nativeState);
      }
      await preferences.saveAppliedConfigMd5(null);
    }
    // Recaptured so _start's catch can roll back after safeRun swallows it.
    (Object, StackTrace)? handoffFailure;
    var setupFailed = false;
    await globalState.loadingRun(
      () async {
        late int corePushMs;
        try {
          if (setupParams.base == null) {
            final configFilePath = await appPath.configFilePath;
            await File(configFilePath).writeAsStringAtomically(yamlString);
          }
          final profileId = profile?.id;
          if (profileId != null) {
            // A Core that ran elevated may have left these root-owned; it
            // reclaims them once it runs elevated again, so the config goes on.
            try {
              await appPath.ensureProviderDirs(profileId);
            } on FileSystemException catch (error) {
              commonPrint.log(
                'provider directories unavailable: ${compactError(error)}',
                logLevel: LogLevel.warning,
              );
            }
          }
          final corePushWatch = Stopwatch()..start();
          try {
            if (profile?.sealed == true) {
              await ref.read(sealedProfileServiceProvider).ensureCacheKey();
              await _applyDeviceAuth(force: true);
            }
            await _core.setupConfig(
              params: setupParams,
              preloadInvoke: preloadInvoke,
            );
          } on CoreMethodException catch (error) {
            if (error.code != 'config_rejected') {
              rethrow;
            }
            globalState.lastConfigCounts = configCountsOf(const {});
            await globalState.safeRun(() => onUpdated?.call());
            throw MessageException(error.message);
          }
          corePushMs = corePushWatch.elapsedMilliseconds;
        } catch (e, s) {
          setupFailed = true;
          if (preloadInvoke != null) {
            handoffFailure = (e, s);
          }
          rethrow;
        }
        globalState.lastConfigMd5 = yamlMd5;
        globalState.lastConfigCounts =
            realProfile?.counts ?? configCountsOf(const {});
        _appliedInputs = inputs;
        if (system.isAndroid) {
          await preferences.saveAppliedConfigMd5(yamlMd5);
        }
        final onUpdatedWatch = Stopwatch()..start();
        await onUpdated?.call();
        commonPrint.log(
          '[SETUP] _setupConfig done (mode=${setupParams.base != null ? 'profileBase' : 'fullYaml'}, '
          'build=${buildMs}ms, corePush=${corePushMs}ms, '
          'onUpdated=${onUpdatedWatch.elapsedMilliseconds}ms, '
          'total=${pushWatch.elapsedMilliseconds}ms)',
        );
      },
      silence: true,
      tag: !silence ? LoadingTag.proxies : null,
    );
    _lastPushDuration = pushWatch.elapsed;
    if (!ref.mounted) return _SetupTaskResult.failed;
    if (_profileBuildKey(ref.read(currentProfileProvider)) != buildKey) {
      return rebuildLatest();
    }
    if (handoffFailure != null) {
      Error.throwWithStackTrace(handoffFailure!.$1, handoffFailure!.$2);
    }
    if (setupFailed && residentialActive) {
      await _failClosedResidential();
    }
    if (setupFailed || profileFailed) {
      return _SetupTaskResult.failed;
    }
    return _SetupTaskResult.completed;
  }
}
