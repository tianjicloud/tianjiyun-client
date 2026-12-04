import 'package:fl_clash/core/scene.dart';
import 'package:flutter/foundation.dart';

enum AppProxyPlatform { windows, macos, linux, android }

enum AppProxyMatchType {
  processName('PROCESS-NAME'),
  processNameWildcard('PROCESS-NAME-WILDCARD'),
  processPathWildcard('PROCESS-PATH-WILDCARD');

  const AppProxyMatchType(this.action);

  final String action;
}

class AppProxyMatcher {
  const AppProxyMatcher(this.type, this.pattern);

  final AppProxyMatchType type;
  final String pattern;

  String get spec => '${type.action},$pattern';
}

class AppProxyPreset {
  const AppProxyPreset({
    required this.id,
    required this.name,
    required this.matchersByPlatform,
  });

  final String id;
  final String name;
  final Map<AppProxyPlatform, List<AppProxyMatcher>> matchersByPlatform;

  List<AppProxyMatcher> matchersFor(AppProxyPlatform platform) =>
      matchersByPlatform[platform] ?? const [];
}

AppProxyPlatform? appProxyPlatformFromTarget(TargetPlatform platform) {
  return switch (platform) {
    TargetPlatform.windows => AppProxyPlatform.windows,
    TargetPlatform.macOS => AppProxyPlatform.macos,
    TargetPlatform.linux => AppProxyPlatform.linux,
    TargetPlatform.android => AppProxyPlatform.android,
    _ => null,
  };
}

AppProxyPlatform? get currentAppProxyPlatform =>
    appProxyPlatformFromTarget(defaultTargetPlatform);

const List<AppProxyPreset> appProxyPresets = [
  AppProxyPreset(
    id: 'chatgpt',
    name: 'ChatGPT',
    matchersByPlatform: {
      AppProxyPlatform.windows: [
        AppProxyMatcher(AppProxyMatchType.processName, 'ChatGPT.exe'),
        AppProxyMatcher(AppProxyMatchType.processNameWildcard, 'ChatGPT*.exe'),
      ],
      AppProxyPlatform.macos: [
        AppProxyMatcher(
          AppProxyMatchType.processPathWildcard,
          '*/ChatGPT.app/*',
        ),
        AppProxyMatcher(AppProxyMatchType.processNameWildcard, 'ChatGPT*'),
      ],
      AppProxyPlatform.linux: [
        AppProxyMatcher(AppProxyMatchType.processNameWildcard, 'chatgpt*'),
      ],
      AppProxyPlatform.android: [
        AppProxyMatcher(AppProxyMatchType.processName, 'com.openai.chatgpt'),
      ],
    },
  ),
  AppProxyPreset(
    id: 'claude',
    name: 'Claude',
    matchersByPlatform: {
      AppProxyPlatform.windows: [
        AppProxyMatcher(AppProxyMatchType.processName, 'Claude.exe'),
        AppProxyMatcher(AppProxyMatchType.processNameWildcard, 'Claude*.exe'),
      ],
      AppProxyPlatform.macos: [
        AppProxyMatcher(
          AppProxyMatchType.processPathWildcard,
          '*/Claude.app/*',
        ),
        AppProxyMatcher(AppProxyMatchType.processNameWildcard, 'Claude*'),
      ],
      AppProxyPlatform.linux: [
        AppProxyMatcher(AppProxyMatchType.processNameWildcard, 'claude*'),
      ],
      AppProxyPlatform.android: [
        AppProxyMatcher(AppProxyMatchType.processName, 'com.anthropic.claude'),
      ],
    },
  ),
  AppProxyPreset(
    id: 'cursor',
    name: 'Cursor',
    matchersByPlatform: {
      AppProxyPlatform.windows: [
        AppProxyMatcher(AppProxyMatchType.processName, 'Cursor.exe'),
        AppProxyMatcher(AppProxyMatchType.processNameWildcard, 'Cursor*.exe'),
        AppProxyMatcher(AppProxyMatchType.processPathWildcard, r'*\Cursor\*'),
      ],
      AppProxyPlatform.macos: [
        AppProxyMatcher(
          AppProxyMatchType.processPathWildcard,
          '*/Cursor.app/*',
        ),
      ],
      AppProxyPlatform.linux: [
        AppProxyMatcher(AppProxyMatchType.processNameWildcard, 'cursor*'),
      ],
    },
  ),
  AppProxyPreset(
    id: 'windsurf',
    name: 'Windsurf',
    matchersByPlatform: {
      AppProxyPlatform.windows: [
        AppProxyMatcher(AppProxyMatchType.processName, 'Windsurf.exe'),
        AppProxyMatcher(AppProxyMatchType.processPathWildcard, r'*\Windsurf\*'),
      ],
      AppProxyPlatform.macos: [
        AppProxyMatcher(
          AppProxyMatchType.processPathWildcard,
          '*/Windsurf.app/*',
        ),
      ],
      AppProxyPlatform.linux: [
        AppProxyMatcher(AppProxyMatchType.processNameWildcard, 'windsurf*'),
      ],
    },
  ),
  AppProxyPreset(
    id: 'antigravity',
    name: 'Antigravity',
    matchersByPlatform: {
      AppProxyPlatform.windows: [
        AppProxyMatcher(AppProxyMatchType.processName, 'Antigravity.exe'),
        AppProxyMatcher(
          AppProxyMatchType.processPathWildcard,
          r'*\Antigravity\*',
        ),
      ],
      AppProxyPlatform.macos: [
        AppProxyMatcher(
          AppProxyMatchType.processPathWildcard,
          '*/Antigravity.app/*',
        ),
      ],
      AppProxyPlatform.linux: [
        AppProxyMatcher(AppProxyMatchType.processNameWildcard, 'antigravity*'),
      ],
    },
  ),
  AppProxyPreset(
    id: 'gemini',
    name: 'Gemini',
    matchersByPlatform: {
      AppProxyPlatform.android: [
        AppProxyMatcher(
          AppProxyMatchType.processName,
          'com.google.android.apps.bard',
        ),
      ],
    },
  ),
  AppProxyPreset(
    id: 'perplexity',
    name: 'Perplexity',
    matchersByPlatform: {
      AppProxyPlatform.windows: [
        AppProxyMatcher(AppProxyMatchType.processName, 'Perplexity.exe'),
      ],
      AppProxyPlatform.macos: [
        AppProxyMatcher(
          AppProxyMatchType.processPathWildcard,
          '*/Perplexity.app/*',
        ),
      ],
      AppProxyPlatform.android: [
        AppProxyMatcher(
          AppProxyMatchType.processName,
          'ai.perplexity.app.android',
        ),
      ],
    },
  ),
  AppProxyPreset(
    id: 'grok',
    name: 'Grok',
    matchersByPlatform: {
      AppProxyPlatform.android: [
        AppProxyMatcher(AppProxyMatchType.processName, 'ai.x.grok'),
      ],
    },
  ),
  AppProxyPreset(
    id: 'poe',
    name: 'Poe',
    matchersByPlatform: {
      AppProxyPlatform.windows: [
        AppProxyMatcher(AppProxyMatchType.processName, 'Poe.exe'),
      ],
      AppProxyPlatform.macos: [
        AppProxyMatcher(AppProxyMatchType.processPathWildcard, '*/Poe.app/*'),
      ],
      AppProxyPlatform.android: [
        AppProxyMatcher(AppProxyMatchType.processName, 'com.poe.android'),
      ],
    },
  ),
  AppProxyPreset(
    id: 'cherry_studio',
    name: 'Cherry Studio',
    matchersByPlatform: {
      AppProxyPlatform.windows: [
        AppProxyMatcher(AppProxyMatchType.processName, 'Cherry Studio.exe'),
        AppProxyMatcher(
          AppProxyMatchType.processNameWildcard,
          'Cherry*Studio*.exe',
        ),
      ],
      AppProxyPlatform.macos: [
        AppProxyMatcher(
          AppProxyMatchType.processPathWildcard,
          '*/Cherry Studio.app/*',
        ),
      ],
      AppProxyPlatform.linux: [
        AppProxyMatcher(
          AppProxyMatchType.processNameWildcard,
          '*cherry*studio*',
        ),
      ],
    },
  ),
  AppProxyPreset(
    id: 'chatbox',
    name: 'Chatbox',
    matchersByPlatform: {
      AppProxyPlatform.windows: [
        AppProxyMatcher(AppProxyMatchType.processName, 'Chatbox.exe'),
        AppProxyMatcher(AppProxyMatchType.processNameWildcard, 'Chatbox*.exe'),
      ],
      AppProxyPlatform.macos: [
        AppProxyMatcher(
          AppProxyMatchType.processPathWildcard,
          '*/Chatbox.app/*',
        ),
      ],
      AppProxyPlatform.linux: [
        AppProxyMatcher(AppProxyMatchType.processNameWildcard, 'chatbox*'),
      ],
    },
  ),
  AppProxyPreset(
    id: 'ai_cli',
    name: 'Claude Code / Codex / Gemini CLI',
    matchersByPlatform: {
      AppProxyPlatform.windows: [
        AppProxyMatcher(AppProxyMatchType.processName, 'claude.exe'),
        AppProxyMatcher(AppProxyMatchType.processName, 'codex.exe'),
        AppProxyMatcher(AppProxyMatchType.processName, 'gemini.exe'),
      ],
      AppProxyPlatform.macos: [
        AppProxyMatcher(AppProxyMatchType.processName, 'claude'),
        AppProxyMatcher(AppProxyMatchType.processName, 'codex'),
        AppProxyMatcher(AppProxyMatchType.processName, 'gemini'),
      ],
      AppProxyPlatform.linux: [
        AppProxyMatcher(AppProxyMatchType.processName, 'claude'),
        AppProxyMatcher(AppProxyMatchType.processName, 'codex'),
        AppProxyMatcher(AppProxyMatchType.processName, 'gemini'),
      ],
    },
  ),
];

const List<String> defaultAppProxyPresetIds = [
  'chatgpt',
  'claude',
  'cursor',
  'windsurf',
  'antigravity',
  'gemini',
  'perplexity',
  'grok',
  'poe',
  'cherry_studio',
  'chatbox',
  'ai_cli',
];

final Map<String, AppProxyPreset> _presetById = {
  for (final preset in appProxyPresets) preset.id: preset,
};

List<AppProxyPreset> appProxyPresetsForPlatform(AppProxyPlatform? platform) {
  if (platform == null) {
    return const [];
  }
  return [
    for (final preset in appProxyPresets)
      if (preset.matchersFor(platform).isNotEmpty) preset,
  ];
}

String? sanitizeAppProxyPattern(String raw) {
  final trimmed = raw.trim();
  if (trimmed.isEmpty ||
      trimmed.contains(',') ||
      trimmed.contains('\n') ||
      trimmed.contains('\r')) {
    return null;
  }
  return trimmed;
}

List<String> resolveForcedAppMatchSpecs({
  required bool enabled,
  required List<String> presetIds,
  required List<({AppProxyMatchType matchType, String pattern})> customEntries,
  required AppProxyPlatform? platform,
}) {
  if (!enabled || platform == null) {
    return const [];
  }
  final seen = <String>{};
  final specs = <String>[];

  void addSpec(AppProxyMatchType type, String rawPattern) {
    final pattern = sanitizeAppProxyPattern(rawPattern);
    if (pattern == null) {
      return;
    }
    final spec = '${type.action},$pattern';
    if (seen.add(spec.toLowerCase())) {
      specs.add(spec);
    }
  }

  for (final id in presetIds) {
    final preset = _presetById[id];
    if (preset == null) {
      continue;
    }
    for (final matcher in preset.matchersFor(platform)) {
      addSpec(matcher.type, matcher.pattern);
    }
  }
  for (final entry in customEntries) {
    addSpec(entry.matchType, entry.pattern);
  }
  return specs;
}

const _nonProxyTargets = {
  'DIRECT',
  'REJECT',
  'REJECT-DROP',
  'PASS',
  'PASS-RULE',
  'COMPATIBLE',
};

const _nonProxyGroupTypes = {'direct', 'reject', 'dns', 'rematch'};

String? resolveAppProxyTarget(
  Map<String, dynamic> rawConfig, {
  String? matchTarget,
  String? fallbackRuleTarget,
}) {
  final groupNames = <String>[];
  final rawGroups = rawConfig['proxy-groups'];
  if (rawGroups is List) {
    for (final item in rawGroups) {
      if (item is! Map) {
        continue;
      }
      final name = item['name'];
      if (name is! String || name.isEmpty) {
        continue;
      }
      final type = item['type']?.toString().toLowerCase() ?? '';
      if (_nonProxyGroupTypes.contains(type)) {
        continue;
      }
      groupNames.add(name);
    }
  }
  bool isUsableTarget(String? candidate) {
    if (candidate == null) {
      return false;
    }
    final trimmed = candidate.trim();
    if (trimmed.isEmpty || _nonProxyTargets.contains(trimmed.toUpperCase())) {
      return false;
    }
    if (groupNames.isEmpty) {
      return true;
    }
    return groupNames.contains(trimmed);
  }

  if (isUsableTarget(matchTarget)) {
    return matchTarget!.trim();
  }
  if (groupNames.contains(sceneRootGroupName)) {
    return sceneRootGroupName;
  }
  if (isUsableTarget(fallbackRuleTarget)) {
    return fallbackRuleTarget!.trim();
  }
  return groupNames.firstOrNull;
}

const _loopbackBypassRules = [
  'IP-CIDR,127.0.0.0/8,DIRECT,no-resolve',
  'IP-CIDR6,::1/128,DIRECT,no-resolve',
];

const appProxyDirectTarget = 'DIRECT';

String appProxyPresetRouteKey(String presetId) => 'preset:$presetId';

String appProxyCustomRouteKey(AppProxyMatchType matchType, String pattern) =>
    '${matchType.action},${pattern.trim().toLowerCase()}';

@immutable
class AppProxyRouteSpec {
  const AppProxyRouteSpec({
    required this.key,
    required this.matchSpecs,
    this.targets = const [],
  });

  final String key;
  final List<String> matchSpecs;
  final List<String> targets;

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is AppProxyRouteSpec &&
        other.key == key &&
        listEquals(other.matchSpecs, matchSpecs) &&
        listEquals(other.targets, targets);
  }

  @override
  int get hashCode =>
      Object.hash(key, Object.hashAll(matchSpecs), Object.hashAll(targets));
}

List<AppProxyRouteSpec> resolveForcedAppRoutes({
  required bool enabled,
  required List<String> presetIds,
  required List<({AppProxyMatchType matchType, String pattern})> customEntries,
  required Map<String, List<String>> targetsByKey,
  required AppProxyPlatform? platform,
}) {
  if (!enabled || platform == null) {
    return const [];
  }
  final seenSpecs = <String>{};
  final routes = <AppProxyRouteSpec>[];

  List<String> normalizedTargets(String key) {
    final raw = targetsByKey[key];
    if (raw == null || raw.isEmpty) {
      return const [];
    }
    final seen = <String>{};
    final result = <String>[];
    for (final item in raw) {
      final trimmed = item.trim();
      if (trimmed.isEmpty) continue;
      if (trimmed.toUpperCase() == appProxyDirectTarget) {
        return const [appProxyDirectTarget];
      }
      if (seen.add(trimmed)) {
        result.add(trimmed);
      }
    }
    return result;
  }

  for (final id in presetIds) {
    final preset = _presetById[id];
    if (preset == null) continue;
    final specs = <String>[];
    for (final matcher in preset.matchersFor(platform)) {
      final pattern = sanitizeAppProxyPattern(matcher.pattern);
      if (pattern == null) continue;
      final spec = '${matcher.type.action},$pattern';
      if (seenSpecs.add(spec.toLowerCase())) {
        specs.add(spec);
      }
    }
    if (specs.isEmpty) continue;
    final key = appProxyPresetRouteKey(id);
    routes.add(
      AppProxyRouteSpec(
        key: key,
        matchSpecs: specs,
        targets: normalizedTargets(key),
      ),
    );
  }

  for (final entry in customEntries) {
    final pattern = sanitizeAppProxyPattern(entry.pattern);
    if (pattern == null) continue;
    final spec = '${entry.matchType.action},$pattern';
    if (!seenSpecs.add(spec.toLowerCase())) continue;
    final key = appProxyCustomRouteKey(entry.matchType, pattern);
    routes.add(
      AppProxyRouteSpec(
        key: key,
        matchSpecs: [spec],
        targets: normalizedTargets(key),
      ),
    );
  }
  return routes;
}

({List<String> topRules, List<Map<String, dynamic>> extraGroups})
buildAppProxyRouting({
  required List<AppProxyRouteSpec> routes,
  required Map<String, dynamic> rawConfig,
  required String? defaultTarget,
  List<String> existingRules = const [],
  String testUrl = 'http://www.gstatic.com/generate_204',
}) {
  if (routes.isEmpty) {
    return (topRules: const [], extraGroups: const []);
  }
  final validTargets = <String>{};
  final existingGroupNames = <String>{};
  final rawProxies = rawConfig['proxies'];
  if (rawProxies is List) {
    for (final item in rawProxies) {
      if (item is Map && item['name'] is String) {
        final name = (item['name'] as String).trim();
        if (name.isNotEmpty) validTargets.add(name);
      }
    }
  }
  final rawGroups = rawConfig['proxy-groups'];
  if (rawGroups is List) {
    for (final item in rawGroups) {
      if (item is! Map || item['name'] is! String) continue;
      final name = (item['name'] as String).trim();
      if (name.isEmpty) continue;
      existingGroupNames.add(name);
      final type = item['type']?.toString().toLowerCase() ?? '';
      if (!_nonProxyGroupTypes.contains(type)) {
        validTargets.add(name);
      }
    }
  }

  final existingLower = {for (final rule in existingRules) rule.toLowerCase()};
  final extraGroups = <Map<String, dynamic>>[];
  final appRules = <String>[];
  final syntheticByTargetsKey = <String, String>{};
  var syntheticCounter = 0;

  for (final route in routes) {
    if (route.matchSpecs.isEmpty) continue;
    String? resolvedTarget;
    if (route.targets.length == 1 &&
        route.targets.first.toUpperCase() == appProxyDirectTarget) {
      resolvedTarget = appProxyDirectTarget;
    } else if (route.targets.isNotEmpty) {
      final usable = [
        for (final target in route.targets)
          if (validTargets.contains(target)) target,
      ];
      if (usable.length == 1) {
        resolvedTarget = usable.first;
      } else if (usable.length >= 2) {
        final cacheKey = usable.join('\u0000');
        resolvedTarget = syntheticByTargetsKey.putIfAbsent(cacheKey, () {
          String name;
          do {
            syntheticCounter++;
            name = '__tj_app_route_$syntheticCounter';
          } while (existingGroupNames.contains(name));
          existingGroupNames.add(name);
          extraGroups.add({
            'name': name,
            'type': 'url-test',
            'proxies': usable,
            'url': testUrl,
            'interval': 300,
            'tolerance': 50,
            'hidden': true,
          });
          return name;
        });
      } else {
        resolvedTarget = defaultTarget;
      }
    } else {
      resolvedTarget = defaultTarget;
    }

    if (resolvedTarget == null || resolvedTarget.isEmpty) continue;
    for (final spec in route.matchSpecs) {
      final rule = '$spec,$resolvedTarget';
      if (existingLower.add(rule.toLowerCase())) {
        appRules.add(rule);
      }
    }
  }

  if (appRules.isEmpty) {
    return (topRules: const [], extraGroups: const []);
  }
  final hasIpv4Loopback = existingRules.any(
    (rule) => rule.contains('127.0.0.0/8'),
  );
  final hasIpv6Loopback = existingRules.any((rule) => rule.contains('::1/128'));
  return (
    topRules: [
      if (!hasIpv4Loopback) _loopbackBypassRules[0],
      if (!hasIpv6Loopback) _loopbackBypassRules[1],
      ...appRules,
    ],
    extraGroups: extraGroups,
  );
}

List<String> buildAppProxyTopRules({
  required List<String> matchSpecs,
  required String target,
  List<String> existingRules = const [],
}) {
  if (matchSpecs.isEmpty) {
    return const [];
  }
  final existingLower = {for (final rule in existingRules) rule.toLowerCase()};
  final hasIpv4Loopback = existingRules.any(
    (rule) => rule.contains('127.0.0.0/8'),
  );
  final hasIpv6Loopback = existingRules.any((rule) => rule.contains('::1/128'));
  final result = <String>[
    if (!hasIpv4Loopback) _loopbackBypassRules[0],
    if (!hasIpv6Loopback) _loopbackBypassRules[1],
  ];
  for (final spec in matchSpecs) {
    final rule = '$spec,$target';
    if (existingLower.add(rule.toLowerCase())) {
      result.add(rule);
    }
  }
  return result;
}
