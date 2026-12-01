import 'package:fl_clash/core/traffic/auth.dart';
import 'package:flutter_test/flutter_test.dart';

const _installation = '0123456789abcdef0123456789abcdef';
const _scope = '0123456789abcdef01234567';

final _now = DateTime.utc(2026, 11, 7, 12);

class _SessionTransport implements TrafficSessionTransport {
  var calls = 0;

  @override
  Future<TrafficSession> exchange({
    required Uri endpoint,
    required String subscriptionToken,
    required String installationId,
    required String scopeKey,
    required Duration timeout,
  }) async {
    calls++;
    return TrafficSession(
      token: 'session-$calls',
      expiresAt: _now.add(const Duration(minutes: 15)),
    );
  }
}

TianjiTrafficProfile _profile() => TianjiTrafficProfile.resolve(
  profileId: '42',
  url: 'https://sub1.tianjiyun.org/s/abcdefgh12345678',
)!;

void main() {
  test('the config endpoint shares the report session cache', () async {
    final profile = _profile();
    final transport = _SessionTransport();
    final authenticator = TianjiTrafficAuthenticator(
      profile: profile,
      transport: transport,
      cache: TrafficSessionCache(),
      clock: () => _now,
    );
    final configEndpoint = profile.origin.replace(
      path: '/s/tianji-client/config',
    );

    final config = await authenticator.authorizationForEndpoint(
      configEndpoint,
      installationId: _installation,
      scopeKey: _scope,
    );
    expect(config, 'Bearer session-1');
    expect(transport.calls, 1);

    final report = await authenticator.authorizationFor(
      profile.reportEndpoint,
      installationId: _installation,
      scopeKey: _scope,
    );
    expect(report, 'Bearer session-1');
    expect(transport.calls, 1, reason: 'the token must be reused');

    authenticator.invalidateEndpoint(
      endpoint: configEndpoint,
      installationId: _installation,
      scopeKey: _scope,
    );
    await authenticator.authorizationForEndpoint(
      configEndpoint,
      installationId: _installation,
      scopeKey: _scope,
    );
    expect(transport.calls, 2);
  });

  test('another origin is never authorized', () async {
    final profile = _profile();
    final transport = _SessionTransport();
    final authenticator = TianjiTrafficAuthenticator(
      profile: profile,
      transport: transport,
      cache: TrafficSessionCache(),
      clock: () => _now,
    );
    final result = await authenticator.authorizationForEndpoint(
      Uri.parse('https://example.com/s/tianji-client/config'),
      installationId: _installation,
      scopeKey: _scope,
    );
    expect(result, isNull);
    expect(transport.calls, 0);
  });
}
