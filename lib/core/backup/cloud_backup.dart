import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:fl_clash/common/subscription_hosts.dart';
import 'package:fl_clash/models/models.dart';

const cloudBackupPath = '/s/tianji-client/backup';
const cloudBackupSchema = 1;
const maxCloudBackupBytes = 256 * 1024;

class CloudBackupSnapshot {
  const CloudBackupSnapshot({
    required this.schema,
    required this.revision,
    required this.updatedAt,
    required this.platform,
    required this.appVersion,
    required this.data,
  });

  final int schema;
  final int revision;
  final DateTime updatedAt;
  final String platform;
  final String appVersion;
  final Map<String, Object?> data;
}

class CloudBackupPutResult {
  const CloudBackupPutResult({required this.revision, required this.updatedAt});

  final int revision;
  final DateTime updatedAt;
}

class CloudBackupException implements Exception {
  const CloudBackupException(this.message, {this.statusCode});

  final String message;
  final int? statusCode;

  @override
  String toString() => message;
}

class CloudBackupConflictException extends CloudBackupException {
  const CloudBackupConflictException({required this.currentRevision})
    : super('cloud backup conflict', statusCode: HttpStatus.conflict);

  final int currentRevision;
}

class CloudBackupTooLargeException extends CloudBackupException {
  const CloudBackupTooLargeException()
    : super(
        'cloud backup exceeds 256 KiB limit',
        statusCode: HttpStatus.requestEntityTooLarge,
      );
}

class CloudBackupUnauthorizedException extends CloudBackupException {
  const CloudBackupUnauthorizedException()
    : super('cloud backup unauthorized', statusCode: HttpStatus.unauthorized);
}

class CloudBackupHttpResponse {
  const CloudBackupHttpResponse({required this.statusCode, required this.body});

  final int statusCode;
  final String body;
}

abstract interface class CloudBackupTransport {
  Future<CloudBackupHttpResponse> send({
    required String method,
    required Uri endpoint,
    required String authorization,
    List<int>? body,
    required Duration timeout,
  });
}

class HttpCloudBackupTransport implements CloudBackupTransport {
  const HttpCloudBackupTransport();

  @override
  Future<CloudBackupHttpResponse> send({
    required String method,
    required Uri endpoint,
    required String authorization,
    List<int>? body,
    required Duration timeout,
  }) async {
    final client = HttpClient()..connectionTimeout = timeout;
    try {
      final request = await client.openUrl(method, endpoint).timeout(timeout);
      request.followRedirects = false;
      request.headers.set(HttpHeaders.acceptHeader, ContentType.json.mimeType);
      request.headers.set(HttpHeaders.authorizationHeader, authorization);
      request.headers.set(HttpHeaders.cacheControlHeader, 'no-store');
      if (body != null) {
        request.headers.contentType = ContentType.json;
        request.contentLength = body.length;
        request.add(body);
      }
      final response = await request.close().timeout(timeout);
      final bytes = await response
          .fold<List<int>>(<int>[], (acc, chunk) {
            acc.addAll(chunk);
            if (acc.length > maxCloudBackupBytes * 2) {
              throw const CloudBackupException('backup response is too large');
            }
            return acc;
          })
          .timeout(timeout);
      return CloudBackupHttpResponse(
        statusCode: response.statusCode,
        body: utf8.decode(bytes),
      );
    } finally {
      client.close(force: true);
    }
  }
}

typedef CloudBackupAuthorization = Future<String?> Function(Uri endpoint);
typedef CloudBackupInvalidate = void Function(Uri endpoint);

class CloudBackupClient {
  CloudBackupClient({
    CloudBackupTransport? transport,
    this.timeout = const Duration(seconds: 15),
  }) : _transport = transport ?? const HttpCloudBackupTransport();

  final CloudBackupTransport _transport;
  final Duration timeout;

  Future<CloudBackupSnapshot?> fetch({
    required Uri primaryOrigin,
    required CloudBackupAuthorization authorization,
    required CloudBackupInvalidate invalidate,
    List<String>? hostCandidates,
  }) async {
    final response = await _sendWithFailover(
      method: 'GET',
      primaryOrigin: primaryOrigin,
      authorization: authorization,
      invalidate: invalidate,
      hostCandidates: hostCandidates,
    );
    if (response.statusCode == HttpStatus.notFound) {
      return null;
    }
    if (response.statusCode == HttpStatus.unauthorized) {
      throw const CloudBackupUnauthorizedException();
    }
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw CloudBackupException(
        'backup fetch failed with status ${response.statusCode}',
        statusCode: response.statusCode,
      );
    }
    return _parseSnapshot(response.body);
  }

  Future<CloudBackupPutResult> upload({
    required Uri primaryOrigin,
    required CloudBackupAuthorization authorization,
    required CloudBackupInvalidate invalidate,
    required int baseRevision,
    required String platform,
    required String appVersion,
    required Map<String, Object?> data,
    List<String>? hostCandidates,
  }) async {
    assertNoBackupSecrets(data);
    final payloadBytes = utf8.encode(
      json.encode({
        'schema': cloudBackupSchema,
        'base_revision': baseRevision,
        'platform': platform,
        'app_version': appVersion,
        'data': data,
      }),
    );
    if (payloadBytes.length > maxCloudBackupBytes) {
      throw const CloudBackupTooLargeException();
    }
    final response = await _sendWithFailover(
      method: 'PUT',
      primaryOrigin: primaryOrigin,
      authorization: authorization,
      invalidate: invalidate,
      body: payloadBytes,
      hostCandidates: hostCandidates,
    );
    if (response.statusCode == HttpStatus.conflict) {
      throw CloudBackupConflictException(
        currentRevision: _parseConflictRevision(response.body),
      );
    }
    if (response.statusCode == HttpStatus.requestEntityTooLarge) {
      throw const CloudBackupTooLargeException();
    }
    if (response.statusCode == HttpStatus.unauthorized) {
      throw const CloudBackupUnauthorizedException();
    }
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw CloudBackupException(
        'backup upload failed with status ${response.statusCode}',
        statusCode: response.statusCode,
      );
    }
    return _parsePutResult(response.body);
  }

  Future<CloudBackupHttpResponse> _sendWithFailover({
    required String method,
    required Uri primaryOrigin,
    required CloudBackupAuthorization authorization,
    required CloudBackupInvalidate invalidate,
    List<int>? body,
    List<String>? hostCandidates,
  }) async {
    final hosts = hostCandidates ?? subscriptionHostCandidates(primaryOrigin);
    Object? lastError;
    for (var i = 0; i < hosts.length; i++) {
      final endpoint =
          (i == 0 ? primaryOrigin : primaryOrigin.replace(host: hosts[i]))
              .replace(path: cloudBackupPath, query: null, fragment: null);
      try {
        final response = await _sendWithAuthRetry(
          method: method,
          endpoint: endpoint,
          authorization: authorization,
          invalidate: invalidate,
          body: body,
        );
        if (response.statusCode >= 500 && i < hosts.length - 1) {
          lastError = CloudBackupException(
            'server error ${response.statusCode}',
            statusCode: response.statusCode,
          );
          continue;
        }
        return response;
      } on CloudBackupUnauthorizedException {
        rethrow;
      } catch (error) {
        lastError = error;
        if (i == hosts.length - 1 || !_isRetryableTransportError(error)) {
          rethrow;
        }
      }
    }
    throw CloudBackupException(
      lastError?.toString() ?? 'no backup host available',
    );
  }

  Future<CloudBackupHttpResponse> _sendWithAuthRetry({
    required String method,
    required Uri endpoint,
    required CloudBackupAuthorization authorization,
    required CloudBackupInvalidate invalidate,
    List<int>? body,
  }) async {
    var authHeader = await authorization(endpoint);
    if (authHeader == null || authHeader.isEmpty) {
      throw const CloudBackupUnauthorizedException();
    }
    var response = await _transport.send(
      method: method,
      endpoint: endpoint,
      authorization: authHeader,
      body: body,
      timeout: timeout,
    );
    if (response.statusCode != HttpStatus.unauthorized) {
      return response;
    }
    invalidate(endpoint);
    authHeader = await authorization(endpoint);
    if (authHeader == null || authHeader.isEmpty) {
      throw const CloudBackupUnauthorizedException();
    }
    response = await _transport.send(
      method: method,
      endpoint: endpoint,
      authorization: authHeader,
      body: body,
      timeout: timeout,
    );
    return response;
  }

  bool _isRetryableTransportError(Object error) =>
      error is TimeoutException ||
      error is SocketException ||
      error is HandshakeException ||
      error is TlsException ||
      error is HttpException;

  CloudBackupSnapshot _parseSnapshot(String raw) {
    final decoded = _decodeJsonMap(raw);
    final schema = decoded['schema'];
    final revision = decoded['revision'];
    final updatedAt = decoded['updated_at'];
    final data = decoded['data'];
    if (schema is! int || schema != cloudBackupSchema) {
      throw const CloudBackupException('unsupported backup schema');
    }
    if (revision is! int || revision < 0) {
      throw const CloudBackupException('invalid backup revision');
    }
    if (updatedAt is! int || updatedAt < 0) {
      throw const CloudBackupException('invalid backup timestamp');
    }
    if (data is! Map) {
      throw const CloudBackupException('invalid backup data object');
    }
    return CloudBackupSnapshot(
      schema: schema,
      revision: revision,
      updatedAt: DateTime.fromMillisecondsSinceEpoch(
        updatedAt * 1000,
        isUtc: true,
      ),
      platform: decoded['platform']?.toString() ?? 'unknown',
      appVersion: decoded['app_version']?.toString() ?? 'unknown',
      data: Map<String, Object?>.from(data),
    );
  }

  CloudBackupPutResult _parsePutResult(String raw) {
    final decoded = _decodeJsonMap(raw);
    final revision = decoded['revision'];
    final updatedAt = decoded['updated_at'];
    if (revision is! int || revision < 0) {
      throw const CloudBackupException('invalid put revision');
    }
    final ts = updatedAt is int && updatedAt > 0
        ? DateTime.fromMillisecondsSinceEpoch(updatedAt * 1000, isUtc: true)
        : DateTime.now().toUtc();
    return CloudBackupPutResult(revision: revision, updatedAt: ts);
  }

  int _parseConflictRevision(String raw) {
    try {
      final decoded = _decodeJsonMap(raw);
      final rev = decoded['revision'] ?? decoded['current_revision'];
      if (rev is int && rev >= 0) return rev;
    } catch (_) {}
    return 0;
  }

  Map<String, dynamic> _decodeJsonMap(String raw) {
    final Object? decoded;
    try {
      decoded = json.decode(raw);
    } on FormatException {
      throw const CloudBackupException('backup response is not valid JSON');
    }
    if (decoded is! Map<String, dynamic>) {
      throw const CloudBackupException('backup response is not a JSON object');
    }
    return decoded;
  }
}

Map<String, Object?> buildCloudBackupData({
  required AppSettingProps appSetting,
  required PatchClashConfig clashConfig,
  required NetworkProps networkSetting,
  required VpnProps vpnSetting,
  required ThemeProps themeSetting,
  Profile? tianjiProfile,
  List<String> customRules = const [],
}) {
  final sanitizedApp = _stripUrls(_toPlainJsonMap(appSetting.toJson()));
  final sanitizedClash = _stripUrls(
    _toPlainJsonMap(clashConfig.toJson())
      ..remove('secret')
      ..remove('external-controller')
      ..remove('authentication')
      ..remove('geox-url')
      ..remove('geoXUrl'),
    path: '.clash_config',
  );
  final sanitizedNetwork = _stripUrls(
    _toPlainJsonMap(networkSetting.toJson())
      ..remove('authentication')
      ..remove('tunAuthorizationDeclined'),
  );
  final sanitizedVpn = _stripUrls(_toPlainJsonMap(vpnSetting.toJson()));
  final sanitizedTheme = _stripUrls(_toPlainJsonMap(themeSetting.toJson()));
  if (themeSetting.background == 'custom') {
    sanitizedTheme['background'] = 'solid';
  }
  sanitizedTheme['customBackgroundId'] = null;
  final savedThemes = sanitizedTheme['savedThemes'];
  if (savedThemes is List) {
    sanitizedTheme['savedThemes'] = [
      for (final saved in savedThemes)
        if (saved is Map<String, Object?>)
          {
            ...saved,
            'background': saved['background'] == 'custom'
                ? 'solid'
                : saved['background'],
            'customBackgroundId': null,
          }
        else
          saved,
    ];
  }
  final Map<String, Object?>? profilePrefs = tianjiProfile == null
      ? null
      : {
          'selected_map': Map<String, String>.from(tianjiProfile.selectedMap),
          'current_group_name': tianjiProfile.currentGroupName,
          'overrides': _stripUrls(
            _sanitizeOverrides(tianjiProfile.overrides),
            path: '.tianji_preferences.overrides',
          ),
        };
  final data = <String, Object?>{
    'app_setting': sanitizedApp,
    'clash_config': sanitizedClash,
    'network_setting': sanitizedNetwork,
    'vpn_setting': sanitizedVpn,
    'theme_setting': sanitizedTheme,
    'custom_rules': [
      for (final rule in customRules)
        if (!_forbiddenUrlPattern.hasMatch(rule)) rule,
    ],
    'tianji_preferences': ?profilePrefs,
  };
  assertNoBackupSecrets(data);
  return data;
}

Map<String, Object?> _toPlainJsonMap(Map<String, dynamic> raw) {
  return Map<String, Object?>.from(json.decode(json.encode(raw)) as Map);
}

Map<String, Object?> _sanitizeOverrides(ProfileOverrides overrides) {
  final map = _toPlainJsonMap(overrides.toJson());
  map.remove('residentialSubscriptionFingerprint');
  map.remove('residential-subscription-fingerprint');
  return map;
}

const _allowedDnsUrlFields = {
  'nameserver',
  'fallback',
  'default-nameserver',
  'proxy-server-nameserver',
  'direct-nameserver',
  'nameserver-policy',
  'proxy-server-nameserver-policy',
};

bool _isAllowedDnsUrlPath(String path) {
  for (final field in _allowedDnsUrlFields) {
    if (path.contains('.dns.$field')) return true;
  }
  return false;
}

Map<String, Object?> _stripUrls(
  Map<String, Object?> input, {
  String path = '',
}) {
  final out = <String, Object?>{};
  for (final entry in input.entries) {
    final key = entry.key;
    if (_forbiddenKeys.contains(key)) continue;
    final childPath = path.isEmpty ? '.$key' : '$path.$key';
    final allowDnsUrl = _isAllowedDnsUrlPath(childPath);
    final val = entry.value;
    if (val is String &&
        ((!allowDnsUrl && _forbiddenUrlPattern.hasMatch(val)) ||
            _forbiddenSubPathPattern.hasMatch(val) ||
            _forbiddenTokenParamPattern.hasMatch(val))) {
      continue;
    }
    if (val is Map) {
      out[key] = _stripUrls(Map<String, Object?>.from(val), path: childPath);
    } else if (val is List) {
      out[key] = [
        for (final item in val)
          if (item is Map)
            _stripUrls(Map<String, Object?>.from(item), path: childPath)
          else if (item is! String ||
              ((allowDnsUrl || !_forbiddenUrlPattern.hasMatch(item)) &&
                  !_forbiddenSubPathPattern.hasMatch(item) &&
                  !_forbiddenTokenParamPattern.hasMatch(item)))
            item,
      ];
    } else {
      out[key] = val;
    }
  }
  return out;
}

final _forbiddenUrlPattern = RegExp(r'https?://', caseSensitive: false);
final _forbiddenSubPathPattern = RegExp(
  r'/(?:s|api/v1/client/subscribe)\b',
  caseSensitive: false,
);
final _forbiddenTokenParamPattern = RegExp(r'[?&]token=', caseSensitive: false);
final _forbiddenAuthHeaderPattern = RegExp(
  r'\b(?:Bearer|Subscription)\s+\S+',
  caseSensitive: false,
);
final _forbiddenPemPattern = RegExp(r'-----BEGIN [A-Z ]*PRIVATE KEY-----');
const _forbiddenKeys = {
  'url',
  'token',
  'subscription_token',
  'session',
  'session_token',
  'private_key',
  'privateKey',
  'ageSecretKey',
  'davProps',
  'profile_yaml',
};

void assertNoBackupSecrets(Map<String, Object?> data) {
  void walk(Object? value, String path) {
    if (value is Map) {
      for (final entry in value.entries) {
        final key = entry.key.toString();
        if (_forbiddenKeys.contains(key)) {
          throw CloudBackupException('forbidden backup key at $path.$key');
        }
        walk(entry.value, '$path.$key');
      }
      return;
    }
    if (value is Iterable) {
      var idx = 0;
      for (final item in value) {
        walk(item, '$path[$idx]');
        idx++;
      }
      return;
    }
    if (value is String) {
      final allowDnsUrl = _isAllowedDnsUrlPath(path);
      if ((!allowDnsUrl && _forbiddenUrlPattern.hasMatch(value)) ||
          _forbiddenSubPathPattern.hasMatch(value) ||
          _forbiddenTokenParamPattern.hasMatch(value) ||
          _forbiddenAuthHeaderPattern.hasMatch(value) ||
          _forbiddenPemPattern.hasMatch(value)) {
        throw CloudBackupException('forbidden secret-like value at $path');
      }
    }
  }

  walk(data, 'data');
}

String cloudBackupPlatformName() {
  if (Platform.isAndroid) return 'android';
  if (Platform.isWindows) return 'windows';
  if (Platform.isMacOS) return 'macos';
  if (Platform.isLinux) return 'linux';
  return Platform.operatingSystem;
}
