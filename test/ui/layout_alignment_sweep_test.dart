import 'package:fl_clash/ui/icons/icons.dart';
import 'package:fl_clash/ui/tj/tj.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:prism_ui/prism_ui.dart';

import '../helpers/test_app.dart';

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
              const SizedBox(
                key: ValueKey('firstCard'),
                height: 80,
                child: ColoredBox(color: Color(0xffeeeeee)),
              ),
              const Expanded(
                child: Align(
                  alignment: AlignmentDirectional.bottomStart,
                  child: SizedBox(
                    key: ValueKey('bottomAction'),
                    width: double.infinity,
                    height: 48,
                    child: ColoredBox(color: Color(0xffdddddd)),
                  ),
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
      final upload = tester.getRect(find.byTooltip('Upload'));
      expect(description.left, 32);
      expect(card.left, description.left);
      expect(action.left, card.left);
      expect(action.width, card.width);
      expect(upload.right, card.right);
      expect(tester.takeException(), isNull);
    });
  }
}
