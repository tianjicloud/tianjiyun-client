import 'dart:convert';
import 'dart:io';

import 'package:fl_clash/core/backup/cloud_backup.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/models/models.dart';
import 'package:flutter_test/flutter_test.dart';

typedef _MockHandler =
    Future<CloudBackupHttpResponse> Function(
      String method,
      Uri endpoint,
      String authorization,
      List<int>? body,
    );

class _FakeTransport implements CloudBackupTransport {
  _FakeTransport(this.handler);

  final _MockHandler handler;

  @override
  Future<CloudBackupHttpResponse> send({
    required String method,
    required Uri endpoint,
    required String authorization,
    List<int>? body,
    required Duration timeout,
  }) => handler(method, endpoint, authorization, body);
}

void main() {
  final primaryOrigin = Uri.parse('https://bslvn.divinations.top');

  test('cloud backup includes the selected update channel', () {
    final data = buildCloudBackupData(
      appSetting: const AppSettingProps(updateChannel: UpdateChannel.beta),
      clashConfig: const PatchClashConfig(),
      networkSetting: const NetworkProps(),
      vpnSetting: const VpnProps(),
      themeSetting: const ThemeProps(),
    );

    expect(
      (data['app_setting']! as Map<String, Object?>)['updateChannel'],
      'beta',
    );
  });

  test('GET 200 parses snapshot and GET 404 returns null', () async {
    var status = HttpStatus.ok;
    final client = CloudBackupClient(
      transport: _FakeTransport((method, endpoint, auth, body) async {
        expect(method, 'GET');
        expect(endpoint.path, cloudBackupPath);
        expect(auth, 'Bearer sess-1');
        if (status == HttpStatus.notFound) {
          return const CloudBackupHttpResponse(
            statusCode: HttpStatus.notFound,
            body: '',
          );
        }
        return CloudBackupHttpResponse(
          statusCode: HttpStatus.ok,
          body: json.encode({
            'schema': 1,
            'revision': 7,
            'updated_at': 1765152000,
            'platform': 'android',
            'app_version': '0.9.5',
            'data': {
              'custom_rules': ['DOMAIN-SUFFIX,example.org,DIRECT'],
            },
          }),
        );
      }),
    );

    final snapshot = await client.fetch(
      primaryOrigin: primaryOrigin,
      authorization: (_) async => 'Bearer sess-1',
      invalidate: (_) {},
      hostCandidates: const ['bslvn.divinations.top'],
    );
    expect(snapshot, isNotNull);
    expect(snapshot!.revision, 7);
    expect(snapshot.platform, 'android');
    expect(snapshot.appVersion, '0.9.5');
    expect(snapshot.data['custom_rules'], ['DOMAIN-SUFFIX,example.org,DIRECT']);

    status = HttpStatus.notFound;
    final empty = await client.fetch(
      primaryOrigin: primaryOrigin,
      authorization: (_) async => 'Bearer sess-1',
      invalidate: (_) {},
      hostCandidates: const ['bslvn.divinations.top'],
    );
    expect(empty, isNull);
  });

  test('PUT 200 uploads backup and parses new revision', () async {
    Map<String, dynamic>? captured;
    final client = CloudBackupClient(
      transport: _FakeTransport((method, endpoint, auth, body) async {
        expect(method, 'PUT');
        expect(auth, 'Bearer sess-ok');
        captured = json.decode(utf8.decode(body!)) as Map<String, dynamic>;
        return CloudBackupHttpResponse(
          statusCode: HttpStatus.ok,
          body: json.encode({'revision': 3, 'updated_at': 1765152600}),
        );
      }),
    );

    final result = await client.upload(
      primaryOrigin: primaryOrigin,
      authorization: (_) async => 'Bearer sess-ok',
      invalidate: (_) {},
      baseRevision: 2,
      platform: 'linux',
      appVersion: '0.9.5',
      data: const {
        'custom_rules': ['DOMAIN,a.test,PROXY'],
      },
      hostCandidates: const ['bslvn.divinations.top'],
    );

    expect(result.revision, 3);
    expect(captured?['schema'], 1);
    expect(captured?['base_revision'], 2);
    expect(captured?['platform'], 'linux');
    expect(captured?['app_version'], '0.9.5');
  });

  test(
    'PUT 409 throws CloudBackupConflictException with server revision',
    () async {
      final client = CloudBackupClient(
        transport: _FakeTransport((method, endpoint, auth, body) async {
          return CloudBackupHttpResponse(
            statusCode: HttpStatus.conflict,
            body: json.encode({'revision': 9}),
          );
        }),
      );

      await expectLater(
        client.upload(
          primaryOrigin: primaryOrigin,
          authorization: (_) async => 'Bearer sess-ok',
          invalidate: (_) {},
          baseRevision: 4,
          platform: 'windows',
          appVersion: '0.9.5',
          data: const {'custom_rules': []},
          hostCandidates: const ['bslvn.divinations.top'],
        ),
        throwsA(
          isA<CloudBackupConflictException>().having(
            (e) => e.currentRevision,
            'currentRevision',
            9,
          ),
        ),
      );
    },
  );

  test(
    'PUT rejects payloads over 256 KiB locally and handles server 413',
    () async {
      var networkCalled = false;
      final client = CloudBackupClient(
        transport: _FakeTransport((method, endpoint, auth, body) async {
          networkCalled = true;
          return const CloudBackupHttpResponse(
            statusCode: HttpStatus.requestEntityTooLarge,
            body: '',
          );
        }),
      );

      final oversized = {'blob': 'a' * (maxCloudBackupBytes + 1024)};
      await expectLater(
        client.upload(
          primaryOrigin: primaryOrigin,
          authorization: (_) async => 'Bearer sess-ok',
          invalidate: (_) {},
          baseRevision: 0,
          platform: 'linux',
          appVersion: '0.9.5',
          data: oversized,
          hostCandidates: const ['bslvn.divinations.top'],
        ),
        throwsA(isA<CloudBackupTooLargeException>()),
      );
      expect(networkCalled, isFalse);

      await expectLater(
        client.upload(
          primaryOrigin: primaryOrigin,
          authorization: (_) async => 'Bearer sess-ok',
          invalidate: (_) {},
          baseRevision: 0,
          platform: 'linux',
          appVersion: '0.9.5',
          data: const {'custom_rules': []},
          hostCandidates: const ['bslvn.divinations.top'],
        ),
        throwsA(isA<CloudBackupTooLargeException>()),
      );
      expect(networkCalled, isTrue);
    },
  );

  test(
    '401 invalidates session and retries once with refreshed bearer token',
    () async {
      var tokenVersion = 1;
      var invalidated = 0;
      final seenAuths = <String>[];

      final client = CloudBackupClient(
        transport: _FakeTransport((method, endpoint, auth, body) async {
          seenAuths.add(auth);
          if (auth == 'Bearer sess-1') {
            return const CloudBackupHttpResponse(
              statusCode: HttpStatus.unauthorized,
              body: '',
            );
          }
          return CloudBackupHttpResponse(
            statusCode: HttpStatus.ok,
            body: json.encode({'revision': 5, 'updated_at': 1765153000}),
          );
        }),
      );

      final res = await client.upload(
        primaryOrigin: primaryOrigin,
        authorization: (_) async => 'Bearer sess-$tokenVersion',
        invalidate: (_) {
          invalidated++;
          tokenVersion = 2;
        },
        baseRevision: 4,
        platform: 'android',
        appVersion: '0.9.5',
        data: const {'custom_rules': []},
        hostCandidates: const ['bslvn.divinations.top'],
      );

      expect(res.revision, 5);
      expect(invalidated, 1);
      expect(seenAuths, ['Bearer sess-1', 'Bearer sess-2']);
    },
  );

  test(
    'fails over to backup host on socket error and surfaces offline error',
    () async {
      final hostsTried = <String>[];
      final client = CloudBackupClient(
        transport: _FakeTransport((method, endpoint, auth, body) async {
          hostsTried.add(endpoint.host);
          if (endpoint.host == 'bslvn.divinations.top') {
            throw const SocketException('network unreachable');
          }
          return const CloudBackupHttpResponse(
            statusCode: HttpStatus.notFound,
            body: '',
          );
        }),
      );

      final res = await client.fetch(
        primaryOrigin: primaryOrigin,
        authorization: (_) async => 'Bearer sess-1',
        invalidate: (_) {},
        hostCandidates: const [
          'bslvn.divinations.top',
          'vn3kq.divinations.top',
        ],
      );
      expect(res, isNull);
      expect(hostsTried, ['bslvn.divinations.top', 'vn3kq.divinations.top']);

      final offlineClient = CloudBackupClient(
        transport: _FakeTransport((_, _, _, _) async {
          throw const SocketException('offline');
        }),
      );
      await expectLater(
        offlineClient.fetch(
          primaryOrigin: primaryOrigin,
          authorization: (_) async => 'Bearer sess-1',
          invalidate: (_) {},
          hostCandidates: const ['bslvn.divinations.top'],
        ),
        throwsA(isA<SocketException>()),
      );
    },
  );

  test(
    'buildCloudBackupData excludes subscription URLs, tokens, and secrets',
    () {
      const subToken = 'secretSubToken998877';
      final profile =
          Profile.normal(
            label: 'Tianji',
            url: 'https://bslvn.divinations.top/s/$subToken',
          ).copyWith(
            selectedMap: const {'Auto': 'JP-01'},
            currentGroupName: 'Auto',
            ageSecretKey: 'AGE-SECRET-KEY-1TEST',
          );

      final data = buildCloudBackupData(
        appSetting: const AppSettingProps(),
        clashConfig: const PatchClashConfig().copyWith(
          secret: 'ctrl-secret-123',
        ),
        networkSetting: const NetworkProps().copyWith(
          tunAuthorizationDeclined: true,
          authentication: const AuthenticationProps(
            enable: true,
            username: 'u',
            password: 'p-secret',
          ),
        ),
        vpnSetting: const VpnProps(),
        themeSetting: const ThemeProps(),
        tianjiProfile: profile,
        customRules: const ['DOMAIN-SUFFIX,openai.com,PROXY'],
      );

      final encoded = json.encode(data);
      expect(encoded, isNot(contains(subToken)));
      expect(encoded, isNot(contains('/s/')));
      expect(encoded, isNot(contains('ctrl-secret-123')));
      expect(encoded, isNot(contains('tunAuthorizationDeclined')));
      expect(encoded, isNot(contains('p-secret')));
      expect(encoded, isNot(contains('AGE-SECRET-KEY')));
      expect(encoded, contains('JP-01'));
      expect(encoded, contains('DOMAIN-SUFFIX,openai.com,PROXY'));
      expect(encoded, contains('https://doh.pub/dns-query'));

      expect(
        () => assertNoBackupSecrets({
          'clash_config': {
            'dns': {
              'nameserver': ['https://bslvn.divinations.top/s/$subToken'],
            },
          },
        }),
        throwsA(isA<CloudBackupException>()),
      );

      expect(
        () => assertNoBackupSecrets({
          'leak': 'https://bslvn.divinations.top/s/$subToken',
        }),
        throwsA(isA<CloudBackupException>()),
      );
      expect(
        () => assertNoBackupSecrets({'subscription_token': subToken}),
        throwsA(isA<CloudBackupException>()),
      );
    },
  );

  test('cloud backup replaces a custom background with a built-in preset', () {
    final data = buildCloudBackupData(
      appSetting: const AppSettingProps(),
      clashConfig: const PatchClashConfig(),
      networkSetting: const NetworkProps(),
      vpnSetting: const VpnProps(),
      themeSetting: const ThemeProps(
        background: 'custom',
        customBackgroundId: 'private-active-image',
        savedThemes: [
          SavedThemeProps(
            id: 'look-1',
            name: 'My look',
            background: 'custom',
            customBackgroundId: 'private-image-id',
          ),
        ],
      ),
    );

    final theme = data['theme_setting'] as Map<String, Object?>;
    expect(theme['background'], 'solid');
    expect(theme['customBackgroundId'], isNull);
    final saved = (theme['savedThemes'] as List).single as Map<String, Object?>;
    expect(saved['background'], 'solid');
    expect(saved['customBackgroundId'], isNull);
    expect(json.encode(data), isNot(contains('customThemeBackground')));
    expect(json.encode(data), isNot(contains('private-image-id')));
    expect(json.encode(data), isNot(contains('private-active-image')));
  });
}
