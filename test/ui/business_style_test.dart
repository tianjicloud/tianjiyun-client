import 'package:fl_clash/ui/business_style.dart';
import 'package:fl_clash/ui/fonts.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:prism_ui/prism_ui.dart';

import '../helpers/test_app.dart';

Future<BuildContext> _context(WidgetTester tester) async {
  late BuildContext context;
  await tester.pumpWidget(
    TestApp(
      child: Builder(
        builder: (inner) {
          context = inner;
          return const SizedBox.shrink();
        },
      ),
    ),
  );
  return context;
}

void main() {
  test('the expiry notice swaps its whole palette with the brightness', () {
    for (final brightness in Brightness.values) {
      final dark = brightness == Brightness.dark;
      expect(
        BusinessPalette.expiryContainerFor(brightness),
        dark
            ? BusinessPalette.expiryBackgroundDark
            : BusinessPalette.expiryBackground,
      );
      expect(
        BusinessPalette.expiryBorderFor(brightness),
        dark ? BusinessPalette.expiryBorderDark : BusinessPalette.expiryBorder,
      );
      expect(
        BusinessPalette.expiryForegroundFor(brightness),
        dark ? BusinessPalette.expiryTextDark : BusinessPalette.expiryText,
      );
    }
  });

  test('a delay is good below 150 ms, slow below 300 ms and bad past that', () {
    final scheme = ColorScheme.fromSeed(seedColor: BusinessPalette.blue);
    final good = BusinessPalette.connectedForegroundFor(scheme.brightness);
    final warn = BusinessPalette.warningForegroundFor(scheme.brightness);
    expect(businessDelayColor(scheme, null), scheme.onSurfaceVariant);
    final bad = BusinessPalette.errorForegroundFor(scheme.brightness);
    expect(businessDelayColor(scheme, 149), good);
    expect(businessDelayColor(scheme, 150), warn);
    expect(businessDelayColor(scheme, 299), warn);
    expect(businessDelayColor(scheme, 300), bad);
    expect(businessDelayColor(scheme, -1), bad);
  });

  testWidgets('addresses, protocols and metrics are set in the mono face', (
    tester,
  ) async {
    final context = await _context(tester);
    final mono = FontFamily.jetBrainsMono.value;
    for (final style in [
      BusinessText.proxyProtocol(context),
      BusinessText.customRuleContent(context),
      BusinessText.inlineIp(context),
    ]) {
      expect(style.fontFamily, mono);
    }
    for (final style in [
      BusinessText.quickLineDelay(context),
      BusinessText.dnsPreviewTitle(context),
      BusinessText.customEditorTitle(context),
      BusinessText.subscriptionPlanName(context),
      BusinessText.subscriptionMetricValue(context),
      BusinessText.quickMetaCompact(context),
    ]) {
      expect(style.fontFamily, isNot(mono));
    }
  });

  testWidgets('delays keep tabular figures so they do not shift as they tick', (
    tester,
  ) async {
    final context = await _context(tester);
    const tabular = FontFeature.tabularFigures();
    for (final style in [
      BusinessText.quickDelay(context),
      BusinessText.quickDelay(context, compact: true),
      BusinessText.quickDelay(context, mobile: true),
      BusinessText.quickLineDelay(context),
    ]) {
      expect(style.fontFeatures, contains(tabular));
    }
  });

  testWidgets('selection and emphasis only change the weight', (tester) async {
    final context = await _context(tester);
    final tab = BusinessText.customEditorTab(context, selected: false);
    final selectedTab = BusinessText.customEditorTab(context, selected: true);
    expect(selectedTab.fontSize, tab.fontSize);
    expect(selectedTab.fontWeight, FontWeight.w600);
    expect(tab.fontWeight, FontWeight.w400);
    final path = BusinessText.connectionPath(context);
    final emphasized = BusinessText.connectionPath(context, emphasized: true);
    expect(emphasized.fontSize, path.fontSize);
    expect(emphasized.fontWeight, FontWeight.w700);
    expect(path.fontWeight, FontWeight.w500);
    for (final compact in [false, true]) {
      for (final mobile in [false, true]) {
        final unit = BusinessText.quickUnit(
          context,
          mobile: mobile,
          compact: compact,
        );
        expect(unit.fontSize, mobile || compact ? 10 : 11);
      }
    }
  });

  test('the primary palette derives a readable on-primary and a gradient', () {
    expect(onPrimaryFor(const Color(0xFF000000)), const Color(0xFFFFFFFF));
    expect(
      onPrimaryFor(const Color(0xFFFFFFFF)),
      isNot(const Color(0xFFFFFFFF)),
    );
    final scheme = ColorScheme.fromSeed(seedColor: const Color(0xFF6666FB));
    expect(
      readablePrimaryScheme(scheme).onPrimary,
      onPrimaryFor(scheme.primary),
    );
    expect(BusinessPalette.gradient(scheme).colors, hasLength(2));
  });

  testWidgets('every business text style resolves against its context', (
    tester,
  ) async {
    final context = await _context(tester);
    final styles = <TextStyle>[
      BusinessText.countryCode(context),
      BusinessText.proxyProtocol(context),
      BusinessText.subscriptionTitle(context),
      BusinessText.subscriptionPlanName(context, desktop: true),
      BusinessText.subscriptionMetricValue(context, desktop: true),
      BusinessText.homeBrand(context),
      BusinessText.homeLineName(context, desktop: false),
      BusinessText.homeMetricValue(context, desktop: false),
      BusinessText.homeUsageValue(context, desktop: true),
      BusinessText.appInitial(context, size: 30),
      BusinessText.linesNodeTitle(context, emphasized: false),
      BusinessText.linesNodeTitle(context, emphasized: true),
      BusinessText.notice(context),
      BusinessText.diagnosticsCount(context, mobile: false),
      BusinessText.diagnosticsCount(context, mobile: true),
      BusinessText.diagnosticsCountLabel(context, mobile: false),
      BusinessText.diagnosticsCountLabel(context, mobile: true),
      BusinessText.diagnosticsCheckTitle(context, mobile: false),
      BusinessText.diagnosticsCheckTitle(context, mobile: true),
      BusinessText.controlLabel(context),
      BusinessText.sceneNote(context),
    ];
    for (final style in styles) {
      expect(style.fontSize, isNotNull);
    }
  });
}
