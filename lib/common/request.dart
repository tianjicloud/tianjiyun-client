import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:dio/io.dart';
import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/plugins/app.dart';
import 'package:fl_clash/state.dart';
import 'package:flutter/foundation.dart' show visibleForTesting;
import 'package:path/path.dart' show join;

class Request {
  late final Dio dio;
  late final Dio _clashDio;
  late final Dio _directDio;

  Dio get clashDio => _clashDio;

  @visibleForTesting
  Dio get clashDioForTesting => _clashDio;

  /// Refuses an untrusted certificate even with the certificate check turned
  /// off, because what it fetches is installed, on Windows as administrator.
  @visibleForTesting
  late final Dio releaseDio;
  String? userAgent;

  ProviderReader? _read;
  UpdateChannel Function()? _updateChannel;

  void attach(ProviderReader read, {UpdateChannel Function()? updateChannel}) {
    _read = read;
    _updateChannel = updateChannel;
  }

  Request() {
    dio = Dio(
      BaseOptions(
        headers: {'User-Agent': browserUa},
        connectTimeout: const Duration(seconds: 5),
        receiveTimeout: const Duration(seconds: 8),
      ),
    );
    _clashDio = Dio(BaseOptions(connectTimeout: const Duration(seconds: 8)));
    _installClashAdapter();
    _directDio = Dio(BaseOptions(connectTimeout: const Duration(seconds: 8)));
    _installDirectAdapter();
    releaseDio = Dio(BaseOptions(headers: {'User-Agent': browserUa}));
    releaseDio.httpClientAdapter = IOHttpClientAdapter(
      createHttpClient: _createVerifiedReleaseClient,
    );
  }

  void _installClashAdapter() {
    _clashDio.httpClientAdapter = IOHttpClientAdapter(
      createHttpClient: _createClashClient,
    );
  }

  void _installDirectAdapter() {
    _directDio.httpClientAdapter = IOHttpClientAdapter(
      createHttpClient: _createDirectClient,
    );
  }

  HttpClient _createClashClient() {
    final client = HttpClient();
    client.findProxy = (Uri uri) {
      client.userAgent = globalState.ua;
      return _findProxy(uri);
    };
    return client;
  }

  HttpClient _createDirectClient() {
    final client = HttpClient();
    client.findProxy = (_) {
      client.userAgent = globalState.ua;
      return 'DIRECT';
    };
    return client;
  }

  HttpClient _createVerifiedReleaseClient() {
    return HttpClient()
      ..badCertificateCallback = ((_, _, _) => false)
      ..findProxy = _findProxy;
  }

  /// Rebuilds the adapters so a client cached under a test binding's HTTP
  /// override cannot answer later requests in the same isolate.
  @visibleForTesting
  void resetHttpClientsForTest() {
    dio.httpClientAdapter = IOHttpClientAdapter();
    _installClashAdapter();
    _installDirectAdapter();
    releaseDio.httpClientAdapter = IOHttpClientAdapter(
      createHttpClient: _createVerifiedReleaseClient,
    );
  }

  String _findProxy(Uri uri) {
    final read = _read;
    if (read == null) {
      return 'DIRECT';
    }
    return FlClashHttpOverrides.findProxyForReader(read, uri);
  }

  Future<Response<T>> _download<T>(
    String url,
    ResponseType responseType, {
    String? userAgent,
    Map<String, String>? headers,
    bool allowNotModified = false,
    bool forceDirect = false,
    CancelToken? cancelToken,
  }) {
    final target = downloadTarget(url);
    final token = cancelToken ?? CancelToken();
    final userAgentHeaders = switch (userAgent) {
      final value? => {'User-Agent': value},
      null => <String, String>{},
    };
    final client = forceDirect ? _directDio : _clashDio;
    return client
        .getUri<T>(
          target.uri,
          options: Options(
            responseType: responseType,
            headers: {...target.headers, ...userAgentHeaders, ...?headers},
            validateStatus: allowNotModified
                ? (status) =>
                      status != null &&
                      (status == HttpStatus.notModified ||
                          (status >= 200 && status < 300))
                : null,
          ),
          cancelToken: token,
        )
        .timeout(
          downloadTimeoutDuration,
          onTimeout: () {
            token.cancel();
            throw DioException.receiveTimeout(
              timeout: downloadTimeoutDuration,
              requestOptions: RequestOptions(path: url),
            );
          },
        );
  }

  bool _isRetryableDownloadError(Object error) {
    if (error is TimeoutException ||
        error is SocketException ||
        error is HandshakeException ||
        error is TlsException) {
      return true;
    }
    if (error is! DioException) return false;
    return switch (error.type) {
      DioExceptionType.connectionTimeout ||
      DioExceptionType.sendTimeout ||
      DioExceptionType.receiveTimeout ||
      DioExceptionType.connectionError => true,
      DioExceptionType.unknown =>
        error.error is TimeoutException ||
            error.error is SocketException ||
            error.error is HandshakeException ||
            error.error is TlsException,
      _ => false,
    };
  }

  Future<Response<Uint8List>> getFileResponseForUrl(
    String url, {
    String? userAgent,
    Map<String, String>? headers,
    bool allowNotModified = false,
    bool retryDirect = false,
    CancelToken? cancelToken,
  }) async {
    try {
      return await _download<Uint8List>(
        url,
        ResponseType.bytes,
        userAgent: userAgent,
        headers: headers,
        allowNotModified: allowNotModified,
        cancelToken: cancelToken,
      );
    } catch (e) {
      if (_isRetryableDownloadError(e)) {
        final target = downloadTarget(url);
        final usedProxy = _findProxy(target.uri) != 'DIRECT';
        if (usedProxy || retryDirect) {
          if (!usedProxy) {
            await Future<void>.delayed(const Duration(milliseconds: 300));
          }
          try {
            return await _download<Uint8List>(
              url,
              ResponseType.bytes,
              userAgent: userAgent,
              headers: headers,
              allowNotModified: allowNotModified,
              forceDirect: usedProxy,
              cancelToken: cancelToken,
            );
          } catch (retryError) {
            commonPrint.log(
              'getFileResponseForUrl retry error ${compactError(retryError)}',
              logLevel: LogLevel.warning,
            );
            rethrow;
          }
        }
      }
      commonPrint.log(
        'getFileResponseForUrl error ${compactError(e)}',
        logLevel: LogLevel.warning,
      );
      rethrow;
    }
  }

  Future<Response<String>> getTextResponseForUrl(String url) async {
    try {
      return await _download<String>(url, ResponseType.plain);
    } catch (e) {
      commonPrint.log(
        'getTextResponseForUrl error ${compactError(e)}',
        logLevel: LogLevel.warning,
      );
      rethrow;
    }
  }

  Future<Map<String, dynamic>?>? _inFlightUpdateCheck;

  /// Null when no newer release exists; throws when GitHub cannot be asked.
  Future<Map<String, dynamic>?> checkForUpdate() {
    final active = _inFlightUpdateCheck;
    if (active != null) return active;
    final future = _checkForUpdateOnce();
    _inFlightUpdateCheck = future;
    future.whenComplete(() {
      if (identical(_inFlightUpdateCheck, future)) {
        _inFlightUpdateCheck = null;
      }
    }).ignore();
    return future;
  }

  Future<Map<String, dynamic>?> _checkForUpdateOnce() async {
    final channel =
        _updateChannel?.call() ??
        (globalState.isPreview ? UpdateChannel.beta : UpdateChannel.stable);
    final releases = channel == UpdateChannel.beta
        ? await Future.wait<Map<String, dynamic>?>([
            latestRelease(),
            previewRelease(),
          ])
        : [await latestRelease(), null];
    final release = releases[0];
    final stable =
        release != null &&
            parsePreviewTag(release['tag_name'] as String) == null
        ? release
        : null;
    final preview = releases[1];
    Map<String, dynamic>? newest = stable;
    if (preview != null &&
        (newest == null ||
            compareReleaseTags(
                  preview['tag_name'] as String,
                  newest['tag_name'] as String,
                ) >
                0)) {
      newest = preview;
    }
    if (newest == null) return null;
    final currentTag = globalState.isPreview
        ? 'v${globalState.packageInfo.version}-preview.${globalState.previewBuild.toString().padLeft(10, '0')}'
        : 'v${globalState.packageInfo.version}';
    return compareReleaseTags(newest['tag_name'] as String, currentTag) > 0
        ? newest
        : null;
  }

  bool _isGithubRateLimited(DioException error) {
    final response = error.response;
    return response?.statusCode == HttpStatus.forbidden &&
        response?.headers.value('x-ratelimit-remaining')?.trim() == '0';
  }

  Map<String, dynamic>? _selectPreviewRelease(
    List<dynamic>? releases,
    String suffix,
  ) {
    if (releases == null) return null;
    Map<String, dynamic>? best;
    PreviewReleaseTag? bestTag;
    for (final raw in releases) {
      if (raw is! Map) continue;
      if (raw['draft'] != false || raw['prerelease'] != true) continue;
      final tag = raw['tag_name'];
      if (tag is! String) continue;
      final parsed = parsePreviewTag(tag);
      if (parsed == null) continue;
      final assets = raw['assets'];
      if (assets is! List) continue;
      final names = {
        for (final asset in assets)
          if (asset is Map && asset['name'] is String) asset['name'] as String,
      };
      if (!names.contains(releaseChecksumsName)) continue;
      if (!names.contains(releaseAssetName(tag, suffix))) continue;
      if (bestTag == null ||
          compareReleaseTags(
                tag,
                'v${bestTag.version}-preview.${bestTag.build}',
              ) >
              0) {
        bestTag = parsed;
        best = {
          'tag_name': tag,
          if (raw['body'] case final String body when body.isNotEmpty)
            'body': body,
        };
      }
    }
    return best;
  }

  /// The newest valid preview shipping this build's package; throws on failure.
  ///
  /// Tries the release mirrors before GitHub, so a shared home IP does not
  /// exhaust the unauthenticated API quota.
  Future<Map<String, dynamic>?> previewRelease() async {
    final suffix = selfUpdateSuffix;
    if (suffix == null) return null;
    for (final host in releaseMirrorHosts) {
      try {
        final response = await dio.get<List<dynamic>>(
          'https://$host/releases.json',
          options: Options(
            responseType: ResponseType.json,
            sendTimeout: const Duration(seconds: 4),
            receiveTimeout: const Duration(seconds: 6),
          ),
        );
        final releases = response.data;
        if (releases == null) {
          throw const FormatException('empty release list');
        }
        return _selectPreviewRelease(releases, suffix);
      } catch (error) {
        commonPrint.log(
          'preview release mirror ($host) failed: ${compactError(error)}',
          logLevel: LogLevel.warning,
        );
      }
    }
    try {
      final response = await dio.get<List<dynamic>>(
        'https://api.github.com/repos/$repository/releases',
        queryParameters: {'per_page': 20},
        options: Options(responseType: ResponseType.json),
      );
      return _selectPreviewRelease(response.data, suffix);
    } on DioException catch (error, stackTrace) {
      if (_isGithubRateLimited(error)) {
        Error.throwWithStackTrace(
          const UpdateRateLimitedException(),
          stackTrace,
        );
      }
      rethrow;
    }
  }

  /// Null without a stable release; tries release mirrors in order before
  /// falling back to GitHub API and page redirect.
  Future<Map<String, dynamic>?> latestRelease() async {
    for (final host in releaseMirrorHosts) {
      try {
        final response = await dio.get<Map<String, dynamic>>(
          'https://$host/latest.json',
          options: Options(
            responseType: ResponseType.json,
            sendTimeout: const Duration(seconds: 4),
            receiveTimeout: const Duration(seconds: 6),
          ),
        );
        final data = response.data;
        final tag = (data?['tag'] ?? data?['tag_name']) as String?;
        if (tag != null && tag.isNotEmpty) {
          return {
            'tag_name': tag,
            if (data?['body'] case final String body when body.isNotEmpty)
              'body': body,
          };
        }
      } catch (error) {
        commonPrint.log(
          'latest release mirror ($host) failed: ${compactError(error)}',
          logLevel: LogLevel.warning,
        );
      }
    }
    var rateLimited = false;
    try {
      final response = await dio.get<Map<String, dynamic>>(
        'https://api.github.com/repos/$repository/releases/latest',
        options: Options(responseType: ResponseType.json),
      );
      return response.data!;
    } on DioException catch (error) {
      if (error.response?.statusCode == HttpStatus.notFound) return null;
      rateLimited = _isGithubRateLimited(error);
      commonPrint.log(
        'latest release API failed: ${compactError(error)}',
        logLevel: LogLevel.warning,
      );
    }
    try {
      final response = await dio.get<void>(
        'https://github.com/$repository/releases/latest',
        options: Options(
          followRedirects: false,
          validateStatus: (status) => status != null && status < 400,
        ),
      );
      final location = response.headers.value(HttpHeaders.locationHeader);
      final segments = Uri.tryParse(location ?? '')?.pathSegments ?? const [];
      if (segments.where((segment) => segment.isNotEmpty).join('/') ==
          '$repository/releases') {
        return null;
      }
      final tagIndex = segments.indexOf('tag') + 1;
      if (tagIndex == 0 || tagIndex >= segments.length) {
        throw FormatException('No release tag in the redirect', location);
      }
      return {'tag_name': segments[tagIndex]};
    } catch (error, stackTrace) {
      if (rateLimited) {
        Error.throwWithStackTrace(
          const UpdateRateLimitedException(),
          stackTrace,
        );
      }
      rethrow;
    }
  }

  Future<String> downloadVerifiedRelease({
    required String tag,
    required String name,
    required String directory,
    ProgressCallback? onReceiveProgress,
    CancelToken? cancelToken,
  }) async {
    Object? lastError;
    StackTrace? lastStack;
    for (final host in releaseMirrorHosts) {
      try {
        return await _downloadVerifiedReleaseFrom(
          host: host,
          tag: tag,
          name: name,
          directory: directory,
          onReceiveProgress: onReceiveProgress,
          cancelToken: cancelToken,
        );
      } catch (error, stackTrace) {
        if (error is DioException && CancelToken.isCancel(error)) {
          rethrow;
        }
        lastError = error;
        lastStack = stackTrace;
        commonPrint.log(
          'release mirror ($host) download failed: ${compactError(error)}',
          logLevel: LogLevel.warning,
        );
      }
    }
    Error.throwWithStackTrace(lastError!, lastStack!);
  }

  Future<String> _downloadVerifiedReleaseFrom({
    required String host,
    required String tag,
    required String name,
    required String directory,
    ProgressCallback? onReceiveProgress,
    CancelToken? cancelToken,
  }) async {
    final sums = await releaseDio.getUri<String>(
      releaseAssetUri(tag, releaseChecksumsName, host: host),
      options: Options(
        responseType: ResponseType.plain,
        sendTimeout: const Duration(seconds: 6),
        receiveTimeout: const Duration(seconds: 10),
      ),
      cancelToken: cancelToken,
    );
    final expected = releaseChecksum(sums.data ?? '', name);
    if (expected == null) {
      throw ReleaseNotVerifiedException(name);
    }
    final path = join(directory, name);
    final uri = releaseAssetUri(tag, name, host: host);
    if (app case final android?) {
      await android.downloadFile(
        uri,
        path,
        title: name,
        onReceiveProgress: onReceiveProgress ?? (_, _) {},
        cancelToken: cancelToken ?? CancelToken(),
      );
    } else {
      await releaseDio.downloadUri(
        uri,
        path,
        onReceiveProgress: onReceiveProgress,
        cancelToken: cancelToken,
      );
    }
    if (await fileSha256(path) != expected) {
      throw ReleaseNotVerifiedException(name);
    }
    return path;
  }
}

final request = Request();

/// Some subscription servers send a gzip or zlib body without saying so in
/// Content-Encoding, which is the only signal dart:io decompresses on.
Uint8List decompressUnlabeled(Uint8List bytes) {
  final codec = switch (bytes) {
    [0x1f, 0x8b, ...] => gzip,
    [0x78, final flags, ...] when (0x78 << 8 | flags) % 31 == 0 => zlib,
    _ => null,
  };
  if (codec == null) {
    return bytes;
  }
  try {
    return Uint8List.fromList(codec.decode(bytes));
  } on FormatException {
    return bytes;
  }
}

/// dart:io turns [Uri.userInfo] into Basic credentials still percent-encoded.
@visibleForTesting
({Uri uri, Map<String, Object> headers}) downloadTarget(String url) {
  final uri = url.webUri ?? Uri.parse(url);
  if (uri.userInfo.isEmpty) {
    return (uri: uri, headers: const {});
  }
  final credentials = uri.userInfo.split(':').map(_decodeUserInfo).join(':');
  return (
    uri: uri.replace(userInfo: ''),
    headers: {
      HttpHeaders.authorizationHeader:
          'Basic ${base64.encode(utf8.encode(credentials))}',
    },
  );
}

String _decodeUserInfo(String value) {
  try {
    return Uri.decodeComponent(value);
  } on ArgumentError {
    return value;
  }
}

String? getFileNameForDisposition(String? disposition) {
  if (disposition == null) return null;
  final parseValue = HeaderValue.parse(disposition);
  final parameters = parseValue.parameters;
  final fileNamePointKey = parameters.keys.firstWhere(
    (key) => key == 'filename*',
    orElse: () => '',
  );
  if (fileNamePointKey.isNotEmpty) {
    final res = parameters[fileNamePointKey]?.split("''") ?? [];
    if (res.length >= 2) {
      return Uri.decodeComponent(res[1]);
    }
  }
  final fileNameKey = parameters.keys.firstWhere(
    (key) => key == 'filename',
    orElse: () => '',
  );
  if (fileNameKey.isEmpty) return null;
  return parameters[fileNameKey];
}
