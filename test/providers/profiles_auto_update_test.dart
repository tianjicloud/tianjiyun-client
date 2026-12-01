import 'package:fl_clash/common/preferences.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/models/models.dart';
import 'package:fl_clash/providers/action.dart';
import 'package:fl_clash/providers/config.dart';
import 'package:fl_clash/providers/database.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:riverpod/riverpod.dart';

import '../helpers/preferences.dart';
import '../helpers/test_profiles.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  ProviderContainer containerWith(
    List<Profile> profiles, {
    required Future<Profile> Function(Profile profile) download,
  }) {
    final container = ProviderContainer(
      overrides: [
        currentProfileIdProvider.overrideWithBuild((_, _) => null),
        profilesProvider.overrideWith(() => TestProfiles(profiles)),
        profileDownloaderProvider.overrideWith((ref) => download),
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

  test(
    'a non-Tianji subscription ignores the stored server interval',
    () async {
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

      await container
          .read(profilesActionProvider.notifier)
          .autoUpdateProfiles();

      expect(downloads, 1);
    },
  );

  test(
    'failures back off but a successful manual update clears them',
    () async {
      final profile = Profile(
        id: 3,
        type: ProfileType.url,
        url: 'https://example.com/sub.yaml',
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
