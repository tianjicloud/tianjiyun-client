import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/models/models.dart';
import 'package:fl_clash/providers/providers.dart';
import 'package:fl_clash/state.dart';
import 'package:fl_clash/ui/tj/tj.dart';
import 'package:fl_clash/views/proxies/card.dart';
import 'package:fl_clash/views/proxies/common.dart';
import 'package:fl_clash/views/proxies/list.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/test_app.dart';
import '../../helpers/test_profiles.dart';

const _longName =
    '🇯🇵 Japan Tokyo Premium Residential Exit 01 — very long name';
const _proxy = Proxy(name: _longName, type: 'Shadowsocks');
const _group = Group(
  name: 'Auto Select Group With A Long Name',
  type: GroupType.Selector,
  hidden: false,
  now: _longName,
  all: [_proxy],
);

ProviderContainer _container() {
  // A third-party subscription: the upstream proxy cards and list headers.
  final profile = Profile.normal(url: 'https://example.com/sub').copyWith(
    currentGroupName: _group.name,
    selectedMap: {_group.name: _longName},
  );
  final container = ProviderContainer(
    overrides: [
      profilesProvider.overrideWith(() => TestProfiles([profile])),
      currentProfileIdProvider.overrideWithBuild((_, _) => profile.id),
      groupsProvider.overrideWithValue(const [_group]),
      selectedMapProvider.overrideWithValue({_group.name: _longName}),
      viewModeProvider.overrideWithValue(ViewMode.desktop),
    ],
  );
  globalState.container = container;
  return container;
}

/// Whether [finder]'s paragraph shows every line it lays out.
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
  for (final scale in [1.0, 1.4]) {
    for (final type in ProxyCardType.values) {
      testWidgets('a ${type.name} proxy card fits its row at $scale', (
        tester,
      ) async {
        tester.view.physicalSize = const Size(800, 600);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        final container = _container();
        addTearDown(container.dispose);
        container
            .read(delayDataSourceProvider.notifier)
            .setDelay(const Delay(name: _longName, url: 'probe', value: 123));
        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: TestApp(
              textScale: scale,
              child: Builder(
                builder: (context) => Align(
                  alignment: Alignment.topLeft,
                  child: SizedBox(
                    key: const ValueKey('cell'),
                    width: 180,
                    height: getItemHeight(type),
                    child: ProxyCard(
                      groupName: _group.name,
                      testUrl: 'probe',
                      proxy: _proxy,
                      groupType: GroupType.Selector,
                      type: type,
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pump(const Duration(milliseconds: 300));
        expect(tester.takeException(), isNull);

        final context = tester.element(find.byType(ProxyCard));
        final measure = globalState.measure;
        final name = find.textContaining('Japan Tokyo');
        final nameStyle = tester.renderObject<RenderParagraph>(name).text.style;
        final rowTitle = TjText.rowTitle(context);
        expect(nameStyle?.fontSize, rowTitle.fontSize);
        expect(nameStyle?.height, rowTitle.height);
        final lines = type == ProxyCardType.compact ? 1 : 2;
        expect(
          tester.getSize(name).height,
          moreOrLessEquals(
            measure.lineHeight(TjText.rowTitle) * lines,
            epsilon: 0.01,
          ),
        );
        _expectUnclipped(tester, name, 'name');
        _expectUnclipped(tester, find.text('Shadowsocks'), 'type');

        {
          final delay = find.text('123 ms');
          final delayStyle = tester
              .renderObject<RenderParagraph>(delay)
              .text
              .style;
          final microStrong = TjText.microStrong(context);
          expect(delayStyle?.fontSize, microStrong.fontSize);
          expect(delayStyle?.height, microStrong.height);
          expect(delayStyle?.fontWeight, microStrong.fontWeight);
          _expectUnclipped(tester, delay, 'delay');
        }

        // The card's content ends inside the extent the grid gives it.
        final cell = tester.getRect(find.byKey(const ValueKey('cell')));
        for (final text in tester.widgetList<RichText>(
          find.descendant(
            of: find.byType(ProxyCard),
            matching: find.byType(RichText),
          ),
        )) {
          final rect = tester.getRect(find.byWidget(text));
          expect(rect.bottom, lessThanOrEqualTo(cell.bottom + 0.01));
        }
      });
    }

    testWidgets('a list group header shows its summary line at $scale', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(800, 600);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final container = _container();
      addTearDown(container.dispose);
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: TestApp(
            textScale: scale,
            child: Builder(
              builder: (context) => Align(
                alignment: Alignment.topLeft,
                child: SizedBox(
                  width: 420,
                  height: listHeaderHeight,
                  child: ListHeader(
                    enterAnimated: false,
                    group: _group,
                    onChange: (_) {},
                    onScrollToSelected: (_) {},
                    isExpand: true,
                    unfolded: false,
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 300));
      expect(tester.takeException(), isNull);

      final context = tester.element(find.byType(ListHeader));
      final measure = globalState.measure;
      // The proxy in use stands in the summary slot until a delay test; the
      // slot was once sized from a line-height factor, about one pixel.
      final selected = find.descendant(
        of: find.byType(ListHeader),
        matching: find.textContaining('Japan Tokyo'),
      );
      expect(
        tester.getSize(selected).height,
        moreOrLessEquals(
          measure.lineHeight(TjText.captionStrong),
          epsilon: 0.01,
        ),
      );
      _expectUnclipped(tester, selected, 'summary');

      final groupName = find.text(_group.name);
      final nameStyle = tester
          .renderObject<RenderParagraph>(groupName)
          .text
          .style;
      expect(nameStyle?.fontSize, TjText.bodyStrong(context).fontSize);
      expect(nameStyle?.height, TjText.bodyStrong(context).height);
      _expectUnclipped(tester, groupName, 'group name');
    });
  }
}
