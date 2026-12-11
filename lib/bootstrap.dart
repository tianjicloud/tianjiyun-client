import 'dart:async';
import 'dart:io';

import 'package:fl_clash/common/boot_guard.dart';
import 'package:fl_clash/common/boot_record.dart';
import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/common/launch.dart';
import 'package:fl_clash/common/migration.dart';
import 'package:fl_clash/common/tray.dart';
import 'package:fl_clash/common/window.dart';
import 'package:fl_clash/core/service.dart';
import 'package:fl_clash/database/database.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/l10n/l10n.dart';
import 'package:fl_clash/models/models.dart';
import 'package:fl_clash/providers/device_binding.dart';
import 'package:fl_clash/providers/providers.dart';
import 'package:fl_clash/state.dart';
import 'package:fl_clash/views/navigation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter/services.dart';
import 'package:dynamic_color/dynamic_color.dart' as system_colors;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:package_info_plus/package_info_plus.dart';

class Bootstrap {
  static Bootstrap? _instance;

  Bootstrap._internal();

  factory Bootstrap() {
    _instance ??= Bootstrap._internal();
    return _instance!;
  }

  BootDecision _bootDecision = const BootDecision();
  // The subscription lives for the process lifetime with the bootstrap singleton.
  // ignore: cancel_subscriptions
  StreamSubscription<Color>? _accentColorSubscription;

  Future<ProviderContainer> init(int version) async {
    globalState.appEnv = const String.fromEnvironment(
      'APP_ENV',
      defaultValue: 'pre',
    );
    globalState.previewBuild = const int.fromEnvironment('PREVIEW_BUILD');
    windowPort = window;
    trayPort = appTray;
    navigationPort = navigation;
    final dynamicColor = await _initDynamicColor();
    return _initData(version, dynamicColor);
  }

  Future<DynamicColorSeeds> _initDynamicColor() async {
    Future<({Color light, Color dark})?> loadSeeds() async {
      try {
        return await system_colors.DynamicColorPlugin.getSystemSeeds();
      } catch (error) {
        commonPrint.log(
          'Failed to get core palette: $error',
          logLevel: LogLevel.warning,
        );
        return null;
      }
    }

    Future<Color?> loadAccent() async {
      try {
        return await system_colors.DynamicColorPlugin.getAccentColor();
      } catch (error) {
        commonPrint.log(
          'Failed to get accent color: $error',
          logLevel: LogLevel.warning,
        );
        return null;
      }
    }

    final (systemSeeds, accentColor) = await (loadSeeds(), loadAccent()).wait;
    return (
      lightSeed: systemSeeds?.light,
      darkSeed: systemSeeds?.dark,
      accentColor: accentColor ?? const Color(defaultPrimaryColor),
    );
  }

  /// Runs before migration and the database: a copy started from another
  /// install path gets past the platform's single-instance hand-off.
  Future<void> _claimDataDirectory() async {
    if (!system.isDesktop || await singleInstanceLock.acquire()) {
      return;
    }
    commonPrint.log('another instance owns the data directory, exiting');
    exit(0);
  }

  Future<ProviderContainer> _initData(
    int version,
    DynamicColorSeeds dynamicColor,
  ) async {
    final watch = Stopwatch()..start();
    commonPrint.log('[BOOT] initData start');
    await _claimDataDirectory();
    await commonPrint.attachPersistence(await appPath.homeDirPath);
    // Before anything sets ours; a crash of any proxy app leaves the machine
    // offline until this is undone.
    unawaited(systemProxyQueue?.clearStale());
    if (system.isDesktop) {
      commonPrint.log('[BOOT] preloading desktop core');
      unawaited(
        coreService?.start().then<void>((_) {}, onError: (Object _) {}),
      );
    }
    final (packageInfo, migratedConfig) = await (
      PackageInfo.fromPlatform(),
      migration.run(),
    ).wait;
    globalState.packageInfo = packageInfo;
    var config = migratedConfig;
    _bootDecision = await bootGuard.evaluate(
      profileId: config.currentProfileId,
    );
    if (_bootDecision.recovery == BootRecovery.clearProfile) {
      config = config.copyWith(currentProfileId: null);
      await preferences.saveConfig(config);
    }
    final patchClashConfig = config.patchClashConfig.ensureControllerSecret();
    if (patchClashConfig != config.patchClashConfig) {
      config = config.copyWith(patchClashConfig: patchClashConfig);
      await preferences.saveConfig(config);
    }
    final appState = AppState(
      brightness: WidgetsBinding.instance.platformDispatcher.platformBrightness,
      version: version,
      viewSize: Size.zero,
      requests: FixedList(maxRequestsLength),
      logs: FixedList(maxLogsLength),
      traffics: FixedList(trafficSampleLength),
      totalTraffic: const Traffic(),
      systemUiOverlayStyle: const SystemUiOverlayStyle(),
    );
    final appStateOverrides = buildAppStateOverrides(appState);
    final configOverrides = buildConfigOverrides(config);
    final container = ProviderContainer(
      overrides: [...appStateOverrides, ...configOverrides],
    );
    globalState.container = container;
    container
        .read(dynamicColorProvider.notifier)
        .seed(
          lightSeed: dynamicColor.lightSeed,
          darkSeed: dynamicColor.darkSeed,
          accentColor: dynamicColor.accentColor,
        );
    if (system.isMacOS) {
      _accentColorSubscription ??= system_colors
          .DynamicColorPlugin
          .accentColorChanges
          .listen((accentColor) {
            final current = container.read(dynamicColorProvider);
            container
                .read(dynamicColorProvider.notifier)
                .seed(
                  lightSeed: current.lightSeed,
                  darkSeed: current.darkSeed,
                  accentColor: accentColor,
                );
          });
    }
    final (profiles, _, _) = await (
      database.profilesDao.query().get(),
      AppLocalizations.load(
        getLocaleForString(config.appSettingProps.locale) ??
            WidgetsBinding.instance.platformDispatcher.locale,
      ),
      window?.init(version, config.windowProps) ?? Future<void>.value(),
    ).wait;
    container.read(profilesProvider.notifier).reorder(profiles);
    if (system.isAndroid) {
      await SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    }
    commonPrint.log(
      '[BOOT] initData done (${watch.elapsedMilliseconds}ms, '
      'profiles=${profiles.length}, '
      'hasCurrent=${config.currentProfileId != null}, '
      'autoRun=${config.appSettingProps.autoRun}, '
      'tun=${config.patchClashConfig.tun.enable})',
    );
    return container;
  }

  Future<void> attach() async {
    if (globalState.isAttach == true) {
      return;
    }
    await _initApp();
    globalState.isAttach = true;
    commonPrint.flushPendingLogs();
  }

  ProviderContainer get _container => globalState.container;

  Future<void> _initApp() async {
    final totalWatch = Stopwatch()..start();
    commonPrint.log('[BOOT] initApp start');
    final health = _container.read(healthServiceProvider.notifier);
    _container.read(tianjiLineMonitorProvider);
    unawaited(_container.read(systemActionProvider.notifier).updateTray());
    unawaited(clearUpdateDownloads());
    unawaited(
      autoLaunch?.updateStatus(_container.read(appSettingProvider).autoLaunch),
    );
    if (!_container.read(appSettingProvider).silentLaunch) {
      unawaited(window?.show());
    } else {
      unawaited(window?.hide());
    }
    final coreStart = _container.read(coreActionProvider.notifier).startCore();
    await _handleFailedPreference();
    await _showCrashRecoveryTip();
    _container.read(trafficStatsProvider);
    if (_bootDecision.isDegraded) {
      await health.recordBootFailure(_bootDecision.toString());
    }
    await coreStart;
    commonPrint.log(
      '[BOOT] coreStart awaited (${totalWatch.elapsedMilliseconds}ms)',
    );
    if (!_bootDecision.isDegraded) {
      final statusWatch = Stopwatch()..start();
      await _container.read(setupActionProvider.notifier).initStatus();
      commonPrint.log(
        '[BOOT] initStatus done (${statusWatch.elapsedMilliseconds}ms)',
      );
    }
    _container.read(initProvider.notifier).value = true;
    unawaited(
      _container.read(deviceBindingControllerProvider).syncDeviceInfo(),
    );
    await bootGuard.markRunning();
    commonPrint.log(
      '[BOOT] initApp ready (${totalWatch.elapsedMilliseconds}ms, '
      'degraded=${_bootDecision.isDegraded})',
    );
    unawaited(_container.read(locationPermissionsProvider.notifier).refresh());
    Timer(const Duration(seconds: 15), () {
      unawaited(
        _container.read(profilesActionProvider.notifier).autoUpdateProfiles(),
      );
      unawaited(
        _container.read(commonActionProvider.notifier).autoCheckUpdate(),
      );
      unawaited(_container.read(resourcesActionProvider.notifier).autoUpdate());
      unawaited(
        _container.read(mitmModulesActionProvider.notifier).autoUpdate(),
      );
    });
  }

  Future<void> _showCrashRecoveryTip() async {
    switch (_bootDecision.recovery) {
      case BootRecovery.none:
        return;
      case BootRecovery.skipAutoSetup:
        await dialogs.showAlert(
          title: currentAppLocalizations.launchInterrupted,
          dismissible: false,
          message: TextSpan(text: currentAppLocalizations.launchInterruptedTip),
        );
      case BootRecovery.clearProfile:
        await dialogs.showAlert(
          title: currentAppLocalizations.crashDetected,
          dismissible: false,
          message: TextSpan(
            text: currentAppLocalizations.crashDetectedTip(_failedProfileLabel),
          ),
        );
    }
  }

  String get _failedProfileLabel {
    final profileId = _bootDecision.failedProfileId;
    if (profileId == null) {
      return '';
    }
    final profile = _container.read(profilesProvider).getProfile(profileId);
    return profile?.label.takeFirstValid(['$profileId']) ?? '$profileId';
  }

  Future<void> _handleFailedPreference() async {
    if (await preferences.isInit) return;
    final res = await dialogs.showMessage(
      title: currentAppLocalizations.tip,
      message: TextSpan(text: currentAppLocalizations.cacheCorrupt),
    );
    if (res == true) {
      final file = File(await appPath.sharedPreferencesPath);
      await file.safeDelete();
    }
    // Saving here would rewrite the preferences file the user just chose to delete.
    await _container.read(systemActionProvider.notifier).handleExit(false);
  }
}

final bootstrap = Bootstrap();
