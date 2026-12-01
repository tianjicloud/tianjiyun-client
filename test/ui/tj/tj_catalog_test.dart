import 'package:fl_clash/ui/icons/icons.dart';
import 'package:fl_clash/ui/tj/tj.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'harness.dart';

Widget _catalog() => SingleChildScrollView(
  child: Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      const TjPageHeader(
        title: 'Page title',
        actions: [
          TjChip(label: 'Beta', tone: TjChipTone.brand),
          TjChip(label: '2'),
        ],
      ),
      TjSection(
        title: 'Rows',
        footer: 'A section footer',
        children: [
          TjRow(
            leading: const GlyphIcon(AppGlyphs.info),
            title: 'Row with icon',
            subtitle: 'A subtitle that explains it',
            onTap: () {},
          ),
          TjRow.nav(title: 'Navigation', value: 'Value', onTap: () {}),
          TjRow.toggle(title: 'Toggle', value: true, onChanged: (_) {}),
          TjRow.check(title: 'Checked', selected: true, onTap: () {}),
          TjRow.check(title: 'Unchecked', selected: false, onTap: () {}),
          TjRow.value(title: 'Read only', value: '42'),
          TjRow(title: 'Destructive', destructive: true, onTap: () {}),
        ],
      ),
      const Padding(
        padding: EdgeInsets.all(TjSpace.lg),
        child: Wrap(
          spacing: TjSpace.xs,
          runSpacing: TjSpace.xs,
          children: [
            TjChip(label: 'Neutral'),
            TjChip(label: 'Brand', tone: TjChipTone.brand),
            TjChip(label: 'OK', tone: TjChipTone.ok, dot: true),
            TjChip(label: 'Warn', tone: TjChipTone.warn, dot: true),
            TjChip(label: 'Danger', tone: TjChipTone.danger, dot: true),
          ],
        ),
      ),
      TjSection(
        title: 'Lines',
        children: [
          TjLineRow(
            regionCode: 'HK',
            name: 'Hong Kong 01',
            tags: const ['IEPL'],
            delayMs: 86,
            onTap: () {},
          ),
          TjLineRow(
            regionCode: 'JP',
            name: 'Japan 02',
            delayMs: 210,
            selected: true,
            onTap: () {},
          ),
          const TjLineRow(
            regionCode: 'US',
            name: 'United States 03',
            testing: true,
          ),
          const TjLineRow(
            regionCode: 'SG',
            name: 'Singapore 04',
            timeout: true,
          ),
          const TjLineRow(regionCode: 'DE', name: 'Germany 05'),
        ],
      ),
      const Padding(
        padding: EdgeInsets.all(TjSpace.lg),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: TjStat(label: 'Download', value: '12.4', unit: 'MB/s'),
            ),
            Expanded(
              child: TjStat(
                label: 'Upload',
                value: '1.2',
                unit: 'MB/s',
                size: TjStatSize.large,
              ),
            ),
          ],
        ),
      ),
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: TjSpace.lg),
        child: Wrap(
          spacing: TjSpace.xs,
          runSpacing: TjSpace.xs,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            TjButton.primary(label: 'Primary', onPressed: () {}),
            TjButton.secondary(label: 'Secondary', onPressed: () {}),
            TjButton.plain(label: 'Plain', onPressed: () {}),
            TjButton.primary(label: 'Busy', onPressed: () {}, busy: true),
            const TjButton.primary(label: 'Disabled'),
            TjButton.secondary(
              label: 'Small',
              onPressed: () {},
              size: TjButtonSize.small,
            ),
            TjButton.primary(
              label: 'Icon',
              onPressed: () {},
              icon: const GlyphIcon(AppGlyphs.check),
            ),
          ],
        ),
      ),
      const Padding(
        padding: EdgeInsets.all(TjSpace.lg),
        child: Column(
          children: [
            TjNotice(
              level: TjNoticeLevel.info,
              title: 'Info',
              message: 'Something to know',
              actionLabel: 'Learn more',
            ),
            SizedBox(height: TjSpace.sm),
            TjNotice(
              level: TjNoticeLevel.warn,
              title: 'Warning',
              message: 'Something to watch',
            ),
            SizedBox(height: TjSpace.sm),
            TjNotice(
              level: TjNoticeLevel.danger,
              title: 'Danger',
              message: 'Something broke',
            ),
          ],
        ),
      ),
      const TjNoticeSlot(
        height: 96,
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: TjSpace.lg),
          child: TjNotice(
            level: TjNoticeLevel.info,
            title: 'Slotted notice',
            message: 'It fades in here',
          ),
        ),
      ),
      TjEmpty(
        message: 'Nothing here yet',
        actionLabel: 'Retry',
        onAction: () {},
      ),
      const TjSheet(title: 'Sheet in a page', child: Text('Sheet body')),
    ],
  ),
);

void main() {
  for (final brightness in Brightness.values) {
    for (final mobile in [true, false]) {
      testWidgets('the catalog builds in $brightness, mobile: $mobile', (
        tester,
      ) async {
        final size = Size(mobile ? 390 : 1100, 2400);
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        await tester.pumpWidget(
          tjHarness(
            _catalog(),
            brightness: brightness,
            mobile: mobile,
            width: size.width,
          ),
        );
        await tester.pump();
        expect(tester.takeException(), isNull);
        expect(find.byType(TjSection), findsWidgets);
      });
    }
  }
}
