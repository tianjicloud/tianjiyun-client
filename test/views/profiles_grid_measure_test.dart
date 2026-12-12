import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/models/models.dart';
import 'package:fl_clash/providers/providers.dart';
import 'package:fl_clash/state.dart';
import 'package:fl_clash/ui/tj/tj.dart';
import 'package:fl_clash/views/profiles/profiles.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:prism_ui/prism_ui.dart';

import '../helpers/test_app.dart';
import '../helpers/test_profiles.dart';

void _expectUnclipped(WidgetTester tester, Finder finder, String reason) {
  final paragraph = tester.renderObject<RenderParagraph>(finder);
  final needed = paragraph.getMinIntrinsicHeight(paragraph.size.width);
  expect(
    paragraph.size.height,
    greaterThanOrEqualTo(needed - 0.01),
    reason: '$reason: ${paragraph.size.height} < $needed',
  );
}

void main() {
  for (final (mode, size) in [
    (ViewMode.mobile, const Size(390, 844)),
    (ViewMode.desktop, const Size(1280, 800)),
  ]) {
    for (final scale in [1.0, 1.4]) {
      testWidgets('a profile card fits its grid row, ${mode.name} $scale', (
        tester,
      ) async {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        // Third-party subscriptions: the grid the business page replaces.
        final profiles = [
          Profile.normal(
            label: 'A third-party subscription with a rather long name',
            url: 'https://example.com/a',
          ).copyWith(
            subscriptionInfo: SubscriptionInfo(
              total: 100 * 1024 * 1024 * 1024,
              expire: DateTime(2030, 1, 2).millisecondsSinceEpoch ~/ 1000,
            ),
          ),
          Profile.normal(label: 'Home', url: 'https://example.com/b'),
        ];
        final container = ProviderContainer(
          overrides: [
            viewModeProvider.overrideWithValue(mode),
            profilesProvider.overrideWith(() => TestProfiles(profiles)),
            currentProfileIdProvider.overrideWithBuild(
              (_, _) => profiles.first.id,
            ),
          ],
        );
        addTearDown(container.dispose);
        globalState.container = container;
        container.read(viewSizeProvider.notifier).value = size;
        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: TestApp(textScale: scale, child: const ProfilesView()),
          ),
        );
        await tester.pump(const Duration(milliseconds: 700));
        expect(tester.takeException(), isNull);

        final measure = globalState.measure;
        final extent =
            measure.lineHeight(TjText.title2) +
            4 +
            measure.lineHeight(TjText.footnote) +
            2 * listRowVerticalPadding;
        final items = find.byType(ProfileItem);
        expect(items, findsNWidgets(2));
        for (final element in items.evaluate()) {
          expect(
            tester.getSize(find.byWidget(element.widget)).height,
            moreOrLessEquals(extent, epsilon: 0.01),
          );
          final texts = find.descendant(
            of: find.byWidget(element.widget),
            matching: find.byType(RichText),
          );
          for (final text in texts.evaluate()) {
            _expectUnclipped(tester, find.byWidget(text.widget), 'profile');
          }
        }
        final title = find.textContaining('third-party');
        final style = tester.renderObject<RenderParagraph>(title).text.style;
        final title2 = TjText.title2(tester.element(title));
        expect(style?.fontSize, title2.fontSize);
        expect(style?.height, title2.height);
      });
    }
  }
}
