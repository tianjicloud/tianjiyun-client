import 'dart:async';

import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/core/core.dart';
import 'package:fl_clash/core/health/health_events.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/models/models.dart';
import 'package:fl_clash/plugins/app.dart';
import 'package:fl_clash/providers/action.dart';
import 'package:fl_clash/providers/app.dart';
import 'package:fl_clash/providers/config.dart';
import 'package:fl_clash/providers/core.dart';
import 'package:fl_clash/providers/database.dart';
import 'package:fl_clash/providers/route_state.dart';
import 'package:fl_clash/providers/state.dart';
import 'package:fl_clash/state.dart';
import 'package:fl_clash/ui/macos_style.dart';
import 'package:fl_clash/views/diagnostics.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:prism_ui/banner.dart';

typedef CoreRecoveryNotification = Future<void> Function(String message);

final coreRecoveryNotificationProvider = Provider<CoreRecoveryNotification>((
  ref,
) {
  return (message) async {
    final plugin = app;
    if (plugin == null) {
      return;
    }
    final l10n = currentAppLocalizations;
    await plugin.sendEventNotification(
      kind: 'coreRecoveryFailure',
      title: l10n.disconnected,
      body: message,
      channelName: l10n.eventAlerts,
      route: 'logs',
    );
  };
});

class CoreManager extends ConsumerStatefulWidget {
  final Widget child;

  const CoreManager({super.key, required this.child});

  @override
  ConsumerState<CoreManager> createState() => _CoreContainerState();
}

class _CoreContainerState extends ConsumerState<CoreManager>
    with CoreEventListener {
  CoreController get _core => ref.read(coreHandlerProvider);

  StreamSubscription<DesktopCoreRecoveryEvent>? _recoverySubscription;
  bool _recovering = false;
  int _recoveryAttempts = 0;

  @override
  Widget build(BuildContext context) {
    return widget.child;
  }

  @override
  void initState() {
    super.initState();
    coreEventManager.addListener(this);
    ref.read(updatingActionProvider.notifier);
    // A rejected profile stays selected on purpose: silently reverting to
    // the previous one hides the error and looks like the switch was lost.
    ref.listenManual(currentProfileIdProvider, (prev, next) {
      if (prev == next) return;
      runAfterFrame(() {
        unawaited(ref.read(setupActionProvider.notifier).fullSetup());
      });
    });
    ref.listenManual(updateParamsProvider, (prev, next) {
      if (prev != next) {
        ref.read(setupActionProvider.notifier).updateConfigDebounce();
      }
    });
    ref.listenManual(setupPatchProvider, (prev, next) {
      if (prev != next) {
        ref
            .read(setupActionProvider.notifier)
            .applyProfileDebounce(silence: true);
      }
    });
    ref.listenManual(globalRulesProvider, (prev, next) {
      if (prev?.value != null && next.hasValue) {
        ref.read(setupActionProvider.notifier).applyIfGlobalRulesUsed();
      }
    });
    ref.listenManual(
      patchClashConfigProvider.select((state) => state.mitm.enable),
      (prev, next) {
        if (prev == false && next) {
          unawaited(ref.read(mitmModulesActionProvider.notifier).autoUpdate());
        }
      },
    );
    ref.listenManual(mitmModulesProvider, (prev, next) {
      if (mitmFeature &&
          prev?.value != null &&
          next.hasValue &&
          ref.read(patchClashConfigProvider).mitm.enable) {
        ref
            .read(setupActionProvider.notifier)
            .applyProfileDebounce(silence: true);
      }
    });
    ref.listenManual(appSettingProvider.select((state) => state.openLogs), (
      prev,
      next,
    ) {
      if (prev != next) {
        _syncLogStream();
      }
    });
    // Every Core process starts without a log stream, and no TUN state
    // survives a disconnect, stop or restart.
    ref.listenManual(coreStatusProvider, (prev, next) {
      if (next == CoreStatus.connected && prev != CoreStatus.connected) {
        _syncLogStream();
      } else if (prev != null && next != CoreStatus.connected) {
        ref.read(tunStartFailedProvider.notifier).reset();
      }
    }, fireImmediately: true);
    _recoverySubscription = _core.recoveryEvents.listen(_onRecovery);
    ref.listenManual(isStartProvider, (prev, next) {
      if (prev != next) {
        ref.read(tunStartFailedProvider.notifier).reset();
      }
      if (prev == true && !next && _recovering) {
        unawaited(_cancelRecoveryForUserStop());
      }
    });
  }

  void _syncLogStream() {
    if (ref.read(coreStatusProvider) != CoreStatus.connected) {
      return;
    }
    if (ref.read(appSettingProvider).openLogs) {
      _core.startLog();
    } else {
      _core.stopLog();
    }
  }

  @override
  void dispose() {
    _recoverySubscription?.cancel();
    coreEventManager.removeListener(this);
    super.dispose();
  }

  bool get _isForeground => ref.read(appVisibleProvider);

  Future<void> _onRecovery(DesktopCoreRecoveryEvent event) async {
    switch (event.phase) {
      case DesktopCoreRecoveryPhase.interrupted:
        _recovering = true;
        _recoveryAttempts = event.attempt;
        healthTelemetry.connectFailure(ConnectFailure.coreStartFailed);
        ref.read(coreStatusProvider.notifier).value = CoreStatus.connecting;
        if (_isForeground) {
          dialogs.showBanner(
            currentAppLocalizations.coreRecoveryInterrupted,
            level: BannerLevel.warning,
          );
        }
      case DesktopCoreRecoveryPhase.recovering:
        _recovering = true;
        _recoveryAttempts = event.attempt;
        ref.read(coreStatusProvider.notifier).value = CoreStatus.connecting;
      case DesktopCoreRecoveryPhase.recovered:
        _recovering = false;
        _recoveryAttempts = event.attempt;
        await _applyRecovered();
      case DesktopCoreRecoveryPhase.exhausted:
        _recovering = false;
        _recoveryAttempts = event.attempt;
        healthTelemetry.connectFailure(ConnectFailure.coreStartFailed);
        await _handleRecoveryExhausted(event);
    }
  }

  Future<void> _applyRecovered() async {
    try {
      await ref.read(coreActionProvider.notifier).initCore();
      if (!mounted) {
        return;
      }
      final applied = await ref
          .read(setupActionProvider.notifier)
          .setRunning(true, initialize: true);
      if (!mounted) {
        return;
      }
      ref.read(coreStatusProvider.notifier).value = applied
          ? CoreStatus.connected
          : CoreStatus.disconnected;
      if (applied) {
        healthTelemetry.connectSuccess();
        if (_isForeground) {
          dialogs.showBanner(
            currentAppLocalizations.coreRecoverySucceeded,
            level: BannerLevel.info,
          );
        }
      }
    } catch (error) {
      commonPrint.log(
        'core recovery apply failed: ${compactError(error)}',
        logLevel: LogLevel.error,
      );
      if (mounted) {
        ref.read(coreStatusProvider.notifier).value = CoreStatus.disconnected;
      }
    }
  }

  Future<void> _handleRecoveryExhausted(DesktopCoreRecoveryEvent event) async {
    ref.read(coreStatusProvider.notifier).value = CoreStatus.disconnected;
    try {
      await ref.read(setupActionProvider.notifier).setRunning(false);
    } catch (error) {
      commonPrint.log(
        'stopping after a failed recovery failed: ${compactError(error)}',
        logLevel: LogLevel.error,
      );
    }
    if (!mounted) {
      return;
    }
    final message = currentAppLocalizations.coreRecoveryFailed(event.attempt);
    if (_isForeground) {
      dialogs.showBanner(
        message,
        level: BannerLevel.error,
        onTap: _showRecoveryActions,
      );
    } else {
      await ref.read(coreRecoveryNotificationProvider)(message);
    }
  }

  Future<void> _cancelRecoveryForUserStop() async {
    _recovering = false;
    ref.read(coreStatusProvider.notifier).value = CoreStatus.disconnected;
    try {
      await _core.stop();
    } catch (error) {
      commonPrint.log(
        'cancelling core recovery failed: ${compactError(error)}',
        logLevel: LogLevel.error,
      );
    }
  }

  Future<void> _showRecoveryActions() async {
    final l10n = currentAppLocalizations;
    final retry = await dialogs.showMessage(
      title: l10n.disconnected,
      message: TextSpan(text: l10n.coreRecoveryFailed(_recoveryAttempts)),
      confirmText: l10n.retry,
      cancelText: l10n.diagnosticsTitle,
    );
    if (!mounted) {
      return;
    }
    if (retry == true) {
      await _retryRecovery();
    } else if (retry == false) {
      final context = globalState.navigatorKey.currentContext;
      if (context == null || !context.mounted) return;
      await Navigator.of(context).push(
        MacOSPagedSheetRoute<void>(
          macOS: MacOSStyle.of(context),
          reducedMotion: MediaQuery.disableAnimationsOf(context),
          builder: (_) => const DiagnosticsView(),
        ),
      );
    }
  }

  Future<void> _retryRecovery() async {
    try {
      await ref.read(coreActionProvider.notifier).startCore();
      if (!mounted) {
        return;
      }
      await ref
          .read(setupActionProvider.notifier)
          .setRunning(true, initialize: true);
    } catch (error) {
      commonPrint.log(
        'retrying after a failed recovery failed: ${compactError(error)}',
        logLevel: LogLevel.error,
      );
    }
  }

  @override
  Future<void> onDelay(Delay delay) async {
    super.onDelay(delay);
    final proxiesAction = ref.read(proxiesActionProvider.notifier);
    proxiesAction.setDelay(delay);
    debouncer.call(FunctionTag.updateDelay, () async {
      proxiesAction.updateGroupsDebounce();
    }, duration: const Duration(milliseconds: 5000));
  }

  @override
  void onLog(Log log) {
    if (log.logLevel == LogLevel.warning || log.logLevel == LogLevel.error) {
      commonPrint.recordCoreLog(log);
    }
    ref.read(logsProvider.notifier).add(log);
    super.onLog(log);
  }

  @override
  void onDialerLoop(String proxyName) {
    throttler.call(
      FunctionTag.dialerLoopNotifier,
      () => dialogs.showBanner(
        currentAppLocalizations.dialerProxyLoopStopped(proxyName),
        level: BannerLevel.error,
      ),
      duration: const Duration(seconds: 3),
      fire: true,
    );
    super.onDialerLoop(proxyName);
  }

  @override
  void onDeviceAuth(String state) {
    commonPrint.log('[ASSURED] core event: $state', logLevel: LogLevel.warning);
    final setup = ref.read(setupActionProvider.notifier);
    if (state == 'failing') {
      // A refusal may only mean the certificate is stale: check it now rather
      // than at the next hourly pass. A new certificate lifts the backoff.
      unawaited(setup.refreshDeviceAuth());
    } else if (state == 'unavailable') {
      setup.showAssuredUnavailableBanner();
    }
    super.onDeviceAuth(state);
  }

  @override
  void onRequest(TrackerInfo trackerInfo) async {
    ref.read(requestsProvider.notifier).addRequest(trackerInfo);
    ref.read(requestCountProvider.notifier).update((count) => count + 1);
    super.onRequest(trackerInfo);
  }

  @override
  void onRequestTraffic(Map<String, RequestTraffic> traffic) {
    ref.read(requestsProvider.notifier).updateTraffic(traffic);
    super.onRequestTraffic(traffic);
  }

  @override
  void onDns(DnsQuery dnsQuery) {
    ref.read(dnsQueriesProvider.notifier).addQuery(dnsQuery);
    ref.read(dnsQueryCountProvider.notifier).update((count) => count + 1);
    super.onDns(dnsQuery);
  }

  @override
  Future<void> onLoaded(String providerName) async {
    final provider = await _core.getExternalProvider(providerName);
    if (!mounted) {
      return;
    }
    ref.read(providersProvider.notifier).setProvider(provider);
    debouncer.call(FunctionTag.loadedProvider, () async {
      if (!mounted) {
        return;
      }
      ref.read(proxiesActionProvider.notifier).updateGroupsDebounce();
    }, duration: const Duration(milliseconds: 5000));
    super.onLoaded(providerName);
  }

  @override
  Future<void> onCrash(String message) async {
    if (ref.read(coreStatusProvider) != CoreStatus.connected) {
      return;
    }
    ref.read(coreStatusProvider.notifier).value = CoreStatus.disconnected;
    ref.read(setupActionProvider.notifier).onCoreLost();
    if (WidgetsBinding.instance.lifecycleState == AppLifecycleState.resumed) {
      dialogs.showBanner(message, level: BannerLevel.error);
    }
    super.onCrash(message);
  }

  @override
  void onGeoUpdate(String geoType, bool updating, bool skipped, String? error) {
    ref
        .read(geoResourceActionProvider.notifier)
        .handleCoreUpdate(geoType, updating, skipped, error);
    super.onGeoUpdate(geoType, updating, skipped, error);
  }

  @override
  void onRouteChanged(RouteSnapshot snapshot) {
    ref.read(routeTrackerProvider.notifier).applySnapshot(snapshot);
    super.onRouteChanged(snapshot);
  }

  @override
  void onTunState(bool requested, bool running) {
    final becameFailed = ref
        .read(tunStartFailedProvider.notifier)
        .record(requested: requested, running: running);
    if (becameFailed &&
        mounted &&
        ref.read(currentPageLabelProvider) != PageLabel.dashboard) {
      dialogs.showBanner(
        currentAppLocalizations.tunStartFailedFallback,
        level: BannerLevel.warning,
      );
    }
    super.onTunState(requested, running);
  }
}
