import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/l10n/l10n.dart';
import 'package:fl_clash/models/models.dart';
import 'package:fl_clash/providers/providers.dart';
import 'package:fl_clash/views/config/on_demand.dart';
import 'package:fl_clash/views/dashboard/widgets/service_status.dart';
import 'package:fl_clash/views/hotkey.dart';
import 'package:fl_clash/widgets/always_on_vpn_row.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wifi_ssid/wifi_ssid.dart';

import 'ia_shot_harness.dart';

// flutter test test/manual/ia_settings_acceptance_screenshots_test.dart \
//   --dart-define=RUN_IA_SCREENSHOTS=true
const _run = bool.fromEnvironment('RUN_IA_SCREENSHOTS');

class _Ssids extends ExcludeSSIDs {
  @override
  List<String> build() => const ['Home-5G', 'Office'];
}

class _Location extends LocationPermissions {
  @override
  WifiSsidPermission build() => WifiSsidPermission.denied;
}

class _Battery extends BatteryOptimizationIgnored {
  @override
  Stream<bool> build() => Stream.value(true);
}

HotKeyAction _bind(HotAction action, PhysicalKeyboardKey key) => HotKeyAction(
  action: action,
  key: key.usbHidUsage,
  modifiers: const {KeyboardModifier.control, KeyboardModifier.shift},
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    await AppLocalizations.load(const Locale('zh', 'CN'));
  });

  testWidgets(
    'OnDemand',
    (tester) async => renderIaPage(
      tester,
      filename: 'OnDemand.png',
      size: const Size(390, 844),
      desktop: false,
      dark: false,
      overrides: [
        excludeSSIDsProvider.overrideWith(_Ssids.new),
        locationPermissionsProvider.overrideWith(_Location.new),
        batteryOptimizationIgnoredProvider.overrideWith(_Battery.new),
      ],
      seed: (container) =>
          container.read(onDemandEnabledProvider.notifier).value = true,
      page: (context) => const OnDemandView(isAndroid: true),
    ),
    skip: !_run,
    timeout: const Timeout(Duration(seconds: 300)),
  );

  testWidgets(
    'HotkeysWin',
    (tester) async => renderIaPage(
      tester,
      filename: 'HotkeysWin.png',
      size: const Size(1280, 800),
      desktop: true,
      dark: false,
      seed: (container) {
        container.read(hotKeyActionsProvider.notifier).value = [
          _bind(HotAction.view, PhysicalKeyboardKey.keyW),
          _bind(HotAction.start, PhysicalKeyboardKey.keyT),
          _bind(HotAction.mode, PhysicalKeyboardKey.keyM),
        ];
      },
      page: (context) => const HotKeyView(),
    ),
    skip: !_run,
    timeout: const Timeout(Duration(seconds: 300)),
  );

  testWidgets(
    'AiChecks',
    (tester) async => renderIaPage(
      tester,
      filename: 'AiChecks.png',
      size: const Size(390, 844),
      desktop: false,
      dark: true,
      page: (context) => const ServiceManageView(),
    ),
    skip: !_run,
    timeout: const Timeout(Duration(seconds: 300)),
  );

  testWidgets(
    'VpnAlwaysOn',
    (tester) async => renderIaPage(
      tester,
      filename: 'VpnAlwaysOn.png',
      size: const Size(390, 844),
      desktop: false,
      dark: true,
      page: (context) => ColoredBox(
        color: const Color(0xFF0B0F14),
        child: Align(
          alignment: Alignment.topCenter,
          child: Padding(
            padding: const EdgeInsets.only(top: 100, left: 12, right: 12),
            child: AlwaysOnVpnRow(
              readStatus: () async => (alwaysOn: false, lockdown: false),
            ),
          ),
        ),
      ),
      afterPump: (tester) async {
        await tester.tap(find.text(currentAppLocalizations.alwaysOnVpn));
        for (var i = 0; i < 8; i++) {
          await tester.pump(const Duration(milliseconds: 100));
        }
      },
    ),
    skip: !_run,
    timeout: const Timeout(Duration(seconds: 300)),
  );
}
