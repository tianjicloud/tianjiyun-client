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
    this.iconPath,
    this.packageName,
  });

  final String label;
  final String subtitle;
  final String pattern;
  final AppProxyMatchType matchType;
  final AppProxyCandidateSource source;
  final String? iconPath;
  final String? packageName;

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

String? matchPresetIdForCandidate(
  AppProxyCandidate candidate,
  AppProxyPlatform platform,
) {
  final key = candidate.specKey;
  for (final preset in appProxyPresetsForPlatform(platform)) {
    for (final matcher in preset.matchersFor(platform)) {
      if ('${matcher.type.action},${matcher.pattern.toLowerCase()}' == key) {
        return preset.id;
      }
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
      packageName: platform == AppProxyPlatform.android ? process : null,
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

List<AppProxyCandidate> parseMacOsAppsJson(String rawJson) {
  final trimmed = rawJson.trim();
  if (trimmed.isEmpty) {
    return const [];
  }
  final decoded = jsonDecode(trimmed);
  if (decoded is! List) {
    return const [];
  }
  final seen = <String>{};
  final results = <AppProxyCandidate>[];
  for (final item in decoded) {
    if (item is! Map) {
      continue;
    }
    final bundle = sanitizeAppProxyPattern(item['bundle']?.toString() ?? '');
    if (bundle == null ||
        !bundle.toLowerCase().endsWith('.app') ||
        bundle.length <= 4) {
      continue;
    }
    final fallbackLabel = bundle.substring(0, bundle.length - 4);
    final display = item['name']?.toString().trim() ?? '';
    final label = display.isNotEmpty ? display : fallbackLabel;
    if (isIgnoredAppProxyProcess(fallbackLabel) ||
        isIgnoredAppProxyProcess(label)) {
      continue;
    }
    final iconPath = item['icon']?.toString().trim();
    final candidate = AppProxyCandidate(
      label: label,
      subtitle: bundle,
      pattern: '*/$bundle/*',
      matchType: AppProxyMatchType.processPathWildcard,
      source: AppProxyCandidateSource.installed,
      iconPath: iconPath != null && iconPath.isNotEmpty ? iconPath : null,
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
    final product =
        row['Name']?.toString().trim() ??
        row['Product']?.toString().trim() ??
        '';
    final label = product.isNotEmpty
        ? product
        : (exeName.toLowerCase().endsWith('.exe')
              ? exeName.substring(0, exeName.length - 4)
              : exeName);
    final iconPath = row['Icon']?.toString().trim();
    final source = row['Source']?.toString() == 'installed'
        ? AppProxyCandidateSource.installed
        : AppProxyCandidateSource.running;
    final candidate = AppProxyCandidate(
      label: label,
      subtitle: exeName,
      pattern: exeName,
      matchType: AppProxyMatchType.processName,
      source: source,
      iconPath: iconPath != null && iconPath.isNotEmpty ? iconPath : null,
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

AppProxyCandidate? parseLinuxDesktopEntry(String content) {
  var inDesktopEntry = false;
  var noDisplay = false;
  String? name;
  String? execLine;
  String? icon;
  for (final rawLine in LineSplitter.split(content)) {
    final line = rawLine.trim();
    if (line.isEmpty || line.startsWith('#')) {
      continue;
    }
    if (line.startsWith('[') && line.endsWith(']')) {
      inDesktopEntry = line == '[Desktop Entry]';
      continue;
    }
    if (!inDesktopEntry) {
      continue;
    }
    if (line == 'NoDisplay=true' || line == 'Hidden=true') {
      noDisplay = true;
    } else if (line.startsWith('Name=') && name == null) {
      name = line.substring(5).trim();
    } else if (line.startsWith('Exec=') && execLine == null) {
      execLine = line.substring(5).trim();
    } else if (line.startsWith('Icon=') && icon == null) {
      icon = line.substring(5).trim();
    }
  }
  if (noDisplay || name == null || name.isEmpty || execLine == null) {
    return null;
  }
  final executable = _linuxExecutableFromExec(execLine);
  if (executable == null || isIgnoredAppProxyProcess(executable)) {
    return null;
  }
  final iconPath =
      icon != null &&
          icon.startsWith('/') &&
          icon.toLowerCase().endsWith('.png')
      ? icon
      : null;
  return AppProxyCandidate(
    label: name,
    subtitle: executable,
    pattern: executable,
    matchType: AppProxyMatchType.processName,
    source: AppProxyCandidateSource.installed,
    iconPath: iconPath,
  );
}

String? _linuxExecutableFromExec(String execLine) {
  final tokens = execLine
      .split(RegExp(r'\s+'))
      .map((item) => item.replaceAll('"', '').replaceAll("'", ''))
      .where((item) => item.isNotEmpty)
      .toList();
  for (final token in tokens) {
    if (token == 'env' || token.contains('=')) {
      continue;
    }
    return sanitizeAppProxyPattern(p.basename(token));
  }
  return null;
}

Future<String> _ensureIconCacheDir() async {
  final dir = Directory(p.join(Directory.systemTemp.path, 'tianji_app_icons'));
  if (!await dir.exists()) {
    await dir.create(recursive: true);
  }
  return dir.path;
}

const _macOsAppScanJxa = r'''
ObjC.import('AppKit');
ObjC.import('Foundation');

function run(argv) {
  var iconDir = argv[0];
  var fm = $.NSFileManager.defaultManager;
  var ws = $.NSWorkspace.sharedWorkspace;
  var home = ObjC.unwrap($.NSHomeDirectory());
  var roots = ['/Applications', home + '/Applications'];
  var out = [];
  var seen = {};
  for (var r = 0; r < roots.length; r++) {
    var root = roots[r];
    var entries = fm.contentsOfDirectoryAtPathError(root, null);
    if (!entries || entries.isNil()) continue;
    var count = entries.count;
    for (var i = 0; i < count; i++) {
      var name = ObjC.unwrap(entries.objectAtIndex(i));
      if (!name.toLowerCase().endsWith('.app')) continue;
      var key = name.toLowerCase();
      if (seen[key]) continue;
      seen[key] = true;
      var fullPath = root + '/' + name;
      var displayName = ObjC.unwrap(fm.displayNameAtPath(fullPath));
      if (displayName.toLowerCase().endsWith('.app')) {
        displayName = displayName.slice(0, -4);
      }
      var safe = name.replace(/[^a-zA-Z0-9._-]/g, '_') + '.png';
      var iconPath = iconDir + '/' + safe;
      if (!fm.fileExistsAtPath(iconPath)) {
        try {
          var img = ws.iconForFile(fullPath);
          img.setSize($.NSMakeSize(64, 64));
          var tiff = img.TIFFRepresentation;
          if (tiff && !tiff.isNil()) {
            var rep = $.NSBitmapImageRep.imageRepWithData(tiff);
            var png = rep.representationUsingTypeProperties($.NSBitmapImageFileTypePNG, $({}));
            if (png && !png.isNil()) {
              png.writeToFileAtomically(iconPath, true);
            }
          }
        } catch (e) {
          iconPath = '';
        }
      }
      out.push({ name: displayName, bundle: name, icon: fm.fileExistsAtPath(iconPath) ? iconPath : '' });
    }
  }
  return JSON.stringify(out);
}
''';

const _windowsAppScanPs = r'''
param([string]$IconDir)
Add-Type -AssemblyName System.Drawing
$shell = New-Object -ComObject WScript.Shell
$roots = @(
  "$env:ProgramData\Microsoft\Windows\Start Menu\Programs",
  "$env:APPDATA\Microsoft\Windows\Start Menu\Programs"
)
$items = @()
$seen = @{}

function Export-AppIcon([string]$exePath) {
  if ([string]::IsNullOrWhiteSpace($exePath) -or -not (Test-Path $exePath)) { return '' }
  $base = [System.IO.Path]::GetFileName($exePath).ToLower()
  $safe = ($base -replace '[^a-z0-9._-]', '_') + '.png'
  $outPath = Join-Path $IconDir $safe
  if (-not (Test-Path $outPath)) {
    try {
      $icon = [System.Drawing.Icon]::ExtractAssociatedIcon($exePath)
      if ($null -ne $icon) {
        $bmp = $icon.ToBitmap()
        $bmp.Save($outPath, [System.Drawing.Imaging.ImageFormat]::Png)
        $bmp.Dispose()
        $icon.Dispose()
      }
    } catch { return '' }
  }
  if (Test-Path $outPath) { return $outPath } else { return '' }
}

foreach ($root in $roots) {
  if (-not (Test-Path $root)) { continue }
  Get-ChildItem -Path $root -Filter *.lnk -Recurse -ErrorAction SilentlyContinue | ForEach-Object {
    try {
      $lnk = $shell.CreateShortcut($_.FullName)
      $target = $lnk.TargetPath
      if ([string]::IsNullOrWhiteSpace($target) -or -not $target.ToLower().EndsWith('.exe')) { return }
      if (-not (Test-Path $target)) { return }
      $exe = [System.IO.Path]::GetFileName($target)
      $low = $exe.ToLower()
      if ($low -match 'unins|uninstall|setup|update|crash|helper|cmd\.exe|powershell\.exe') { return }
      if ($seen.ContainsKey($low)) { return }
      $seen[$low] = $true
      $name = [System.IO.Path]::GetFileNameWithoutExtension($_.Name)
      $items += [PSCustomObject]@{
        Name = $name
        Path = $target
        Icon = (Export-AppIcon $target)
        Source = 'installed'
      }
    } catch {}
  }
}

Get-Process -ErrorAction SilentlyContinue | Where-Object { $_.Path -and $_.MainWindowHandle -ne 0 } | ForEach-Object {
  try {
    $target = $_.Path
    $exe = [System.IO.Path]::GetFileName($target)
    $low = $exe.ToLower()
    if ($seen.ContainsKey($low)) { return }
    $seen[$low] = $true
    $prod = $_.MainModule.FileVersionInfo.ProductName
    $name = if ([string]::IsNullOrWhiteSpace($prod)) { $_.ProcessName } else { $prod }
    $items += [PSCustomObject]@{
      Name = $name
      Path = $target
      Icon = (Export-AppIcon $target)
      Source = 'running'
    }
  } catch {}
}

$items | ConvertTo-Json -Compress
''';

Future<List<AppProxyCandidate>> discoverDesktopAppProxyCandidates(
  AppProxyPlatform platform,
) async {
  try {
    final iconDir = await _ensureIconCacheDir();
    switch (platform) {
      case AppProxyPlatform.macos:
        if (!Platform.isMacOS) {
          return const [];
        }
        final jxaResult = await Process.run('osascript', [
          '-l',
          'JavaScript',
          '-e',
          _macOsAppScanJxa,
          iconDir,
        ]).timeout(const Duration(seconds: 8));
        if (jxaResult.exitCode == 0) {
          final parsed = parseMacOsAppsJson(jxaResult.stdout.toString());
          if (parsed.isNotEmpty) {
            return parsed;
          }
        }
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
        if (!Platform.isWindows) {
          return const [];
        }
        final scriptFile = File(p.join(iconDir, 'scan_apps.ps1'));
        await scriptFile.writeAsString(_windowsAppScanPs);
        final psResult = await Process.run('powershell', [
          '-NoProfile',
          '-NonInteractive',
          '-ExecutionPolicy',
          'Bypass',
          '-File',
          scriptFile.path,
          '-IconDir',
          iconDir,
        ]).timeout(const Duration(seconds: 10));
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
        if (!Platform.isLinux) {
          return const [];
        }
        final home = Platform.environment['HOME'] ?? '';
        final desktopDirs = [
          Directory('/usr/share/applications'),
          if (home.isNotEmpty)
            Directory(p.join(home, '.local/share/applications')),
        ];
        final entries = <AppProxyCandidate>[];
        for (final dir in desktopDirs) {
          if (!await dir.exists()) {
            continue;
          }
          await for (final entity in dir.list(followLinks: false)) {
            if (entity is File && entity.path.endsWith('.desktop')) {
              try {
                final candidate = parseLinuxDesktopEntry(
                  await entity.readAsString(),
                );
                if (candidate != null) {
                  entries.add(candidate);
                }
              } catch (_) {}
            }
          }
        }
        if (entries.isNotEmpty) {
          final deduped = deduplicateAppProxyCandidates(entries)
            ..sort(
              (a, b) => a.label.toLowerCase().compareTo(b.label.toLowerCase()),
            );
          return deduped;
        }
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
