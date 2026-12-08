import 'dart:io';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/common/subscription_hosts.dart';
import 'package:fl_clash/core/controller.dart';
import 'package:fl_clash/core/interface.dart';
import 'package:fl_clash/database/database.dart' as db;
import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/l10n/l10n.dart';
import 'package:fl_clash/models/models.dart';
import 'package:fl_clash/providers/action.dart';
import 'package:fl_clash/providers/core.dart';
import 'package:fl_clash/providers/database.dart';
import 'package:fl_clash/state.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../helpers/app_paths.dart';
import '../helpers/preferences.dart';

class _MockCoreHandlerInterface extends Mock implements CoreHandlerInterface {}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late _MockCoreHandlerInterface core;
  late ProviderContainer container;
  var downloadCalls = 0;

  setUpAll(() async {
    await AppLocalizations.load(const Locale('zh', 'CN'));
  });

  setUp(() async {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
    final dir = await Directory.systemTemp.createTemp('flclash_profiles_test_');
    addTearDown(() async {
      if (await dir.exists()) {
        await dir.delete(recursive: true);
      }
    });
    await useAppPaths(dir);
    await mockPreferences();
    final memoryDb = db.Database(NativeDatabase.memory());
    db.database = memoryDb;
    addTearDown(memoryDb.close);
    addTearDown(() => applyRemoteSubscriptionHosts(null));

    core = _MockCoreHandlerInterface();
    when(() => core.validateConfig(any())).thenAnswer((_) async => null);
    when(() => core.clearEffect(any())).thenAnswer((_) async => '');
    downloadCalls = 0;

    container = ProviderContainer(
      overrides: [
        coreHandlerProvider.overrideWithValue(CoreController.scoped(core)),
        profileDownloaderProvider.overrideWith(
          (ref) => (profile) async {
            downloadCalls++;
            final file = await profile.file;
            await file.writeAsString('proxies: []\nrules: []\n');
            return profile.copyWith(lastUpdateDate: DateTime.now());
          },
        ),
      ],
    );
    addTearDown(container.dispose);
    globalState.container = container;
  });

  test('accepts built-in Tianji subscription URL', () async {
    const url = 'https://bslvn.divinations.top/s/abcd1234EFGH';

    final error = await container
        .read(profilesActionProvider.notifier)
        .addProfileFromLink(url, keepDialogOpen: true);

    expect(error, isNull);
    expect(downloadCalls, 1);
    final profile = container.read(profilesProvider).single;
    expect(profile.url, url);
    expect(profile.type, ProfileType.url);
  });

  test('accepts remote subscription_hosts URL', () async {
    applyRemoteSubscriptionHosts(['custom-sub.tianji.example']);
    const url = 'https://custom-sub.tianji.example/s/abcd1234EFGH';

    final error = await container
        .read(profilesActionProvider.notifier)
        .addProfileFromLink(url, keepDialogOpen: true);

    expect(error, isNull);
    expect(downloadCalls, 1);
    expect(container.read(profilesProvider), hasLength(1));
  });

  test(
    'rejects third-party URLs and share links without creating profile',
    () async {
      final action = container.read(profilesActionProvider.notifier);

      final thirdPartyError = await action.addProfileFromLink(
        'https://example.com/s/abcd1234EFGH',
        keepDialogOpen: true,
      );
      final shareError = await action.addProfileFromLink(
        'vless://id@hk.example.com:443#HK',
        keepDialogOpen: true,
      );

      expect(thirdPartyError, currentAppLocalizations.tianjiSubscriptionOnly);
      expect(shareError, currentAppLocalizations.tianjiSubscriptionOnly);
      expect(downloadCalls, 0);
      expect(container.read(profilesProvider), isEmpty);
    },
  );

  test('importForOnboarding rejects non-Tianji URL', () async {
    await expectLater(
      container
          .read(profilesActionProvider.notifier)
          .importForOnboarding('https://thirdparty.example/sub?token=abc12345'),
      throwsA(
        isA<MessageException>().having(
          (e) => e.message,
          'message',
          currentAppLocalizations.tianjiSubscriptionOnly,
        ),
      ),
    );
    expect(container.read(profilesProvider), isEmpty);
  });

  test(
    'keeps legacy third-party and file profiles but skips updates',
    () async {
      final legacyUrl = Profile.normal(
        label: 'Legacy URL',
        url: 'https://thirdparty.example/s/abcd1234EFGH',
      );
      final legacyFile = Profile.normal(label: 'Legacy File');
      await container.read(profilesProvider.notifier).putAndWait(legacyUrl);
      await container.read(profilesProvider.notifier).putAndWait(legacyFile);

      final action = container.read(profilesActionProvider.notifier);
      await action.autoUpdateProfiles();
      await action.updateProfiles();
      await action.updateProfile(legacyUrl);
      await action.updateProfile(legacyFile);

      expect(downloadCalls, 0);
      expect(container.read(profilesProvider), hasLength(2));
    },
  );
}
