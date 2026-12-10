import 'package:fl_clash/ui/feedback/feedback.dart';
import 'package:fl_clash/ui/icons/icons.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:prism_ui/prism_ui.dart';

import '../../helpers/test_app.dart';

Future<void> _pump(
  WidgetTester tester,
  Widget child, {
  bool reducedMotion = false,
  TargetPlatform? platform,
}) async {
  debugDefaultTargetPlatformOverride = platform;
  await tester.pumpWidget(
    TestApp(
      child: MediaQuery(
        data: MediaQueryData(
          size: const Size(400, 800),
          disableAnimations: reducedMotion,
        ),
        child: Center(child: child),
      ),
    ),
  );
}

DrawnCheckPainter _checkPainter(WidgetTester tester) {
  final paint = tester.widget<CustomPaint>(
    find
        .descendant(
          of: find.byType(DrawnCheck).first,
          matching: find.byType(CustomPaint),
        )
        .first,
  );
  return paint.painter! as DrawnCheckPainter;
}

double _boltOffset(WidgetTester tester) {
  final transform = tester
      .widget<Transform>(
        find
            .descendant(
              of: find.byType(TestingBolt),
              matching: find.byType(Transform),
            )
            .first,
      )
      .transform;
  return transform.getTranslation().y;
}

void main() {
  tearDown(() => debugDefaultTargetPlatformOverride = null);

  group('DrawnCheck', () {
    testWidgets('draws from nothing to the full check', (tester) async {
      await _pump(tester, const DrawnCheck());
      expect(_checkPainter(tester).progress, 0);
      await tester.pump(FeedbackTokens.checkDraw ~/ 2);
      expect(_checkPainter(tester).progress, greaterThan(0));
      expect(_checkPainter(tester).progress, lessThan(1));
      await tester.pump(FeedbackTokens.checkDraw);
      expect(_checkPainter(tester).progress, 1);
    });

    testWidgets('reduced motion shows the finished check at once', (
      tester,
    ) async {
      await _pump(tester, const DrawnCheck(), reducedMotion: true);
      expect(_checkPainter(tester).progress, 1);
    });

    testWidgets('circled draws a ring around the check', (tester) async {
      await _pump(tester, const DrawnCheck(circled: true), reducedMotion: true);
      final painter = _checkPainter(tester);
      expect(painter.circled, isTrue);
      expect(painter.progress, 1);
    });

    testWidgets('appears when it becomes visible and hides when it leaves', (
      tester,
    ) async {
      var visible = false;
      late StateSetter setState;
      await _pump(
        tester,
        StatefulBuilder(
          builder: (context, setter) {
            setState = setter;
            return DrawnCheck(visible: visible);
          },
        ),
      );
      expect(_checkPainter(tester).progress, 0);
      setState(() => visible = true);
      await tester.pump();
      expect(_checkPainter(tester).progress, 0);
      await tester.pump(FeedbackTokens.checkDraw ~/ 2);
      expect(_checkPainter(tester).progress, greaterThan(0));
      await tester.pump(FeedbackTokens.checkDraw);
      expect(_checkPainter(tester).progress, 1);
      setState(() => visible = false);
      await tester.pump();
      expect(_checkPainter(tester).progress, 0);
    });
  });

  group('TestingBolt', () {
    testWidgets('lifts while a test runs and rests when it ends', (
      tester,
    ) async {
      await _pump(tester, const TestingBolt(testing: true));
      final first = _boltOffset(tester);
      await tester.pump(const Duration(milliseconds: 250));
      final second = _boltOffset(tester);
      expect(second, isNot(equals(first)));

      await tester.pumpWidget(const SizedBox.shrink());
      await _pump(tester, const TestingBolt(testing: false));
      expect(_boltOffset(tester), 0);
      await tester.pump(const Duration(milliseconds: 250));
      expect(_boltOffset(tester), 0);
    });

    testWidgets('reduced motion leaves the bolt still', (tester) async {
      await _pump(
        tester,
        const TestingBolt(testing: true),
        reducedMotion: true,
      );
      expect(_boltOffset(tester), 0);
      await tester.pump(const Duration(milliseconds: 250));
      expect(_boltOffset(tester), 0);
    });
  });

  group('RollingNumber', () {
    testWidgets('shows its first value while it rolls in', (tester) async {
      await _pump(
        tester,
        const RollingNumber(value: '100', style: TextStyle()),
      );
      expect(find.text('100'), findsOneWidget);
      await tester.pump(FeedbackTokens.numberRoll);
      expect(find.text('100'), findsOneWidget);
    });

    testWidgets('rolls the old value out and the new one in', (tester) async {
      await _pump(
        tester,
        const RollingNumber(value: '100', style: TextStyle()),
      );
      await tester.pump(FeedbackTokens.numberRoll);
      await _pump(
        tester,
        const RollingNumber(value: '200', style: TextStyle()),
      );
      await tester.pump(FeedbackTokens.numberRoll ~/ 2);
      expect(find.text('100'), findsOneWidget);
      expect(find.text('200'), findsOneWidget);
      await tester.pump(FeedbackTokens.numberRoll);
      expect(find.text('100'), findsNothing);
      expect(find.text('200'), findsOneWidget);
    });

    testWidgets('reduced motion snaps to the new value', (tester) async {
      await _pump(
        tester,
        const RollingNumber(value: '100', style: TextStyle()),
        reducedMotion: true,
      );
      await _pump(
        tester,
        const RollingNumber(value: '200', style: TextStyle()),
        reducedMotion: true,
      );
      expect(find.text('100'), findsNothing);
      expect(find.text('200'), findsOneWidget);
    });
  });

  group('BusyIcon', () {
    testWidgets('shows one state at a time', (tester) async {
      await _pump(tester, const BusyIcon(phase: BusyPhase.idle));
      expect(find.byType(GlyphIcon), findsOneWidget);
      expect(find.byType(ActivityIndicator), findsNothing);

      await _pump(tester, const BusyIcon(phase: BusyPhase.busy));
      await tester.pump(FeedbackTokens.state);
      expect(find.byType(ActivityIndicator), findsOneWidget);

      await _pump(tester, const BusyIcon(phase: BusyPhase.success));
      await tester.pump(FeedbackTokens.state);
      expect(find.byType(DrawnCheck), findsOneWidget);

      await _pump(tester, const BusyIcon(phase: BusyPhase.failure));
      await tester.pump(FeedbackTokens.state);
      expect(
        find.descendant(
          of: find.byType(BusyIcon),
          matching: find.byType(GlyphIcon),
        ),
        findsOneWidget,
      );
    });
  });

  group('BusyAction', () {
    Widget host({
      required Future<bool> Function() action,
      Duration hold = const Duration(milliseconds: 20),
    }) => TestApp(
      child: BusyAction(
        key: UniqueKey(),
        minimum: const Duration(milliseconds: 10),
        hold: hold,
        action: action,
        builder: (context, phase, onPressed) =>
            GestureDetector(onTap: onPressed, child: Text(phase.name)),
      ),
    );

    testWidgets('runs busy, success, then idle', (tester) async {
      await tester.pumpWidget(host(action: () async => true));
      expect(find.text('idle'), findsOneWidget);
      await tester.tap(find.text('idle'));
      await tester.pump();
      expect(find.text('busy'), findsOneWidget);
      await tester.pump(const Duration(milliseconds: 20));
      await tester.pump();
      expect(find.text('success'), findsOneWidget);
      await tester.pump(const Duration(milliseconds: 30));
      expect(find.text('idle'), findsOneWidget);
    });

    testWidgets('a false result and a throw both end in failure', (
      tester,
    ) async {
      await tester.pumpWidget(host(action: () async => false));
      await tester.tap(find.text('idle'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 20));
      await tester.pump();
      expect(find.text('failure'), findsOneWidget);

      await tester.pumpWidget(
        host(
          action: () async {
            throw Exception('boom');
          },
        ),
      );
      await tester.tap(find.text('idle'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 20));
      await tester.pump();
      expect(find.text('failure'), findsOneWidget);
    });

    testWidgets('leaves no result timer behind when it unmounts', (
      tester,
    ) async {
      await tester.pumpWidget(host(action: () async => true));
      await tester.tap(find.text('idle'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 20));
      await tester.pump();
      expect(find.text('success'), findsOneWidget);
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(seconds: 2));
      expect(tester.takeException(), isNull);
    });
  });

  testWidgets('every platform gets the same feedback widgets', (tester) async {
    for (final platform in TargetPlatform.values) {
      await _pump(
        tester,
        const Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            DrawnCheck(),
            TestingBolt(testing: true),
            BusyIcon(phase: BusyPhase.success),
          ],
        ),
        platform: platform,
      );
      await tester.pump(FeedbackTokens.checkDraw);
      expect(_checkPainter(tester).progress, 1);
      expect(
        find.descendant(
          of: find.byType(BusyIcon),
          matching: find.byType(DrawnCheck),
        ),
        findsOneWidget,
      );
      final first = _boltOffset(tester);
      await tester.pump(const Duration(milliseconds: 250));
      expect(_boltOffset(tester), isNot(equals(first)));
    }
    debugDefaultTargetPlatformOverride = null;
  });
}
