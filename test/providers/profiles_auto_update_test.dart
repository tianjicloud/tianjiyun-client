import 'dart:typed_data';

import 'package:fl_clash/common/preferences.dart';
import 'package:fl_clash/core/custom_routing/site_rules.dart';
import 'package:fl_clash/core/device/device_binding.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/models/models.dart';
import 'package:fl_clash/providers/action.dart';
import 'package:fl_clash/providers/config.dart';
import 'package:fl_clash/providers/database.dart';
import 'package:fl_clash/providers/device_binding.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:riverpod/riverpod.dart';

import '../helpers/preferences.dart';
import '../helpers/test_profiles.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  ProviderContainer containerWith(
    List<Profile> profiles, {
    required Future<Profile> Function(Profile profile) download,
    int? currentProfileId,
    SiteRulesClient? siteRulesClient,
  }) {
    final container = ProviderContainer(
      overrides: [
        currentProfileIdProvider.overrideWithBuild((_, _) => currentProfileId),
        profilesProvider.overrideWith(() => TestProfiles(profiles)),
        profileDownloaderProvider.overrideWith((ref) => download),
        if (siteRulesClient != null) ...[
          siteRulesClientProvider.overrideWithValue(siteRulesClient),
          deviceKeyProvider.overrideWithValue(_AvailableDeviceKey()),
          clashProvidersActionProvider.overrideWith(
            _IdleClashProvidersAction.new,
          ),
        ],
      ],
    );
    addTearDown(container.dispose);
    return container;
  }

  setUp(() async {
    await mockPreferences();
  });

  test('a server interval decides when a Tianji subscription is due', () async {
    final now = DateTime.now();
    final profile = Profile(
      id: 1,
      type: ProfileType.url,
      url: 'https://sub1.tianjiyun.org/s/abcdefgh',
      autoUpdateDuration: const Duration(hours: 1),
      lastUpdateDate: now.subtract(const Duration(hours: 2)),
    );
    await preferences.saveSubscriptionUpdateIntervalHours('1', 3);
    var downloads = 0;
    final container = containerWith(
      [profile],
      download: (profile) async {
        downloads++;
        return profile.copyWith(lastUpdateDate: DateTime.now());
      },
    );
    final action = container.read(profilesActionProvider.notifier);

    await action.autoUpdateProfiles();
    expect(downloads, 0);

    container
        .read(profilesProvider.notifier)
        .put(
          profile.copyWith(
            lastUpdateDate: now.subtract(const Duration(hours: 3, minutes: 1)),
          ),
        );
    await action.autoUpdateProfiles();
    expect(downloads, 1);
  });

  test('a non-Tianji subscription is left alone by auto update', () async {
    final now = DateTime.now();
    final profile = Profile(
      id: 2,
      type: ProfileType.url,
      url: 'https://example.com/sub.yaml',
      autoUpdateDuration: const Duration(hours: 1),
      lastUpdateDate: now.subtract(const Duration(hours: 2)),
    );
    await preferences.saveSubscriptionUpdateIntervalHours('2', 3);
    var downloads = 0;
    final container = containerWith(
      [profile],
      download: (profile) async {
        downloads++;
        return profile.copyWith(lastUpdateDate: DateTime.now());
      },
    );

    await container.read(profilesActionProvider.notifier).autoUpdateProfiles();

    expect(downloads, 0);
  });

  test(
    'a successful subscription update starts one account rules read',
    () async {
      await preferences.setBoundDeviceId('device');
      const current = Profile(
        id: 1,
        type: ProfileType.url,
        url: 'https://sub1.tianjiyun.org/s/current01',
        autoUpdateDuration: Duration.zero,
      );
      const updated = Profile(
        id: 2,
        type: ProfileType.url,
        url: 'https://sub1.tianjiyun.org/s/updated02',
        autoUpdateDuration: Duration.zero,
      );
      final client = _AccountRulesClient();
      final container = containerWith(
        [current, updated],
        currentProfileId: current.id,
        siteRulesClient: client,
        download: (profile) async =>
            profile.copyWith(lastUpdateDate: DateTime.now()),
      );

      await container
          .read(profilesActionProvider.notifier)
          .updateProfile(updated);
      await Future<void>.delayed(const Duration(milliseconds: 10));

      expect(client.getCount, 1);
    },
  );

  test(
    'failures back off but a successful manual update clears them',
    () async {
      final profile = Profile(
        id: 3,
        type: ProfileType.url,
        url: 'https://sub1.tianjiyun.org/s/abcdefgh',
        autoUpdateDuration: const Duration(hours: 1),
        lastUpdateDate: DateTime(2000),
      );
      var downloads = 0;
      var succeeds = false;
      final container = containerWith(
        [profile],
        download: (profile) async {
          downloads++;
          if (!succeeds) throw StateError('download failed');
          return profile.copyWith(lastUpdateDate: DateTime.now());
        },
      );
      final action = container.read(profilesActionProvider.notifier);

      await action.autoUpdateProfiles();
      expect(downloads, 1);

      await action.autoUpdateProfiles();
      expect(downloads, 1);

      succeeds = true;
      await action.updateProfile(profile);
      expect(downloads, 2);

      container.read(profilesProvider.notifier).put(profile);
      await action.autoUpdateProfiles();
      expect(downloads, 3);
    },
  );
}

class _AvailableDeviceKey implements DeviceKeyProvider {
  @override
  Future<bool> hasKey() async => true;

  @override
  Future<DeviceKeyMaterial> ensureKey({
    required Uint8List attestationChallenge,
  }) => throw UnimplementedError();

  @override
  Future<void> deleteKey() async {}

  @override
  Future<Uint8List> signMessageSha256(Uint8List message) async => Uint8List(0);
}

class _AccountRulesClient extends SiteRulesClient {
  _AccountRulesClient()
    : super(
        bindingClient: DeviceBindingClient(),
        keyProvider: _AvailableDeviceKey(),
        deviceIdProvider: () async => 'device',
      );

  var getCount = 0;

  @override
  Future<SiteRulesLoaded> get(String deviceId) async {
    getCount++;
    return const SiteRulesLoaded(
      eligible: true,
      enabled: true,
      version: 1,
      rules: [],
      presets: {},
      protected: [],
      groups: [],
      nodes: [],
      appRulesSupported: true,
    );
  }
}

class _IdleClashProvidersAction extends ClashProvidersAction {
  @override
  Future<void> applyIfReferenced(
    ProviderKind kind,
    Set<String> labels, {
    bool force = false,
  }) async {}
}
