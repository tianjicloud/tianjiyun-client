import 'package:fl_clash/ui/icons/icons.dart';
import 'package:fl_clash/ui/list_item.dart';
import 'package:fl_clash/ui/scaffold/scaffold.dart';
import 'package:fl_clash/ui/tj/tj.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:prism_ui/prism_ui.dart';

import '../helpers/test_app.dart';

void main() {
  for (final (platform, width) in [
    (TargetPlatform.android, 360.0),
    (TargetPlatform.android, 1000.0),
    (TargetPlatform.windows, 390.0),
    (TargetPlatform.windows, 1200.0),
    (TargetPlatform.macOS, 1000.0),
  ]) {
    testWidgets('business toolbar actions and back on $platform at $width', (
      tester,
    ) async {
      final size = Size(width, 800);
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      var changes = 0;
      final mobile = width < 600;
      await tester.pumpWidget(
        TestApp(
          theme: ThemeData(platform: platform),
          homeBuilder: (child) => BusinessPageStyle(
            enabled: true,
            child: ViewScope(
              size: size,
              isMobile: mobile,
              child: Navigator(
                onGenerateInitialRoutes: (_, _) => [
                  HostPageRoute<void>(builder: (_) => const Text('Parent')),
                  HostPageRoute<void>(builder: (_) => child),
                ],
              ),
            ),
          ),
          child: Scaffold(
            title: 'Resources',
            iconActions: [
              IconButtonData(
                glyph: AppGlyphs.add,
                tooltip: 'Add',
                onPressed: () => changes++,
              ),
            ],
            menuItems: [
              PopupMenuItem(label: 'Refresh all', onPressed: () => changes++),
            ],
            canSort: true,
            opaqueAppBar: true,
            body: ListView.builder(
              itemCount: 80,
              itemBuilder: (_, index) =>
                  SizedBox(height: 64, child: Text('Row $index')),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(TjPageToolbar), findsOneWidget);
      // A pushed page: the 36 card back and 17/600 on a phone, the bare
      // chevron and 22/700 on a desktop.
      final back = find.byType(
        mobile ? TjSubpageBackButton : TjDesktopBackChevron,
      );
      expect(back, findsOneWidget);
      expect(find.byType(TjBackButton), findsNothing);
      // The phone back aligns with the page content, at the page inset.
      expect(tester.getTopLeft(back).dx, mobile ? TjSpace.pageInset : 32);
      if (mobile) expect(tester.getSize(back), const Size(36, 36));
      final title = find.text('Resources');
      final context = tester.element(title);
      expect(
        DefaultTextStyle.of(context).style.fontSize,
        mobile
            ? TjText.title2(context).fontSize
            : TjText.desktopTitle(context).fontSize,
      );
      await tester.tap(find.byTooltip('Add'));
      await tester.tap(find.byTooltip('More'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Refresh all'));
      await tester.pumpAndSettle();
      expect(changes, 2);
      await tester.tap(find.byTooltip('Sort'));
      await tester.pumpAndSettle();
      expect(find.byTooltip('Add'), findsNothing);
      await tester.tap(find.byTooltip('Sort'));
      await tester.pumpAndSettle();
      final before = tester.getRect(title);
      await tester.drag(find.byType(ListView), const Offset(0, -350));
      await tester.pumpAndSettle();
      expect(tester.getRect(title), before);
      expect(find.byKey(const ValueKey('opaque-app-bar')), findsOneWidget);
      await tester.tap(back);
      await tester.pumpAndSettle();
      expect(find.text('Parent'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets(
    'business bar keeps its search field and leaves sheet headers alone',
    (tester) async {
      String? query;
      await tester.pumpWidget(
        TestApp(
          homeBuilder: (child) => BusinessPageStyle(
            enabled: true,
            child: ViewScope(
              size: const Size(390, 800),
              isMobile: true,
              child: Navigator(
                onGenerateInitialRoutes: (_, _) => [
                  HostPageRoute<void>(builder: (_) => const Text('Parent')),
                  HostPageRoute<void>(builder: (_) => child),
                ],
              ),
            ),
          ),
          child: Scaffold(
            title: 'Logs',
            searchInBar: true,
            searchState: AppBarSearchState(onSearch: (value) => query = value),
            body: Builder(
              builder: (context) => Center(
                child: TextButton(
                  onPressed: () => showSheet<void>(
                    context: context,
                    builder: (_) => const BaseScaffold(
                      title: 'Details',
                      body: SizedBox(height: 80),
                    ),
                  ),
                  child: const Text('Open details'),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Search'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(EditableText), 'error');
      expect(query, 'error');
      await tester.tap(find.byTooltip('Cancel'));
      await tester.pumpAndSettle();
      expect(find.byType(TjSubpageBackButton), findsOneWidget);
      await tester.tap(find.text('Open details'));
      await tester.pumpAndSettle();
      expect(
        find.ancestor(of: find.text('Details'), matching: find.byType(AppBar)),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('section toggles share the native Tianji row geometry and fill', (
    tester,
  ) async {
    Widget toggle(String title) => ListItem.toggle(
      title: Text(title),
      subtitle: const Text('Description'),
      value: false,
      onChanged: (_) {},
    );
    await tester.pumpWidget(
      TestApp(
        wrapInProviderScope: true,
        child: BusinessPageStyle(
          enabled: true,
          child: Column(
            children: [
              TjSection(
                first: true,
                children: [
                  toggle('Legacy'),
                  TjRow.toggle(
                    title: 'Native',
                    subtitle: 'Description',
                    value: false,
                    onChanged: (_) {},
                  ),
                ],
              ),
              ItemPositionProvider(
                position: ItemPosition.startAndEnd,
                child: toggle('Outside'),
              ),
            ],
          ),
        ),
      ),
    );
    final section = find.byType(TjSection);
    final rows = find.descendant(
      of: section,
      matching: find.byType(TjRowContent),
    );
    final switches = find.descendant(
      of: section,
      matching: find.byType(TjSwitch),
    );
    final native = tester.getRect(rows.last);
    final legacy = tester.getRect(rows.first);
    final toggleRect = tester.getRect(switches.first);
    expect(legacy.height, moreOrLessEquals(native.height));
    expect(toggleRect.center.dy, moreOrLessEquals(legacy.center.dy));
    expect(legacy.right - toggleRect.right, TjSpace.md);
    expect(tester.getTopLeft(find.text('Legacy')).dx - legacy.left, TjSpace.md);
    expect(
      find.descendant(of: section, matching: find.byType(DecorationListItem)),
      findsNothing,
    );
    for (final press in tester.widgetList<PressSurface>(
      find.descendant(of: section, matching: find.byType(PressSurface)),
    )) {
      expect(press.fill, Colors.transparent);
    }
    expect(find.byType(TjSectionDivider), findsOneWidget);
    final outside = find.byType(DecorationListItem);
    expect(outside, findsOneWidget);
    expect(
      tester.widget<DecorationListItem>(outside).contentPadding,
      const EdgeInsets.only(left: 16, right: 8),
    );
    expect(
      find.descendant(of: outside, matching: find.byType(Card)),
      findsOneWidget,
    );
  });

  testWidgets('a header and a bar draw one back button and one title edge', (
    tester,
  ) async {
    Future<({double left, double width, double titleLeft})> pumpPage({
      required bool toolbar,
    }) async {
      const size = Size(1000, 800);
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(
        TestApp(
          // A fresh navigator per page: the initial routes are built once.
          key: ValueKey(toolbar),
          theme: ThemeData(platform: TargetPlatform.android),
          homeBuilder: (child) => BusinessPageStyle(
            enabled: true,
            child: ViewScope(
              size: size,
              isMobile: false,
              child: Navigator(
                onGenerateInitialRoutes: (_, _) => [
                  HostPageRoute<void>(builder: (_) => const Text('Parent')),
                  HostPageRoute<void>(builder: (_) => child),
                ],
              ),
            ),
          ),
          child: toolbar
              ? const Scaffold(title: 'Unified', body: SizedBox.expand())
              : const _HeaderPage(),
        ),
      );
      await tester.pumpAndSettle();
      final back = find.byType(TjDesktopBackChevron);
      expect(back, findsOneWidget);
      final rect = tester.getRect(back);
      return (
        left: rect.left,
        width: rect.width,
        titleLeft: tester.getTopLeft(find.text('Unified')).dx,
      );
    }

    final header = await pumpPage(toolbar: false);
    final bar = await pumpPage(toolbar: true);
    expect(bar.left, moreOrLessEquals(header.left));
    expect(bar.width, moreOrLessEquals(header.width));
    expect(bar.titleLeft, moreOrLessEquals(header.titleLeft));
  });

  testWidgets('page rows draw the trailing arrow TjRow.nav draws', (
    tester,
  ) async {
    await tester.pumpWidget(
      TestApp(
        wrapInProviderScope: true,
        child: BusinessPageStyle(
          enabled: true,
          child: Column(
            children: [
              TjSection(
                first: true,
                children: [
                  TjRow.nav(title: 'Native', onTap: () {}),
                  ListItem.open(
                    title: const Text('Page'),
                    widget: const SizedBox(),
                    onChanged: (_) {},
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
    final arrows = tester
        .widgetList<GlyphIcon>(
          find.byWidgetPredicate(
            (widget) =>
                widget is GlyphIcon && widget.glyph == AppGlyphs.chevronForward,
          ),
        )
        .toList();
    expect(arrows, hasLength(2));
    final color = Theme.of(
      tester.element(find.byType(TjRow)),
    ).colorScheme.onSurfaceVariant;
    for (final arrow in arrows) {
      expect(arrow.size, TjChevron.rowSize);
      expect(arrow.color, color);
    }
  });
}

class _HeaderPage extends StatelessWidget {
  const _HeaderPage();

  @override
  Widget build(BuildContext context) => const Column(
    children: [
      TjPageHeader(title: 'Unified'),
      Expanded(child: SizedBox()),
    ],
  );
}
