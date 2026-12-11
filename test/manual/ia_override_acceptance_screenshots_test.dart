import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/l10n/l10n.dart';
import 'package:fl_clash/models/models.dart';
import 'package:fl_clash/providers/providers.dart';
import 'package:fl_clash/views/config/dns.dart';
import 'package:fl_clash/views/config/general.dart';
import 'package:fl_clash/views/config/override.dart';
import 'package:fl_clash/views/config/sniffer.dart';
import 'package:fl_clash/views/config/tun.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'ia_shot_harness.dart';

// flutter test test/manual/ia_override_acceptance_screenshots_test.dart \
//   --dart-define=RUN_IA_SCREENSHOTS=true
const _run = bool.fromEnvironment('RUN_IA_SCREENSHOTS');

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    await AppLocalizations.load(const Locale('zh', 'CN'));
  });

  testWidgets(
    'AdvDns',
    (tester) async => renderIaPage(
      tester,
      filename: 'AdvDns.png',
      size: const Size(390, 844),
      desktop: false,
      dark: true,
      page: (context) => const DnsView(),
      seed: (container) {
        container
            .read(patchClashConfigProvider.notifier)
            .update(
              (config) => config.copyWith(
                dns: config.dns.copyWith(
                  enable: true,
                  listen: '0.0.0.0:1053',
                  enhancedMode: DnsMode.fakeIp,
                  ipv6: false,
                  useHosts: true,
                ),
                dnsOverrideKeys: {
                  DnsOverrideKey.enable,
                  DnsOverrideKey.listen,
                  DnsOverrideKey.enhancedMode,
                  DnsOverrideKey.ipv6,
                  DnsOverrideKey.useHosts,
                  DnsOverrideKey.defaultNameserver,
                  DnsOverrideKey.nameserver,
                  DnsOverrideKey.fallback,
                  DnsOverrideKey.nameserverPolicy,
                },
              ),
            );
      },
      verify: () => expect(find.text('DNS'), findsWidgets),
    ),
    skip: !_run,
    timeout: const Timeout(Duration(seconds: 300)),
  );

  testWidgets(
    'AdvKernel',
    (tester) async => renderIaPage(
      tester,
      filename: 'AdvKernel.png',
      size: const Size(390, 844),
      desktop: false,
      dark: false,
      page: (context) => const GeneralOverridesView(),
      seed: (container) {
        container
            .read(patchClashConfigProvider.notifier)
            .update(
              (config) => config.copyWith(
                testUrl: 'https://www.gstatic.com/generate_204',
                unifiedDelay: true,
                tcpConcurrent: true,
                ipv6: false,
                hosts: const {'a.example': '1.1.1.1', 'b.example': '2.2.2.2'},
                generalOverrideKeys: GeneralOverrideKey.values.toSet(),
              ),
            );
      },
      verify: () => expect(find.text('内核选项'), findsOneWidget),
    ),
    skip: !_run,
    timeout: const Timeout(Duration(seconds: 300)),
  );

  testWidgets(
    'sniffer',
    (tester) async => renderIaPage(
      tester,
      filename: 'sniffer.png',
      size: const Size(390, 844),
      desktop: false,
      dark: false,
      page: (context) => SnifferView(1),
      seed: (container) {
        container
            .read(profilesProvider.notifier)
            .put(
              Profile(
                id: 1,
                type: ProfileType.url,
                label: '天机云',
                autoUpdateDuration: const Duration(days: 1),
                overrides: ProfileOverrides(
                  sniffer: defaultSniffer.copyWith(enable: true),
                  snifferOverrideKeys: {
                    SnifferOverrideKey.enable,
                    SnifferOverrideKey.overrideDest,
                    SnifferOverrideKey.forceDomain,
                  },
                ),
              ),
            );
      },
    ),
    skip: !_run,
    timeout: const Timeout(Duration(seconds: 300)),
  );

  testWidgets(
    'AdvTun',
    (tester) async => renderIaPage(
      tester,
      filename: 'AdvTun.png',
      size: const Size(390, 844),
      desktop: false,
      dark: true,
      page: (context) => OverrideView<TunOverrideKey, ProfileTun>(
        spec: appTunOverrideSpec(isLinux: false, isWindows: false),
      ),
      seed: (container) {
        container
            .read(patchClashConfigProvider.notifier)
            .update(
              (config) => config.copyWith(
                tunOverrideKeys: {
                  TunOverrideKey.mtu,
                  TunOverrideKey.routeAddress,
                  TunOverrideKey.routeExcludeAddress,
                },
              ),
            );
      },
    ),
    skip: !_run,
    timeout: const Timeout(Duration(seconds: 300)),
  );
}
