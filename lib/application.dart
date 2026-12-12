import 'dart:async';
import 'dart:io';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:fl_clash/bootstrap.dart';
import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/core/device/device_binding.dart';
import 'package:fl_clash/providers/device_binding.dart';
import 'package:fl_clash/common/feedback.dart';
import 'package:fl_clash/common/system_dns.dart';
import 'package:fl_clash/common/window.dart';
import 'package:fl_clash/core/custom_routing/site_rules.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/l10n/l10n.dart';
import 'package:fl_clash/manager/hotkey_manager.dart';
import 'package:fl_clash/manager/manager.dart';
import 'package:fl_clash/manager/macos_menu.dart';
import 'package:fl_clash/plugins/app.dart';
import 'package:fl_clash/providers/providers.dart';
import 'package:fl_clash/state.dart';
import 'package:fl_clash/ui/tj/tj.dart';
import 'package:fl_clash/ui/ui.dart';
import 'package:fl_clash/views/log_upload.dart';
import 'package:fl_clash/views/notice/notice_gate.dart';
import 'package:fl_clash/widgets/brand_splash.dart';
import 'package:fl_clash/views/remote/remote_update_guard.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'pages/pages.dart';

Widget buildManagerStack({
  required bool isDesktop,
  required Future<void> Function(List<ConnectivityResult> results)
  onConnectivityChanged,
  Stream<ProcessSignal>? terminateSignals,
  required Widget child,
}) {
  final platformApp = isDesktop
      ? WindowHeaderContainer(child: child)
      : VpnManager(child: child);
  final state = AppStateManager(
    child: CoreManager(
      child: ConnectivityManager(
        onConnectivityChanged: onConnectivityChanged,
        child: platformApp,
      ),
    ),
  );
  final platformState = isDesktop
      ? WindowManager(
          terminateSignals: terminateSignals,
          child: TrayManager(
            child: HotKeyManager(child: ProxyManager(child: state)),
          ),
        )
      : AndroidManager(child: TileManager(child: state));
  final managedApp = AppEnvManager(
    child: LocaleManager(child: ThemeManager(child: platformState)),
  );
  final guardedApp = RemoteUpdateGuard(child: managedApp);
  return system.isMacOS ? MacOSMenuBar(child: guardedApp) : guardedApp;
}

void scheduleStartupAccountAppRulesSync(WidgetRef ref) {
  WidgetsBinding.instance.addPostFrameCallback((_) {
    unawaited(ref.read(syncAccountAppRulesProvider)());
  });
}

final _labelButtonShapes = ButtonThemeData(
  text: ButtonStyle(shape: TjRadius.buttonShape),
  filled: ButtonStyle(shape: TjRadius.buttonShape),
  outlined: ButtonStyle(shape: TjRadius.buttonShape),
);

class Application extends ConsumerStatefulWidget {
  const Application({super.key});

  @override
  ConsumerState<Application> createState() => ApplicationState();
}

class ApplicationState extends ConsumerState<Application>
    with WidgetsBindingObserver {
  Timer? _autoUpdateProfilesTaskTimer;
  Timer? _remoteConfigTaskTimer;
  bool _preHasVpn = false;
  // Windows can only watch SIGINT and SIGHUP.
  final _terminateSignals = system.isDesktop && !system.isWindows
      ? ProcessSignal.sigterm.watch()
      : null;

  @override
  void initState() {
    super.initState();
    subscriptionFailureFeedbackPresenter =
        showSubscriptionAllEntriesFailedDialog;
    SystemNavigator.setFrameworkHandlesBack(true);
    WidgetsBinding.instance.addObserver(this);
    scheduleStartupAccountAppRulesSync(ref);
    WidgetsBinding.instance.addPostFrameCallback((timeStamp) async {
      if (globalState.navigatorKey.currentContext != null) {
        await bootstrap.attach();
      } else {
        exit(0);
      }
      _autoUpdateProfilesTask();
      _remoteConfigTask();
      _initLink();
      if (kTianjiCloudBackupEnabled) _initCloudAutoBackup();
      if (!safeModeBuild) {
        unawaited(app?.initShortcuts());
      }
    });
  }

  void _initLink() {
    linkManager.initAppLinksListen((payload) async {
      unawaited(window?.show());
      final bindCode = parseBindingCodeInput(payload);
      if (bindCode == null) {
        dialogs.showBanner(
          currentAppLocalizations.tianjiSubscriptionOnly,
          level: BannerLevel.error,
        );
        return;
      }
      await globalState.safeRun(() async {
        await ref.read(deviceBindingControllerProvider).bindWithCode(bindCode);
        dialogs.showBanner(
          currentAppLocalizations.bindDeviceSuccess,
          level: BannerLevel.success,
        );
      });
    });
  }

  void _initCloudAutoBackup() {
    void schedule<T>(T? _, T _) {
      ref.read(backupActionProvider.notifier).scheduleAutoBackup();
    }

    ref.listenManual(appSettingProvider, schedule);
    ref.listenManual(patchClashConfigProvider, schedule);
    ref.listenManual(networkSettingProvider, schedule);
    ref.listenManual(vpnSettingProvider, schedule);
    ref.listenManual(themeSettingProvider, schedule);
  }

  void _autoUpdateProfilesTask() {
    _autoUpdateProfilesTaskTimer = Timer(const Duration(minutes: 20), () async {
      await ref.read(profilesActionProvider.notifier).autoUpdateProfiles();
      await ref.read(resourcesActionProvider.notifier).autoUpdate();
      await ref.read(mitmModulesActionProvider.notifier).autoUpdate();
      if (!mounted) {
        return;
      }
      _autoUpdateProfilesTask();
    });
  }

  void _remoteConfigTask() {
    unawaited(ref.read(remoteConfigProvider.notifier).initialize());
    unawaited(ref.read(inboxProvider.notifier).initialize());
    _remoteConfigTaskTimer ??= Timer.periodic(remoteConfigRefreshInterval, (_) {
      unawaited(ref.read(remoteConfigProvider.notifier).refresh());
      unawaited(ref.read(inboxProvider.notifier).refresh());
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      unawaited(
        ref.read(remoteConfigProvider.notifier).maybeRefreshOnForeground(),
      );
      unawaited(ref.read(inboxProvider.notifier).maybeRefreshOnForeground());
    }
  }

  Future<void> _handleConnectivityChanged(
    List<ConnectivityResult> results,
  ) async {
    commonPrint.log('connectivityChanged ${results.toString()}');
    unawaited(systemDnsCoordinator?.resync() ?? Future.value());
    unawaited(ref.read(systemActionProvider.notifier).updateLocalIp());
    final hasVpn = results.contains(ConnectivityResult.vpn);
    final networkChanged = _preHasVpn == hasVpn;
    if (networkChanged) {
      ref.read(routeTrackerProvider.notifier).bumpHostEpoch();
      // Android's NetworkObserver tells the Core about a new network itself.
      if (system.isDesktop) {
        debouncer.call(
          FunctionTag.networkChange,
          ref.read(coreActionProvider.notifier).reportNetworkChange,
          duration: const Duration(milliseconds: 200),
        );
      }
    }
    _preHasVpn = hasVpn;
  }

  @override
  Widget build(context) {
    return Consumer(
      builder: (_, ref, child) {
        final locale = ref.watch(
          appSettingProvider.select((state) => state.locale),
        );
        final themeProps = ref.watch(themeSettingProvider);
        final textScale = themeProps.textScale;
        final themeMode = themeProps.followSunriseSunset
            ? ref.watch(currentBrightnessProvider) == Brightness.dark
                  ? ThemeMode.dark
                  : ThemeMode.light
            : themeProps.themeMode;
        return PrismApp(
          debugShowCheckedModeBanner: false,
          navigatorKey: globalState.navigatorKey,
          onNavigationNotification: (_) => true,
          localizationsDelegates: const [
            AppLocalizations.delegate,
            AppUiLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
          ],
          builder: (context, child) {
            return BannerHost(
              stacked: !ref.watch(isMobileViewProvider),
              topInset: ref.watch(overlayTopOffsetProvider),
              leftInset: ref.watch(isMobileViewProvider)
                  ? 0
                  : ref.watch(sideWidthProvider),
              child: RemoteNoticeGate(
                child: buildManagerStack(
                  isDesktop: system.isDesktop,
                  onConnectivityChanged: _handleConnectivityChanged,
                  terminateSignals: _terminateSignals,
                  child: ScrollConfiguration(
                    behavior: const TjScrollBehavior(),
                    child: ButtonTheme.merge(
                      data: _labelButtonShapes,
                      child: child!,
                    ),
                  ),
                ),
              ),
            );
          },
          title: appName,
          locale: getLocaleForString(locale),
          supportedLocales: AppLocalizations.delegate.supportedLocales,
          themeMode: themeMode,
          theme: watchAppTheme(ref, Brightness.light),
          darkTheme: watchAppTheme(ref, Brightness.dark),
          textScale: textScale.enable ? textScale.scale : null,
          minTextScale: minTextScale,
          maxTextScale: maxTextScale,
          liquidGlass: switch (themeProps.liquidGlass) {
            LiquidGlassMode.none => null,
            LiquidGlassMode.ultra => LiquidGlassQuality.ultra,
            LiquidGlassMode.standard => LiquidGlassQuality.standard,
          },
          emojiFont: (family: FontFamily.twEmoji.value, pattern: emojiPattern),
          remoteFocus: system.isTV,
          floatingKeyboard: app?.floatingKeyboard,
          onGenerateRoute: (settings) => HomeRoute(
            settings: settings,
            builder: (_) => KeyboardInsetHold(child: child!),
          ),
        );
      },
      child: BrandSplashGate(
        enabled: !system.isDesktop,
        child: const HomePage(),
      ),
    );
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    linkManager.destroy();
    _autoUpdateProfilesTaskTimer?.cancel();
    _remoteConfigTaskTimer?.cancel();
    super.dispose();
  }
}
