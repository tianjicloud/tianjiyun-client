import 'dart:typed_data';

import 'package:fl_clash/core/custom_routing/site_rules.dart';
import 'package:fl_clash/core/device/device_binding.dart';
import 'package:fl_clash/models/models.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/providers/device_binding.dart';
import 'package:fl_clash/providers/providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/preferences.dart';

class _FakeSiteRulesClient extends SiteRulesClient {
  _FakeSiteRulesClient({this.failPut = false, this.getError})
    : super(
        bindingClient: DeviceBindingClient(),
        keyProvider: _FakeKey(),
        deviceIdProvider: () async => 'device',
      );

  final bool failPut;
  final SiteRulesException? getError;
  var getCount = 0;
  var putCount = 0;
  late SiteRulesLoaded current = _loaded();

  @override
  Future<SiteRulesLoaded> get(String deviceId) async {
    getCount++;
    if (getError case final error?) throw error;
    return current;
  }

  @override
  Future<SiteRulesLoaded> put(
    SiteRulesLoaded current,
    List<SiteRoutingRule> rules, {
    List<AppRoutingRule>? appRules,
  }) async {
    putCount++;
    if (failPut) throw const SiteRulesException(409, 'conflict');
    this.current = SiteRulesLoaded(
      eligible: current.eligible,
      enabled: current.enabled,
      version: current.version + 1,
      rules: rules,
      presets: current.presets,
      protected: current.protected,
      groups: current.groups,
      nodes: current.nodes,
      appRules: appRules ?? current.appRules,
      appRulesSupported: current.appRulesSupported,
    );
    return this.current;
  }
}

class _FakeKey implements DeviceKeyProvider {
  _FakeKey({this.available = true});

  final bool available;

  @override
  Future<bool> hasKey() async => available;

  @override
  Future<DeviceKeyMaterial> ensureKey({
    required Uint8List attestationChallenge,
  }) => throw UnimplementedError();

  @override
  Future<void> deleteKey() async {}

  @override
  Future<Uint8List> signMessageSha256(Uint8List message) async => Uint8List(0);
}

SiteRulesLoaded _loaded({bool appRulesSupported = false}) => SiteRulesLoaded(
  eligible: true,
  enabled: true,
  version: 2,
  rules: [],
  presets: {},
  protected: [],
  groups: [],
  nodes: [],
  appRulesSupported: appRulesSupported,
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('not bound does not call the client', () async {
    await mockPreferences();
    final client = _FakeSiteRulesClient();
    final container = ProviderContainer(
      overrides: [
        siteRulesClientProvider.overrideWithValue(client),
        deviceKeyProvider.overrideWithValue(_FakeKey()),
      ],
    );
    addTearDown(container.dispose);

    final state = await container.read(siteRulesProvider.future);

    expect(state, isA<SiteRulesUnavailable>());
    expect(client.getCount, 0);
  });

  test('missing local key does not call the client', () async {
    await mockPreferences({'boundDeviceId': 'device'});
    final client = _FakeSiteRulesClient();
    final container = ProviderContainer(
      overrides: [
        siteRulesClientProvider.overrideWithValue(client),
        deviceKeyProvider.overrideWithValue(_FakeKey(available: false)),
      ],
    );
    addTearDown(container.dispose);

    final state = await container.read(siteRulesProvider.future);

    expect(
      state,
      const SiteRulesUnavailable(SiteRulesUnavailableReason.notBound),
    );
    expect(client.getCount, 0);
  });

  test('409 reloads current rules and does not send another PUT', () async {
    await mockPreferences({'boundDeviceId': 'device'});
    final client = _FakeSiteRulesClient(failPut: true);
    final container = ProviderContainer(
      overrides: [
        siteRulesClientProvider.overrideWithValue(client),
        deviceKeyProvider.overrideWithValue(_FakeKey()),
      ],
    );
    addTearDown(container.dispose);
    await container.read(siteRulesProvider.future);

    await expectLater(
      container.read(siteRulesProvider.notifier).save(const []),
      throwsA(
        isA<SiteRulesException>().having(
          (error) => error.statusCode,
          'status',
          409,
        ),
      ),
    );

    expect(client.putCount, 1);
    expect(client.getCount, 2);
    expect(container.read(siteRulesProvider).value, isA<SiteRulesData>());
  });

  test(
    '401 becomes not bound and retains its server message separately',
    () async {
      await mockPreferences({'boundDeviceId': 'device'});
      final client = _FakeSiteRulesClient(
        getError: const SiteRulesException(401, 'device_revoked'),
      );
      final container = ProviderContainer(
        overrides: [
          siteRulesClientProvider.overrideWithValue(client),
          deviceKeyProvider.overrideWithValue(_FakeKey()),
        ],
      );
      addTearDown(container.dispose);

      final state = await container.read(siteRulesProvider.future);

      expect(
        state,
        const SiteRulesUnavailable(SiteRulesUnavailableReason.notBound),
      );
    },
  );

  test('a clock skew 401 surfaces as an error, not as unbound', () async {
    await mockPreferences({'boundDeviceId': 'device'});
    final client = _FakeSiteRulesClient(
      getError: const SiteRulesException(401, '设备时间不准', code: 'clock_skew'),
    );
    final container = ProviderContainer(
      overrides: [
        siteRulesClientProvider.overrideWithValue(client),
        deviceKeyProvider.overrideWithValue(_FakeKey()),
      ],
    );
    addTearDown(container.dispose);
    container.listen(siteRulesProvider, (_, _) {});

    await expectLater(
      container.read(siteRulesProvider.future),
      throwsA(
        isA<SiteRulesException>().having((e) => e.code, 'code', 'clock_skew'),
      ),
    );
  });

  test('network errors become the offline unavailable reason', () async {
    await mockPreferences({'boundDeviceId': 'device'});
    final client = _FakeSiteRulesClient(
      getError: const SiteRulesException(null, 'offline'),
    );
    final container = ProviderContainer(
      overrides: [
        siteRulesClientProvider.overrideWithValue(client),
        deviceKeyProvider.overrideWithValue(_FakeKey()),
      ],
    );
    addTearDown(container.dispose);

    final state = await container.read(siteRulesProvider.future);

    expect(
      state,
      const SiteRulesUnavailable(SiteRulesUnavailableReason.offline),
    );
  });

  test(
    'local rules migrate once and later remote clears stay cleared',
    () async {
      await mockPreferences({'boundDeviceId': 'device'});
      final client = _FakeSiteRulesClient()
        ..current = _loaded(appRulesSupported: true);
      const profile = Profile(
        id: 1,
        type: ProfileType.url,
        label: 'Tianji',
        url: 'https://sub1.tianjiyun.org/s/test_subscription_001',
        autoUpdateDuration: Duration.zero,
      );
      final container = ProviderContainer(
        overrides: [
          siteRulesClientProvider.overrideWithValue(client),
          deviceKeyProvider.overrideWithValue(_FakeKey()),
          currentProfileProvider.overrideWithValue(profile),
          networkSettingProvider.overrideWithBuild(
            (_, _) => const NetworkProps(
              appProxyEnabled: true,
              appProxyPresetIds: ['chatgpt'],
            ),
          ),
        ],
      );
      addTearDown(container.dispose);

      await container.read(siteRulesProvider.future);
      expect(client.putCount, 1);
      expect(client.current.appRules, hasLength(1));
      expect(container.read(networkSettingProvider).appRulesUploaded, isTrue);

      client.current = _loaded(appRulesSupported: true);
      await container.read(siteRulesProvider.notifier).refresh();
      expect(client.putCount, 1);
      expect(container.read(networkSettingProvider).appProxyPresetIds, isEmpty);
    },
  );
}
