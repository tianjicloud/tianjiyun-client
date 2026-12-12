import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:dio/dio.dart';
import 'package:fl_clash/common/app_update.dart';
import 'package:fl_clash/common/constant.dart';
import 'package:fl_clash/common/exception.dart';
import 'package:fl_clash/common/request.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/state.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:package_info_plus/package_info_plus.dart';

class _StalledHttpClient extends Fake implements HttpClient {
  @override
  Duration? connectionTimeout;

  @override
  String Function(Uri url)? findProxy;

  @override
  Future<HttpClientRequest> openUrl(String method, Uri url) =>
      Completer<HttpClientRequest>().future;
}

class _HostAdapter implements HttpClientAdapter {
  _HostAdapter(this.byHost);

  final Map<String, ResponseBody Function()> byHost;
  final List<String> requested = [];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requested.add(options.uri.authority);
    return (byHost[options.uri.authority] ?? byHost[options.uri.host])!();
  }

  @override
  void close({bool force = false}) {}
}

class _PathAdapter implements HttpClientAdapter {
  _PathAdapter(this.byPath);

  final Map<String, ResponseBody Function()> byPath;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    return byPath[options.uri.path]!();
  }

  @override
  void close({bool force = false}) {}
}

class _RecordingAdapter implements HttpClientAdapter {
  RequestOptions? options;

  @override
  Future<ResponseBody> fetch(
    RequestOptions requestOptions,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    options = requestOptions;
    return ResponseBody.fromBytes([1, 2, 3], 200);
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() {
    globalState.appEnv = 'stable';
    globalState.packageInfo = PackageInfo(
      appName: 'TianjiCloud',
      packageName: 'org.tianjiyun.app',
      version: '0.9.100',
      buildNumber: '1',
    );
  });

  test('a stable build ignores a preview release tag', () async {
    final request = Request()
      ..dio.httpClientAdapter = _HostAdapter({
        releaseMirrorHosts.first: () => ResponseBody.fromString(
          '{"tag":"v0.9.200-preview.2026121101"}',
          200,
          headers: {
            Headers.contentTypeHeader: [Headers.jsonContentType],
          },
        ),
      });

    expect(await request.checkForUpdate(), isNull);
  });

  group('preview update channel', () {
    const localSuffix = 'android-arm64-v8a.apk';
    const localAsset = 'TianjiCloud-0.9.103-$localSuffix';

    late String appEnv;
    late int previewBuild;
    late String? Function() suffix;
    late PackageInfo packageInfo;

    setUp(() {
      appEnv = globalState.appEnv;
      previewBuild = globalState.previewBuild;
      packageInfo = globalState.packageInfo;
      suffix = resolveSelfUpdateSuffix;
      globalState.appEnv = 'preview';
      globalState.previewBuild = 2026121101;
      globalState.packageInfo = PackageInfo(
        appName: 'TianjiCloud',
        packageName: 'org.tianjiyun.app',
        version: '0.9.103',
        buildNumber: '1',
      );
      resolveSelfUpdateSuffix = () => localSuffix;
    });

    tearDown(() {
      resolveSelfUpdateSuffix = suffix;
      globalState.appEnv = appEnv;
      globalState.previewBuild = previewBuild;
      globalState.packageInfo = packageInfo;
    });

    Map<String, dynamic> releaseListing({
      required String tag,
      List<String> assets = const [],
      bool draft = false,
      bool prerelease = true,
    }) {
      return {
        'tag_name': tag,
        'draft': draft,
        'prerelease': prerelease,
        'body': 'notes for $tag',
        'assets': [
          for (final name in assets) {'name': name},
        ],
      };
    }

    Request requestListing(
      String body, {
      int status = 200,
      String stableTag = 'v0.9.102',
    }) {
      final request = Request();
      request.dio.httpClientAdapter = _HostAdapter({
        releaseMirrorHosts.first: () => ResponseBody.fromString(
          jsonEncode({'tag': stableTag}),
          200,
          headers: {
            Headers.contentTypeHeader: [Headers.jsonContentType],
          },
        ),
        'api.github.com': () => ResponseBody.fromString(
          body,
          status,
          headers: {
            Headers.contentTypeHeader: [Headers.jsonContentType],
          },
        ),
      });
      return request;
    }

    Request requestWithChannel(
      String body, {
      required UpdateChannel channel,
      String stableTag = 'v0.9.102',
    }) {
      final request = requestListing(body, stableTag: stableTag);
      final container = ProviderContainer();
      addTearDown(container.dispose);
      request.attach(container.read, updateChannel: () => channel);
      return request;
    }

    test('picks the newest preview that ships this build package', () async {
      final request = requestListing(
        jsonEncode([
          releaseListing(
            tag: 'v0.9.103-preview.2026121105',
            assets: [releaseChecksumsName],
          ),
          releaseListing(
            tag: 'v0.9.103-preview.2026121104',
            assets: [releaseChecksumsName, localAsset],
          ),
          releaseListing(
            tag: 'v0.9.103-preview.2026121103',
            assets: [releaseChecksumsName, localAsset],
          ),
        ]),
      );

      final release = await request.previewRelease();

      expect(release?['tag_name'], 'v0.9.103-preview.2026121104');
      expect(release?['body'], 'notes for v0.9.103-preview.2026121104');
    });

    test('ignores drafts, stable tags and malformed preview tags', () async {
      final request = requestListing(
        jsonEncode([
          releaseListing(
            tag: 'v0.9.103-preview.2026121105',
            assets: [releaseChecksumsName, localAsset],
            draft: true,
          ),
          releaseListing(
            tag: 'v0.9.103-preview.2026121106',
            assets: [releaseChecksumsName, localAsset],
            prerelease: false,
          ),
          releaseListing(
            tag: 'v0.9.103',
            assets: [releaseChecksumsName, localAsset],
            prerelease: false,
          ),
          releaseListing(
            tag: 'v0.9.103-preview.20261211',
            assets: [releaseChecksumsName, localAsset],
          ),
          releaseListing(
            tag: 'v0.9.103-preview.2026131101',
            assets: [releaseChecksumsName, localAsset],
          ),
        ]),
      );

      expect(await request.previewRelease(), isNull);
    });

    test('reports an update only above the compiled preview build', () async {
      Future<Map<String, dynamic>?> check(String tag) {
        final request = requestListing(
          jsonEncode([
            releaseListing(
              tag: tag,
              assets: [
                releaseChecksumsName,
                releaseAssetName(tag, localSuffix),
              ],
            ),
          ]),
        );
        return request.checkForUpdate();
      }

      expect((await check('v0.9.103-preview.2026121101'))?['tag_name'], isNull);
      expect((await check('v0.9.103-preview.2026121100'))?['tag_name'], isNull);
      expect(
        (await check('v0.9.103-preview.2026121102'))?['tag_name'],
        'v0.9.103-preview.2026121102',
      );
    });

    test('throws instead of reporting latest when GitHub fails', () async {
      final request = requestListing('', status: 500);

      await expectLater(request.previewRelease(), throwsA(isA<DioException>()));
      await expectLater(request.checkForUpdate(), throwsA(isA<DioException>()));
    });

    test('prefers the release mirror list and leaves GitHub unasked', () async {
      final request = Request();
      final adapter = _HostAdapter({
        releaseMirrorHosts.first: () => ResponseBody.fromString(
          jsonEncode([
            releaseListing(
              tag: 'v0.9.103-preview.2026121102',
              assets: [releaseChecksumsName, localAsset],
            ),
          ]),
          200,
          headers: {
            Headers.contentTypeHeader: [Headers.jsonContentType],
          },
        ),
        'api.github.com': () => ResponseBody.fromString(
          '[]',
          200,
          headers: {
            Headers.contentTypeHeader: [Headers.jsonContentType],
          },
        ),
      });
      request.dio.httpClientAdapter = adapter;

      final release = await request.previewRelease();

      expect(release?['tag_name'], 'v0.9.103-preview.2026121102');
      expect(adapter.requested, isNot(contains('api.github.com')));
    });

    test('falls back to GitHub when every mirror misses', () async {
      final request = Request();
      request.dio.httpClientAdapter = _HostAdapter({
        releaseMirrorHosts.first: () => ResponseBody.fromString('', 404),
        releaseMirrorHosts.last: () => ResponseBody.fromString('', 404),
        'api.github.com': () => ResponseBody.fromString(
          jsonEncode([
            releaseListing(
              tag: 'v0.9.103-preview.2026121102',
              assets: [releaseChecksumsName, localAsset],
            ),
          ]),
          200,
          headers: {
            Headers.contentTypeHeader: [Headers.jsonContentType],
          },
        ),
      });

      expect(
        (await request.previewRelease())?['tag_name'],
        'v0.9.103-preview.2026121102',
      );
    });

    test('falls back to GitHub when a mirror times out', () async {
      final request = Request();
      request.dio.httpClientAdapter = _HostAdapter({
        releaseMirrorHosts.first: () => throw DioException.receiveTimeout(
          timeout: const Duration(seconds: 6),
          requestOptions: RequestOptions(path: '/releases.json'),
        ),
        releaseMirrorHosts.last: () => ResponseBody.fromString('', 404),
        'api.github.com': () => ResponseBody.fromString(
          jsonEncode([
            releaseListing(
              tag: 'v0.9.103-preview.2026121102',
              assets: [releaseChecksumsName, localAsset],
            ),
          ]),
          200,
          headers: {
            Headers.contentTypeHeader: [Headers.jsonContentType],
          },
        ),
      });

      expect(
        (await request.previewRelease())?['tag_name'],
        'v0.9.103-preview.2026121102',
      );
    });

    test('asks the user to retry later when GitHub rate-limits', () async {
      final request = Request();
      request.dio.httpClientAdapter = _HostAdapter({
        releaseMirrorHosts.first: () => ResponseBody.fromString('', 404),
        releaseMirrorHosts.last: () => ResponseBody.fromString('', 404),
        'api.github.com': () => ResponseBody.fromString(
          '{"message":"API rate limit exceeded"}',
          403,
          headers: {
            Headers.contentTypeHeader: [Headers.jsonContentType],
            'x-ratelimit-remaining': ['0'],
          },
        ),
      });

      await expectLater(
        request.previewRelease(),
        throwsA(isA<UpdateRateLimitedException>()),
      );
    });

    test('leaves an ordinary GitHub 403 unchanged', () async {
      final request = Request();
      request.dio.httpClientAdapter = _HostAdapter({
        releaseMirrorHosts.first: () => ResponseBody.fromString('', 404),
        releaseMirrorHosts.last: () => ResponseBody.fromString('', 404),
        'api.github.com': () => ResponseBody.fromString('{}', 403),
      });

      await expectLater(
        request.previewRelease(),
        throwsA(
          isA<DioException>().having(
            (error) => error.response?.statusCode,
            'statusCode',
            403,
          ),
        ),
      );
    });

    test('beta channel also offers a newer stable release', () async {
      final request = Request();
      request.dio.httpClientAdapter = _HostAdapter({
        'api.github.com': () => ResponseBody.fromString(
          '[]',
          200,
          headers: {
            Headers.contentTypeHeader: [Headers.jsonContentType],
          },
        ),
        releaseMirrorHosts.first: () => ResponseBody.fromString(
          '{"tag":"v0.9.200"}',
          200,
          headers: {
            Headers.contentTypeHeader: [Headers.jsonContentType],
          },
        ),
      });

      expect(await request.previewRelease(), isNull);
      expect((await request.checkForUpdate())?['tag_name'], 'v0.9.200');
    });

    test('compares semantic version before preview build number', () async {
      final request = requestWithChannel(
        jsonEncode([
          releaseListing(
            tag: 'v0.9.104-preview.2026121199',
            assets: [
              releaseChecksumsName,
              releaseAssetName('v0.9.104-preview.2026121199', localSuffix),
            ],
          ),
        ]),
        channel: UpdateChannel.beta,
        stableTag: 'v0.9.105',
      );

      expect((await request.checkForUpdate())?['tag_name'], 'v0.9.105');
    });

    test('same version stable release outranks every preview build', () async {
      final request = requestWithChannel(
        jsonEncode([
          releaseListing(
            tag: 'v0.9.103-preview.2026121199',
            assets: [releaseChecksumsName, localAsset],
          ),
        ]),
        channel: UpdateChannel.beta,
        stableTag: 'v0.9.103',
      );

      expect((await request.checkForUpdate())?['tag_name'], 'v0.9.103');
    });

    test('stable channel never checks beta previews', () async {
      final request = requestWithChannel(
        jsonEncode([
          releaseListing(
            tag: 'v0.9.104-preview.2026121102',
            assets: [
              releaseChecksumsName,
              releaseAssetName('v0.9.104-preview.2026121102', localSuffix),
            ],
          ),
        ]),
        channel: UpdateChannel.stable,
        stableTag: 'v0.9.103',
      );

      expect((await request.checkForUpdate())?['tag_name'], 'v0.9.103');
    });

    test(
      'stable channel waits for stable promotion before leaving preview',
      () async {
        final sameVersion = requestWithChannel(
          '[]',
          channel: UpdateChannel.stable,
          stableTag: 'v0.9.103',
        );
        final older = requestWithChannel(
          '[]',
          channel: UpdateChannel.stable,
          stableTag: 'v0.9.102',
        );

        expect((await sameVersion.checkForUpdate())?['tag_name'], 'v0.9.103');
        expect(await older.checkForUpdate(), isNull);
      },
    );

    test(
      'beta channel picks a newer preview over an older stable release',
      () async {
        final request = requestWithChannel(
          jsonEncode([
            releaseListing(
              tag: 'v0.9.104-preview.2026121102',
              assets: [
                releaseChecksumsName,
                releaseAssetName('v0.9.104-preview.2026121102', localSuffix),
              ],
            ),
          ]),
          channel: UpdateChannel.beta,
          stableTag: 'v0.9.103',
        );

        expect(
          (await request.checkForUpdate())?['tag_name'],
          'v0.9.104-preview.2026121102',
        );
      },
    );

    test('beta channel offers previews to a stable installation', () async {
      globalState.appEnv = 'stable';
      final request = requestWithChannel(
        jsonEncode([
          releaseListing(
            tag: 'v0.9.104-preview.2026121102',
            assets: [
              releaseChecksumsName,
              releaseAssetName('v0.9.104-preview.2026121102', localSuffix),
            ],
          ),
        ]),
        channel: UpdateChannel.beta,
        stableTag: 'v0.9.103',
      );

      final release = await request.checkForUpdate();
      globalState.appEnv = 'preview';
      expect(release?['tag_name'], 'v0.9.104-preview.2026121102');
    });
  });

  test('getTextResponseForUrl propagates the typed DioException', () async {
    // flutter_test's mocked HttpClient answers every request with HTTP 400,
    // which Dio surfaces as a badResponse DioException.
    await expectLater(
      request.getTextResponseForUrl('http://127.0.0.1/anything'),
      throwsA(
        isA<DioException>().having(
          (e) => e.type,
          'type',
          DioExceptionType.badResponse,
        ),
      ),
    );
  });

  test('getFileResponseForUrl propagates the typed DioException', () async {
    await expectLater(
      request.getFileResponseForUrl('http://127.0.0.1/anything'),
      throwsA(
        isA<DioException>().having(
          (e) => e.type,
          'type',
          DioExceptionType.badResponse,
        ),
      ),
    );
  });

  test(
    'getFileResponseForUrl sends the selected subscription User-Agent',
    () async {
      final request = Request();
      final adapter = _RecordingAdapter();
      request.clashDioForTesting.httpClientAdapter = adapter;

      await request.getFileResponseForUrl(
        'https://example.com/sub',
        userAgent: 'mihomo/1.19.28',
      );

      expect(adapter.options?.headers['User-Agent'], 'mihomo/1.19.28');
    },
  );

  group('latestRelease', () {
    Request requestAnswering(Map<String, ResponseBody Function()> byHost) {
      return Request()..dio.httpClientAdapter = _HostAdapter(byHost);
    }

    test('prefers the primary release mirror when available', () async {
      final request = requestAnswering({
        releaseMirrorHosts.first: () => ResponseBody.fromString(
          '{"version":"1.2.6","tag":"v1.2.6"}',
          200,
          headers: {
            Headers.contentTypeHeader: [Headers.jsonContentType],
          },
        ),
        releaseMirrorHosts.last: () => ResponseBody.fromString(
          '{"version":"1.2.5","tag":"v1.2.5"}',
          200,
          headers: {
            Headers.contentTypeHeader: [Headers.jsonContentType],
          },
        ),
      });

      expect(await request.latestRelease(), {'tag_name': 'v1.2.6'});
    });

    test('falls back to the secondary mirror when primary fails', () async {
      final request = requestAnswering({
        releaseMirrorHosts.first: () => ResponseBody.fromString('', 503),
        releaseMirrorHosts.last: () => ResponseBody.fromString(
          '{"version":"1.2.5","tag":"v1.2.5"}',
          200,
          headers: {
            Headers.contentTypeHeader: [Headers.jsonContentType],
          },
        ),
      });

      expect(await request.latestRelease(), {'tag_name': 'v1.2.5'});
    });

    test('reads the release from the API', () async {
      final request = requestAnswering({
        'api.github.com': () => ResponseBody.fromString(
          '{"tag_name":"v1.2.3","body":"notes"}',
          200,
          headers: {
            Headers.contentTypeHeader: [Headers.jsonContentType],
          },
        ),
      });

      expect(await request.latestRelease(), {
        'tag_name': 'v1.2.3',
        'body': 'notes',
      });
    });

    test(
      'falls back to the release page when the API is rate limited',
      () async {
        final request = requestAnswering({
          'api.github.com': () => ResponseBody.fromString('{}', 403),
          'github.com': () => ResponseBody.fromString(
            '',
            302,
            headers: {
              HttpHeaders.locationHeader: [
                'https://github.com/owner/repo/releases/tag/v1.2.4',
              ],
            },
          ),
        });

        expect(await request.latestRelease(), {'tag_name': 'v1.2.4'});
      },
    );

    test('reports a rate limit when the page fallback fails too', () async {
      final request = requestAnswering({
        'api.github.com': () => ResponseBody.fromString(
          '{}',
          403,
          headers: {
            'x-ratelimit-remaining': ['0'],
          },
        ),
        'github.com': () => ResponseBody.fromString('', 503),
      });

      await expectLater(
        request.latestRelease(),
        throwsA(isA<UpdateRateLimitedException>()),
      );
    });

    test('reports no update when there is no stable release', () async {
      final request = requestAnswering({
        'api.github.com': () => ResponseBody.fromString('{}', 404),
      });

      expect(await request.latestRelease(), isNull);
      expect(await request.checkForUpdate(), isNull);
    });

    for (final location in [
      'https://github.com/$repository/releases',
      '/$repository/releases/',
    ]) {
      test('accepts the release-list redirect $location', () async {
        final request = requestAnswering({
          'api.github.com': () => ResponseBody.fromString('{}', 403),
          'github.com': () => ResponseBody.fromString(
            '',
            302,
            headers: {
              HttpHeaders.locationHeader: [location],
            },
          ),
        });

        expect(await request.latestRelease(), isNull);
        expect(await request.checkForUpdate(), isNull);
      });
    }

    test('still rejects an unexpected redirect', () async {
      final request = requestAnswering({
        'api.github.com': () => ResponseBody.fromString('{}', 403),
        'github.com': () => ResponseBody.fromString(
          '',
          302,
          headers: {
            HttpHeaders.locationHeader: ['https://github.com/login'],
          },
        ),
      });

      await expectLater(request.latestRelease(), throwsFormatException);
    });

    test('fails instead of answering when neither endpoint does', () async {
      final request = requestAnswering({
        'api.github.com': () => ResponseBody.fromString('{}', 403),
        'github.com': () => ResponseBody.fromString('', 503),
      });

      await expectLater(request.latestRelease(), throwsA(isA<DioException>()));
    });
  });

  group('downloadVerifiedRelease', () {
    const name = 'FlClash-1.2.3-android-arm64-v8a.apk';
    final package = utf8.encode('package');
    final digest = sha256.convert(package).toString();
    late Directory directory;

    setUp(() async {
      directory = await Directory.systemTemp.createTemp('release');
    });

    tearDown(() => directory.delete(recursive: true));

    Request requestServing(String sums, List<int> asset) {
      return Request()
        ..releaseDio.httpClientAdapter = _PathAdapter({
          '/v/v1.2.3/SHA256SUMS': () => ResponseBody.fromString(sums, 200),
          '/v/v1.2.3/$name': () => ResponseBody.fromBytes(asset, 200),
        });
    }

    Future<String> download(Request request) {
      return request.downloadVerifiedRelease(
        tag: 'v1.2.3',
        name: name,
        directory: directory.path,
      );
    }

    test('keeps a file matching the published digest', () async {
      final request = requestServing('$digest  ./$name\n', package);

      final path = await download(request);

      expect(await File(path).readAsBytes(), package);
    });

    test('refuses a file that does not match', () async {
      final request = requestServing('$digest  ./$name\n', utf8.encode('x'));

      await expectLater(
        download(request),
        throwsA(isA<ReleaseNotVerifiedException>()),
      );
    });

    test('refuses an asset the listing does not name', () async {
      final request = requestServing('$digest  ./other.apk\n', package);

      await expectLater(
        download(request),
        throwsA(isA<ReleaseNotVerifiedException>()),
      );
      expect(directory.listSync(), isEmpty);
    });
  });

  group('downloadTarget', () {
    test('sends a URL without credentials unchanged', () {
      final target = downloadTarget('https://example.com/a.yaml?x=1');

      expect(target.uri.toString(), 'https://example.com/a.yaml?x=1');
      expect(target.headers, isEmpty);
    });

    test('moves decoded credentials into the Authorization header', () {
      for (final url in [
        'https://me@mail.com:p:w@dav.example.com/dav/a.yaml',
        'https://me%40mail.com:p%3Aw@dav.example.com/dav/a.yaml',
      ]) {
        final target = downloadTarget(url);

        expect(target.uri.toString(), 'https://dav.example.com/dav/a.yaml');
        expect(
          target.headers[HttpHeaders.authorizationHeader],
          'Basic ${base64.encode(utf8.encode('me@mail.com:p:w'))}',
        );
      }
    });
  });

  group('decompressUnlabeled', () {
    final yaml = utf8.encode('proxies: []\n');

    test('inflates a gzip or zlib body that arrived unlabeled', () {
      for (final codec in [gzip, zlib]) {
        final body = Uint8List.fromList(codec.encode(yaml));

        expect(decompressUnlabeled(body), yaml);
      }
    });

    test('leaves a plain body untouched', () {
      final body = Uint8List.fromList(yaml);

      expect(decompressUnlabeled(body), same(body));
    });

    test('keeps a body that only starts like gzip', () {
      final body = Uint8List.fromList([0x1f, 0x8b, 1, 2, 3]);

      expect(decompressUnlabeled(body), same(body));
    });
  });

  testWidgets('a stalled connection fails at the connect timeout', (
    tester,
  ) async {
    late final Future<Response<String>> pending;
    HttpOverrides.runZoned(() {
      pending = Request().getTextResponseForUrl('http://127.0.0.1/stalled');
    }, createHttpClient: (_) => _StalledHttpClient());
    var settled = false;
    final outcome = expectLater(
      pending.whenComplete(() => settled = true),
      throwsA(
        isA<DioException>().having(
          (e) => e.type,
          'type',
          DioExceptionType.connectionTimeout,
        ),
      ),
    );

    await tester.pump(const Duration(seconds: 7));
    expect(settled, isFalse);
    await tester.pump(const Duration(seconds: 1));
    await outcome;
  });
}
