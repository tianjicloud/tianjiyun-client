import 'dart:convert';
import 'dart:io';

import 'package:fl_clash/core/app_proxy.dart';
import 'package:fl_clash/models/models.dart';
import 'package:path/path.dart' as p;

enum AppProxyCandidateSource { recent, installed, running }

class AppProxyCandidate {
  const AppProxyCandidate({
    required this.label,
    required this.subtitle,
    required this.pattern,
    required this.matchType,
    required this.source,
  });

  final String label;
  final String subtitle;
  final String pattern;
  final AppProxyMatchType matchType;
  final AppProxyCandidateSource source;

  String get specKey => '${matchType.action},${pattern.toLowerCase()}';
}

const _ignoredProcessLower = {
  '',
  'clash',
  'flclash',
  'fl_clash',
  'flclash.exe',
  'fl_clash.exe',
  'mihomo',
  'mihomo.exe',
  'clash-meta',
  'tianjiyun',
  'tianjiyun.exe',
  'tianjicloud',
  'tianjicloud.exe',
  'tianjiyun-helper',
  'tianjiyun-helper.exe',
  'system',
  'idle',
  'kernel_task',
};

bool isIgnoredAppProxyProcess(String name) {
  final trimmed = name.trim().toLowerCase();
  return _ignoredProcessLower.contains(trimmed) ||
      trimmed.contains('tianjiyun-flclash') ||
      trimmed.contains('tianjicloud') ||
      trimmed.contains('flclashcore');
}

String? extractMacOsAppBundleName(String rawPath) {
  final normalized = rawPath.replaceAll('\\', '/');
  for (final segment in normalized.split('/')) {
    if (segment.toLowerCase().endsWith('.app') && segment.length > 4) {
      return segment;
    }
  }
  return null;
}

AppProxyCandidate? candidateFromPickedPath(
  String rawPath,
  AppProxyPlatform platform,
) {
  final trimmed = rawPath.trim();
  if (trimmed.isEmpty) {
    return null;
  }
  if (platform == AppProxyPlatform.macos) {
    final bundle = extractMacOsAppBundleName(trimmed);
    if (bundle != null) {
      final cleanBundle = sanitizeAppProxyPattern(bundle);
      if (cleanBundle == null) {
        return null;
      }
      final label = cleanBundle.substring(0, cleanBundle.length - 4);
      return AppProxyCandidate(
        label: label,
        subtitle: cleanBundle,
        pattern: '*/$cleanBundle/*',
        matchType: AppProxyMatchType.processPathWildcard,
        source: AppProxyCandidateSource.installed,
      );
    }
  }
  final rawName = platform == AppProxyPlatform.windows
      ? p.windows.basename(trimmed)
      : p.basename(trimmed);
  final base = sanitizeAppProxyPattern(rawName);
  if (base == null || isIgnoredAppProxyProcess(base)) {
    return null;
  }
  final label = base.toLowerCase().endsWith('.exe')
      ? base.substring(0, base.length - 4)
      : base;
  return AppProxyCandidate(
    label: label,
    subtitle: trimmed,
    pattern: base,
    matchType: AppProxyMatchType.processName,
    source: AppProxyCandidateSource.installed,
  );
}

List<AppProxyCandidate> candidatesFromRequests(
  Iterable<TrackerInfo> requests, {
  AppProxyPlatform? platform,
}) {
  final seen = <String>{};
  final results = <AppProxyCandidate>[];
  for (final info in requests.toList().reversed) {
    final process = sanitizeAppProxyPattern(info.metadata.process);
    final processPath = info.metadata.processPath.trim();
    if (process == null || isIgnoredAppProxyProcess(process)) {
      continue;
    }
    if (platform == AppProxyPlatform.macos && processPath.isNotEmpty) {
      final bundle = extractMacOsAppBundleName(processPath);
      if (bundle != null) {
        final pattern = sanitizeAppProxyPattern('*/$bundle/*');
        if (pattern != null) {
          final candidate = AppProxyCandidate(
            label: bundle.substring(0, bundle.length - 4),
            subtitle: bundle,
            pattern: pattern,
            matchType: AppProxyMatchType.processPathWildcard,
            source: AppProxyCandidateSource.recent,
          );
          if (seen.add(candidate.specKey)) {
            results.add(candidate);
          }
          continue;
        }
      }
    }
    final candidate = AppProxyCandidate(
      label: process,
      subtitle: processPath.isEmpty ? process : processPath,
      pattern: process,
      matchType: AppProxyMatchType.processName,
      source: AppProxyCandidateSource.recent,
    );
    if (seen.add(candidate.specKey)) {
      results.add(candidate);
    }
  }
  return results;
}

List<AppProxyCandidate> parseMacOsAppBundles(Iterable<String> bundleNames) {
  final seen = <String>{};
  final results = <AppProxyCandidate>[];
  for (final raw in bundleNames) {
    final clean = sanitizeAppProxyPattern(raw);
    if (clean == null ||
        !clean.toLowerCase().endsWith('.app') ||
        clean.length <= 4 ||
        isIgnoredAppProxyProcess(clean.substring(0, clean.length - 4))) {
      continue;
    }
    final label = clean.substring(0, clean.length - 4);
    final candidate = AppProxyCandidate(
      label: label,
      subtitle: clean,
      pattern: '*/$clean/*',
      matchType: AppProxyMatchType.processPathWildcard,
      source: AppProxyCandidateSource.installed,
    );
    if (seen.add(candidate.specKey)) {
      results.add(candidate);
    }
  }
  results.sort(
    (a, b) => a.label.toLowerCase().compareTo(b.label.toLowerCase()),
  );
  return results;
}

List<AppProxyCandidate> parseWindowsProcessJson(String rawJson) {
  final trimmed = rawJson.trim();
  if (trimmed.isEmpty) {
    return const [];
  }
  final decoded = jsonDecode(trimmed);
  final rows = decoded is List ? decoded : [decoded];
  final seen = <String>{};
  final results = <AppProxyCandidate>[];
  for (final row in rows) {
    if (row is! Map) {
      continue;
    }
    final exePath = row['Path']?.toString().trim() ?? '';
    final exeName = sanitizeAppProxyPattern(
      exePath.isNotEmpty
          ? p.windows.basename(exePath)
          : '${row['ProcessName'] ?? ''}.exe',
    );
    if (exeName == null || isIgnoredAppProxyProcess(exeName)) {
      continue;
    }
    final product = row['Product']?.toString().trim() ?? '';
    final label = product.isNotEmpty
        ? product
        : (exeName.toLowerCase().endsWith('.exe')
              ? exeName.substring(0, exeName.length - 4)
              : exeName);
    final candidate = AppProxyCandidate(
      label: label,
      subtitle: exePath.isNotEmpty ? '$exeName · $exePath' : exeName,
      pattern: exeName,
      matchType: AppProxyMatchType.processName,
      source: AppProxyCandidateSource.running,
    );
    if (seen.add(candidate.specKey)) {
      results.add(candidate);
    }
  }
  results.sort(
    (a, b) => a.label.toLowerCase().compareTo(b.label.toLowerCase()),
  );
  return results;
}

List<AppProxyCandidate> parseWindowsTasklistCsv(String rawCsv) {
  final seen = <String>{};
  final results = <AppProxyCandidate>[];
  for (final line in LineSplitter.split(rawCsv)) {
    final trimmed = line.trim();
    if (!trimmed.startsWith('"')) {
      continue;
    }
    final endQuote = trimmed.indexOf('"', 1);
    if (endQuote <= 1) {
      continue;
    }
    final imageName = sanitizeAppProxyPattern(trimmed.substring(1, endQuote));
    if (imageName == null || isIgnoredAppProxyProcess(imageName)) {
      continue;
    }
    final label = imageName.toLowerCase().endsWith('.exe')
        ? imageName.substring(0, imageName.length - 4)
        : imageName;
    final candidate = AppProxyCandidate(
      label: label,
      subtitle: imageName,
      pattern: imageName,
      matchType: AppProxyMatchType.processName,
      source: AppProxyCandidateSource.running,
    );
    if (seen.add(candidate.specKey)) {
      results.add(candidate);
    }
  }
  results.sort(
    (a, b) => a.label.toLowerCase().compareTo(b.label.toLowerCase()),
  );
  return results;
}

List<AppProxyCandidate> parseLinuxCommOutput(String rawOutput) {
  final seen = <String>{};
  final results = <AppProxyCandidate>[];
  for (final line in LineSplitter.split(rawOutput)) {
    final name = sanitizeAppProxyPattern(line);
    if (name == null || isIgnoredAppProxyProcess(name)) {
      continue;
    }
    final candidate = AppProxyCandidate(
      label: name,
      subtitle: name,
      pattern: name,
      matchType: AppProxyMatchType.processName,
      source: AppProxyCandidateSource.running,
    );
    if (seen.add(candidate.specKey)) {
      results.add(candidate);
    }
  }
  results.sort(
    (a, b) => a.label.toLowerCase().compareTo(b.label.toLowerCase()),
  );
  return results;
}

Future<List<AppProxyCandidate>> discoverDesktopAppProxyCandidates(
  AppProxyPlatform platform,
) async {
  try {
    switch (platform) {
      case AppProxyPlatform.macos:
        final home = Platform.environment['HOME'] ?? '';
        final dirs = [
          Directory('/Applications'),
          if (home.isNotEmpty) Directory(p.join(home, 'Applications')),
        ];
        final bundleNames = <String>[];
        for (final dir in dirs) {
          if (!await dir.exists()) {
            continue;
          }
          await for (final entity in dir.list(followLinks: false)) {
            if (entity is Directory &&
                entity.path.toLowerCase().endsWith('.app')) {
              bundleNames.add(p.basename(entity.path));
            }
          }
        }
        return parseMacOsAppBundles(bundleNames);
      case AppProxyPlatform.windows:
        final psResult = await Process.run('powershell', [
          '-NoProfile',
          '-NonInteractive',
          '-Command',
          r'Get-Process | Where-Object { $_.Path } | Select-Object -Unique @{n="ProcessName";e={$_.ProcessName}},@{n="Path";e={$_.Path}},@{n="Product";e={$_.MainModule.FileVersionInfo.ProductName}} | ConvertTo-Json -Compress',
        ]).timeout(const Duration(seconds: 5));
        if (psResult.exitCode == 0 &&
            psResult.stdout.toString().trim().isNotEmpty) {
          final parsed = parseWindowsProcessJson(psResult.stdout.toString());
          if (parsed.isNotEmpty) {
            return parsed;
          }
        }
        final csvResult = await Process.run('tasklist', [
          '/FO',
          'CSV',
          '/NH',
        ]).timeout(const Duration(seconds: 4));
        if (csvResult.exitCode == 0) {
          return parseWindowsTasklistCsv(csvResult.stdout.toString());
        }
        return const [];
      case AppProxyPlatform.linux:
        final psResult = await Process.run('ps', [
          '-eo',
          'comm=',
        ]).timeout(const Duration(seconds: 3));
        if (psResult.exitCode == 0) {
          return parseLinuxCommOutput(psResult.stdout.toString());
        }
        return const [];
      case AppProxyPlatform.android:
        return const [];
    }
  } catch (_) {
    return const [];
  }
}

List<AppProxyCandidate> deduplicateAppProxyCandidates(
  Iterable<AppProxyCandidate> candidates,
) {
  final seen = <String>{};
  final result = <AppProxyCandidate>[];
  for (final item in candidates) {
    if (seen.add(item.specKey)) {
      result.add(item);
    }
  }
  return result;
}
