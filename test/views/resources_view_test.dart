import 'dart:io';

import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/models/models.dart';
import 'package:fl_clash/providers/app.dart';
import 'package:fl_clash/providers/config.dart';
import 'package:fl_clash/providers/database.dart';
import 'package:fl_clash/state.dart';
import 'package:fl_clash/ui/icons/icons.dart';
import 'package:fl_clash/ui/tj/tj.dart';
import 'package:fl_clash/views/resources.dart';
import 'package:fl_clash/widgets/widgets.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' hide context;

import '../helpers/app_paths.dart';
import '../helpers/context_menu.dart';
import '../helpers/glyph_finders.dart';
import '../helpers/test_app.dart';
import '../helpers/test_database_providers.dart';
import 'package:prism_ui/prism_ui.dart';

void main() {
  setUp(() {
    mitmFeature = true;
    addTearDown(() => mitmFeature = false);
  });

  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory home;

  setUpAll(() async {
    home = Directory.systemTemp.createTempSync('flclash-resources-');
    await useAppPaths(home);
  });

  tearDownAll(() {
    if (home.existsSync()) home.deleteSync(recursive: true);
  });

  // `getFileInfo` stats the file on the real event loop, outside fake-async.
  Future<void> settle(WidgetTester tester, {int rounds = 1}) async {
    for (var i = 0; i < rounds; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 20)),
      );
      await tester.pump(const Duration(milliseconds: 50));
    }
  }

  ProviderContainer createContainer({
    List<IconSet> iconSets = const [],
    List<ClashProvider> ruleProviders = const [],
    List<Script> scripts = const [],
    List<MitmModule> modules = const [],
  }) {
    final container = ProviderContainer(
      overrides: [
        iconSetsProvider.overrideWith(() => TestIconSets(iconSets)),
        clashProvidersProvider.overrideWith(
          () => TestClashProviders(ruleProviders),
        ),
        scriptsProvider.overrideWith(() => TestScripts(scripts)),
        mitmModulesProvider.overrideWith(() => TestMitmModules(modules)),
      ],
    );
    addTearDown(container.dispose);
    globalState.container = container;
    return container;
  }

  Future<void> pumpUntilFound(WidgetTester tester, Finder finder) async {
    for (var i = 0; i < 100; i++) {
      await settle(tester);
      if (finder.evaluate().isNotEmpty) {
        return;
      }
    }
    fail('timed out waiting for $finder');
  }

  testWidgets('a geo row opens its link editor without a per-row action', (
    tester,
  ) async {
    const size = Size(1000, 1000);
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final container = createContainer();
    container.read(viewSizeProvider.notifier).update((_) => size);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const TestApp(child: ResourcesView()),
      ),
    );
    await pumpUntilFound(tester, find.text(GeoResource.MMDB.name));
    await tester.pumpAndSettle();

    expect(find.text(currentAppLocalizations.geoResources), findsOneWidget);
    for (final type in GeoResource.values) {
      final row = find.ancestor(
        of: find.text(type.name),
        matching: find.byType(TjRowContent),
      );
      expect(row, findsOneWidget);
      expect(
        find.descendant(of: row, matching: find.byType(Switch)),
        findsNothing,
      );
      expect(
        find.descendant(of: row, matching: find.byGlyph(AppGlyphs.more)),
        findsNothing,
      );
    }
    expect(find.byType(FutureBuilder<FileInfo?>), findsNWidgets(4));
    for (final url in defaultGeoXUrl.values) {
      expect(find.text(url), findsNothing);
    }

    await tester.tap(find.text(GeoResource.MMDB.name));
    await tester.pumpAndSettle();

    expect(
      find.descendant(
        of: find.byType(UpdateGeoUrlFormDialog),
        matching: find.text(defaultGeoXUrl[GeoResource.MMDB]!),
      ),
      findsOneWidget,
    );
    expect(tester.takeException(), null);

    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('a switch row turns auto update on and reveals its interval', (
    tester,
  ) async {
    const size = Size(1000, 1000);
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final container = createContainer();
    container.read(viewSizeProvider.notifier).update((_) => size);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const TestApp(child: ResourcesView()),
      ),
    );
    final l10n = currentAppLocalizations;
    await pumpUntilFound(tester, find.text(l10n.autoUpdate));
    await tester.pumpAndSettle();

    bool autoUpdate() => container.read(patchClashConfigProvider).geoAutoUpdate;
    final interval = find.text(l10n.resourceUpdateInterval);

    expect(find.byTooltip(l10n.update), findsOneWidget);
    expect(
      find.descendant(
        of: find.byType(AppBar),
        matching: find.byGlyph(AppGlyphs.more),
      ),
      findsNothing,
    );
    expect(autoUpdate(), isFalse);
    expect(interval, findsNothing);

    await tester.tap(find.text(l10n.autoUpdate));
    await tester.pumpAndSettle();
    expect(autoUpdate(), isTrue);
    expect(tester.widget<Switch>(find.byType(Switch)).value, isTrue);
    expect(
      find.text('${defaultClashConfig.geoUpdateInterval} ${l10n.hours}'),
      findsOneWidget,
    );

    await tester.tap(interval);
    await tester.pumpAndSettle();
    expect(find.byType(InputDialog), findsOneWidget);
    expect(
      find.text(defaultClashConfig.geoUpdateInterval.toString()),
      findsOneWidget,
    );

    await tester.enterText(find.byType(TextFormField), '6');
    await tester.tap(find.text(l10n.submit));
    await tester.pumpAndSettle();

    expect(find.byType(InputDialog), findsNothing);
    expect(container.read(patchClashConfigProvider).geoUpdateInterval, 6);
    expect(find.text('6 ${l10n.hours}'), findsOneWidget);

    await tester.tap(find.byType(Switch));
    await tester.pumpAndSettle();
    expect(autoUpdate(), isFalse);
    expect(interval, findsNothing);
    expect(tester.takeException(), null);

    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('refreshes the update time once the core finishes updating', (
    tester,
  ) async {
    const size = Size(1000, 1000);
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final file = File(join(home.path, MMDB))
      ..writeAsBytesSync([0])
      ..setLastModifiedSync(DateTime.now().subtract(const Duration(days: 3)));
    addTearDown(file.deleteSync);

    final container = createContainer();
    container.read(viewSizeProvider.notifier).update((_) => size);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const TestApp(child: ResourcesView()),
      ),
    );
    final l10n = currentAppLocalizations;
    await pumpUntilFound(tester, find.text(1.traffic.show));
    expect(find.text(l10n.daysAgo(3)), findsOneWidget);

    final updatingKeys = container.read(updatingKeysProvider.notifier);
    final key = GeoResource.MMDB.updatingKey;
    final operation = updatingKeys.start(key, scope: UpdatingScope.core);
    await settle(tester);
    await tester.pump(const Duration(seconds: 1));
    final geoItem = find.ancestor(
      of: find.text(GeoResource.MMDB.name),
      matching: find.byType(TjRowContent),
    );
    expect(
      find.descendant(of: geoItem, matching: find.byType(ActivityIndicator)),
      findsOneWidget,
    );
    expect(find.text(1.traffic.show), findsNothing);

    file.writeAsBytesSync(List.filled(2048, 0));
    await settle(tester, rounds: 5);
    expect(find.text(l10n.daysAgo(3)), findsOneWidget);

    updatingKeys.stop(key, operation);
    await pumpUntilFound(tester, find.text(2048.traffic.show));
    await tester.pump(const Duration(seconds: 1));

    expect(find.text(l10n.justNow), findsOneWidget);
    expect(find.text(l10n.daysAgo(3)), findsNothing);
    expect(find.byType(ActivityIndicator), findsNothing);
    expect(tester.takeException(), null);

    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('a row opens its actions from a context menu', (tester) async {
    const size = Size(1000, 1000);
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    String? copied;
    final messenger = tester.binding.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
      if (call.method == 'Clipboard.setData') {
        copied = (call.arguments as Map)['text'] as String;
      }
      return null;
    });
    addTearDown(
      () => messenger.setMockMethodCallHandler(SystemChannels.platform, null),
    );

    final container = createContainer();
    container.read(viewSizeProvider.notifier).update((_) => size);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const TestApp(child: ResourcesView()),
      ),
    );
    await pumpUntilFound(tester, find.text(GeoResource.MMDB.name));

    final l10n = currentAppLocalizations;
    Future<void> openMenu(String title) async {
      await rightClick(tester, find.text(title));
      await tester.pumpAndSettle();
    }

    await openMenu(GeoResource.MMDB.name);
    expect(find.text(l10n.sync), findsOneWidget);
    expect(find.text(l10n.edit), findsOneWidget);
    await tester.tap(find.text(l10n.copyLink));
    await tester.pumpAndSettle();
    expect(copied, defaultGeoXUrl[GeoResource.MMDB]);

    container
        .read(updatingKeysProvider.notifier)
        .start(GeoResource.MMDB.updatingKey);
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    await rightClick(tester, find.text(GeoResource.MMDB.name));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(find.text(l10n.copyLink), findsOneWidget);
    expect(find.text(l10n.sync), findsNothing);
    expect(tester.takeException(), null);

    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('shows every row in one step once all are ready', (tester) async {
    const size = Size(1000, 1400);
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final container = createContainer();
    container.read(viewSizeProvider.notifier).update((_) => size);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: TestApp(
          child: Builder(
            builder: (context) => TextButton(
              onPressed: () => Navigator.of(context).push(
                HostPageRoute<void>(builder: (_) => const ResourcesView()),
              ),
              child: const Text('open'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pump();
    expect(find.text(GeoResource.MMDB.name), findsNothing);

    final l10n = currentAppLocalizations;
    await pumpUntilFound(tester, find.text(GeoResource.MMDB.name));
    expect(find.text(l10n.unknown), findsNWidgets(GeoResource.values.length));
    await tester.pumpAndSettle();
    expect(tester.takeException(), null);

    await tester.pumpWidget(const SizedBox.shrink());
  });
}
