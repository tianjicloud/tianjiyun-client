import 'dart:async';
import 'dart:convert';
import 'dart:io';

enum FeedbackKind {
  issue('issue'),
  idea('idea');

  const FeedbackKind(this.wire);

  final String wire;
}

class FeedbackRequest {
  const FeedbackRequest({
    required this.kind,
    required this.text,
    required this.appVersion,
    required this.platform,
    this.logCode,
  });

  final FeedbackKind kind;
  final String text;
  final String appVersion;
  final String platform;
  final String? logCode;

  Map<String, Object?> toJson() => {
    'kind': kind.wire,
    'text': text.trim(),
    if (logCode != null && logCode!.isNotEmpty) 'log_code': logCode,
    if (appVersion.isNotEmpty) 'app_version': appVersion,
    if (platform.isNotEmpty) 'platform': platform,
  };
}

enum FeedbackFailureKind {
  unavailable,
  tooManyRequests,
  unauthorized,
  forbidden,
  invalidText,
  serverError,
  noSession,
  other,
}

class FeedbackResult {
  const FeedbackResult.success({required this.ticketId, this.ticketUrl})
    : failure = null,
      message = null,
      retryAfter = null;

  const FeedbackResult.failure(
    FeedbackFailureKind this.failure, {
    this.message,
    this.retryAfter,
  }) : ticketId = null,
       ticketUrl = null;

  final int? ticketId;
  final String? ticketUrl;
  final FeedbackFailureKind? failure;
  final String? message;
  final Duration? retryAfter;

  bool get isSuccess => failure == null;
}

class FeedbackTarget {
  const FeedbackTarget({
    required this.endpoint,
    required this.authorization,
    required this.invalidate,
  });

  final Uri endpoint;
  final Future<String?> Function(Uri endpoint) authorization;
  final void Function(Uri endpoint) invalidate;
}

abstract interface class FeedbackTransport {
  Future<({int status, String body, String? retryAfter})> post({
    required Uri endpoint,
    required String authorization,
    required List<int> body,
    required Duration timeout,
  });
}

class HttpFeedbackTransport implements FeedbackTransport {
  const HttpFeedbackTransport();

  @override
  Future<({int status, String body, String? retryAfter})> post({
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
              throw const FormatException('feedback response is too large');
            }
            return buffer;
          })
          .timeout(timeout);
      return (
        status: response.statusCode,
        body: utf8.decode(bytes, allowMalformed: true),
        retryAfter: response.headers.value(HttpHeaders.retryAfterHeader),
      );
    } finally {
      client.close(force: true);
    }
  }
}

Future<FeedbackResult> submitClientFeedback({
  required FeedbackRequest request,
  required FeedbackTarget target,
  required FeedbackTransport transport,
  Duration timeout = const Duration(seconds: 30),
}) async {
  final text = request.text.trim();
  if (text.isEmpty || text.runes.length > 1000) {
    return const FeedbackResult.failure(FeedbackFailureKind.invalidText);
  }
  final body = utf8.encode(jsonEncode(request.toJson()));
  for (var attempt = 0; attempt < 2; attempt++) {
    final String? authorization;
    try {
      authorization = await target.authorization(target.endpoint);
    } catch (error) {
      return FeedbackResult.failure(
        FeedbackFailureKind.unavailable,
        message: error.toString(),
      );
    }
    if (authorization == null || authorization.isEmpty) {
      return const FeedbackResult.failure(FeedbackFailureKind.noSession);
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
      return _resultOf(response);
    } catch (error) {
      return FeedbackResult.failure(
        FeedbackFailureKind.unavailable,
        message: error.toString(),
      );
    }
  }
  return const FeedbackResult.failure(FeedbackFailureKind.unauthorized);
}

FeedbackResult _resultOf(
  ({int status, String body, String? retryAfter}) response,
) {
  final status = response.status;
  if (status >= 200 && status < 300) {
    try {
      final decoded = json.decode(response.body);
      if (decoded is Map) {
        final id = decoded['ticket_id'];
        if (id is int) {
          final url = decoded['ticket_url'];
          return FeedbackResult.success(
            ticketId: id,
            ticketUrl: url is String && url.isNotEmpty ? url : null,
          );
        }
      }
    } catch (_) {}
    return const FeedbackResult.failure(FeedbackFailureKind.other);
  }
  final message = _messageOf(response.body);
  return switch (status) {
    HttpStatus.badRequest || HttpStatus.requestEntityTooLarge =>
      FeedbackResult.failure(FeedbackFailureKind.invalidText, message: message),
    HttpStatus.unauthorized => FeedbackResult.failure(
      FeedbackFailureKind.unauthorized,
      message: message,
    ),
    HttpStatus.forbidden => FeedbackResult.failure(
      FeedbackFailureKind.forbidden,
      message: message,
    ),
    HttpStatus.notFound => FeedbackResult.failure(
      FeedbackFailureKind.unavailable,
      message: message,
    ),
    HttpStatus.tooManyRequests => FeedbackResult.failure(
      FeedbackFailureKind.tooManyRequests,
      message: message,
      retryAfter: _retryAfterOf(response.retryAfter),
    ),
    >= 500 => FeedbackResult.failure(
      FeedbackFailureKind.serverError,
      message: message,
    ),
    _ => FeedbackResult.failure(
      FeedbackFailureKind.other,
      message: message ?? 'HTTP $status',
    ),
  };
}

String? _messageOf(String body) {
  try {
    final decoded = json.decode(body);
    if (decoded is Map) {
      final message = decoded['message'];
      if (message is String && message.trim().isNotEmpty) {
        return message.trim();
      }
    }
  } catch (_) {}
  return null;
}

Duration? _retryAfterOf(String? header) {
  if (header == null || header.trim().isEmpty) return null;
  final value = header.trim();
  final seconds = int.tryParse(value);
  if (seconds != null) {
    return seconds > 0 ? Duration(seconds: seconds) : null;
  }
  try {
    final delay = HttpDate.parse(value).difference(DateTime.now());
    return delay > Duration.zero ? delay : null;
  } catch (_) {
    return null;
  }
}
