import 'dart:async';
import 'dart:convert';
import 'dart:ffi' show Abi;
import 'dart:io';
import 'dart:isolate';

import 'package:device_info_plus/device_info_plus.dart';
import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/common/service_probe.dart';
import 'package:fl_clash/core/health/feedback.dart';
import 'package:fl_clash/core/health/health_events.dart';
import 'package:fl_clash/core/health/health_models.dart';
import 'package:fl_clash/core/health/health_reporter.dart';
import 'package:fl_clash/core/health/log_bundle.dart';
import 'package:fl_clash/core/health/log_records.dart';
import 'package:fl_clash/core/health/log_uploader.dart';
import 'package:fl_clash/core/remote_config/remote_config.dart';
import 'package:fl_clash/core/service.dart';
import 'package:fl_clash/core/traffic/auth.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/models/models.dart';
import 'package:fl_clash/providers/action.dart';
import 'package:fl_clash/providers/app.dart';
import 'package:fl_clash/providers/auto_switch.dart';
import 'package:fl_clash/providers/config.dart';
import 'package:fl_clash/providers/core_startup_error.dart';
import 'package:fl_clash/providers/database.dart';
import 'package:fl_clash/providers/outbound_ip.dart';
import 'package:fl_clash/providers/remote_config.dart';
import 'package:fl_clash/providers/residential.dart';
import 'package:fl_clash/providers/route_state.dart';
import 'package:fl_clash/providers/selection_check.dart';
import 'package:fl_clash/providers/selection_verification.dart';
import 'package:fl_clash/providers/state.dart';
import 'package:fl_clash/providers/traffic.dart';
import 'package:fl_clash/state.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

const healthReportPath = '/s/tianji-client/health';
const healthLogPath = '/s/tianji-client/logs';
const healthFeedbackPath = '/s/tianji-client/feedback';
const healthTickInterval = Duration(seconds: 15);
const healthCrashRetryInterval = Duration(minutes: 10);

class HealthServiceState {
  const HealthServiceState({this.enabled = true, this.loaded = false});

  final bool enabled;
  final bool loaded;

  HealthServiceState copyWith({bool? enabled, bool? loaded}) {
    return HealthServiceState(
      enabled: enabled ?? this.enabled,
      loaded: loaded ?? this.loaded,
    );
  }
}

class _TianjiSession {
  const _TianjiSession({
    required this.origin,
    required this.installationId,
    required this.scopeKey,
    required this.authenticator,
  });

  final Uri origin;
  final String installationId;
  final String scopeKey;
  final TianjiTrafficAuthenticator authenticator;

  Uri get healthEndpoint => origin.replace(path: healthReportPath);

  Uri get logEndpoint => origin.replace(path: healthLogPath);

  Uri get feedbackEndpoint => origin.replace(path: healthFeedbackPath);

  Future<String?> authorization(Uri endpoint) {
    return authenticator.authorizationForEndpoint(
      endpoint,
      installationId: installationId,
      scopeKey: scopeKey,
    );
  }

  void invalidate(Uri endpoint) {
    authenticator.invalidateEndpoint(
      endpoint: endpoint,
      installationId: installationId,
      scopeKey: scopeKey,
    );
  }
}

class HealthService extends Notifier<HealthServiceState> {
  late HealthCollector _collector;
  late HealthReporter _reporter;
  Timer? _timer;
  bool _collecting = false;
  bool _ticking = false;
  bool _initialized = false;
  final _ready = Completer<void>();
  late DateTime _lastSelectedSample;
  ExitCheckResult? _lastExit;
  DateTime? _crashAttemptAt;
  final _handledRequests = HandledLogRequests();
  String? _osVersionCache;

  DateTime get _now => DateTime.now();

  @override
  HealthServiceState build() {
    _collector = HealthCollector(now: _now);
    _lastSelectedSample = _now;
    _reporter = HealthReporter(
      collector: _collector,
      store: const PreferencesHealthBacklogStore(
        read: _readBacklog,
        write: _writeBacklog,
      ),
      transport: const HttpHealthReportTransport(),
    );
    final sink = _HealthSink(this);
    healthTelemetry = sink;
    final autoSwitchSubscription = ref.watch(autoSwitchEventsProvider).listen((
      event,
    ) {
      if (_collecting) {
        _collector.autoSwitch(
          group: event.group,
          from: event.from,
          to: event.to,
          at: _now.millisecondsSinceEpoch ~/ 1000,
        );
      }
    });
    ref.onDispose(() {
      _timer?.cancel();
      unawaited(autoSwitchSubscription.cancel());
      if (identical(healthTelemetry, sink)) {
        clearHealthTelemetry();
      }
    });
    ref.listen(selectionCheckProvider, (previous, next) {
      _recordVerdict(next);
    });
    unawaited(_init());
    return const HealthServiceState();
  }

  static Future<String?> _readBacklog() =>
      preferences.getHealthTelemetryBacklog();

  static Future<void> _writeBacklog(String? value) =>
      preferences.saveHealthTelemetryBacklog(value);

  Future<void> _init() async {
    if (_initialized) return;
    _initialized = true;
    try {
      final enabled = await preferences.getHealthTelemetryEnabled();
      final handled = await preferences.getHandledLogRequests();
      _handledRequests.restore(handled);
      await _reporter.load();
      if (!ref.mounted) return;
      _collecting = enabled;
      state = state.copyWith(enabled: enabled, loaded: true);
      if (!enabled) {
        await _reporter.clear();
        return;
      }
      _startTimer();
      unawaited(_tick());
    } catch (error) {
      commonPrint.log(
        'health init failed: ${compactError(error)}',
        logLevel: LogLevel.warning,
      );
      if (ref.mounted) {
        state = state.copyWith(loaded: true);
      }
    } finally {
      if (!_ready.isCompleted) _ready.complete();
    }
  }

  Future<void> ensureReady() => _ready.future;

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(healthTickInterval, (_) => unawaited(_tick()));
  }

  Future<void> setEnabled(bool enabled) async {
    await preferences.saveHealthTelemetryEnabled(enabled);
    if (!ref.mounted) return;
    state = state.copyWith(enabled: enabled, loaded: true);
    _collecting = enabled;
    if (!enabled) {
      _timer?.cancel();
      _timer = null;
      _collector.reset(now: _now, duration: _windowDuration(null));
      _lastSelectedSample = _now;
      await _reporter.clear();
      return;
    }
    _startTimer();
    unawaited(_tick());
  }

  Duration _windowDuration(RemoteTelemetry? telemetry) {
    final minutes = telemetry?.intervalMinutes ?? 30;
    return Duration(minutes: minutes.clamp(1, 24 * 60));
  }

  Future<void> _tick() async {
    if (_ticking || !_collecting) return;
    _ticking = true;
    try {
      final telemetry = ref.read(remoteTelemetryProvider);
      final window = _windowDuration(telemetry);
      _collector.setDuration(window);
      final now = _now;
      _sampleSelected(now);
      final session = await _session();
      final target = session == null
          ? null
          : HealthReportTarget(
              endpoint: session.healthEndpoint,
              authorization: session.authorization,
              invalidate: session.invalidate,
            );
      await _reporter.tick(
        enabled: telemetry?.enabled != false,
        target: target,
        windowDuration: window,
        appVersion: _appVersion(),
        platform: remoteConfigPlatformName(),
        osVersion: await _osVersion(),
      );
      await _maybeUploadCrash(session);
    } catch (error) {
      commonPrint.log(
        'health telemetry failed: ${compactError(error)}',
        logLevel: LogLevel.warning,
      );
    } finally {
      _ticking = false;
    }
  }

  void _sampleSelected(DateTime now) {
    final elapsed = now.difference(_lastSelectedSample).inSeconds;
    _lastSelectedSample = now;
    if (elapsed <= 0) return;
    if (!ref.read(isStartProvider)) return;
    if (_tianjiProfile(ref.read(currentProfileProvider)) == null) {
      return;
    }
    final seen = <String>{};
    for (final group in ref.read(groupsProvider)) {
      final name = group.realNow;
      if (name.isEmpty || !seen.add(name)) continue;
      _collector.selectedSeconds(name, elapsed);
    }
  }

  void _recordVerdict(SelectionVerdict verdict) {
    if (!_collecting) return;
    final result = switch (verdict) {
      SelectionVerdict.consistent => ExitCheckResult.verified,
      SelectionVerdict.egressMismatch ||
      SelectionVerdict.egressAnomaly ||
      SelectionVerdict.groupOverridden ||
      SelectionVerdict.unknown => ExitCheckResult.mismatch,
      SelectionVerdict.failed => ExitCheckResult.failed,
      _ => null,
    };
    if (result == null || result == _lastExit) return;
    _lastExit = result;
    _collector.exitCheck(result);
  }

  Future<_TianjiSession?> _session() async {
    final profile = ref.read(currentProfileProvider);
    final tianji = _tianjiProfile(profile);
    if (tianji == null) return null;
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
    final authenticator = ref.read(trafficAuthenticatorFactoryProvider)(tianji);
    if (authenticator is! TianjiTrafficAuthenticator) return null;
    return _TianjiSession(
      origin: tianji.origin,
      installationId: installationId,
      scopeKey: scopeKey,
      authenticator: authenticator,
    );
  }

  TianjiTrafficProfile? _tianjiProfile(Profile? profile) {
    if (profile == null) return null;
    return TianjiTrafficProfile.resolve(
      profileId: profile.id.toString(),
      url: profile.url,
    );
  }

  String _appVersion() {
    try {
      return globalState.packageInfo.version;
    } catch (_) {
      return '';
    }
  }

  Future<String> _osVersion() async {
    final cached = _osVersionCache;
    if (cached != null) return cached;
    var value = Platform.operatingSystemVersion;
    try {
      final info = await DeviceInfoPlugin().deviceInfo;
      value = switch (info) {
        AndroidDeviceInfo() => 'Android ${info.version.release}',
        IosDeviceInfo() => 'iOS ${info.systemVersion}',
        MacOsDeviceInfo() => 'macOS ${info.osRelease}',
        WindowsDeviceInfo() =>
          'Windows ${info.majorVersion}.${info.minorVersion}.${info.buildNumber}',
        LinuxDeviceInfo() => 'Linux ${info.prettyName}',
        _ => value,
      };
    } catch (_) {}
    _osVersionCache = value;
    return value;
  }

  String _architecture() {
    try {
      return Abi.current().toString().split('.').last;
    } catch (_) {
      return '';
    }
  }

  String? _currentLineName() {
    try {
      final groups = ref.read(groupsProvider);
      for (final group in groups) {
        if (group.type == GroupType.URLTest && group.realNow.isNotEmpty) {
          return group.realNow;
        }
      }
      for (final group in groups) {
        if (group.realNow.isNotEmpty) return group.realNow;
      }
    } catch (_) {}
    return null;
  }

  Map<String, String> _runtimeDiagnostics() {
    final snapshot = <String, String>{};
    void capture(String key, String Function() read) {
      try {
        final value = read();
        if (value.isNotEmpty) {
          snapshot[key] = value;
        }
      } catch (_) {}
    }

    capture('Running', () => '${ref.read(isStartProvider)}');
    capture('Initialized', () => '${ref.read(initProvider)}');
    capture('Safe mode', () => '${ref.read(safeModeProvider)}');
    capture('Core owner', () {
      if (system.isDesktop) {
        return coreService?.processOwnerName ?? 'none';
      }
      return system.isAndroid ? 'android-service' : 'embedded';
    });
    capture('Mode', () => ref.read(patchClashConfigProvider).mode.name);
    capture(
      'TUN',
      () =>
          'enabled=${ref.read(patchClashConfigProvider).tun.enable} '
          'tunPerm=${ref.read(authorizedTunEnableProvider).name} '
          'startFailed=${ref.read(tunStartFailedProvider)} '
          'stack=${ref.read(patchClashConfigProvider).tun.stack.name}',
    );
    capture('System proxy', () => '${ref.read(systemProxyActiveProvider)}');
    capture(
      'App settings',
      () =>
          'autoRun=${ref.read(appSettingProvider).autoRun} '
          'openLogs=${ref.read(appSettingProvider).openLogs}',
    );
    capture('Profiles', () {
      final profiles = ref.read(profilesProvider);
      final current = ref.read(currentProfileProvider);
      return 'count=${profiles.length} '
          'hasCurrent=${current != null} '
          'selected=${current?.selectedMap.length ?? 0} '
          'manual=${current?.overrides.manualSelections.length ?? 0}';
    });
    capture('Groups', () {
      final groups = ref.read(groupsProvider);
      final source = ref.read(groupsSourceProfileProvider);
      final current = ref.read(currentProfileProvider);
      final sourceMatch = source.matches(current?.id, current?.url);
      final counts = globalState.lastConfigCounts;
      return 'count=${groups.length} '
          'sourceMatch=$sourceMatch '
          'configProxies=${counts?.proxies ?? -1} '
          'configGroups=${counts?.groups ?? -1}';
    });
    capture('Delays', () {
      final delayMap = ref.read(delayDataSourceProvider);
      final total = delayMap.values.fold<int>(
        0,
        (sum, entries) => sum + entries.length,
      );
      final pending = ref.read(pendingDelayTestsProvider).length;
      return 'cached=$total pending=$pending';
    });
    capture('Route', () {
      final route = ref.read(routeTrackerProvider);
      return 'synced=${route.synced} live=${route.live} '
          'proxied=${route.proxied} epoch=${route.coreEpoch} '
          'ver=${route.routeVersion} host=${route.hostEpoch}';
    });
    capture('Exit IP probe', () {
      final entry = ref.read(outboundIpProbeProvider).entryOf(routedOutbound);
      final chains = entry.stamp?.chains.join('>') ?? '';
      return 'phase=${entry.phase.name} '
          'hasValue=${entry.value != null} '
          'country=${entry.value?.countryCode ?? ''} '
          'chains=$chains';
    });
    capture('Selection verdict', () => ref.read(selectionCheckProvider).name);
    capture(
      'Last setup push',
      () =>
          '${ref.read(setupActionProvider.notifier).lastPushDuration.inMilliseconds}ms',
    );
    return snapshot;
  }

  Future<String> _assuredDiagnostics() async {
    try {
      return await ref.read(setupActionProvider.notifier).assuredDiagnostics();
    } catch (error) {
      return 'error=$error';
    }
  }

  Future<LogBundleHeader> _logHeader() async {
    return LogBundleHeader(
      version: _appVersion(),
      platform: remoteConfigPlatformName(),
      architecture: _architecture(),
      osVersion: await _osVersion(),
      lineName: _currentLineName(),
      coreStatus: ref.read(coreStatusProvider).name,
      lastError: ref.read(coreStartupErrorProvider),
      diagnostics: {
        ..._runtimeDiagnostics(),
        'Assured line': await _assuredDiagnostics(),
      },
    );
  }

  Future<LogUploadResult> _uploadLogs({
    required LogUploadKind kind,
    String? requestId,
    String? note,
    String? crashError,
    String? crashStack,
  }) async {
    if (kind == LogUploadKind.crash && !state.enabled) {
      return const LogUploadResult.failure('disabled');
    }
    final session = await _session();
    if (session == null) {
      return const LogUploadResult.failure('no tianji subscription');
    }
    final header = await _logHeader();
    final String content;
    if (kind == LogUploadKind.crash) {
      content = buildCrashBundle(
        error: crashError ?? '',
        stack: crashStack,
        header: header,
      );
    } else {
      final logs = ref.read(logsProvider).list;
      final appLogs = commonPrint.diagnosticLogs;
      content = await Isolate.run(
        () => gzipBase64(
          buildLogBundle(logs: logs, appLogs: appLogs, header: header),
        ),
      );
    }
    final request = LogUploadRequest(
      kind: kind,
      createdAt: _now,
      appVersion: header.version,
      platform: header.platform,
      osVersion: header.osVersion,
      contentGzipBase64: kind == LogUploadKind.crash
          ? gzipBase64(content)
          : content,
      requestId: requestId,
      note: note,
    );
    final result = await uploadLogBundle(
      request: request,
      target: LogUploadTarget(
        endpoint: session.logEndpoint,
        authorization: session.authorization,
        invalidate: session.invalidate,
      ),
      transport: const HttpLogUploadTransport(),
    );
    if (result.isSuccess) {
      await _saveLocalLogRecord(
        LogRecord(
          code: result.code!,
          kind: kind.wire,
          platform: header.platform,
          appVersion: header.version,
          osVersion: header.osVersion,
          note: note,
          receivedAt: _now,
        ),
      );
    }
    return result;
  }

  Future<List<LogRecord>> localLogRecords() async {
    final raw = await preferences.getLocalLogRecords();
    final records = <LogRecord>[];
    for (final item in raw) {
      try {
        if (LogRecord.fromJson(json.decode(item)) case final record?) {
          records.add(record);
        }
      } catch (_) {}
    }
    return records;
  }

  Future<void> _saveLocalLogRecord(LogRecord record) async {
    final existing = await localLogRecords();
    final merged = [
      record,
      ...existing.where((item) => item.code != record.code),
    ].take(localLogRecordsLimit);
    await preferences.saveLocalLogRecords([
      for (final item in merged) json.encode(item.toJson()),
    ]);
  }

  Future<LogRecordsResult> fetchLogRecords() async {
    final session = await _session();
    if (session == null) {
      return const LogRecordsResult.failure('no tianji subscription');
    }
    return fetchLogRecordsFromServer(
      endpoint: session.logEndpoint,
      authorization: session.authorization,
      invalidate: session.invalidate,
      transport: const HttpLogRecordsTransport(),
    );
  }

  Future<LogUploadResult> uploadUserLogs({String? note}) {
    return _uploadLogs(kind: LogUploadKind.user, note: note);
  }

  Future<FeedbackResult> submitFeedback({
    required FeedbackKind kind,
    required String text,
    String? logCode,
  }) async {
    final session = await _session();
    if (session == null) {
      return const FeedbackResult.failure(FeedbackFailureKind.noSession);
    }
    return submitClientFeedback(
      request: FeedbackRequest(
        kind: kind,
        text: text,
        logCode: logCode,
        appVersion: appVersionLabel(_appVersion()),
        platform: remoteConfigPlatformName(),
      ),
      target: FeedbackTarget(
        endpoint: session.feedbackEndpoint,
        authorization: session.authorization,
        invalidate: session.invalidate,
      ),
      transport: const HttpFeedbackTransport(),
    );
  }

  Future<LogUploadResult> uploadRequestedLogs({
    required String requestId,
    String? note,
  }) {
    return _uploadLogs(
      kind: LogUploadKind.requested,
      requestId: requestId,
      note: note,
    );
  }

  Future<LogUploadResult> uploadCrashReport() async {
    final pending = await _pendingCrash();
    if (pending == null) {
      return const LogUploadResult.failure('no crash report');
    }
    return _uploadCrash(pending.$1, pending.$2);
  }

  Future<(String, String?)?> _pendingCrash() async {
    final raw = await preferences.getPendingCrashReport();
    if (raw == null || raw.isEmpty) return null;
    try {
      final decoded = json.decode(raw);
      if (decoded is! Map) return null;
      final error = decoded['error'];
      final stack = decoded['stack'];
      if (error is! String) return null;
      return (error, stack is String ? stack : null);
    } catch (_) {
      return null;
    }
  }

  Future<LogUploadResult> _uploadCrash(String error, String? stack) async {
    final result = await _uploadLogs(
      kind: LogUploadKind.crash,
      crashError: error,
      crashStack: stack,
    );
    if (result.isSuccess) {
      await preferences.savePendingCrashReport(null);
    }
    return result;
  }

  Future<void> _maybeUploadCrash(_TianjiSession? session) async {
    if (!_collecting || session == null) return;
    final pending = await _pendingCrash();
    if (pending == null) return;
    final now = _now;
    final last = _crashAttemptAt;
    if (last != null && now.difference(last) < healthCrashRetryInterval) {
      return;
    }
    _crashAttemptAt = now;
    await _uploadCrash(pending.$1, pending.$2);
  }

  Future<void> recordBootFailure(String reason) async {
    if (!state.loaded) {
      _collecting = await preferences.getHealthTelemetryEnabled();
    }
    if (!_collecting) return;
    await _saveCrash('boot', reason);
  }

  Future<void> _saveCrash(String error, String? stack) async {
    await preferences.savePendingCrashReport(
      json.encode({'error': error, 'stack': ?stack}),
    );
  }

  bool isLogRequestHandled(String id) => !_handledRequests.shouldAsk(id);

  Future<void> markLogRequestHandled(String id) async {
    if (!_handledRequests.mark(id)) return;
    await preferences.saveHandledLogRequests(_handledRequests.ids);
  }

  Future<void> _recordCrash(String error, String? stack) async {
    if (!_collecting) return;
    await _saveCrash(error, stack);
  }
}

class _HealthSink implements HealthTelemetrySink {
  _HealthSink(this._service);

  final HealthService _service;

  HealthCollector? get _collector =>
      _service._collecting ? _service._collector : null;

  @override
  void connectAttempt() => _collector?.connectAttempt();

  @override
  void connectSuccess() => _collector?.connectSuccess();

  @override
  void connectFailure(ConnectFailure reason) =>
      _collector?.connectFailure(reason);

  @override
  void delaySample(String name, int delayMs) =>
      _collector?.delaySample(name, delayMs);

  @override
  void delayFailure(String name, {required bool timedOut}) =>
      _collector?.delayFailure(name, timedOut: timedOut);

  @override
  void selectedSeconds(String name, int seconds) =>
      _collector?.selectedSeconds(name, seconds);

  @override
  void autoSwitch({
    required String group,
    required String from,
    required String to,
    required int at,
  }) => _collector?.autoSwitch(group: group, from: from, to: to, at: at);

  @override
  void subscriptionAttempt() => _collector?.subscriptionAttempt();

  @override
  void subscriptionSuccess() => _collector?.subscriptionSuccess();

  @override
  void subscriptionNotModified() => _collector?.subscriptionNotModified();

  @override
  void subscriptionHostFallback() => _collector?.subscriptionHostFallback();

  @override
  void subscriptionFailure(ConnectFailure reason) =>
      _collector?.subscriptionFailure(reason);

  @override
  void exitCheck(ExitCheckResult result) => _collector?.exitCheck(result);

  @override
  void crashReport({required String error, String? stack}) {
    unawaited(_service._recordCrash(error, stack));
  }
}

final healthServiceProvider =
    NotifierProvider<HealthService, HealthServiceState>(HealthService.new);

class LogRecordsData {
  const LogRecordsData({required this.items, required this.remoteFailed});

  final List<LogRecord> items;
  final bool remoteFailed;
}

final logRecordsProvider = FutureProvider.autoDispose<LogRecordsData>((
  ref,
) async {
  final service = ref.read(healthServiceProvider.notifier);
  final local = await service.localLogRecords();
  final remote = await service.fetchLogRecords();
  return LogRecordsData(
    items: mergeLogRecords(
      local: local,
      remote: remote.isSuccess ? remote.items : const [],
    ),
    remoteFailed: !remote.isSuccess,
  );
});
