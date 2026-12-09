import 'dart:convert';
import 'dart:io';

import 'package:fl_clash/common/report_redaction.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/models/models.dart';

const maxLogBundleBytes = 2 * 1024 * 1024;
const maxLogBodyBytes = 700 * 1024;

const _eventMarkers = [
  'banner',
  'assured',
  'boot',
  'launch',
  'startcore',
  'start core',
  'initcore',
  'ipc',
  'connect',
  'disconnect',
  'stopcore',
  'vpn',
  'tun',
  'changeproxy',
  'switch',
  'line',
  'delay',
  'latency',
  'sub',
  'subscription',
  'profile',
  'update',
  'exit',
  'selection',
  'verdict',
  'egress',
  'route',
  'setup',
  'helper',
  'probe',
  'group',
  'core',
  'network',
  'dns',
  'proxy',
  'config',
  'status',
  'watchdog',
  'restart',
  'error',
  'fail',
  'timeout',
  'health',
  'traffic',
  'remote',
];

final _connectionMarker = RegExp(r'-->|\bmatch\b', caseSensitive: false);
final _ipv4 = RegExp(r'\b(?:\d{1,3}\.){3}\d{1,3}\b');
final _ipCandidate = RegExp(r'[0-9A-Fa-f:]{2,}');

class LogBundleHeader {
  const LogBundleHeader({
    required this.version,
    required this.platform,
    required this.architecture,
    required this.osVersion,
    this.lineName,
    this.coreStatus,
    this.lastError,
    this.diagnostics = const {},
  });

  final String version;
  final String platform;
  final String architecture;
  final String osVersion;
  final String? lineName;
  final String? coreStatus;
  final String? lastError;
  final Map<String, String> diagnostics;

  String render() => redactLogLine(
    [
      'App version: $version',
      'Platform: $platform',
      'Architecture: $architecture',
      'OS version: $osVersion',
      if (lineName != null && lineName!.isNotEmpty) 'Line: $lineName',
      if (coreStatus != null && coreStatus!.isNotEmpty)
        'Core status: $coreStatus',
      if (lastError != null && lastError!.isNotEmpty) 'Last error: $lastError',
      if (diagnostics.isNotEmpty) ...[
        '',
        'Runtime snapshot:',
        for (final entry in diagnostics.entries)
          if (entry.value.isNotEmpty) '${entry.key}: ${entry.value}',
      ],
    ].join('\n'),
  );
}

bool isLogBundleEventLine(Log log) {
  if (log.logLevel == LogLevel.warning || log.logLevel == LogLevel.error) {
    return true;
  }
  final lower = log.payload.toLowerCase();
  return _eventMarkers.any(lower.contains);
}

String redactLogLine(String line) {
  final withIpv4 = line.replaceAll(_ipv4, '<ip>');
  final withIp = withIpv4.replaceAllMapped(_ipCandidate, (match) {
    final token = match[0]!;
    if (!token.contains(':') || token.split(':').length < 3) return token;
    return InternetAddress.tryParse(token)?.type == InternetAddressType.IPv6
        ? '<ip>'
        : token;
  });
  return redactReport(withIp);
}

/// Whether a line belongs in an uploaded log bundle. The diagnostic history
/// keeps only these, so its fixed size is spent on lines that are uploaded.
bool keepInLogBundle(Log log) {
  if (log.payload.startsWith('--- ')) return true;
  if (!isLogBundleEventLine(log)) return false;
  return !_connectionMarker.hasMatch(log.payload);
}

List<String> filterLogLines(Iterable<Log> logs) {
  final lines = <String>[];
  for (final log in logs) {
    if (!keepInLogBundle(log)) continue;
    lines.add('${log.dateTime} ${log.logLevel.name} ${log.payload}');
  }
  return lines;
}

String buildLogBundle({
  required Iterable<Log> logs,
  required LogBundleHeader header,
  Iterable<Log> appLogs = const [],
  int maxBytes = maxLogBundleBytes,
}) {
  final headerText = header.render();
  final timelineLines = filterLogLines(appLogs).map(redactLogLine).toList();
  final coreLines = filterLogLines(logs).map(redactLogLine).toList();
  final buffer = StringBuffer(headerText);
  var used = utf8.encode(headerText).length;

  void writeSection(String title, List<String> lines, int budgetBytes) {
    if (lines.isEmpty || budgetBytes <= 0) return;
    final heading = '\n\n$title:\n';
    final headingBytes = utf8.encode(heading).length;
    if (headingBytes >= budgetBytes) return;
    final kept = <String>[];
    var sectionUsed = headingBytes;
    for (final line in lines.reversed) {
      final size = utf8.encode('$line\n').length;
      if (sectionUsed + size > budgetBytes) break;
      kept.add(line);
      sectionUsed += size;
    }
    if (kept.isEmpty) return;
    buffer.write(heading);
    buffer.write(kept.reversed.join('\n'));
    used += sectionUsed;
  }

  final remaining = maxBytes - used;
  if (timelineLines.isNotEmpty && coreLines.isNotEmpty) {
    final timelineBudget = remaining ~/ 2;
    writeSection('Diagnostic timeline', timelineLines, timelineBudget);
    writeSection('Application log tail', coreLines, maxBytes - used);
  } else if (timelineLines.isNotEmpty) {
    writeSection('Diagnostic timeline', timelineLines, remaining);
  } else {
    writeSection('Application log tail', coreLines, remaining);
  }
  return buffer.toString();
}

String buildCrashBundle({
  required String error,
  String? stack,
  required LogBundleHeader header,
}) {
  return redactLogLine(
    [
      header.render(),
      '',
      'Failure: $error',
      if (stack != null && stack.trim().isNotEmpty) 'Stack:\n$stack',
    ].join('\n'),
  );
}

String gzipBase64(String text, {int maxBytes = maxLogBodyBytes}) {
  var input = text;
  var compressed = gzip.encode(utf8.encode(input));
  while (compressed.length > maxBytes && input.isNotEmpty) {
    final nextLength = (input.length * 3) ~/ 4;
    input = input.substring(input.length - nextLength);
    final firstLine = input.indexOf('\n');
    if (firstLine > 0) input = input.substring(firstLine + 1);
    compressed = gzip.encode(utf8.encode(input));
  }
  return base64Encode(compressed);
}
