import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:fl_clash/common/request.dart';
import 'package:fl_clash/common/subscription_hosts.dart';
import 'package:fl_clash/core/traffic/auth.dart';
import 'package:fl_clash/common/exception.dart';
import 'package:flutter_test/flutter_test.dart';

class _ScriptedAdapter implements HttpClientAdapter {
  _ScriptedAdapter(this.handler);

  final Future<ResponseBody> Function(RequestOptions options) handler;
  final requests = <RequestOptions>[];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) {
    requests.add(options);
    return handler(options);
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  tearDown(() {
    remoteSubscriptionHosts = null;
    applyTianjiSubscriptionEntries(null);
  });

  group('parseProfileUpdateInterval', () {
    test('accepts the 1 to 48 hour range', () {
      expect(parseProfileUpdateInterval('1'), 1);
      expect(parseProfileUpdateInterval('48'), 48);
    });

    test('ignores out of range and non-numeric values', () {
      expect(parseProfileUpdateInterval('0'), isNull);
      expect(parseProfileUpdateInterval('49'), isNull);
      expect(parseProfileUpdateInterval('abc'), isNull);
      expect(parseProfileUpdateInterval(null), isNull);
    });
  });

  group('isTianjiSubscriptionHost', () {
    test('recognizes the IP subscription host without its port', () {
      expect(isTianjiSubscriptionHost('216.195.196.25'), isTrue);
      expect(isTianjiSubscriptionHost('216.195.196.25:2053'), isTrue);
      expect(isTianjiSubscriptionHost('s.divinations.top'), isTrue);
      expect(isTianjiSubscriptionHost('216.195.196.26'), isFalse);
    });
  });

  group('subscriptionHostCandidates', () {
    test('puts the current host first and drops repeats', () {
      final hosts = subscriptionHostCandidates(
        Uri.parse('https://sub1.tianjiyun.org/s/abcdefgh'),
      );

      expect(hosts.first, 'sub1.tianjiyun.org');
      expect(hosts.where((host) => host == 'sub1.tianjiyun.org'), hasLength(1));
      expect(hosts, contains('bslvn.divinations.top'));
    });

    test('never adds the IP-only origin as a fallback host', () {
      final hosts = subscriptionHostCandidates(
        Uri.parse('https://sub1.tianjiyun.org/s/abcdefgh'),
      );

      expect(hosts, isNot(contains('216.195.196.25')));
      expect(hosts, isNot(contains('216.195.196.25:2053')));
    });

    test('uses the injected remote list when it is not empty', () {
      remoteSubscriptionHosts = () => ['custom.example'];

      final hosts = subscriptionHostCandidates(
        Uri.parse('https://sub1.tianjiyun.org/s/abcdefgh'),
      );

      expect(hosts, ['sub1.tianjiyun.org', 'custom.example']);
    });
  });

  group('fetchSubscription', () {
    Request requestWith(_ScriptedAdapter adapter) {
      return Request()..clashDioForTesting.httpClientAdapter = adapter;
    }

    test('falls back to the next host on a timeout', () async {
      final adapter = _ScriptedAdapter((options) async {
        if (options.uri.host == 'sub1.tianjiyun.org') {
          throw DioException(
            requestOptions: options,
            type: DioExceptionType.receiveTimeout,
          );
        }
        return ResponseBody.fromString('ok', 200);
      });
      final url = Uri.parse('https://sub1.tianjiyun.org/s/abcdefgh?plan=pro');

      final result = await fetchSubscription(
        request: requestWith(adapter),
        url: url,
      );

      expect(result.switched, isTrue);
      expect(result.response.statusCode, 200);
      expect(adapter.requests, hasLength(2));
      expect(adapter.requests[1].uri.host, 'bslvn.divinations.top');
      expect(adapter.requests[1].uri.path, url.path);
      expect(adapter.requests[1].uri.query, url.query);
    });

    test('drops the IP entry port when falling back to a domain', () async {
      final adapter = _ScriptedAdapter((options) async {
        if (options.uri.host == '216.195.196.25') {
          throw DioException(
            requestOptions: options,
            type: DioExceptionType.connectionTimeout,
          );
        }
        return ResponseBody.fromString('ok', 200);
      });

      final result = await fetchSubscription(
        request: requestWith(adapter),
        url: Uri.parse('https://216.195.196.25:2053/s/abcdefgh'),
      );

      expect(result.switched, isTrue);
      expect(adapter.requests[0].uri.port, 2053);
      expect(adapter.requests[1].uri.host, isNot('216.195.196.25'));
      expect(adapter.requests[1].uri.port, 443);
    });

    test('does not switch hosts on a 404', () async {
      final adapter = _ScriptedAdapter(
        (options) async => ResponseBody.fromString('missing', 404),
      );

      await expectLater(
        fetchSubscription(
          request: requestWith(adapter),
          url: Uri.parse('https://sub1.tianjiyun.org/s/abcdefgh'),
        ),
        throwsA(
          isA<DioException>().having(
            (error) => error.response?.statusCode,
            'status',
            404,
          ),
        ),
      );
      expect(adapter.requests, hasLength(1));
    });

    test('sends the stored ETag as If-None-Match', () async {
      final adapter = _ScriptedAdapter(
        (options) async => ResponseBody.fromString('', 304),
      );

      await fetchSubscription(
        request: requestWith(adapter),
        url: Uri.parse('https://sub1.tianjiyun.org/s/abcdefgh'),
        etag: '"v1"',
      );

      expect(adapter.requests.single.headers['If-None-Match'], '"v1"');
    });
  });

  group('racing entries', () {
    Request requestWith(_ScriptedAdapter adapter) {
      return Request()..clashDioForTesting.httpClientAdapter = adapter;
    }

    test('the second entry wins and reports the origin', () async {
      final adapter = _ScriptedAdapter((options) async {
        if (options.uri.host == 'sub1.tianjiyun.org') {
          throw DioException(
            requestOptions: options,
            type: DioExceptionType.receiveTimeout,
          );
        }
        return ResponseBody.fromString('ok', 200);
      });

      final result = await fetchSubscription(
        request: requestWith(adapter),
        url: Uri.parse('https://sub1.tianjiyun.org/s/abcdefgh?plan=pro'),
      );

      expect(result.switched, isTrue);
      expect(result.origin.host, 'bslvn.divinations.top');
    });

    test('a stored preferred origin is raced second', () async {
      final candidates = subscriptionFetchCandidates(
        Uri.parse('https://sub1.tianjiyun.org/s/abcdefgh'),
        preferredOrigin: 'https://s.divinations.top',
      );

      expect(candidates[1].host, 's.divinations.top');
      expect(candidates[1].path, '/s/abcdefgh');
    });

    test('falling back from an IP origin uses port 443', () async {
      final candidates = subscriptionFetchCandidates(
        Uri.parse('https://216.195.196.25:2053/s/abcdefgh'),
        preferredOrigin: 'https://216.195.196.25:2053',
      );

      final domain = candidates.firstWhere(
        (uri) => uri.host != '216.195.196.25',
      );
      expect(domain.port, 443);
      expect(domain.hasPort, isFalse);
      expect(domain.path, '/s/abcdefgh');
    });

    test('every entry failing throws SubscriptionAllEntriesFailed', () async {
      remoteSubscriptionHosts = () => ['only.example'];
      final adapter = _ScriptedAdapter(
        (options) async => throw DioException(
          requestOptions: options,
          type: DioExceptionType.connectionTimeout,
        ),
      );

      await expectLater(
        fetchSubscription(
          request: requestWith(adapter),
          url: Uri.parse('https://sub1.tianjiyun.org/s/abcdefgh'),
        ),
        throwsA(isA<SubscriptionAllEntriesFailed>()),
      );
      expect(adapter.requests, hasLength(2));
    });
  });
}
