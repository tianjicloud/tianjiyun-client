import 'dart:convert';
import 'dart:io';

class LogRecord {
  const LogRecord({
    required this.code,
    this.kind,
    this.platform,
    this.appVersion,
    this.osVersion,
    this.note,
    this.sizeBytes,
    this.receivedAt,
  });

  final String code;
  final String? kind;
  final String? platform;
  final String? appVersion;
  final String? osVersion;
  final String? note;
  final int? sizeBytes;
  final DateTime? receivedAt;

  Map<String, Object?> toJson() => {
    'code': code,
    if (kind != null) 'kind': kind,
    if (platform != null) 'platform': platform,
    if (appVersion != null) 'app_version': appVersion,
    if (osVersion != null) 'os_version': osVersion,
    if (note != null && note!.isNotEmpty) 'note': note,
    if (sizeBytes != null) 'size_bytes': sizeBytes,
    if (receivedAt != null)
      'received_at': receivedAt!.millisecondsSinceEpoch ~/ 1000,
  };

  static LogRecord? fromJson(Object? json) {
    if (json is! Map) return null;
    final code = json['code'];
    if (code is! String || code.isEmpty) return null;
    return LogRecord(
      code: code,
      kind: _string(json['kind']),
      platform: _string(json['platform']),
      appVersion: _string(json['app_version']),
      osVersion: _string(json['os_version']),
      note: _string(json['note']),
      sizeBytes: _int(json['size_bytes']),
      receivedAt: _time(json['received_at']),
    );
  }

  static String? _string(Object? value) =>
      value is String && value.isNotEmpty ? value : null;

  static int? _int(Object? value) => value is int
      ? value
      : value is num
      ? value.toInt()
      : null;

  static DateTime? _time(Object? value) {
    if (value is int) {
      return DateTime.fromMillisecondsSinceEpoch(value * 1000);
    }
    if (value is String) {
      final parsed = DateTime.tryParse(value);
      if (parsed != null) return parsed;
      final seconds = int.tryParse(value);
      if (seconds != null) {
        return DateTime.fromMillisecondsSinceEpoch(seconds * 1000);
      }
    }
    return null;
  }
}

List<LogRecord> parseLogRecordsResponse(String body) {
  final decoded = json.decode(body);
  if (decoded is! Map) return const [];
  final items = decoded['items'];
  if (items is! List) return const [];
  return [for (final item in items) ?LogRecord.fromJson(item)];
}

/// Local and server records are the same log when their codes match. Server
/// metadata wins, and the newest upload sorts first.
List<LogRecord> mergeLogRecords({
  required List<LogRecord> local,
  required List<LogRecord> remote,
}) {
  final byCode = <String, LogRecord>{};
  for (final record in local) {
    byCode[record.code] = record;
  }
  for (final record in remote) {
    byCode[record.code] = record;
  }
  final merged = byCode.values.toList()
    ..sort((a, b) {
      final left = a.receivedAt;
      final right = b.receivedAt;
      if (left == null && right == null) return 0;
      if (left == null) return 1;
      if (right == null) return -1;
      return right.compareTo(left);
    });
  return merged;
}

class LogRecordsResult {
  const LogRecordsResult.success(this.items) : error = null;

  const LogRecordsResult.failure(String this.error) : items = const [];

  final List<LogRecord> items;
  final String? error;

  bool get isSuccess => error == null;
}

abstract interface class LogRecordsTransport {
  Future<({int status, String body})> get({
    required Uri endpoint,
    required String authorization,
    required Duration timeout,
  });
}

class HttpLogRecordsTransport implements LogRecordsTransport {
  const HttpLogRecordsTransport();

  @override
  Future<({int status, String body})> get({
    required Uri endpoint,
    required String authorization,
    required Duration timeout,
  }) async {
    final client = HttpClient()..connectionTimeout = timeout;
    try {
      final request = await client.getUrl(endpoint).timeout(timeout);
      request.followRedirects = false;
      request.headers.set(HttpHeaders.acceptHeader, 'application/json');
      request.headers.set(HttpHeaders.authorizationHeader, authorization);
      request.headers.set(HttpHeaders.cacheControlHeader, 'no-store');
      final response = await request.close().timeout(timeout);
      final bytes = await response
          .fold<List<int>>(<int>[], (buffer, chunk) {
            buffer.addAll(chunk);
            if (buffer.length > 64 * 1024) {
              throw const FormatException('log records response is too large');
            }
            return buffer;
          })
          .timeout(timeout);
      return (
        status: response.statusCode,
        body: utf8.decode(bytes, allowMalformed: true),
      );
    } finally {
      client.close(force: true);
    }
  }
}

Future<LogRecordsResult> fetchLogRecordsFromServer({
  required Uri endpoint,
  required Future<String?> Function(Uri endpoint) authorization,
  required void Function(Uri endpoint) invalidate,
  required LogRecordsTransport transport,
  Duration timeout = const Duration(seconds: 20),
}) async {
  for (var attempt = 0; attempt < 2; attempt++) {
    final String? auth;
    try {
      auth = await authorization(endpoint);
    } catch (error) {
      return LogRecordsResult.failure(error.toString());
    }
    if (auth == null || auth.isEmpty) {
      return const LogRecordsResult.failure('no session');
    }
    try {
      final response = await transport.get(
        endpoint: endpoint,
        authorization: auth,
        timeout: timeout,
      );
      if (response.status == HttpStatus.unauthorized && attempt == 0) {
        invalidate(endpoint);
        continue;
      }
      if (response.status < 200 || response.status >= 300) {
        return LogRecordsResult.failure('HTTP ${response.status}');
      }
      return LogRecordsResult.success(parseLogRecordsResponse(response.body));
    } catch (error) {
      return LogRecordsResult.failure(error.toString());
    }
  }
  return const LogRecordsResult.failure('unauthorized');
}
