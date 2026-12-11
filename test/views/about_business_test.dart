import 'dart:io';

import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/providers/providers.dart';
import 'package:fl_clash/state.dart';
import 'package:fl_clash/views/about.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../helpers/app_paths.dart';
import '../helpers/preferences.dart';
import '../helpers/test_app.dart';
import '../helpers/traffic_stats_store.dart';

Future<void> _pump(
  WidgetTester tester, {
  required Size size,
  required bool desktop,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  final container = ProviderContainer(overrides: [idleTrafficStatsOverride()]);
  addTearDown(container.dispose);
  container.read(viewSizeProvider.notifier).value = size;
  system.isDesktopOverride = desktop;
  system.isAndroidOverride = !desktop;
  addTearDown(() {
    system.isDesktopOverride = null;
    system.isAndroidOverride = null;
  });
  globalState.container = container;
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: const TestApp(
        locale: Locale('zh', 'CN'),
        child: AboutView(business: true, showCheckUpdate: false),
      ),
    ),
  );
  await tester.pump(const Duration(milliseconds: 300));
  await tester.pump(const Duration(milliseconds: 100));
}

void main() {
  setUpAll(() async {
    await useAppPaths(Directory('build/_tmp/about-test'));
    await mockPreferences();
    globalState.appEnv = 'preview';
    globalState.previewBuild = 2026121104;
    globalState.packageInfo = PackageInfo(
      appName: 'TianjiCloud',
      packageName: 'org.tianjiyun.app',
      version: '0.9.104',
      buildNumber: '1',
    );
    await preferences.setLastBackupAt(DateTime(2025, 12, 10, 9, 12));
  });

  testWidgets('business about shows the design groups and version', (
    tester,
  ) async {
    kTianjiCloudBackupEnabled = true;
    addTearDown(() => kTianjiCloudBackupEnabled = false);
    await _pump(tester, size: const Size(390, 2000), desktop: false);
    final l = currentAppLocalizations;
    expect(find.text(l.about), findsOneWidget);
    expect(find.textContaining('0.9.104-preview.2026121104'), findsOneWidget);
    expect(find.text(l.backupAndRestore), findsOneWidget);
    expect(find.text(l.businessWebDavBackup), findsOneWidget);
    expect(find.text(l.businessNotSet), findsOneWidget);
    expect(find.text(l.businessLegal), findsOneWidget);
    expect(find.text(l.disclaimer), findsOneWidget);
    expect(find.text(l.businessPrivacyTerms), findsOneWidget);
    expect(find.text(l.businessOpenSourceDescription), findsOneWidget);
  });

  testWidgets('backup rows stay hidden while the feature is off', (
    tester,
  ) async {
    kTianjiCloudBackupEnabled = false;
    await _pump(tester, size: const Size(390, 2000), desktop: false);
    final l = currentAppLocalizations;
    expect(find.text(l.backupAndRestore), findsNothing);
    expect(find.text(l.businessWebDavBackup), findsNothing);
  });

  testWidgets('business about desktop shows the breadcrumb and legal rows', (
    tester,
  ) async {
    kTianjiCloudBackupEnabled = true;
    addTearDown(() => kTianjiCloudBackupEnabled = false);
    await _pump(tester, size: const Size(1280, 2000), desktop: true);
    final l = currentAppLocalizations;
    expect(find.text('‹ ${l.settings} / ${l.about}'), findsOneWidget);
    expect(find.text(l.onboardingOpenPanel), findsOneWidget);
    expect(find.text(l.lastBackupTime), findsOneWidget);
    expect(find.text(l.businessOpenSourceProjects), findsOneWidget);
    expect(find.text(l.disclaimerPrivacyTitle), findsOneWidget);
    expect(find.text(l.businessWebDavBackup), findsNothing);
  });
}
