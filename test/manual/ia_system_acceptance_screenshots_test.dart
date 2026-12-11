import 'package:fl_clash/l10n/l10n.dart';
import 'package:fl_clash/state.dart';
import 'package:fl_clash/views/developer.dart';
import 'package:fl_clash/views/resources.dart';
import 'package:fl_clash/views/system_service.dart';
import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/app_paths.dart';
import 'ia_shot_harness.dart';

// flutter test test/manual/ia_system_acceptance_screenshots_test.dart \
//   --dart-define=RUN_IA_SCREENSHOTS=true
const _run = bool.fromEnvironment('RUN_IA_SCREENSHOTS');

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    await AppLocalizations.load(const Locale('zh', 'CN'));
    globalState.appEnv = 'dev';
    final home = Directory.systemTemp.createTempSync('ia-system-');
    addTearDown(() => home.deleteSync(recursive: true));
    await useAppPaths(home);
  });

  for (final dark in [false, true]) {
    final suffix = dark ? '_dark' : '';
    testWidgets(
      'system_service$suffix',
      (tester) async => renderIaPage(
        tester,
        filename: 'system_service$suffix.png',
        size: const Size(390, 844),
        desktop: false,
        dark: dark,
        page: (context) =>
            SystemServiceView(readinessNameReader: () async => 'notReady'),
        verify: () => expect(find.text('安装'), findsOneWidget),
      ),
      skip: !_run,
      timeout: const Timeout(Duration(seconds: 300)),
    );
    testWidgets(
      'developer$suffix',
      (tester) async => renderIaPage(
        tester,
        filename: 'developer$suffix.png',
        size: const Size(390, 844),
        desktop: false,
        dark: dark,
        page: (context) => const DeveloperView(business: true),
      ),
      skip: !_run,
      timeout: const Timeout(Duration(seconds: 300)),
    );
    testWidgets(
      'resources$suffix',
      (tester) async => renderIaPage(
        tester,
        filename: 'resources$suffix.png',
        size: const Size(390, 844),
        desktop: false,
        dark: dark,
        page: (context) => const ResourcesView(),
        afterPump: (tester) async {
          for (var i = 0; i < 5; i++) {
            await tester.runAsync(
              () => Future<void>.delayed(const Duration(milliseconds: 50)),
            );
            await tester.pump(const Duration(milliseconds: 100));
          }
        },
        verify: () => expect(find.text('Geo 数据'), findsOneWidget),
      ),
      skip: !_run,
      timeout: const Timeout(Duration(seconds: 300)),
    );
  }
}
