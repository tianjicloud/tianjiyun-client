import 'dart:convert';
import 'dart:io';

import 'package:fl_clash/common/preferences.dart';
import 'package:fl_clash/core/device/device_binding.dart';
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
  });

  final bool eligible;
  final bool enabled;
  final int version;
  final List<SiteRoutingRule> rules;
  final Map<String, String> presets;
  final List<String> protected;
  final List<SiteRoutingGroup> groups;
  final List<SiteRoutingNode> nodes;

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
    );
  }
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
    final deviceId = await preferences.getBoundDeviceId();
    if (deviceId == null ||
        deviceId.isEmpty ||
        !await ref.read(deviceKeyProvider).hasKey()) {
      return const SiteRulesUnavailable(SiteRulesUnavailableReason.notBound);
    }
    try {
      final value = await ref.read(siteRulesClientProvider).get(deviceId);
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

  Future<void> save(List<SiteRoutingRule> rules) async {
    final current = state.requireValue;
    if (current is! SiteRulesData) return;
    state = AsyncData(SiteRulesData(current.value, saving: true));
    try {
      final updated = await ref
          .read(siteRulesClientProvider)
          .put(current.value, rules);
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
    List<SiteRoutingRule> rules,
  ) async {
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
