import 'package:fl_clash/common/residential.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/l10n/l10n.dart';
import 'package:fl_clash/models/models.dart';
import 'package:fl_clash/providers/providers.dart';
import 'package:fl_clash/state.dart';
import 'package:fl_clash/views/about.dart';
import 'package:fl_clash/views/activity/activity_view.dart';
import 'package:fl_clash/views/dashboard/business_theme.dart';
import 'package:fl_clash/views/developer.dart';
import 'package:fl_clash/views/feedback.dart';
import 'package:fl_clash/views/logs.dart';
import 'package:fl_clash/views/profiles/profiles.dart';
import 'package:fl_clash/views/tools.dart';
import 'package:fl_clash/views/theme.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../helpers/test_profiles.dart';
import 'ia_shot_harness.dart';

// flutter test test/manual/batch9_acceptance_screenshots_test.dart \
//   --dart-define=RUN_BATCH9_ACCEPTANCE_SCREENSHOTS=true
const _run = bool.fromEnvironment('RUN_BATCH9_ACCEPTANCE_SCREENSHOTS');
const _directory = 'build/_tmp/accept';

Profile _tianjiProfile() {
  final base = Profile.normal(
    label: 'AI 住宅原生 IP · 年付',
    url: 'https://sub1.tianjiyun.org/s/acceptance_subscription',
  );
  final fingerprint = resolveTianjiProfile(base)!.fingerprint;
  return base.copyWith(
    lastUpdateDate: DateTime.now().subtract(const Duration(minutes: 10)),
    overrides: ProfileOverrides(
      residentialExit: 'Tokyo',
      residentialSubscriptionFingerprint: fingerprint,
    ),
    subscriptionInfo: SubscriptionInfo(
      upload: 20 * 1024 * 1024 * 1024,
      download: 26 * 1024 * 1024 * 1024,
      total: 200 * 1024 * 1024 * 1024,
      expire:
          DateTime.now()
              .add(const Duration(days: 386))
              .millisecondsSinceEpoch ~/
          1000,
    ),
  );
}

const _logs = [
  Log(
    logLevel: LogLevel.info,
    payload: '[TCP] 192.168.1.5:50988 → api.anthropic.com:443 使用 美国家宽',
    dateTime: '21:39:02',
  ),
  Log(
    logLevel: LogLevel.error,
    payload: '订阅更新失败：网络超时，将在 10 分钟后重试',
    dateTime: '21:39:40',
  ),
  Log(
    logLevel: LogLevel.warning,
    payload: '延迟测试超时：伦敦 01',
    dateTime: '21:39:58',
  ),
  Log(
    logLevel: LogLevel.info,
    payload: '[DNS] chatgpt.com → fake-ip 198.18.0.12',
    dateTime: '21:40:11',
  ),
  Log(
    logLevel: LogLevel.info,
    payload: '[TCP] 192.168.1.5:51022 → chatgpt.com:443 使用 美国家宽 · 洛杉矶',
    dateTime: '21:40:12',
  ),
];

final _connections = [
  TrackerInfo(
    id: 'a',
    download: 1258291,
    upload: 0,
    start: DateTime.now().subtract(const Duration(minutes: 2, seconds: 14)),
    metadata: const Metadata(
      network: 'tcp',
      host: 'chatgpt.com',
      destinationIP: '1.1.1.1',
      destinationPort: '443',
      process: 'chrome',
    ),
    chains: const ['美国家宽 · 洛杉矶'],
    rule: 'App 规则',
    rulePayload: 'ChatGPT',
  ),
  TrackerInfo(
    id: 'b',
    download: 866304,
    upload: 0,
    start: DateTime.now().subtract(const Duration(minutes: 5, seconds: 40)),
    metadata: const Metadata(
      network: 'tcp',
      host: 'api.anthropic.com',
      destinationIP: '1.1.1.1',
      destinationPort: '443',
      process: 'chrome',
    ),
    chains: const ['美国家宽 · 洛杉矶'],
    rule: 'App 规则',
    rulePayload: 'Claude',
  ),
];

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    await AppLocalizations.load(const Locale('zh', 'CN'));
    globalState.packageInfo = PackageInfo(
      appName: 'TianjiCloud',
      packageName: 'org.tianjiyun.app',
      version: '0.9.104',
      buildNumber: '1',
    );
  });

  void seed(ProviderContainer container) {
    final notifier = container.read(logsProvider.notifier);
    for (final log in _logs) {
      notifier.add(log);
    }
    for (var index = 0; index < 18; index++) {
      notifier.add(
        Log(
          logLevel: LogLevel.info,
          payload:
              '[TCP] 192.168.1.5:${51000 + index} → example.com:443 使用 美国家宽',
          dateTime: '21:4${index % 10}:0${index % 10}',
        ),
      );
    }
    container
        .read(patchClashConfigProvider.notifier)
        .update((config) => config.copyWith(logLevel: LogLevel.info));
    container
        .read(appSettingProvider.notifier)
        .update((state) => state.copyWith(openLogs: true));
  }

  final pages = <(String, Widget Function(BuildContext))>[
    (
      'settings',
      (_) => const BusinessTheme(
        child: BusinessSettingsMobileView(developerMode: false),
      ),
    ),
    ('appearance', (_) => const ThemeView(business: true)),
    ('about', (_) => const AboutView(business: true, showCheckUpdate: false)),
    ('feedback', (_) => const FeedbackForm()),
    ('developer', (_) => const DeveloperView(business: true)),
    ('subscriptions', (_) => const ProfilesView()),
  ];

  for (final (name, page) in pages) {
    for (final dark in [false, true]) {
      testWidgets(
        'batch9 $name ${dark ? 'dark' : 'light'}',
        (tester) => renderIaPage(
          tester,
          filename: 'batch9-$name-${dark ? 'dark' : 'light'}.png',
          directory: _directory,
          size: const Size(390, 844),
          desktop: false,
          dark: dark,
          page: page,
          overrides: [
            viewModeProvider.overrideWithValue(ViewMode.mobile),
            profilesProvider.overrideWith(
              () => TestProfiles([_tianjiProfile()]),
            ),
            currentProfileIdProvider.overrideWithBuild(
              (_, _) => _tianjiProfile().id,
            ),
            currentProfileProvider.overrideWithValue(_tianjiProfile()),
          ],
          defaultProfiles: false,
          seed: seed,
        ),
        skip: !_run,
        timeout: const Timeout(Duration(seconds: 300)),
      );
    }
  }

  for (final dark in [false, true]) {
    testWidgets(
      'batch9 logs ${dark ? 'dark' : 'light'}',
      (tester) => renderIaPage(
        tester,
        filename: 'batch9-logs-standalone-${dark ? 'dark' : 'light'}.png',
        directory: _directory,
        size: const Size(390, 844),
        desktop: false,
        dark: dark,
        page: (_) => const LogsView(),
        bottomInset: 34,
        overrides: [currentProfileProvider.overrideWithValue(_tianjiProfile())],
        seed: seed,
      ),
      skip: !_run,
      timeout: const Timeout(Duration(seconds: 300)),
    );
  }

  for (final tab in ActivityTab.values) {
    for (final dark in [false, true]) {
      testWidgets(
        'batch9 activity ${tab.name} ${dark ? 'dark' : 'light'}',
        (tester) => renderIaPage(
          tester,
          filename:
              'batch9-logs-activity-${tab.name}-${dark ? 'dark' : 'light'}.png',
          directory: _directory,
          size: const Size(390, 844),
          desktop: false,
          dark: dark,
          page: (_) =>
              ActivityView(connectionsReader: () async => _connections),
          bottomInset: 34,
          overrides: [
            currentProfileProvider.overrideWithValue(_tianjiProfile()),
          ],
          seed: (container) {
            seed(container);
            container.read(activityTabProvider.notifier).select(tab);
          },
        ),
        skip: !_run,
        timeout: const Timeout(Duration(seconds: 300)),
      );
    }
  }
}
