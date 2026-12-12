import 'dart:io';

import 'package:fl_clash/common/system.dart';
import 'package:fl_clash/common/theme_background.dart';
import 'package:fl_clash/providers/app.dart';
import 'package:fl_clash/ui/tj/tj.dart';
import 'package:fl_clash/views/dashboard/widgets/segmented.dart';
import 'package:fl_clash/views/theme.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:prism_ui/prism_ui.dart' show BuildContextExtension;

import '../../helpers/app_paths.dart';
import '../../helpers/test_app.dart';
import 'harness.dart';

TextStyle _styleOf(WidgetTester tester, String text) =>
    tester.widget<Text>(find.text(text).first).style!;

Future<void> _pump(WidgetTester tester, Widget child) async {
  await tester.pumpWidget(
    tjHarness(
      Align(
        alignment: Alignment.topCenter,
        child: SizedBox(width: 390, child: child),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('appearance page', () {
    late ProviderContainer container;
    late Directory temp;

    setUp(() {
      container = ProviderContainer();
      system.isDesktopOverride = false;
      system.isAndroidOverride = false;
      temp = Directory.systemTemp.createTempSync('type-blocks');
      themeBackgroundPath = () async => '${temp.path}/current.jpg';
      savedThemeBackgroundPath = (id) async => '${temp.path}/saved-$id.jpg';
      refreshThemeBackground();
      useAppPaths(temp);
    });

    tearDown(() {
      container.dispose();
      system.isDesktopOverride = null;
      system.isAndroidOverride = null;
      temp.deleteSync(recursive: true);
    });

    testWidgets('its card titles are block titles, 17 semibold', (
      tester,
    ) async {
      const size = Size(390, 844);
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

      final title = _styleOf(tester, 'Text size');
      expect(title.fontSize, 17);
      expect(title.fontWeight, FontWeight.w600);
    });
  });

  testWidgets('a title above a grouped card is a 12 muted group title', (
    tester,
  ) async {
    await _pump(
      tester,
      const TjSection(
        title: 'Ports',
        children: [TjRow(title: 'Mixed port')],
      ),
    );
    final context = tester.element(find.text('Ports'));
    final style = _styleOf(tester, 'Ports');
    expect(style.fontSize, 12);
    expect(style.fontWeight, FontWeight.w400);
    expect(style.color, context.colorScheme.onSurfaceVariant);
  });

  testWidgets('a segmented control sets 13, semibold only where chosen', (
    tester,
  ) async {
    await _pump(
      tester,
      BusinessSegmented<int>(
        selected: 0,
        onSelected: (_) {},
        items: const [
          BusinessSegment(value: 0, label: 'Live'),
          BusinessSegment(value: 1, label: 'Recent'),
        ],
      ),
    );
    final chosen = _styleOf(tester, 'Live');
    final other = _styleOf(tester, 'Recent');
    expect(chosen.fontSize, 13);
    expect(chosen.fontWeight, FontWeight.w600);
    expect(other.fontSize, 13);
    expect(other.fontWeight, FontWeight.w400);
  });

  testWidgets('an empty state titles itself 16 semibold', (tester) async {
    await _pump(tester, const TjEmpty(message: 'Nothing here'));
    final title = _styleOf(tester, 'Nothing here');
    expect(title.fontSize, 16);
    expect(title.fontWeight, FontWeight.w600);
  });
}
