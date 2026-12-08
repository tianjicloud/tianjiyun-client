import 'dart:io';
import 'dart:typed_data';

import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/common/residential.dart';
import 'package:fl_clash/core/controller.dart';
import 'package:fl_clash/core/interface.dart';
import 'package:fl_clash/core/residential.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/l10n/l10n.dart';
import 'package:fl_clash/models/models.dart';
import 'package:fl_clash/providers/providers.dart';
import 'package:fl_clash/state.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:riverpod/riverpod.dart';
import 'package:yaml/yaml.dart';

import '../helpers/app_paths.dart';
import '../helpers/preferences.dart';
import '../helpers/test_profiles.dart';

class _Core extends Mock implements CoreHandlerInterface {}

class _Setup extends SetupAction {
  @override
  Future<bool> requestAdmin(bool enableTun) => Future.value(true);
}

class _Groups extends ProxiesAction {
  @override
  void build() {}

  @override
  Future<void> updateGroups() async {}
}

class _Profiles extends ProfilesAction {
  @override
  void build() {}

  @override
  Future<void> updateProfile(
    Profile profile, {
    bool showLoading = false,
    bool showAllEntriesFailedDialog = true,
  }) async {}
}

const _profile = Profile(
  id: 7,
  type: ProfileType.url,
  url: 'https://sub1.tianjiyun.org/s/review_subscription_A',
  autoUpdateDuration: Duration(days: 1),
  sealed: true,
);

Map<String, dynamic> _config() => {
  'proxies': [
    for (final name in ['Tokyo', 'Paris', 'Ordinary'])
      {'name': name, 'type': 'socks5', 'tianji-sealed': true},
  ],
  'proxy-groups': [
    {
      'name': tianjiResidentialRootName,
      'type': 'select',
      'proxies': ['Tokyo', 'Paris'],
    },
    {
      'name': 'Default',
      'type': 'select',
      'proxies': ['Ordinary', tianjiResidentialRootName],
    },
  ],
  'rules': ['DOMAIN-SUFFIX,example.cn,DIRECT', 'MATCH,Default'],
};

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() {
    registerFallbackValue(
      const SetupParams(
        selectedMap: {},
        options: CoreOptions(testUrl: ''),
      ),
    );
    registerFallbackValue(
      const PatchClashConfig().toUpdateParams(
        authentication: [],
        options: const CoreOptions(testUrl: ''),
      ),
    );
    registerFallbackValue(Uint8List(0));
  });

  late Directory directory;
  late ProviderContainer container;
  late _Core core;
  late _Setup setup;

  setUp(() async {
    await mockPreferences();
    directory = await Directory.systemTemp.createTemp('sealed_setup_');
    await useAppPaths(directory);
    await AppLocalizations.load(const Locale('en'));
    globalState.packageInfo = PackageInfo(
      appName: 'TianjiCloud',
      packageName: 'test',
      version: '0.0.0',
      buildNumber: '0',
    );
    globalState.lastConfigMd5 = null;
    globalState.lastConfigCounts = null;
    core = _Core();
    setup = _Setup();
    when(
      () => core.getProfileSkeleton(any()),
    ).thenAnswer((_) async => yaml.encode(_config()));
    when(() => core.setupConfig(any())).thenAnswer((_) async {});
    when(() => core.updateConfig(any())).thenAnswer((_) async {});
    when(() => core.startListener()).thenAnswer((_) async {});
    when(() => core.stopListener()).thenAnswer((_) async {});
    when(() => core.resetTraffic()).thenAnswer((_) async {});
    when(() => core.getExternalProviders()).thenAnswer((_) async => []);
    when(() => core.setSealedCacheKey(any())).thenAnswer((_) async {});
    container = ProviderContainer(
      overrides: [
        profilesProvider.overrideWith(() => TestProfiles(const [_profile])),
        setupActionProvider.overrideWith(() => setup),
        proxiesActionProvider.overrideWith(_Groups.new),
        profilesActionProvider.overrideWith(_Profiles.new),
        coreHandlerProvider.overrideWithValue(CoreController.scoped(core)),
        networkSettingProvider.overrideWithBuild(
          (_, _) => const NetworkProps(antiLeakMode: false),
        ),
        setupStateProvider.overrideWith((ref, id) {
          final profile = ref.watch(currentProfileProvider);
          final active = isResidentialPolicyActive(profile);
          return SetupState(
            profileId: id,
            profileLastUpdateDate: null,
            profileType: ProfileType.url,
            extendType: ExtendType.standard,
            rules: const [],
            proxyGroups: const [],
            addedRules: const [],
            script: null,
            overrides: const ProfileOverrides(),
            residentialActive: active,
            residentialExit: active ? profile?.overrides.residentialExit : null,
          );
        }),
      ],
    );
    globalState.container = container;
    container.listen(currentProfileProvider, (_, _) {});
    container.read(currentProfileIdProvider.notifier).value = _profile.id;
    container.read(setupActionProvider.notifier);
  });

  tearDown(() async {
    container.dispose();
    globalState.lastConfigMd5 = null;
    globalState.lastConfigCounts = null;
    await directory.delete(recursive: true);
  });

  void choose(String? exit) {
    container
        .read(profilesProvider.notifier)
        .updateProfile(
          _profile.id,
          (profile) => profile.copyWith(
            overrides: profile.overrides.copyWith(
              residentialExit: exit,
              residentialSubscriptionFingerprint: exit == null
                  ? null
                  : resolveTianjiProfile(profile)!.fingerprint,
            ),
          ),
        );
  }

  test(
    'a protected profile builds the full locked residential route',
    () async {
      choose('Tokyo');
      final state = await container.read(
        setupStateProvider(_profile.id).future,
      );
      final built = await setup.getProfile(
        setupState: state,
        patchConfig: const PatchClashConfig(mode: Mode.global),
      );
      final config = loadYaml(built.yaml) as YamlMap;

      expect(built.base, isNull);
      expect(config['mode'], 'rule');
      expect((config['proxy-groups'] as List).last['proxies'], ['Tokyo']);
      expect(config['rules'], [
        'DOMAIN-SUFFIX,example.cn,DIRECT',
        'MATCH,$tianjiResidentialLockedGroupName',
      ]);
      verify(() => core.getProfileSkeleton(any())).called(1);
      verifyNever(() => core.readConfig(any()));
      verifyNever(() => core.getProfileBase(any()));
    },
  );

  test('applying a protected profile carries its sealed source', () async {
    choose('Tokyo');

    expect(await setup.applyProfile(force: true, silence: true), isTrue);

    final params =
        verify(() => core.setupConfig(captureAny())).captured.single
            as SetupParams;
    expect(params.base, isNull);
    expect(
      params.sealedSource,
      await appPath.getSealedProfilePath(_profile.id.toString()),
    );
    final written =
        loadYaml(await File(await appPath.configFilePath).readAsString())
            as YamlMap;
    expect((written['proxy-groups'] as List).last['proxies'], ['Tokyo']);
    verifyNever(() => core.readConfig(any()));
    verifyNever(() => core.getProfileBase(any()));
  });
}
