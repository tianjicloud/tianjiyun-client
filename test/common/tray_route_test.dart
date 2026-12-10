import 'package:fl_clash/common/app_localizations.dart';
import 'package:fl_clash/common/tray.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/l10n/l10n.dart';
import 'package:fl_clash/manager/tray_manager.dart';
import 'package:fl_clash/models/models.dart';
import 'package:fl_clash/providers/providers.dart';
import 'package:fl_clash/state.dart';
import 'package:fl_clash/views/activity/activity_view.dart';
import 'package:fl_clash/views/diagnostics.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:prism_ui/prism_ui.dart';
import 'package:tray/tray.dart';

import '../helpers/test_app.dart';

const _channel = 'tray';

const _profile = Profile(
  id: 1,
  type: ProfileType.url,
  label: 'Tianji',
  url: 'https://sub1.tianjiyun.org/s/test_subscription_001',
  autoUpdateDuration: Duration(days: 1),
);

TrayState _trayState() => const TrayState(
  mode: Mode.rule,
  port: 7890,
  autoLaunch: false,
  systemProxy: false,
  tunEnable: false,
  isStart: false,
  groups: [],
  selectedMap: {},
  showTrayTitle: false,
  safeMode: false,
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late List<MethodCall> calls;
  late ProviderContainer container;

  setUpAll(() async {
    await AppLocalizations.load(const Locale('en'));
  });

  setUp(() {
    calls = [];
    container = ProviderContainer(
      overrides: [currentProfileProvider.overrideWithValue(_profile)],
    );
    globalState.container = container;
    Tray.instance.resetForTesting();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(const MethodChannel(_channel), (call) async {
          calls.add(call);
          return true;
        });
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(const MethodChannel(_channel), null);
    container.dispose();
  });

  Map<Object?, Object?>? showCall() {
    for (final call in calls.reversed) {
      if (call.method == 'show') return call.arguments as Map<Object?, Object?>;
    }
    return null;
  }

  Future<void> updateTray() async {
    await AppTray.forPlatform(isMacOS: true, isWindows: false).update(
      trayState: _trayState(),
      traffic: const Traffic(),
      read: container.read,
    );
  }

  Future<void> sendPlatformCall(String method, Object? arguments) async {
    final data = const StandardMethodCodec().encodeMethodCall(
      MethodCall(method, arguments),
    );
    await TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .handlePlatformMessage(_channel, data, (_) {});
  }

  Future<void> selectMenuItem(String label) async {
    final menu = showCall()?['menu'] as List<Object?>? ?? const [];
    final item = menu.cast<Map<Object?, Object?>>().firstWhere(
      (item) => item['label'] == label,
      orElse: () => throw StateError(
        'missing $label in ${menu.map((item) => (item as Map)['label'])}',
      ),
    );
    await sendPlatformCall('onMenuItemSelected', {'id': item['id']});
  }

  Future<void> resetApp(WidgetTester tester) async {
    rootNavigatorKey.currentState?.pop();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
    debugDefaultTargetPlatformOverride = null;
  }

  testWidgets('the tray diagnostics item opens the diagnostics page', (
    tester,
  ) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.macOS;
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const TestApp(child: SizedBox.shrink()),
      ),
    );
    await tester.runAsync(updateTray);
    await selectMenuItem(currentAppLocalizations.diagnosticsTitle);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.byType(DiagnosticsView), findsOneWidget);
    await resetApp(tester);
  });

  testWidgets('a second diagnostics selection does not stack a page', (
    tester,
  ) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.macOS;
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const TestApp(child: SizedBox.shrink()),
      ),
    );
    await tester.runAsync(updateTray);
    await selectMenuItem(currentAppLocalizations.diagnosticsTitle);
    await selectMenuItem(currentAppLocalizations.diagnosticsTitle);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.byType(DiagnosticsView), findsOneWidget);
    await resetApp(tester);
  });

  testWidgets('a logs notification replaces an open diagnostics page', (
    tester,
  ) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.macOS;
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const TestApp(child: TrayManager(child: SizedBox.shrink())),
      ),
    );
    await tester.runAsync(updateTray);
    await selectMenuItem(currentAppLocalizations.diagnosticsTitle);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byType(DiagnosticsView), findsOneWidget);

    await sendPlatformCall('onNotificationClicked', {'route': 'logs'});
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(container.read(activityTabProvider), ActivityTab.logs);
    expect(find.byType(ActivityView), findsOneWidget);
    expect(find.byType(DiagnosticsView), findsNothing);
    await resetApp(tester);
  });

  testWidgets('a logs notification opens activity on the logs tab', (
    tester,
  ) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.macOS;
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const TestApp(child: TrayManager(child: SizedBox.shrink())),
      ),
    );
    await tester.pump();
    await sendPlatformCall('onNotificationClicked', {'route': 'logs'});
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(container.read(activityTabProvider), ActivityTab.logs);
    expect(container.read(currentPageLabelProvider), PageLabel.tools);
    expect(find.byType(ActivityView), findsOneWidget);
    expect(find.text(currentAppLocalizations.businessActivity), findsOneWidget);
    await resetApp(tester);
  });
}
