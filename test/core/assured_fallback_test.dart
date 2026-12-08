import 'package:fl_clash/core/assured/fallback.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  AssuredFallbackController controller({
    bool hasEntitlement = true,
    bool autoMode = true,
    DateTime Function()? clock,
  }) => AssuredFallbackController(
    hasEntitlement: hasEntitlement,
    autoMode: autoMode,
    clock: clock,
  );

  void failAssured(AssuredFallbackController c, int n) {
    for (var i = 0; i < n; i++) {
      c.onAssuredProbe(ok: false);
    }
  }

  void passAssured(AssuredFallbackController c, int n) {
    for (var i = 0; i < n; i++) {
      c.onAssuredProbe(ok: true);
    }
  }

  test('starts on the assured line with no notice', () {
    expect(
      controller().decision,
      const AssuredFallbackDecision(AssuredLine.assured, AssuredNotice.none),
    );
  });

  test('three assured failures with CN2 up fall back to CN2', () {
    final c = controller();
    c.onCn2Probe(ok: true);
    failAssured(c, 2);
    expect(c.decision.line, AssuredLine.assured);
    failAssured(c, 1);
    expect(
      c.decision,
      const AssuredFallbackDecision(
        AssuredLine.cn2,
        AssuredNotice.assuredNotStarted,
      ),
    );
  });

  test('both lines down reports network unavailable, stays on assured', () {
    final c = controller();
    c.onCn2Probe(ok: false);
    failAssured(c, 3);
    expect(
      c.decision,
      const AssuredFallbackDecision(
        AssuredLine.assured,
        AssuredNotice.networkUnavailable,
      ),
    );
  });

  test('recovers only after three successes and 60s residency', () {
    var now = DateTime(2026, 12, 9, 0, 0, 0);
    final c = controller(clock: () => now);
    c.onCn2Probe(ok: true);
    failAssured(c, 3);
    expect(c.decision.line, AssuredLine.cn2);

    now = now.add(const Duration(seconds: 90));
    passAssured(c, 2);
    expect(c.decision.line, AssuredLine.cn2, reason: 'under success threshold');
    passAssured(c, 1);
    expect(c.decision.line, AssuredLine.assured);
    expect(c.decision.notice, AssuredNotice.none);
  });

  test('three successes without residency keeps CN2', () {
    var now = DateTime(2026, 12, 9, 0, 0, 0);
    final c = controller(clock: () => now);
    c.onCn2Probe(ok: true);
    failAssured(c, 3);
    now = now.add(const Duration(seconds: 10));
    passAssured(c, 3);
    expect(c.decision.line, AssuredLine.cn2);
  });

  test('snapshot invalid with CN2 up falls back immediately', () {
    final c = controller();
    c.onCn2Probe(ok: true);
    c.onSnapshotInvalid();
    expect(
      c.decision,
      const AssuredFallbackDecision(
        AssuredLine.cn2,
        AssuredNotice.assuredNotStarted,
      ),
    );
  });

  test('security error surfaces alone and does not switch lines', () {
    final c = controller();
    c.onCn2Probe(ok: true);
    c.onSecurityError();
    failAssured(c, 5);
    expect(c.decision.notice, AssuredNotice.securityError);
    expect(c.decision.line, AssuredLine.assured);
  });

  test('revoked disables assured and uses CN2 when available', () {
    final c = controller();
    c.onCn2Probe(ok: true);
    c.onRevoked();
    expect(
      c.decision,
      const AssuredFallbackDecision(AssuredLine.cn2, AssuredNotice.revoked),
    );
  });

  test('no entitlement always yields CN2 with no notice', () {
    final c = controller(hasEntitlement: false);
    c.onCn2Probe(ok: true);
    failAssured(c, 5);
    expect(
      c.decision,
      const AssuredFallbackDecision(AssuredLine.cn2, AssuredNotice.none),
    );
  });

  test('manual selection freezes auto switching', () {
    final c = controller();
    c.setManual(true);
    c.onCn2Probe(ok: true);
    failAssured(c, 5);
    expect(c.decision.line, AssuredLine.assured);
  });

  test('a single success resets the failure streak', () {
    final c = controller();
    c.onCn2Probe(ok: true);
    failAssured(c, 2);
    passAssured(c, 1);
    failAssured(c, 2);
    expect(c.decision.line, AssuredLine.assured, reason: 'streak was broken');
  });
}
