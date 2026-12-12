import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:fl_clash/common/system.dart';
import 'package:fl_clash/common/theme_background.dart';
import 'package:fl_clash/models/models.dart';
import 'package:fl_clash/plugins/app.dart';
import 'package:fl_clash/providers/app.dart';
import 'package:fl_clash/providers/config.dart';
import 'package:fl_clash/ui/tj/tj.dart';
import 'package:fl_clash/views/theme.dart';
import 'package:fl_clash/views/theme_presets.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:prism_ui/prism_ui.dart' show ContextMenuRegion, PressSurface;

import '../helpers/app_paths.dart';
import '../helpers/test_app.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late ProviderContainer container;
  late Directory temp;

  setUp(() {
    container = ProviderContainer();
    system.isDesktopOverride = false;
    system.isAndroidOverride = false;
    temp = Directory.systemTemp.createTempSync('appearance-fixes');
    themeBackgroundPath = () async => '${temp.path}/current.jpg';
    savedThemeBackgroundPath = (id) async => '${temp.path}/saved-$id.jpg';
    refreshThemeBackground();
  });

  setUp(() => useAppPaths(temp));

  tearDown(() {
    container.dispose();
    system.isDesktopOverride = null;
    system.isAndroidOverride = null;
    themeBackgroundPickerOverride = null;
    temp.deleteSync(recursive: true);
  });

  Future<void> pumpAt(WidgetTester tester, Size size) async {
    container.read(viewSizeProvider.notifier).value = size;
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const TestApp(child: ThemeView(business: true)),
      ),
    );
    await tester.pumpAndSettle();
  }

  ThemeProps readTheme() => container.read(themeSettingProvider);
  void writeTheme(ThemeProps Function(ThemeProps) update) =>
      container.read(themeSettingProvider.notifier).update(update);

  group('deleting the look in use', () {
    const dusk = SavedThemeProps(
      id: 'dusk-look',
      name: 'Dusk look',
      primaryColor: 0xFF112233,
      background: 'dusk',
    );

    Future<void> deleteFromMenu(WidgetTester tester, String name) async {
      final card = find
          .descendant(
            of: find.byType(ContextMenuRegion),
            matching: find.textContaining(name, findRichText: true),
          )
          .first;
      await tester.ensureVisible(card);
      await tester.longPress(card);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Delete').last);
      await tester.pumpAndSettle();
    }

    testWidgets('falls back to the default preset, image and accent too', (
      tester,
    ) async {
      final image = File('${temp.path}/saved-img-look.jpg')
        ..writeAsBytesSync([1]);
      File('${temp.path}/current.jpg').writeAsBytesSync([1]);
      const saved = SavedThemeProps(
        id: 'img-look',
        name: 'Room',
        primaryColor: 0xFF445566,
        background: 'custom',
        customBackgroundOverlay: 2,
        customBackgroundId: 'img-look',
      );
      writeTheme(
        (state) => state.copyWith(
          savedThemes: [saved],
          primaryColor: saved.primaryColor,
          background: 'custom',
          customBackgroundOverlay: 2,
          customBackgroundId: 'img-look',
        ),
      );
      await pumpAt(tester, const Size(390, 844));

      await deleteFromMenu(tester, 'Room');
      for (var i = 0; i < 5; i++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 50)),
        );
        await tester.pump();
      }

      final theme = readTheme();
      expect(theme.savedThemes, isEmpty);
      expect(theme.background, 'solid');
      expect(theme.customBackgroundId, isNull);
      expect(theme.customBackgroundOverlay, 1);
      expect(theme.primaryColor, themePresets.first.primaryColor);
      expect(matchingThemePreset(theme, desktop: false)?.id, 'default');
      expect(image.existsSync(), isFalse);
      expect(File('${temp.path}/current.jpg').existsSync(), isFalse);
    });

    testWidgets('falls back to the last preset used when one is known', (
      tester,
    ) async {
      writeTheme(
        (state) => applyThemePreset(
          state,
          themePresets[2],
          desktop: false,
        ).copyWith(savedThemes: [dusk]),
      );
      writeTheme((state) => applySavedTheme(state, dusk));
      expect(readTheme().lastPresetId, 'aurora');
      await pumpAt(tester, const Size(390, 844));

      await deleteFromMenu(tester, 'Dusk look');

      expect(readTheme().background, 'aurora');
      expect(readTheme().primaryColor, themePresets[2].primaryColor);
      expect(readTheme().savedThemes, isEmpty);
    });

    testWidgets('leaves the look alone when another one is deleted', (
      tester,
    ) async {
      const other = SavedThemeProps(
        id: 'other',
        name: 'Other look',
        primaryColor: 0xFF778899,
        background: 'mist',
      );
      writeTheme(
        (state) =>
            applySavedTheme(state.copyWith(savedThemes: [dusk, other]), dusk),
      );
      await pumpAt(tester, const Size(390, 844));

      await deleteFromMenu(tester, 'Other look');

      expect(readTheme().savedThemes.map((item) => item.id), ['dusk-look']);
      expect(readTheme().background, 'dusk');
      expect(readTheme().primaryColor, 0xFF112233);
    });
  });

  group('theme_presets', () {
    test('old settings without a last preset fall back to the default', () {
      final theme = ThemeProps.fromJson(const {'background': 'dusk'});
      expect(theme.lastPresetId, isNull);
      expect(fallbackThemePreset(theme).id, 'default');
      expect(
        fallbackThemePreset(theme.copyWith(lastPresetId: 'gone')).id,
        'default',
      );
      expect(
        ThemeProps.fromJson(
          jsonDecode(jsonEncode(theme.copyWith(lastPresetId: 'aurora')))
              as Map<String, Object?>,
        ).lastPresetId,
        'aurora',
      );
    });

    test('a preset applied after the look in use is the one to return to', () {
      const saved = SavedThemeProps(
        id: 'a',
        name: 'A',
        primaryColor: 0xFF123456,
        background: 'dusk',
      );
      final theme = applySavedTheme(
        applyThemePreset(
          const ThemeProps(),
          themePresets[4],
          desktop: false,
        ).copyWith(savedThemes: [saved]),
        saved,
      );
      final after = themeAfterDeletingSaved(theme, saved, desktop: false);
      expect(after.background, 'gold');
      expect(after.savedThemes, isEmpty);
    });
  });

  group('image picker', () {
    Future<void> openPanel(WidgetTester tester) async {
      await pumpAt(tester, const Size(390, 844));
      await tester.ensureVisible(find.text('Colors and background'));
      await tester.tap(find.text('Colors and background'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Custom image'));
    }

    testWidgets('a second tap while one is open is ignored', (tester) async {
      var calls = 0;
      final open = Completer<File?>();
      themeBackgroundPickerOverride = () {
        calls++;
        return open.future;
      };
      await openPanel(tester);

      await tester.tap(find.text('Custom image'));
      await tester.pump();
      await tester.tap(find.text('Custom image'));
      await tester.pump();
      expect(calls, 1);

      open.complete(null);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Custom image'));
      await tester.pump();
      expect(calls, 2, reason: 'free again once the first one ended');
      expect(tester.takeException(), isNull);
    });

    testWidgets('cancelling is silent', (tester) async {
      themeBackgroundPickerOverride = () async => null;
      await openPanel(tester);
      await tester.tap(find.text('Custom image'));
      await tester.pumpAndSettle();

      expect(readTheme().background, isNot('custom'));
      expect(find.textContaining('Couldn’t open'), findsNothing);
      expect(find.textContaining('Exception'), findsNothing);
    });

    testWidgets('a failure shows a friendly message, not the exception', (
      tester,
    ) async {
      themeBackgroundPickerOverride = () async => throw PlatformException(
        code: 'already_active',
        message: 'Image picker is already active',
      );
      await openPanel(tester);
      await tester.tap(find.text('Custom image'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));

      expect(
        find.text('Couldn’t open the photo library. Please try again later.'),
        findsOneWidget,
      );
      expect(find.textContaining('PlatformException'), findsNothing);
      expect(find.textContaining('already active'), findsNothing);
    });
  });

  group('press feedback stays on the card', () {
    // The pressed surface is the card; the label under it is not inside.
    void expectCardOnly(
      WidgetTester tester,
      Finder surface,
      Finder label, {
      required double height,
    }) {
      expect(surface, findsOneWidget);
      expect(tester.getSize(surface).height, closeTo(height, 0.5));
      expect(
        find.descendant(of: surface, matching: label),
        findsNothing,
        reason: 'the label is not pressed with the card',
      );
      expect(
        tester.getTopLeft(label).dy,
        greaterThanOrEqualTo(tester.getBottomRight(surface).dy),
      );
    }

    Finder tiles() => find.byWidgetPredicate(
      (widget) => widget.runtimeType.toString() == '_PressTile',
    );

    // The label, the card it sits under, and that card's pressed surface.
    (Finder, Finder) tileOf(String name) {
      final label = find
          .descendant(
            of: tiles(),
            matching: find.text(name, findRichText: true),
          )
          .first;
      final tile = find.ancestor(of: label, matching: tiles()).first;
      return (
        label,
        find.descendant(of: tile, matching: find.byType(PressSurface)),
      );
    }

    testWidgets('theme row cards, the custom card included', (tester) async {
      await pumpAt(tester, const Size(390, 844));
      for (final name in ['Default', 'Custom']) {
        final (label, surface) = tileOf(name);
        await tester.ensureVisible(label);
        expectCardOnly(tester, surface, label, height: 120);
        expect(tester.getSize(surface).width, 96);
      }
    });

    testWidgets('tapping a theme name still chooses it', (tester) async {
      await pumpAt(tester, const Size(390, 844));
      await tester.ensureVisible(find.text('Minimal'));
      await tester.tap(find.text('Minimal'));
      await tester.pumpAndSettle();
      expect(matchingThemePreset(readTheme(), desktop: false)?.id, 'minimal');
    });

    testWidgets('the custom image tile of the panel', (tester) async {
      await pumpAt(tester, const Size(390, 844));
      await tester.ensureVisible(find.text('Colors and background'));
      await tester.tap(find.text('Colors and background'));
      await tester.pumpAndSettle();
      final (label, surface) = tileOf('Custom image');
      await tester.ensureVisible(label);
      final width = tester.getSize(surface).width;
      expectCardOnly(tester, surface, label, height: width * 4 / 3);
    });

    testWidgets('launcher icons', (tester) async {
      system.isAndroidOverride = true;
      final channel = App().methodChannel;
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(
            channel,
            (call) async => call.method == 'getLauncherIcon' ? 'default' : null,
          );
      addTearDown(
        () => TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(channel, null),
      );
      await pumpAt(tester, const Size(390, 844));
      final surface = find.byKey(const ValueKey('launcher-icon-aurora'));
      await tester.ensureVisible(surface);
      final label = find.descendant(
        of: find.ancestor(of: surface, matching: tiles()).first,
        matching: find.text('Aurora'),
      );
      expectCardOnly(tester, surface, label, height: 60);
      expect(tester.getSize(surface).width, 60);
    });
  });

  group('page header', () {
    testWidgets('uses the shared T2 header at 390', (tester) async {
      system.isDesktopOverride = false;
      await pumpAt(tester, const Size(390, 844));
      final header = find.byKey(const ValueKey('appearance-header'));
      expect(header, findsOneWidget);
      expect(tester.widget(header), isA<TjSubpageHeader>());
      final back = find.descendant(
        of: header,
        matching: find.byType(TjSubpageBackButton),
      );
      expect(
        tester.getSize(
          find.descendant(of: back, matching: find.byType(PressSurface)),
        ),
        const Size(36, 36),
      );
      expect(
        find.descendant(of: header, matching: find.byTooltip('Back')),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: header,
          matching: find.text('Appearance and personalization'),
        ),
        findsOneWidget,
      );
    });

    testWidgets('uses the desktop "Settings / title" bar at 22/700 at 1280', (
      tester,
    ) async {
      system.isDesktopOverride = true;
      addTearDown(() => system.isDesktopOverride = null);
      await pumpAt(tester, const Size(1280, 800));
      final header = find.byKey(const ValueKey('appearance-header'));
      expect(header, findsOneWidget);
      expect(tester.widget(header), isA<TjDesktopSubpageBar>());
      expect(
        find.descendant(
          of: header,
          matching: find.byType(TjDesktopBackChevron),
        ),
        findsOneWidget,
      );
      final title = find.descendant(
        of: header,
        matching: find.text('Settings / Appearance and personalization'),
      );
      expect(title, findsOneWidget);
      final style = tester.renderObject<RenderParagraph>(title).text.style!;
      expect(style.fontSize, 22);
      expect(style.fontWeight, FontWeight.w700);
    });
  });
}
