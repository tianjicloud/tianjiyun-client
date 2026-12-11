import 'dart:convert';
import 'dart:io';

import 'package:fl_clash/common/preferences.dart';
import 'package:fl_clash/common/residential.dart';
import 'package:fl_clash/core/app_proxy.dart';
import 'package:fl_clash/core/device/device_binding.dart';
import 'package:fl_clash/models/config.dart';
import 'package:fl_clash/common/app_localizations.dart';
import 'package:fl_clash/providers/device_binding.dart';
import 'package:fl_clash/providers/providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

enum SiteRulesUnavailableReason { notBound, notEligible, offline }

class SiteRoutingRule {
  const SiteRoutingRule({
    required this.id,
    required this.enabled,
    required this.note,
    required this.match,
    required this.target,
  });

  final String id;
  final bool enabled;
  final String note;
  final SiteRuleMatch match;
  final SiteRuleTarget target;

  factory SiteRoutingRule.fromJson(Map<String, dynamic> json) =>
      SiteRoutingRule(
        id: json['id'] as String,
        enabled: json['enabled'] as bool,
        note: json['note'] as String? ?? '',
        match: SiteRuleMatch.fromJson(json['match'] as Map<String, dynamic>),
        target: SiteRuleTarget.fromJson(json['target'] as Map<String, dynamic>),
      );

  Map<String, dynamic> toJson() => {
    'id': id,
    'enabled': enabled,
    'note': note,
    'match': match.toJson(),
    'target': target.toJson(),
  };
}

class AppRoutingRule {
  const AppRoutingRule({
    required this.id,
    required this.enabled,
    required this.label,
    required this.kind,
    required this.target,
    this.presetId,
    this.platform,
    this.matchType,
    this.pattern,
  });

  final String id;
  final bool enabled;
  final String? label;
  final String kind;
  final String? presetId;
  final String? platform;
  final String? matchType;
  final String? pattern;
  final SiteRuleTarget target;

  factory AppRoutingRule.fromJson(Map<String, dynamic> json) {
    final match = json['match'] as Map<String, dynamic>?;
    return AppRoutingRule(
      id: json['id'] as String,
      enabled: json['enabled'] as bool,
      label: json['label'] as String?,
      kind: json['kind'] as String,
      presetId: json['preset_id'] as String?,
      platform: json['platform'] as String?,
      matchType: match?['type'] as String?,
      pattern: match?['pattern'] as String?,
      target: SiteRuleTarget.fromJson(json['target'] as Map<String, dynamic>),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'enabled': enabled,
    if (label != null) 'label': label,
    'kind': kind,
    if (kind == 'preset') 'preset_id': presetId,
    if (kind == 'custom') ...{
      'platform': platform,
      'match': {'type': matchType, 'pattern': pattern},
    },
    'target': _appTargetJson(target),
  };
}

Map<String, dynamic> _appTargetJson(SiteRuleTarget target) => {
  'type': target.type,
  if (target.type == 'group' || target.type == 'node') 'value': target.value,
  if (target.type == 'nodes') 'values': target.values,
};

class SiteRuleMatch {
  const SiteRuleMatch({required this.type, required this.value});

  final String type;
  final String value;

  factory SiteRuleMatch.fromJson(Map<String, dynamic> json) => SiteRuleMatch(
    type: json['type'] as String,
    value: json['value'] as String,
  );

  Map<String, dynamic> toJson() => {'type': type, 'value': value};
}

class SiteRuleTarget {
  const SiteRuleTarget({
    required this.type,
    this.value = '',
    this.values = const [],
  });

  final String type;
  final String value;
  final List<String> values;

  factory SiteRuleTarget.fromJson(Map<String, dynamic> json) => SiteRuleTarget(
    type: json['type'] as String,
    value: json['value'] as String? ?? '',
    values: (json['values'] as List<dynamic>? ?? const []).cast<String>(),
  );

  Map<String, dynamic> toJson() => {
    'type': type,
    'value': value,
    if (type == 'nodes') 'values': values,
  };
}

class SiteRoutingGroup {
  const SiteRoutingGroup({
    required this.id,
    required this.key,
    required this.name,
    required this.type,
  });

  final String id;
  final String key;
  final String name;
  final String type;
}

class SiteRoutingNode {
  const SiteRoutingNode({required this.id, required this.name});

  final String id;
  final String name;
}

class SiteRulesLoaded {
  const SiteRulesLoaded({
    required this.eligible,
    required this.enabled,
    required this.version,
    required this.rules,
    required this.presets,
    required this.protected,
    required this.groups,
    required this.nodes,
    this.appRules = const [],
    this.appRulesSupported = false,
    this.appRulesPendingCount = 0,
  });

  final bool eligible;
  final bool enabled;
  final int version;
  final List<SiteRoutingRule> rules;
  final Map<String, String> presets;
  final List<String> protected;
  final List<SiteRoutingGroup> groups;
  final List<SiteRoutingNode> nodes;
  final List<AppRoutingRule> appRules;
  final bool appRulesSupported;
  final int appRulesPendingCount;

  SiteRulesLoaded withPendingAppRules(int count) => SiteRulesLoaded(
    eligible: eligible,
    enabled: enabled,
    version: version,
    rules: rules,
    presets: presets,
    protected: protected,
    groups: groups,
    nodes: nodes,
    appRules: appRules,
    appRulesSupported: appRulesSupported,
    appRulesPendingCount: count,
  );

  factory SiteRulesLoaded.fromJson(Map<String, dynamic> json) {
    final targets = json['targets'] as Map<String, dynamic>;
    return SiteRulesLoaded(
      eligible: json['eligible'] as bool,
      enabled: json['enabled'] as bool,
      version: json['version'] as int,
      rules: [
        for (final rule in json['rules'] as List<dynamic>)
          SiteRoutingRule.fromJson(rule as Map<String, dynamic>),
      ],
      presets: {
        for (final preset
            in ((json['presets'] as Map<String, dynamic>)['services']
                    as List<dynamic>? ??
                const []))
          (preset as Map<String, dynamic>)['key'] as String:
              preset['name'] as String,
      },
      protected: (json['protected'] as List<dynamic>? ?? const [])
          .cast<String>(),
      groups: [
        for (final group in targets['groups'] as List<dynamic>)
          SiteRoutingGroup(
            id: group['id'] as String,
            key: group['key'] as String,
            name: group['name'] as String,
            type: group['type'] as String,
          ),
      ],
      nodes: [
        for (final node in targets['nodes'] as List<dynamic>)
          SiteRoutingNode(
            id: node['id'] as String,
            name: node['name'] as String,
          ),
      ],
      appRules: [
        for (final rule in json['app_rules'] as List<dynamic>? ?? const [])
          AppRoutingRule.fromJson(rule as Map<String, dynamic>),
      ],
      appRulesSupported: json.containsKey('app_rules'),
    );
  }
}

Future<SiteRulesLoaded?>? _accountAppRulesSyncInFlight;

final syncAccountAppRulesProvider =
    Provider<Future<SiteRulesLoaded?> Function()>((ref) {
      return () => syncAccountAppRules(ref);
    });

Future<SiteRulesLoaded?> syncAccountAppRules(
  Ref ref, {
  bool silent = true,
  bool allowNonTianji = false,
}) async {
  try {
    if (!allowNonTianji &&
        !isTianjiSubscriptionProfile(ref.read(currentProfileProvider))) {
      return null;
    }
  } catch (_) {
    if (!silent) rethrow;
    return null;
  }
  final inFlight = _accountAppRulesSyncInFlight ??= _syncAccountAppRules(ref);
  try {
    return await inFlight;
  } catch (_) {
    if (!silent) rethrow;
    return null;
  } finally {
    if (identical(_accountAppRulesSyncInFlight, inFlight)) {
      _accountAppRulesSyncInFlight = null;
    }
  }
}

Future<SiteRulesLoaded?> _syncAccountAppRules(Ref ref) async {
  final deviceId = await preferences.getBoundDeviceId();
  if (deviceId == null ||
      deviceId.isEmpty ||
      !await ref.read(deviceKeyProvider).hasKey()) {
    return null;
  }
  final value = await ref.read(siteRulesClientProvider).get(deviceId);
  if (!value.eligible ||
      !value.appRulesSupported ||
      !isTianjiSubscriptionProfile(ref.read(currentProfileProvider))) {
    return value;
  }
  final network = ref.read(networkSettingProvider);
  final localRuleCount =
      network.appProxyPresetIds.length + network.appProxyCustomEntries.length;
  if (value.appRules.isNotEmpty || network.appRulesUploaded) {
    ref.read(networkSettingProvider.notifier).value = networkFromAppRules(
      network,
      value.appRules,
      currentAppProxyPlatform,
      value,
    );
    return value;
  }
  if (localRuleCount == 0) return value;

  final migration = appRulesFromNetwork(
    network,
    currentAppProxyPlatform,
    value,
  );
  if (migration.length != localRuleCount) {
    return value.withPendingAppRules(localRuleCount);
  }
  try {
    final updated = await ref
        .read(siteRulesClientProvider)
        .put(value, value.rules, appRules: migration);
    ref.read(networkSettingProvider.notifier).value = network.copyWith(
      appRulesUploaded: true,
    );
    return updated;
  } on SiteRulesException catch (error) {
    if (error.statusCode == HttpStatus.conflict) {
      try {
        final refreshed = await ref.read(siteRulesClientProvider).get(deviceId);
        if (refreshed.appRules.isNotEmpty || network.appRulesUploaded) {
          ref.read(networkSettingProvider.notifier).value = networkFromAppRules(
            network,
            refreshed.appRules,
            currentAppProxyPlatform,
            refreshed,
          );
          return refreshed;
        }
        return refreshed.withPendingAppRules(localRuleCount);
      } catch (_) {
        return value.withPendingAppRules(localRuleCount);
      }
    }
    return value.withPendingAppRules(localRuleCount);
  } catch (_) {
    return value.withPendingAppRules(localRuleCount);
  }
}

String? _appTargetValue(
  SiteRuleTarget target,
  List<SiteRoutingGroup> groups,
  List<SiteRoutingNode> nodes,
) {
  if (target.type == 'global') return '';
  if (target.type == 'direct') return appProxyDirectTarget;
  if (target.type == 'group') {
    return groups.where((group) => group.key == target.value).firstOrNull?.name;
  }
  if (target.type == 'node') {
    return nodes.where((node) => node.id == target.value).firstOrNull?.name;
  }
  if (target.type == 'nodes') {
    final values = [
      for (final id in target.values)
        nodes.where((node) => node.id == id).firstOrNull?.name,
    ];
    return values.any((value) => value == null) ? null : values.join('\u001f');
  }
  return null;
}

bool appRuleTargetAvailable(AppRoutingRule rule, SiteRulesLoaded data) =>
    _appTargetValue(rule.target, data.groups, data.nodes) != null;

SiteRuleTarget? _serverAppTarget(
  List<String> targets,
  List<SiteRoutingGroup> groups,
  List<SiteRoutingNode> nodes,
) {
  if (targets.isEmpty) return const SiteRuleTarget(type: 'global');
  if (targets.length == 1 &&
      targets.single.toUpperCase() == appProxyDirectTarget) {
    return const SiteRuleTarget(type: 'direct');
  }
  final group = groups.where((item) => item.name == targets.single).firstOrNull;
  if (targets.length == 1 && group != null) {
    return SiteRuleTarget(type: 'group', value: group.key);
  }
  final resolvedNodes = [
    for (final target in targets)
      nodes.where((item) => item.name == target).firstOrNull,
  ];
  if (resolvedNodes.any((node) => node == null)) return null;
  if (resolvedNodes.length == 1) {
    return SiteRuleTarget(type: 'node', value: resolvedNodes.single!.id);
  }
  return SiteRuleTarget(
    type: 'nodes',
    values: [for (final node in resolvedNodes) node!.id],
  );
}

String _stableAppRuleId(String value) {
  var hash = 0x811c9dc5;
  for (final unit in value.codeUnits) {
    hash = ((hash ^ unit) * 0x01000193) & 0xffffffff;
  }
  return hash.toRadixString(16).padLeft(8, '0');
}

List<AppRoutingRule> appRulesFromNetwork(
  NetworkProps network,
  AppProxyPlatform? platform,
  SiteRulesLoaded data,
) {
  final rules = <AppRoutingRule>[];
  for (final id in network.appProxyPresetIds) {
    final key = appProxyPresetRouteKey(id);
    final target =
        _serverAppTarget(
          network.appProxyTargets[key] ?? const [],
          data.groups,
          data.nodes,
        ) ??
        data.appRules
            .where((rule) => rule.kind == 'preset' && rule.presetId == id)
            .firstOrNull
            ?.target;
    if (target == null) continue;
    rules.add(
      AppRoutingRule(
        id: key,
        enabled: network.appProxyEnabled,
        label: appProxyPresets
            .where((preset) => preset.id == id)
            .firstOrNull
            ?.name,
        kind: 'preset',
        presetId: id,
        target: target,
      ),
    );
  }
  if (platform == null) return rules;
  for (final entry in network.appProxyCustomEntries) {
    final key = appProxyCustomRouteKey(entry.matchType, entry.pattern);
    final target =
        _serverAppTarget(
          network.appProxyTargets[key] ?? const [],
          data.groups,
          data.nodes,
        ) ??
        data.appRules
            .where(
              (rule) =>
                  rule.kind == 'custom' &&
                  rule.platform == platform.name &&
                  rule.matchType ==
                      switch (entry.matchType) {
                        AppProxyMatchType.processName => 'process_name',
                        AppProxyMatchType.processNameWildcard =>
                          'process_name_wildcard',
                        AppProxyMatchType.processPathWildcard =>
                          'process_path_wildcard',
                      } &&
                  rule.pattern == entry.pattern,
            )
            .firstOrNull
            ?.target;
    if (target == null) continue;
    rules.add(
      AppRoutingRule(
        id: 'custom:${platform.name}:${_stableAppRuleId('${entry.matchType.name}:${entry.pattern}')}',
        enabled: network.appProxyEnabled,
        label: String.fromCharCodes(entry.label.runes.take(60)),
        kind: 'custom',
        platform: platform.name,
        matchType: switch (entry.matchType) {
          AppProxyMatchType.processName => 'process_name',
          AppProxyMatchType.processNameWildcard => 'process_name_wildcard',
          AppProxyMatchType.processPathWildcard => 'process_path_wildcard',
        },
        pattern: entry.pattern,
        target: target,
      ),
    );
  }
  return rules;
}

List<AppRoutingRule> mergeCurrentPlatformAppRules(
  List<AppRoutingRule> existing,
  List<AppRoutingRule> local,
  AppProxyPlatform? platform,
) => [
  for (final rule in existing)
    if (!rule.enabled ||
        rule.kind == 'custom' && rule.platform != platform?.name)
      rule,
  ...local,
];

NetworkProps networkFromAppRules(
  NetworkProps current,
  List<AppRoutingRule> rules,
  AppProxyPlatform? platform,
  SiteRulesLoaded data,
) {
  final presets = <String>[];
  final entries = <AppProxyCustomEntry>[];
  final targets = Map<String, List<String>>.from(current.appProxyTargets);
  for (final rule in rules) {
    final isCurrentCustom =
        rule.kind == 'custom' &&
        platform != null &&
        rule.platform == platform.name;
    if (!rule.enabled || (rule.kind != 'preset' && !isCurrentCustom)) continue;
    final key = rule.kind == 'preset'
        ? appProxyPresetRouteKey(rule.presetId!)
        : appProxyCustomRouteKey(switch (rule.matchType) {
            'process_name' => AppProxyMatchType.processName,
            'process_name_wildcard' => AppProxyMatchType.processNameWildcard,
            _ => AppProxyMatchType.processPathWildcard,
          }, rule.pattern!);
    if (rule.kind == 'preset') {
      presets.add(rule.presetId!);
    } else {
      entries.add(
        AppProxyCustomEntry(
          id: rule.id,
          label: rule.label ?? rule.pattern!,
          pattern: rule.pattern!,
          matchType: switch (rule.matchType) {
            'process_name' => AppProxyMatchType.processName,
            'process_name_wildcard' => AppProxyMatchType.processNameWildcard,
            _ => AppProxyMatchType.processPathWildcard,
          },
        ),
      );
    }
    final mapped = _appTargetValue(rule.target, data.groups, data.nodes);
    if (mapped != null) {
      targets[key] = mapped.contains('\u001f')
          ? mapped.split('\u001f')
          : [mapped];
    }
  }
  final activeKeys = {
    ...presets.map(appProxyPresetRouteKey),
    ...entries.map(
      (entry) => appProxyCustomRouteKey(entry.matchType, entry.pattern),
    ),
  };
  targets.removeWhere(
    (key, _) =>
        (key.startsWith('preset:') || key.startsWith('PROCESS-')) &&
        !activeKeys.contains(key),
  );
  return current.copyWith(
    appProxyPresetIds: presets,
    appProxyCustomEntries: entries,
    appProxyTargets: targets,
    appProxyEnabled: presets.isNotEmpty || entries.isNotEmpty,
    appRulesUploaded: true,
  );
}

sealed class SiteRulesState {
  const SiteRulesState();
}

final class SiteRulesUnavailable extends SiteRulesState {
  const SiteRulesUnavailable(this.reason);

  final SiteRulesUnavailableReason reason;
}

final class SiteRulesData extends SiteRulesState {
  const SiteRulesData(
    this.value, {
    this.subscriptionUpdateFailed = false,
    this.saving = false,
  });

  final SiteRulesLoaded value;
  final bool subscriptionUpdateFailed;
  final bool saving;
}

class SiteRulesException implements Exception {
  const SiteRulesException(this.statusCode, this.message, {this.code});

  final int? statusCode;
  final String message;
  final String? code;

  @override
  String toString() => message;
}

final siteRulesClientProvider = Provider<SiteRulesClient>(
  (ref) => SiteRulesClient(
    bindingClient: ref.read(deviceBindingClientProvider),
    keyProvider: ref.read(deviceKeyProvider),
    deviceIdProvider: preferences.getBoundDeviceId,
  ),
);

final siteRulesProvider =
    AsyncNotifierProvider<SiteRulesController, SiteRulesState>(
      SiteRulesController.new,
      retry: (_, _) => null,
    );

class SiteRulesController extends AsyncNotifier<SiteRulesState> {
  @override
  Future<SiteRulesState> build() => _fetch();

  Future<SiteRulesState> _fetch() async {
    try {
      final value = await syncAccountAppRules(
        ref,
        silent: false,
        allowNonTianji: true,
      );
      if (value == null) {
        return const SiteRulesUnavailable(SiteRulesUnavailableReason.notBound);
      }
      return value.eligible
          ? SiteRulesData(value)
          : const SiteRulesUnavailable(SiteRulesUnavailableReason.notEligible);
    } on SiteRulesException catch (error) {
      if (error.statusCode == HttpStatus.unauthorized &&
          error.code != 'clock_skew') {
        return const SiteRulesUnavailable(SiteRulesUnavailableReason.notBound);
      }
      if (error.statusCode == null || error.statusCode! >= 500) {
        return const SiteRulesUnavailable(SiteRulesUnavailableReason.offline);
      }
      rethrow;
    }
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(_fetch);
  }

  Future<void> save(
    List<SiteRoutingRule> rules, {
    List<AppRoutingRule>? appRules,
  }) async {
    final current = state.requireValue;
    if (current is! SiteRulesData) return;
    state = AsyncData(SiteRulesData(current.value, saving: true));
    try {
      final updated = await ref
          .read(siteRulesClientProvider)
          .put(current.value, rules, appRules: appRules);
      if (appRules != null && updated.appRulesSupported) {
        final network = ref.read(networkSettingProvider);
        ref.read(networkSettingProvider.notifier).value = networkFromAppRules(
          network,
          updated.appRules,
          currentAppProxyPlatform,
          updated,
        );
      }
      state = AsyncData(SiteRulesData(updated));
      await refreshSubscription();
    } on SiteRulesException catch (error) {
      if (error.statusCode == HttpStatus.conflict) {
        await refresh();
        throw const SiteRulesException(409, 'conflict');
      }
      state = AsyncData(current);
      rethrow;
    } catch (_) {
      state = AsyncData(current);
      rethrow;
    }
  }

  Future<void> refreshSubscription() async {
    final current = state.requireValue;
    if (current is! SiteRulesData) return;
    final profile = ref.read(currentProfileProvider);
    if (profile == null) return;
    try {
      await ref
          .read(profilesActionProvider.notifier)
          .updateProfile(profile, showLoading: true);
      state = AsyncData(SiteRulesData(current.value));
    } catch (_) {
      state = AsyncData(
        SiteRulesData(current.value, subscriptionUpdateFailed: true),
      );
    }
  }
}

class SiteRulesClient {
  SiteRulesClient({
    required DeviceBindingClient bindingClient,
    required DeviceKeyProvider keyProvider,
    required Future<String?> Function() deviceIdProvider,
    this.hostCandidates,
  }) : _bindingClient = bindingClient,
       _keyProvider = keyProvider,
       _deviceIdProvider = deviceIdProvider;

  final DeviceBindingClient _bindingClient;
  final DeviceKeyProvider _keyProvider;
  final Future<String?> Function() _deviceIdProvider;
  final List<String>? hostCandidates;

  Future<SiteRulesLoaded> get(String deviceId) async {
    final response = await _request('GET', deviceId);
    final body = _decode(response.body);
    if (response.statusCode != HttpStatus.ok) {
      throw _failure(response.statusCode, body);
    }
    return SiteRulesLoaded.fromJson(body['data'] as Map<String, dynamic>);
  }

  Future<SiteRulesLoaded> put(
    SiteRulesLoaded current,
    List<SiteRoutingRule> rules, {
    List<AppRoutingRule>? appRules,
  }) async {
    final deviceId = await _deviceIdProvider();
    if (deviceId == null || deviceId.isEmpty) {
      throw const SiteRulesException(401, 'device not bound');
    }
    final response = await _request(
      'PUT',
      deviceId,
      body: utf8.encode(
        json.encode({
          'enabled':
              current.enabled ||
              rules.any(
                (rule) =>
                    !current.rules.any((previous) => previous.id == rule.id),
              ),
          'rules': [for (final rule in rules) rule.toJson()],
          if (current.appRulesSupported)
            'app_rules': [
              for (final rule in appRules ?? current.appRules) rule.toJson(),
            ],
          'base_version': current.version,
        }),
      ),
    );
    final body = _decode(response.body);
    if (response.statusCode != HttpStatus.ok) {
      throw _failure(response.statusCode, body);
    }
    final data = body['data'] as Map<String, dynamic>;
    return SiteRulesLoaded(
      eligible: current.eligible,
      enabled: data['enabled'] as bool,
      version: data['version'] as int,
      rules: rules,
      presets: current.presets,
      protected: current.protected,
      groups: current.groups,
      nodes: current.nodes,
      appRules: appRules ?? current.appRules,
      appRulesSupported: current.appRulesSupported,
    );
  }

  Future<DeviceHttpResponse> _request(
    String method,
    String deviceId, {
    List<int>? body,
  }) async {
    try {
      return await _bindingClient.signedRequest(
        method: method,
        path: deviceRoutingPath,
        deviceId: deviceId,
        keyProvider: _keyProvider,
        hostCandidates: hostCandidates,
        body: body,
      );
    } catch (error) {
      if (error is DeviceBindingException) {
        throw SiteRulesException(error.statusCode, error.message);
      }
      throw SiteRulesException(null, error.toString());
    }
  }

  Map<String, dynamic> _decode(String raw) {
    final decoded = json.decode(raw);
    if (decoded is Map<String, dynamic>) return decoded;
    throw const SiteRulesException(null, 'invalid response');
  }

  SiteRulesException _failure(int statusCode, Map<String, dynamic> body) =>
      SiteRulesException(
        statusCode,
        _message(body),
        code: body['code'] as String?,
      );

  String _message(Map<String, dynamic> body) =>
      body['message'] as String? ??
      body['code'] as String? ??
      currentAppLocalizations.siteRulesRequestFailed;
}

String? normalizeSiteRuleDomain(String input) {
  final value = input.trim().toLowerCase().replaceAll(RegExp(r'^\.+|\.+$'), '');
  if (value.isEmpty ||
      value.length > 253 ||
      value.contains(RegExp(r'[*:/,@\s]')) ||
      InternetAddress.tryParse(value) != null) {
    return null;
  }
  final labels = value.split('.');
  if (labels.length < 2 ||
      labels.any(
        (label) =>
            label.isEmpty ||
            label.startsWith('-') ||
            label.endsWith('-') ||
            !RegExp(r'^[a-z0-9-]+$').hasMatch(label),
      )) {
    return null;
  }
  return value;
}

bool isProtectedSiteRuleDomain(String domain, Iterable<String> protected) {
  final normalized = normalizeSiteRuleDomain(domain);
  if (normalized == null) return false;
  return protected.any((item) {
    final protectedDomain = normalizeSiteRuleDomain(item);
    return protectedDomain != null &&
        (normalized == protectedDomain ||
            normalized.endsWith('.$protectedDomain'));
  });
}
