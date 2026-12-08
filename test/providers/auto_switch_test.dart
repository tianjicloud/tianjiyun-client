import 'package:fl_clash/common/constant.dart';
import 'package:fl_clash/core/remote_config/remote_config.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/l10n/l10n.dart';
import 'package:fl_clash/models/models.dart';
import 'package:fl_clash/providers/providers.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:riverpod/riverpod.dart';

import '../helpers/test_profiles.dart';

const _url = 'https://sub1.tianjiyun.org/s/abcdefgh';
const _testUrl = 'https://test.example';

Group _group(String now) => Group(
  name: 'Auto',
  type: GroupType.URLTest,
  now: now,
  testUrl: _testUrl,
  all: const [
    Proxy(name: 'A', type: 'ss'),
    Proxy(name: 'B', type: 'ss'),
    Proxy(name: 'C', type: 'ss'),
    Proxy(name: 'D', type: 'ss'),
  ],
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late ProviderContainer container;
  late List<String> banners;
  late DateTime now;

  Profile profile({Map<String, ManualSelection> manual = const {}}) => Profile(
    id: 1,
    type: ProfileType.url,
    url: _url,
    autoUpdateDuration: Duration.zero,
    overrides: ProfileOverrides(manualSelections: manual),
  );

  void build({
    Map<String, ManualSelection> manual = const {},
    RemoteConfig? config,
    bool enabled = true,
  }) {
    container = ProviderContainer(
      overrides: [
        profilesProvider.overrideWith(
          () => TestProfiles([profile(manual: manual)]),
        ),
        currentProfileIdProvider.overrideWithBuild((_, _) => 1),
        autoSwitchClockProvider.overrideWithValue(() => now),
        autoSwitchBannerProvider.overrideWithValue(
          (text, {onTap}) => banners.add(text),
        ),
        if (config != null)
          remoteConfigProvider.overrideWithBuild((_, _) => config),
      ],
    );
    container.listen(appSettingProvider, (_, _) {});
    if (enabled) {
      container
          .read(appSettingProvider.notifier)
          .update((state) => state.copyWith(autoSwitchNotice: true));
    }
    container.read(autoSwitchNoticeProvider);
  }

  Future<void> select(String now) async {
    container.read(groupsProvider.notifier).value = [_group(now)];
    await Future<void>.delayed(Duration.zero);
  }

  setUp(() async {
    await AppLocalizations.load(const Locale('en'));
    banners = [];
    now = DateTime(2026, 1, 1, 12);
  });

  tearDown(() => container.dispose());

  test(
    'does not emit UI banners on automatic group switches even when enabled',
    () async {
      build(enabled: true);
      await select('A');
      await select('B');
      now = now.add(const Duration(minutes: 10));
      await select('D');
      expect(banners, isEmpty);
    },
  );

  test(
    'still records auto-switch events with timeout reason on the stream',
    () async {
      build();
      final events = <AutoSwitchEvent>[];
      final sub = container.read(autoSwitchEventsProvider).listen(events.add);
      addTearDown(sub.cancel);
      container.read(delayDataSourceProvider.notifier).value = {
        _testUrl: {'A': delayTimedOutValue},
      };
      await select('A');
      await select('B');
      expect(events, hasLength(1));
      expect(events.single.from, 'A');
      expect(events.single.to, 'B');
      expect(events.single.reason, AutoSwitchReason.timeout);
      expect(banners, isEmpty);
    },
  );

  test('a manual selection is not an automatic switch', () async {
    build(manual: {'Auto': const ManualSelection(node: 'B', sequence: 1)});
    await select('A');
    await select('B');
    expect(banners, isEmpty);
  });

  test('the setting defaults to off and turns the notice off', () async {
    build(enabled: false);
    await select('A');
    await select('B');
    expect(banners, isEmpty);
  });

  test('hidden auto groups do not emit notices', () async {
    build();
    container.read(groupsProvider.notifier).value = [
      _group('A').copyWith(hidden: true),
    ];
    await Future<void>.delayed(Duration.zero);
    container.read(groupsProvider.notifier).value = [
      _group('B').copyWith(hidden: true),
    ];
    await Future<void>.delayed(Duration.zero);
    expect(banners, isEmpty);
  });

  test('the remote feature turns the notice off', () async {
    build(config: const RemoteConfig(features: {'auto_switch_notice': false}));
    await select('A');
    await select('B');
    expect(banners, isEmpty);
  });
}
