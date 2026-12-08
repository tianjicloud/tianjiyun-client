import 'package:fl_clash/common/constant.dart';
import 'package:fl_clash/common/line_switch.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final start = DateTime.utc(2026, 12, 8, 12);

  List<int?> mostlyFailed(int count) => [
    for (var index = 0; index < count; index++)
      index == 0 ? 120 : delayTimedOutValue,
  ];

  group('delayRoundMostlyFailed', () {
    test('fails when at least 90% of five or more nodes are down', () {
      expect(delayRoundMostlyFailed(mostlyFailed(10)), isTrue);
      expect(delayRoundMostlyFailed(const [-1, -1, -1, -1, -1]), isTrue);
    });

    test('passes a round with fewer than five nodes', () {
      expect(delayRoundMostlyFailed(mostlyFailed(4)), isFalse);
    });

    test('passes a round above the failure ratio', () {
      expect(
        delayRoundMostlyFailed([-1, -1, -1, -1, -1, -1, -1, -1, 100, 200]),
        isFalse,
      );
    });
  });

  group('shouldSwitchToIpNodes', () {
    test('triggers on two failing rounds a minute apart', () {
      expect(
        shouldSwitchToIpNodes([
          DelayRound(at: start, delays: mostlyFailed(10)),
          DelayRound(
            at: start.add(const Duration(seconds: 60)),
            delays: mostlyFailed(10),
          ),
        ]),
        isTrue,
      );
    });

    test('does not trigger on a single round', () {
      expect(
        shouldSwitchToIpNodes([
          DelayRound(at: start, delays: mostlyFailed(10)),
        ]),
        isFalse,
      );
    });

    test('does not trigger when the rounds are less than a minute apart', () {
      expect(
        shouldSwitchToIpNodes([
          DelayRound(at: start, delays: mostlyFailed(10)),
          DelayRound(
            at: start.add(const Duration(seconds: 59)),
            delays: mostlyFailed(10),
          ),
        ]),
        isFalse,
      );
    });

    test('does not trigger when the node count is below five', () {
      expect(
        shouldSwitchToIpNodes([
          DelayRound(at: start, delays: mostlyFailed(4)),
          DelayRound(
            at: start.add(const Duration(seconds: 60)),
            delays: mostlyFailed(4),
          ),
        ]),
        isFalse,
      );
    });
  });

  group('ipNodesExpired', () {
    test('expires after 24 hours', () {
      expect(
        ipNodesExpired(start, start.add(const Duration(hours: 24))),
        isTrue,
      );
      expect(
        ipNodesExpired(start, start.add(const Duration(hours: 23))),
        isFalse,
      );
    });
  });
}
