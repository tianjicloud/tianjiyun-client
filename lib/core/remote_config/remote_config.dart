import 'package:fl_clash/core/remote_config/subscription_entry.dart';

enum RemoteNoticeLevel { info, warning, critical }

RemoteNoticeLevel remoteNoticeLevelOf(String? value) {
  return switch (value) {
    'critical' => RemoteNoticeLevel.critical,
    'warning' => RemoteNoticeLevel.warning,
    _ => RemoteNoticeLevel.info,
  };
}

class RemoteNotice {
  const RemoteNotice({
    this.id,
    this.level,
    this.title,
    this.body,
    this.url,
    this.startsAt,
    this.endsAt,
    this.dismissible,
  });

  final String? id;
  final String? level;
  final String? title;
  final String? body;
  final String? url;
  final int? startsAt;
  final int? endsAt;
  final bool? dismissible;

  RemoteNoticeLevel get levelValue => remoteNoticeLevelOf(level);

  DateTime? get startsAtTime => _timeOf(startsAt);

  DateTime? get endsAtTime => _timeOf(endsAt);

  factory RemoteNotice.fromJson(Object? json) {
    final map = _mapOf(json);
    return RemoteNotice(
      id: _stringOf(map['id']),
      level: _stringOf(map['level']),
      title: _stringOf(map['title']),
      body: _stringOf(map['body']),
      url: _stringOf(map['url']),
      startsAt: _intOf(map['starts_at']),
      endsAt: _intOf(map['ends_at']),
      dismissible: _boolOf(map['dismissible']),
    );
  }
}

class RemoteSupport {
  const RemoteSupport({this.telegram, this.ticketUrl, this.email});

  final String? telegram;
  final String? ticketUrl;
  final String? email;

  factory RemoteSupport.fromJson(Object? json) {
    final map = _mapOf(json);
    return RemoteSupport(
      telegram: _stringOf(map['telegram']),
      ticketUrl: _stringOf(map['ticket_url']),
      email: _stringOf(map['email']),
    );
  }
}

class RemoteTelemetry {
  const RemoteTelemetry({this.enabled, this.intervalMinutes});

  final bool? enabled;
  final int? intervalMinutes;

  factory RemoteTelemetry.fromJson(Object? json) {
    final map = _mapOf(json);
    return RemoteTelemetry(
      enabled: _boolOf(map['enabled']),
      intervalMinutes: _intOf(map['interval_minutes']),
    );
  }
}

class RemoteLogRequest {
  const RemoteLogRequest({this.id, this.reason, this.expiresAt});

  final String? id;
  final String? reason;
  final int? expiresAt;

  DateTime? get expiresAtTime => _timeOf(expiresAt);

  factory RemoteLogRequest.fromJson(Object? json) {
    final map = _mapOf(json);
    return RemoteLogRequest(
      id: _stringOf(map['id']),
      reason: _stringOf(map['reason']),
      expiresAt: _intOf(map['expires_at']),
    );
  }
}

/// The signed remote configuration payload. Every field is optional, so a
/// server may push only what it is changing; a missing value keeps whatever
/// the client already does.
class RemoteConfig {
  const RemoteConfig({
    this.schema,
    this.issuedAt,
    this.expiresAt,
    this.installationId,
    this.profileUpdateHours,
    this.subscriptionHosts,
    this.subscriptionEntries,
    this.minVersion,
    this.minVersionMessage,
    this.latestVersion,
    this.notices,
    this.features,
    this.support,
    this.renewUrl,
    this.telemetry,
    this.logRequest,
  });

  final int? schema;
  final int? issuedAt;
  final int? expiresAt;
  final String? installationId;
  final int? profileUpdateHours;
  final List<String>? subscriptionHosts;
  final List<SubscriptionEntry>? subscriptionEntries;
  final String? minVersion;
  final String? minVersionMessage;
  final String? latestVersion;
  final List<RemoteNotice>? notices;
  final Map<String, bool>? features;
  final RemoteSupport? support;
  final String? renewUrl;
  final RemoteTelemetry? telemetry;
  final RemoteLogRequest? logRequest;

  factory RemoteConfig.fromJson(Object? json) {
    final map = _mapOf(json);
    return RemoteConfig(
      schema: _intOf(map['schema']),
      issuedAt: _intOf(map['issued_at']),
      expiresAt: _intOf(map['expires_at']),
      installationId: _stringOf(map['installation_id']),
      profileUpdateHours: _intOf(map['profile_update_hours']),
      subscriptionHosts: _stringListOf(map['subscription_hosts']),
      subscriptionEntries: parseSubscriptionEntries(
        map['subscription_entries'],
      ),
      minVersion: _stringOf(map['min_version']),
      minVersionMessage: _stringOf(map['min_version_message']),
      latestVersion: _stringOf(map['latest_version']),
      notices: _listOf(
        map['notices'],
      )?.map(RemoteNotice.fromJson).toList(growable: false),
      features: _boolMapOf(map['features']),
      support: map['support'] == null
          ? null
          : RemoteSupport.fromJson(map['support']),
      renewUrl: _stringOf(map['renew_url']),
      telemetry: map['telemetry'] == null
          ? null
          : RemoteTelemetry.fromJson(map['telemetry']),
      logRequest: map['log_request'] == null
          ? null
          : RemoteLogRequest.fromJson(map['log_request']),
    );
  }
}

Map<String, Object?> _mapOf(Object? value) {
  if (value is! Map) return const {};
  return <String, Object?>{
    for (final entry in value.entries)
      if (entry.key is String) entry.key as String: entry.value,
  };
}

List<Object?>? _listOf(Object? value) {
  return value is List ? value : null;
}

int? _intOf(Object? value) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  return null;
}

String? _stringOf(Object? value) {
  if (value is! String || value.isEmpty) return null;
  return value;
}

bool? _boolOf(Object? value) => value is bool ? value : null;

DateTime? _timeOf(int? seconds) {
  if (seconds == null || seconds <= 0) return null;
  return DateTime.fromMillisecondsSinceEpoch(seconds * 1000, isUtc: true);
}

List<String>? _stringListOf(Object? value) {
  if (value is! List) return null;
  return [
    for (final item in value)
      if (item is String && item.trim().isNotEmpty) item.trim(),
  ];
}

Map<String, bool>? _boolMapOf(Object? value) {
  if (value is! Map) return null;
  return {
    for (final entry in value.entries)
      if (entry.key is String && entry.value is bool)
        entry.key as String: entry.value as bool,
  };
}
