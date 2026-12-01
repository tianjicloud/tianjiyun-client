import 'dart:async';
import 'dart:convert';
import 'dart:io';

enum LogUploadKind {
  user('user'),
  requested('requested'),
  crash('crash');

  const LogUploadKind(this.wire);

  final String wire;
}

class LogUploadRequest {
  const LogUploadRequest({
    required this.kind,
    required this.createdAt,
    required this.appVersion,
    required this.platform,
    required this.osVersion,
    required this.contentGzipBase64,
    this.requestId,
    this.note,
  });

  final LogUploadKind kind;
  final DateTime createdAt;
  final String appVersion;
  final String platform;
  final String osVersion;
  final String contentGzipBase64;
  final String? requestId;
  final String? note;

  Map<String, Object?> toJson() => {
    'schema': 1,
    'kind': kind.wire,
    if (requestId != null && requestId!.isNotEmpty) 'request_id': requestId,
    'app_version': appVersion,
    'platform': platform,
    'os_version': osVersion,
    'created_at': createdAt.millisecondsSinceEpoch ~/ 1000,
    if (note != null && note!.isNotEmpty) 'note': note,
    'content_gzip_base64': contentGzipBase64,
  };
}

class HandledLogRequests {
  final _ids = <String>{};

  void restore(Iterable<String> ids) => _ids
    ..clear()
    ..addAll(ids);

  bool shouldAsk(String id) => id.isNotEmpty && !_ids.contains(id);

  bool mark(String id) => _ids.add(id);

  List<String> get ids => _ids.toList();
}

class LogUploadResult {
  const LogUploadResult.success(String this.code) : error = null;

  const LogUploadResult.failure(String this.error) : code = null;

  final String? code;
  final String? error;

  bool get isSuccess => code != null;
}

class LogUploadTarget {
  const LogUploadTarget({
    required this.endpoint,
    required this.authorization,
    required this.invalidate,
  });

  final Uri endpoint;
  final Future<String?> Function(Uri endpoint) authorization;
  final void Function(Uri endpoint) invalidate;
}

abstract interface class LogUploadTransport {
  Future<({int status, String body})> post({
    required Uri endpoint,
    required String authorization,
    required List<int> body,
    required Duration timeout,
  });
}

class HttpLogUploadTransport implements LogUploadTransport {
  const HttpLogUploadTransport();

  @override
  Future<({int status, String body})> post({
    required Uri endpoint,
    required String authorization,
    required List<int> body,
    required Duration timeout,
  }) async {
    final client = HttpClient()..connectionTimeout = timeout;
    try {
      final request = await client.postUrl(endpoint).timeout(timeout);
      request.followRedirects = false;
      request.headers.contentType = ContentType.json;
      request.headers.set(HttpHeaders.authorizationHeader, authorization);
      request.headers.set(HttpHeaders.cacheControlHeader, 'no-store');
      request.contentLength = body.length;
      request.add(body);
      final response = await request.close().timeout(timeout);
      final bytes = await response
          .fold<List<int>>(<int>[], (buffer, chunk) {
            buffer.addAll(chunk);
            if (buffer.length > 64 * 1024) {
              throw const FormatException('log upload response is too large');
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

Future<LogUploadResult> uploadLogBundle({
  required LogUploadRequest request,
  required LogUploadTarget target,
  required LogUploadTransport transport,
  Duration timeout = const Duration(seconds: 30),
}) async {
  final body = utf8.encode(jsonEncode(request.toJson()));
  for (var attempt = 0; attempt < 2; attempt++) {
    final String? authorization;
    try {
      authorization = await target.authorization(target.endpoint);
    } catch (error) {
      return LogUploadResult.failure(error.toString());
    }
    if (authorization == null || authorization.isEmpty) {
      return const LogUploadResult.failure('no session');
    }
    try {
      final response = await transport.post(
        endpoint: target.endpoint,
        authorization: authorization,
        body: body,
        timeout: timeout,
      );
      if (response.status == HttpStatus.unauthorized && attempt == 0) {
        target.invalidate(target.endpoint);
        continue;
      }
      if (response.status < 200 || response.status >= 300) {
        return LogUploadResult.failure('HTTP ${response.status}');
      }
      final decoded = json.decode(response.body);
      final code = decoded is Map ? decoded['code'] : null;
      if (code is! String || code.isEmpty) {
        return const LogUploadResult.failure('missing code');
      }
      return LogUploadResult.success(code);
    } catch (error) {
      return LogUploadResult.failure(error.toString());
    }
  }
  return const LogUploadResult.failure('unauthorized');
}
