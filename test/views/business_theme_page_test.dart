import 'package:fl_clash/providers/app.dart';
import 'package:fl_clash/providers/config.dart';
import 'package:fl_clash/views/theme.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/test_app.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late ProviderContainer container;

  setUp(() {
    container = ProviderContainer();
  });

  tearDown(() => container.dispose());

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

  for (final size in const [Size(320, 640), Size(390, 844), Size(1280, 800)]) {
    testWidgets('business theme page has no overflow at ${size.width}', (
      tester,
    ) async {
      await pumpAt(tester, size);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('text size presets scale the app text', (tester) async {
    const size = Size(390, 844);
    container.read(viewSizeProvider.notifier).value = size;
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: Consumer(
          builder: (context, ref, _) {
            final textScale = ref.watch(
              themeSettingProvider.select((state) => state.textScale),
            );
            return TestApp(
              textScale: textScale.enable ? textScale.scale : null,
              child: Builder(
                builder: (context) {
                  final factor = MediaQuery.textScalerOf(context).scale(1);
                  return Column(
                    children: [
                      Text('factor=$factor', key: const ValueKey('factor')),
                      const Expanded(child: ThemeView(business: true)),
                    ],
                  );
                },
              ),
            );
          },
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('factor=1.0'), findsOneWidget);

    await tester.ensureVisible(find.text('Large'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Large'));
    await tester.pumpAndSettle();
    expect(find.text('factor=1.1'), findsOneWidget);

    await tester.ensureVisible(find.text('Extra large'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Extra large'));
    await tester.pumpAndSettle();
    expect(find.text('factor=1.2'), findsOneWidget);

    await tester.ensureVisible(find.text('Standard'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Standard'));
    await tester.pumpAndSettle();
    expect(find.text('factor=1.0'), findsOneWidget);
  });
}
