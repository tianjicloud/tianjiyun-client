import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/l10n/l10n.dart';
import 'package:fl_clash/models/models.dart';
import 'package:fl_clash/providers/providers.dart';
import 'package:fl_clash/views/activity/activity_view.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'ia_shot_harness.dart';

// flutter test test/manual/ia_activity_acceptance_screenshots_test.dart \
//   --dart-define=RUN_IA_SCREENSHOTS=true
const _run = bool.fromEnvironment('RUN_IA_SCREENSHOTS');

const _profile = Profile(
  id: 1,
  type: ProfileType.url,
  label: '天机云',
  url: 'https://sub1.tianjiyun.org/s/acceptance',
  autoUpdateDuration: Duration(days: 1),
);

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

TrackerInfo _tracker({
  required String id,
  required String host,
  required String exit,
  required String rule,
  required String rulePayload,
  required int download,
  required int upload,
  required Duration age,
}) {
  return TrackerInfo(
    id: id,
    download: download,
    upload: upload,
    start: DateTime.now().subtract(age),
    metadata: Metadata(
      network: 'tcp',
      host: host,
      destinationIP: '1.1.1.1',
      destinationPort: '443',
      process: 'chrome',
    ),
    chains: [exit],
    rule: rule,
    rulePayload: rulePayload,
  );
}

final _connections = [
  _tracker(
    id: 'a',
    host: 'chatgpt.com',
    exit: '美国家宽 · 洛杉矶',
    rule: 'App 规则',
    rulePayload: 'ChatGPT',
    download: 1258291,
    upload: 0,
    age: const Duration(minutes: 2, seconds: 14),
  ),
  _tracker(
    id: 'b',
    host: 'api.anthropic.com',
    exit: '美国家宽 · 洛杉矶',
    rule: 'App 规则',
    rulePayload: 'Claude',
    download: 866304,
    upload: 0,
    age: const Duration(minutes: 5, seconds: 40),
  ),
  _tracker(
    id: 'c',
    host: 'www.bilibili.com',
    exit: '直连',
    rule: '网站规则',
    rulePayload: '',
    download: 13000000,
    upload: 0,
    age: const Duration(minutes: 11, seconds: 2),
  ),
  _tracker(
    id: 'd',
    host: 'github.com',
    exit: '东京家宽 · 04',
    rule: '规则模式',
    rulePayload: '',
    download: 327680,
    upload: 0,
    age: const Duration(seconds: 48),
  ),
];

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    await AppLocalizations.load(const Locale('zh', 'CN'));
  });

  void seedLogs(ProviderContainer container) {
    final notifier = container.read(logsProvider.notifier);
    for (final log in _logs) {
      notifier.add(log);
    }
  }

  for (final (name, tab, desktop, dark, size) in [
    ('ActLogs', ActivityTab.logs, false, true, const Size(390, 844)),
    ('ActConn', ActivityTab.connections, false, true, const Size(390, 844)),
    ('ActDns', ActivityTab.dns, false, true, const Size(390, 844)),
    ('ActConnWin', ActivityTab.connections, true, false, const Size(1280, 800)),
  ]) {
    testWidgets(
      name,
      (tester) async => renderIaPage(
        tester,
        filename: '$name.png',
        size: size,
        desktop: desktop,
        dark: dark,
        page: (context) =>
            ActivityView(connectionsReader: () async => _connections),
        overrides: [currentProfileProvider.overrideWithValue(_profile)],
        seed: (container) {
          seedLogs(container);
          container
              .read(patchClashConfigProvider.notifier)
              .update((config) => config.copyWith(logLevel: LogLevel.info));
          container
              .read(appSettingProvider.notifier)
              .update((state) => state.copyWith(openLogs: true));
          container.read(activityTabProvider.notifier).select(tab);
        },
      ),
      skip: !_run,
      timeout: const Timeout(Duration(seconds: 300)),
    );
  }
}
