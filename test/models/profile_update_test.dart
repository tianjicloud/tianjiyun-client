import 'dart:io';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/models/models.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/app_paths.dart';
import '../helpers/preferences.dart';

class _SequenceAdapter implements HttpClientAdapter {
  _SequenceAdapter(this.responses);

  final List<ResponseBody Function(RequestOptions options)> responses;
  final requests = <RequestOptions>[];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    return responses[requests.length - 1](options);
  }

  @override
  void close({bool force = false}) {}
}

Profile _tianjiProfile(int id) => Profile(
  id: id,
  type: ProfileType.url,
  url: 'https://sub1.tianjiyun.org/s/abcdefgh',
  autoUpdateDuration: const Duration(hours: 1),
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory home;

  setUpAll(() async {
    home = Directory.systemTemp.createTempSync('profile-update-test');
    await useAppPaths(home);
  });

  tearDownAll(() {
    if (home.existsSync()) home.deleteSync(recursive: true);
  });

  setUp(() async {
    await mockPreferences();
  });

  test('a 304 keeps the file and updates the metadata and time', () async {
    final profile = _tianjiProfile(41);
    await (await profile.file).writeAsString('original');
    final adapter = _SequenceAdapter([
      (_) => ResponseBody.fromString(
        'replacement',
        200,
        headers: {
          'etag': ['"v1"'],
          'subscription-userinfo': ['upload=1; download=2; total=3'],
        },
      ),
      (_) => ResponseBody.fromString(
        '',
        304,
        headers: {
          'subscription-userinfo': ['upload=4; download=5; total=9'],
        },
      ),
    ]);
    request.clashDioForTesting.httpClientAdapter = adapter;

    final first = await profile.update(validate: (_, _) async => null);
    expect(await (await profile.file).readAsString(), 'replacement');
    expect(first.subscriptionInfo?.total, 3);
    expect(await preferences.getSubscriptionEtag('41'), '"v1"');

    final firstUpdatedAt = first.lastUpdateDate!;
    await Future<void>.delayed(const Duration(milliseconds: 2));
    final second = await first.update(validate: (_, _) async => null);

    expect(await (await profile.file).readAsString(), 'replacement');
    expect(second.subscriptionInfo?.upload, 4);
    expect(second.subscriptionInfo?.total, 9);
    expect(second.lastUpdateDate!.isAfter(firstUpdatedAt), isTrue);
    expect(adapter.requests[1].headers['If-None-Match'], '"v1"');
  });

  test('a validation failure does not store the new ETag', () async {
    final profile = _tianjiProfile(42);
    final adapter = _SequenceAdapter([
      (_) => ResponseBody.fromString(
        'proxies: []',
        200,
        headers: {
          'etag': ['"bad"'],
        },
      ),
    ]);
    request.clashDioForTesting.httpClientAdapter = adapter;

    await expectLater(
      profile.update(validate: (_, _) async => 'invalid config'),
      throwsA(isA<MessageException>()),
    );

    expect(await preferences.getSubscriptionEtag('42'), isNull);
  });

  test('an invalid update interval leaves the stored value alone', () async {
    final profile = _tianjiProfile(43);
    await preferences.saveSubscriptionUpdateIntervalHours('43', 5);
    final adapter = _SequenceAdapter([
      (_) => ResponseBody.fromString(
        'proxies: []',
        200,
        headers: {
          'profile-update-interval': ['49'],
        },
      ),
    ]);
    request.clashDioForTesting.httpClientAdapter = adapter;

    await profile.update(validate: (_, _) async => null);

    expect(await preferences.getSubscriptionUpdateIntervalHours('43'), 5);
  });
}
