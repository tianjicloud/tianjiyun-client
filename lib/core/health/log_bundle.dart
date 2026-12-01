import 'dart:convert';
import 'dart:io';

import 'package:fl_clash/common/report_redaction.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/models/models.dart';

const maxLogBundleBytes = 2 * 1024 * 1024;
const maxLogBodyBytes = 700 * 1024;

const _eventMarkers = [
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
  'delay test',
  'subscription',
  'profile',
  'update',
  'exit',
  'selection',
  'verdict',
  'egress',
  'route',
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
  });

  final String version;
  final String platform;
  final String architecture;
  final String osVersion;
  final String? lineName;
  final String? coreStatus;
  final String? lastError;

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

List<String> filterLogLines(Iterable<Log> logs) {
  final lines = <String>[];
  for (final log in logs) {
    if (!isLogBundleEventLine(log)) continue;
    if (_connectionMarker.hasMatch(log.payload)) continue;
    lines.add('${log.dateTime} ${log.logLevel.name} ${log.payload}');
  }
  return lines;
}

String buildLogBundle({
  required Iterable<Log> logs,
  required LogBundleHeader header,
  int maxBytes = maxLogBundleBytes,
}) {
  final headerText = header.render();
  final lines = filterLogLines(logs).map(redactLogLine).toList();
  final buffer = StringBuffer(headerText);
  if (lines.isNotEmpty) {
    buffer.write('\n\nApplication log tail:\n');
  }
  final headBytes = utf8.encode(buffer.toString()).length;
  final kept = <String>[];
  var used = headBytes;
  for (final line in lines.reversed) {
    final size = utf8.encode('$line\n').length;
    if (used + size > maxBytes) break;
    kept.add(line);
    used += size;
  }
  buffer.write(kept.reversed.join('\n'));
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
