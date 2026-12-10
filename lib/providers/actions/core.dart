part of '../action.dart';

@Riverpod(keepAlive: true)
class CoreAction extends _$CoreAction {
  CoreController get _core => ref.read(coreHandlerProvider);

  int _requestedRestartRevision = 0;
  Future<bool>? _restartOperation;

  @override
  void build() {}

  Future<void> initCore() async {
    final watch = Stopwatch()..start();
    final isInit = await _core.isInit;

    final version = ref.read(versionProvider);
    if (!isInit) {
      await _core.init(version);
    } else {
      await ref.read(proxiesActionProvider.notifier).updateGroups();
      await ref.read(providersProvider.notifier).syncProviders();
    }
    // Reading the key can make macOS ask for the keychain, so an account
    // without a sealed profile is left alone.
    if (ref.read(profilesProvider).any((profile) => profile.sealed)) {
      try {
        await ref.read(sealedProfileServiceProvider).ensureCacheKey();
      } catch (error) {
        commonPrint.log(
          'install sealed cache key failed: ${compactError(error)}',
          logLevel: LogLevel.warning,
        );
      }
    }
    commonPrint.log(
      '[CORE] initCore done (${watch.elapsedMilliseconds}ms, isInit=$isInit)',
    );
  }

  Future<void> startCore() async {
    final watch = Stopwatch()..start();
    commonPrint.log('[CORE] startCore begin');
    ref.read(coreStartupErrorProvider.notifier).clear();
    ref.read(coreStatusProvider.notifier).value = CoreStatus.connecting;
    healthTelemetry.connectAttempt();
    try {
      final result = await startLifecycle();
      commonPrint.log(
        '[CORE] startLifecycle done (${watch.elapsedMilliseconds}ms, '
        'outcome=${result.outcome.name})',
      );
      final applied = await _applyLifecycleResult(result);
      if (applied) {
        healthTelemetry.connectSuccess();
      }
      commonPrint.log(
        '[CORE] startCore ready (${watch.elapsedMilliseconds}ms, '
        'applied=$applied)',
      );
    } catch (error, stackTrace) {
      commonPrint.log(
        '[CORE] startCore failed (${watch.elapsedMilliseconds}ms): '
        '${compactError(error)}',
        logLevel: LogLevel.error,
      );
      healthTelemetry.connectFailure(classifyConnectFailure(error));
      healthTelemetry.crashReport(
        error: error.toString(),
        stack: '$stackTrace',
      );
      ref.read(coreStatusProvider.notifier).value = CoreStatus.disconnected;
      ref.read(coreStartupErrorProvider.notifier).record(error);
      dialogs.showBanner(error.toString(), level: BannerLevel.error);
    }
  }

  @protected
  Future<CoreLifecycleResult> startLifecycle() {
    return _core.start();
  }

  @protected
  Future<CoreLifecycleResult> restartLifecycle() {
    return _core.restart();
  }

  // Nothing in lib/ calls CoreController.stop(); only close() (app exit)
  // supersedes a start/restart. statusFirst lets onCrash catch a crash
  // during initCore itself (it early-returns unless status is connected).
  Future<bool> _applyLifecycleResult(
    CoreLifecycleResult result, {
    bool statusFirst = false,
  }) async {
    if (result.outcome == CoreLifecycleOutcome.superseded) {
      return false;
    }
    if (statusFirst) {
      ref.read(coreStatusProvider.notifier).value = CoreStatus.connected;
      await initCore();
    } else {
      await initCore();
      ref.read(coreStatusProvider.notifier).value = CoreStatus.connected;
    }
    if (mitmFeature && ref.read(patchClashConfigProvider).mitm.enable) {
      unawaited(ref.read(mitmTrustStateProvider.notifier).refresh());
    }
    return true;
  }

  Future<void> closeConnection(String id) async {
    await _core.closeConnection(id);
  }

  Future<void> closeConnections() async {
    await _core.closeConnections();
  }

  Future<void> reportNetworkChange() async {
    if (ref.read(coreStatusProvider) != CoreStatus.connected) {
      return;
    }
    try {
      await _core.reportNetworkChange();
    } catch (error) {
      commonPrint.log(
        'reportNetworkChange error: $error',
        logLevel: coreFailureLogLevel(error),
      );
    }
  }

  Future<void> forceGc() async {
    await _core.forceGc();
  }

  Future<void> crash() async {
    await _core.crash();
  }

  Future<bool> restartCore() {
    _requestedRestartRevision++;
    final activeOperation = _restartOperation;
    if (activeOperation != null) {
      return activeOperation;
    }

    final operation = _runRestartWorker();
    _restartOperation = operation;
    return operation;
  }

  Future<bool> _runRestartWorker() async {
    final watch = Stopwatch()..start();
    commonPrint.log('[CORE] restartCore begin');
    ref.read(coreStartupErrorProvider.notifier).clear();
    healthTelemetry.connectAttempt();
    final setup = ref.read(setupActionProvider.notifier);
    var authorizedNow = false;
    try {
      ref.read(coreStatusProvider.notifier).value = CoreStatus.connecting;
      authorizedNow = await setup._authorizeTunBeforeRestart();
      final result = await restartLifecycle();
      if (!await _applyLifecycleResult(result, statusFirst: true)) {
        commonPrint.log(
          '[CORE] restartCore superseded (${watch.elapsedMilliseconds}ms)',
        );
        return false;
      }
      healthTelemetry.connectSuccess();

      var appliedRevision = 0;
      var applied = true;
      while (appliedRevision < _requestedRestartRevision) {
        final revision = _requestedRestartRevision;
        if (ref.read(setupActionProvider.notifier).wantsRunning) {
          applied = await ref
              .read(setupActionProvider.notifier)
              .setRunning(true, initialize: true);
        } else {
          applied = await ref
              .read(setupActionProvider.notifier)
              .applyProfile(force: true);
        }
        appliedRevision = revision;
      }
      commonPrint.log(
        '[CORE] restartCore done (${watch.elapsedMilliseconds}ms, '
        'applied=$applied)',
      );
      return applied;
    } catch (error, stackTrace) {
      commonPrint.log(
        '[CORE] restartCore failed (${watch.elapsedMilliseconds}ms): '
        '${compactError(error)}',
        logLevel: LogLevel.error,
      );
      if (authorizedNow) {
        setup._forgetTunAuthorization();
      }
      healthTelemetry.connectFailure(classifyConnectFailure(error));
      healthTelemetry.crashReport(
        error: error.toString(),
        stack: '$stackTrace',
      );
      ref.read(coreStatusProvider.notifier).value = CoreStatus.disconnected;
      ref.read(coreStartupErrorProvider.notifier).record(error);
      rethrow;
    } finally {
      _restartOperation = null;
    }
  }
}
