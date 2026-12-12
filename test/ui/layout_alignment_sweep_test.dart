import 'package:fl_clash/ui/icons/icons.dart';
import 'package:fl_clash/ui/tj/tj.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:prism_ui/prism_ui.dart';

import '../helpers/test_app.dart';

const _contentWidth = 680.0;

void main() {
  for (final size in [const Size(1280, 800), const Size(1600, 1000)]) {
    testWidgets('desktop subpage content aligns at $size', (tester) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        TestApp(
          homeBuilder: (child) =>
              ViewScope(size: size, isMobile: false, child: child),
          child: TjSubpageLayout(
            title: 'Page',
            desktopCrumb: 'Parent',
            actions: [
              TjHeaderAction(
                glyph: AppGlyphs.upload,
                tooltip: 'Upload',
                onPressed: () {},
              ),
            ],
            children: [
              const Text('Description', key: ValueKey('description')),
              Expanded(
                child: Builder(
                  builder: (context) => ListView(
                    padding: EdgeInsets.symmetric(
                      horizontal: TjSpace.pageGutter(context),
                    ),
                    children: const [
                      SizedBox(
                        key: ValueKey('firstCard'),
                        width: _contentWidth,
                        height: 80,
                        child: ColoredBox(color: Color(0xffeeeeee)),
                      ),
                    ],
                  ),
                ),
              ),
              const Align(
                alignment: AlignmentDirectional.bottomStart,
                child: SizedBox(
                  key: ValueKey('bottomAction'),
                  width: _contentWidth,
                  height: 48,
                  child: ColoredBox(color: Color(0xffdddddd)),
                ),
              ),
            ],
          ),
        ),
      );
      await tester.pumpAndSettle();

      final description = tester.getRect(
        find.byKey(const ValueKey('description')),
      );
      final card = tester.getRect(find.byKey(const ValueKey('firstCard')));
      final action = tester.getRect(find.byKey(const ValueKey('bottomAction')));
      final upload = tester.getRect(find.byType(TjHeaderAction));
      final bar = tester.getRect(find.byType(TjDesktopSubpageBar));
      expect(description.left, 32);
      expect(card.left, description.left);
      expect(action.left, card.left);
      expect(bar.width, _contentWidth + 64);
      expect(upload.right, lessThanOrEqualTo(card.right));
      expect(tester.takeException(), isNull);
    });

    testWidgets('desktop detail action aligns with content at $size', (
      tester,
    ) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        TestApp(
          homeBuilder: (child) =>
              ViewScope(size: size, isMobile: false, child: child),
          child: TjDetailPage(
            title: 'Detail',
            desktopCrumb: 'Parent',
            actions: [
              IconButtonData(
                glyph: AppGlyphs.reset,
                tooltip: 'Reset',
                onPressed: () {},
              ),
            ],
            children: [
              const SizedBox(
                key: ValueKey('detailCard'),
                width: _contentWidth,
                height: 80,
              ),
            ],
          ),
        ),
      );
      await tester.pumpAndSettle();

      final card = tester.getRect(find.byKey(const ValueKey('detailCard')));
      final action = tester.getRect(find.byType(TjHeaderAction));
      expect(action.right, card.right);
      expect(card.width, _contentWidth);
      expect(tester.takeException(), isNull);
    });
  }
}
