import 'dart:async';
import 'dart:convert';

import 'package:fl_clash/common/boot_record.dart';
import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/common/system_dns.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/models/models.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class Preferences {
  static Preferences? _instance;
  var _store = ResolveOnce(_open);

  Future<bool> get isInit async => await _store.value != null;

  Preferences._internal();

  static Future<SharedPreferences?> _open() async {
    try {
      return await SharedPreferences.getInstance();
    } catch (_) {
      return null;
    }
  }

  @visibleForTesting
  Future<void> rebind() async {
    _store = ResolveOnce(_open);
    await _store.value;
  }

  /// Returns the store to the unopened state a new process starts in, so a
  /// shared test isolate cannot carry one file's mock into the next.
  @visibleForTesting
  void resetForTest() {
    _store = ResolveOnce(_open);
  }

  factory Preferences() {
    _instance ??= Preferences._internal();
    return _instance!;
  }

  Future<int> getVersion() async {
    final preferences = await _store.value;
    return preferences?.getInt('version') ?? 0;
  }

  Future<void> setVersion(int version) async {
    final preferences = await _store.value;
    await preferences?.setInt('version', version);
  }

  Future<int?> getEventDate(String key) async =>
      (await _store.value)?.getInt('event:$key');

  Future<void> setEventDate(String key, int value) async {
    await (await _store.value)?.setInt('event:$key', value);
  }

  Future<int?> getLastBackupAt() async =>
      (await _store.value)?.getInt('lastBackupAt');

  Future<void> setLastBackupAt(DateTime value) async {
    await (await _store.value)?.setInt(
      'lastBackupAt',
      value.millisecondsSinceEpoch,
    );
  }

  Future<int> getCloudBackupRevision() async =>
      (await _store.value)?.getInt('cloudBackupRevision') ?? 0;

  Future<void> setCloudBackupRevision(int revision) async {
    await (await _store.value)?.setInt('cloudBackupRevision', revision);
  }

  Future<int?> getLastAutoCloudBackupAt() async =>
      (await _store.value)?.getInt('lastAutoCloudBackupAt');

  Future<void> setLastAutoCloudBackupAt(DateTime value) async {
    await (await _store.value)?.setInt(
      'lastAutoCloudBackupAt',
      value.millisecondsSinceEpoch,
    );
  }

  Future<String?> getBoundDeviceId() async =>
      (await _store.value)?.getString('boundDeviceId');

  Future<void> setBoundDeviceId(String? deviceId) async {
    final store = await _store.value;
    if (store == null) return;
    if (deviceId == null || deviceId.isEmpty) {
      await store.remove('boundDeviceId');
    } else {
      await store.setString('boundDeviceId', deviceId);
    }
  }

  Future<String?> getReportedDeviceInfo() async =>
      (await _store.value)?.getString('reportedDeviceInfo');

  Future<void> setReportedDeviceInfo(String? value) async {
    final store = await _store.value;
    if (store == null) return;
    if (value == null || value.isEmpty) {
      await store.remove('reportedDeviceInfo');
    } else {
      await store.setString('reportedDeviceInfo', value);
    }
  }

  Future<Map<String, String>?> getSoftwareDeviceKey() async {
    final raw = (await _store.value)?.getString('softwareDeviceKey');
    if (raw == null || raw.isEmpty) return null;
    try {
      final decoded = json.decode(raw);
      if (decoded is Map) {
        return Map<String, String>.from(decoded);
      }
    } catch (_) {}
    return null;
  }

  Future<void> setSoftwareDeviceKey(Map<String, String>? keyJson) async {
    final store = await _store.value;
    if (store == null) return;
    if (keyJson == null) {
      await store.remove('softwareDeviceKey');
    } else {
      await store.setString('softwareDeviceKey', json.encode(keyJson));
    }
  }

  Future<int> getUpgradeVersion() async {
    final preferences = await _store.value;
    return preferences?.getInt('upgradeVersion') ?? 0;
  }

  Future<void> setUpgradeVersion(int version) async {
    final preferences = await _store.value;
    await preferences?.setInt('upgradeVersion', version);
  }

  Future<void> saveShareState(SharedState shareState) async {
    final preferences = await _store.value;
    await preferences?.setString('sharedState', json.encode(shareState));
  }

  /// The md5 of the config.yaml the Core last accepted, which is also what
  /// the Android service applies when it starts without Flutter.
  Future<String?> getAppliedConfigMd5() async {
    final preferences = await _store.value;
    return preferences?.getString(appliedConfigMd5Key);
  }

  Future<void> saveAppliedConfigMd5(String? md5) async {
    final preferences = await _store.value;
    if (md5 == null) {
      await preferences?.remove(appliedConfigMd5Key);
    } else {
      await preferences?.setString(appliedConfigMd5Key, md5);
    }
  }

  Future<Map<String, Object?>?> getConfigMap() async {
    try {
      final preferences = await _store.value;
      final configString = preferences?.getString(configKey);
      if (configString == null) return null;
      final Map<String, Object?>? configMap = json.decode(configString);
      return configMap;
    } catch (e) {
      commonPrint.log(
        'getConfigMap error ${e.toString()}',
        logLevel: LogLevel.warning,
      );
      return null;
    }
  }

  Future<Map<String, Object?>?> getClashConfigMap() async {
    try {
      final preferences = await _store.value;
      final clashConfigString = preferences?.getString(clashConfigKey);
      if (clashConfigString == null) return null;
      return json.decode(clashConfigString);
    } catch (e) {
      commonPrint.log(
        'getClashConfigMap error ${e.toString()}',
        logLevel: LogLevel.warning,
      );
      return null;
    }
  }

  Future<void> clearClashConfig() async {
    try {
      final preferences = await _store.value;
      await preferences?.remove(clashConfigKey);
      return;
    } catch (e) {
      commonPrint.log(
        'clearClashConfig error ${e.toString()}',
        logLevel: LogLevel.warning,
      );
      return;
    }
  }

  Future<Config?> getConfig() async {
    final configMap = await getConfigMap();
    if (configMap == null) {
      return null;
    }
    return Config.fromJson(configMap);
  }

  Future<bool> saveConfig(Config config) async {
    final preferences = await _store.value;
    return preferences?.setString(configKey, json.encode(config)) ?? false;
  }

  Future<SystemDnsRecord?> getSystemDnsRecord() async {
    try {
      final sharedPreferencesIns = await _store.value;
      final raw = sharedPreferencesIns?.getString(systemDnsRecordKey);
      if (raw == null) {
        return null;
      }
      return SystemDnsRecord.fromJson(json.decode(raw));
    } catch (e) {
      commonPrint.log(
        'getSystemDnsRecord error ${e.toString()}',
        logLevel: LogLevel.warning,
      );
      return null;
    }
  }

  Future<void> saveSystemDnsRecord(SystemDnsRecord record) async {
    final sharedPreferencesIns = await _store.value;
    await sharedPreferencesIns?.setString(
      systemDnsRecordKey,
      json.encode(record),
    );
  }

  Future<void> clearSystemDnsRecord() async {
    final sharedPreferencesIns = await _store.value;
    await sharedPreferencesIns?.remove(systemDnsRecordKey);
  }

  Future<BootRecord?> getBootRecord() async {
    try {
      final sharedPreferencesIns = await _store.value;
      final raw = sharedPreferencesIns?.getString(bootRecordKey);
      if (raw == null) {
        return null;
      }
      return BootRecord.fromJson(json.decode(raw));
    } catch (e) {
      commonPrint.log(
        'getBootRecord error ${e.toString()}',
        logLevel: LogLevel.warning,
      );
      return null;
    }
  }

  Future<void> saveBootRecord(BootRecord record) async {
    final sharedPreferencesIns = await _store.value;
    await sharedPreferencesIns?.setString(bootRecordKey, json.encode(record));
  }

  Future<String?> getTrafficAccounting() async {
    final sharedPreferencesIns = await _store.value;
    if (sharedPreferencesIns == null) {
      throw StateError('Traffic accounting store is unavailable');
    }
    return sharedPreferencesIns.getString(trafficAccountingKey);
  }

  Future<void> saveTrafficAccounting(String? value) async {
    final sharedPreferencesIns = await _store.value;
    if (sharedPreferencesIns == null) {
      throw StateError('Traffic accounting store is unavailable');
    }
    final saved = value == null
        ? await sharedPreferencesIns.remove(trafficAccountingKey)
        : await sharedPreferencesIns.setString(trafficAccountingKey, value);
    if (!saved) {
      throw StateError('Traffic accounting could not be persisted');
    }
  }

  Future<String?> getRemoteConfigEnvelope() async =>
      (await _store.value)?.getString(remoteConfigEnvelopeKey);

  Future<void> saveRemoteConfigEnvelope(String? value) async {
    final store = await _store.value;
    if (value == null) {
      await store?.remove(remoteConfigEnvelopeKey);
    } else {
      await store?.setString(remoteConfigEnvelopeKey, value);
    }
  }

  Future<String?> getRemoteConfigEtag() async =>
      (await _store.value)?.getString(remoteConfigEtagKey);

  Future<void> saveRemoteConfigEtag(String? value) async {
    final store = await _store.value;
    if (value == null) {
      await store?.remove(remoteConfigEtagKey);
    } else {
      await store?.setString(remoteConfigEtagKey, value);
    }
  }

  Future<List<String>> getRemoteConfigDismissedNotices() async =>
      (await _store.value)?.getStringList(remoteConfigDismissedNoticesKey) ??
      const [];

  Future<void> saveRemoteConfigDismissedNotices(List<String> ids) async {
    await (await _store.value)?.setStringList(
      remoteConfigDismissedNoticesKey,
      ids,
    );
  }

  Future<List<String>> getRemoteConfigSeenCriticalNotices() async =>
      (await _store.value)?.getStringList(remoteConfigSeenCriticalNoticesKey) ??
      const [];

  Future<void> saveRemoteConfigSeenCriticalNotices(List<String> ids) async {
    await (await _store.value)?.setStringList(
      remoteConfigSeenCriticalNoticesKey,
      ids,
    );
  }

  Future<String?> getRemoteConfigNoticeHistory() async =>
      (await _store.value)?.getString(remoteConfigNoticeHistoryKey);

  Future<void> saveRemoteConfigNoticeHistory(String? value) async {
    final store = await _store.value;
    if (value == null) {
      await store?.remove(remoteConfigNoticeHistoryKey);
    } else {
      await store?.setString(remoteConfigNoticeHistoryKey, value);
    }
  }

  Future<String?> getInboxCache() async =>
      (await _store.value)?.getString(inboxCacheKey);

  Future<void> saveInboxCache(String? value) async {
    final store = await _store.value;
    if (value == null) {
      await store?.remove(inboxCacheKey);
    } else {
      await store?.setString(inboxCacheKey, value);
    }
  }

  Future<String?> getInboxEtag() async =>
      (await _store.value)?.getString(inboxEtagKey);

  Future<void> saveInboxEtag(String? value) async {
    final store = await _store.value;
    if (value == null) {
      await store?.remove(inboxEtagKey);
    } else {
      await store?.setString(inboxEtagKey, value);
    }
  }

  Future<bool> getHealthTelemetryEnabled() async =>
      (await _store.value)?.getBool(healthTelemetryEnabledKey) ?? true;

  Future<void> saveHealthTelemetryEnabled(bool value) async {
    await (await _store.value)?.setBool(healthTelemetryEnabledKey, value);
  }

  Future<String?> getHealthTelemetryBacklog() async =>
      (await _store.value)?.getString(healthTelemetryBacklogKey);

  Future<void> saveHealthTelemetryBacklog(String? value) async {
    final store = await _store.value;
    if (value == null) {
      await store?.remove(healthTelemetryBacklogKey);
    } else {
      await store?.setString(healthTelemetryBacklogKey, value);
    }
  }

  Future<List<String>> getHandledLogRequests() async =>
      (await _store.value)?.getStringList(healthHandledLogRequestsKey) ??
      const [];

  Future<void> saveHandledLogRequests(List<String> ids) async {
    await (await _store.value)?.setStringList(healthHandledLogRequestsKey, ids);
  }

  Future<String?> getPendingCrashReport() async =>
      (await _store.value)?.getString(healthPendingCrashKey);

  Future<void> savePendingCrashReport(String? value) async {
    final store = await _store.value;
    if (value == null) {
      await store?.remove(healthPendingCrashKey);
    } else {
      await store?.setString(healthPendingCrashKey, value);
    }
  }

  Future<String?> getTianjiNodesCache() async =>
      (await _store.value)?.getString('tianjiNodesCache');

  Future<void> saveTianjiNodesCache(String value) async {
    await (await _store.value)?.setString('tianjiNodesCache', value);
  }

  Future<String?> getSubscriptionEtag(String profileId) async =>
      (await _store.value)?.getString('subscriptionEtag:$profileId');

  Future<void> saveSubscriptionEtag(String profileId, String etag) async {
    await (await _store.value)?.setString('subscriptionEtag:$profileId', etag);
  }

  Future<String?> getPreferredSubscriptionOrigin(String profileId) async =>
      (await _store.value)?.getString('preferredSubscriptionOrigin:$profileId');

  Future<void> savePreferredSubscriptionOrigin(
    String profileId,
    String? origin,
  ) async {
    final store = await _store.value;
    if (origin == null || origin.isEmpty) {
      await store?.remove('preferredSubscriptionOrigin:$profileId');
    } else {
      await store?.setString('preferredSubscriptionOrigin:$profileId', origin);
    }
  }

  Future<int?> getSubscriptionIpNodesActiveSince(String profileId) async =>
      (await _store.value)?.getInt('subscriptionIpNodesActiveSince:$profileId');

  Future<void> saveSubscriptionIpNodesActiveSince(
    String profileId,
    DateTime? time,
  ) async {
    final store = await _store.value;
    if (time == null) {
      await store?.remove('subscriptionIpNodesActiveSince:$profileId');
    } else {
      await store?.setInt(
        'subscriptionIpNodesActiveSince:$profileId',
        time.millisecondsSinceEpoch,
      );
    }
  }

  Future<List<String>> getLocalLogRecords() async =>
      (await _store.value)?.getStringList(localLogRecordsKey) ?? const [];

  Future<void> saveLocalLogRecords(List<String> records) async {
    await (await _store.value)?.setStringList(localLogRecordsKey, records);
  }

  Future<int?> getSubscriptionUpdateIntervalHours(String profileId) async =>
      (await _store.value)?.getInt('subscriptionUpdateInterval:$profileId');

  Future<void> saveSubscriptionUpdateIntervalHours(
    String profileId,
    int hours,
  ) async {
    await (await _store.value)?.setInt(
      'subscriptionUpdateInterval:$profileId',
      hours,
    );
  }

  Future<Map<String, Map<String, Object?>>> getProviderUpdateFailures() async {
    final store = await _store.value;
    if (store == null) return {};
    const prefix = 'providerUpdateFailure:';
    final failures = <String, Map<String, Object?>>{};
    for (final key in store.getKeys().where((key) => key.startsWith(prefix))) {
      try {
        final raw = store.getString(key);
        if (raw == null) continue;
        failures[key.substring(prefix.length)] = Map<String, Object?>.from(
          json.decode(raw) as Map,
        );
      } catch (_) {
        continue;
      }
    }
    return failures;
  }

  Future<void> recordProviderUpdateFailure(
    String name,
    DateTime time,
    String reason,
  ) async {
    final safeReason = redactReport(reason);
    final summary = {
      'time': time.toIso8601String(),
      'reason': safeReason.length > 120
          ? '${safeReason.substring(0, 117)}…'
          : safeReason,
    };
    await (await _store.value)?.setString(
      'providerUpdateFailure:$name',
      json.encode(summary),
    );
  }

  Future<void> clearProviderUpdateFailure(String name) async {
    await (await _store.value)?.remove('providerUpdateFailure:$name');
  }

  Future<void> clearPreferences() async {
    final sharedPreferencesIns = await _store.value;
    await sharedPreferencesIns?.clear();
  }
}

final preferences = Preferences();
