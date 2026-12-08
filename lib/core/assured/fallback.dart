/// Pure decision core for the assured-line auto fallback, per tianjiv3
/// docs/secure-subscription-v1.md section 5. Probes and events go in; the line
/// new connections take and the notice to show come out.
enum AssuredLine { assured, cn2 }

enum AssuredNotice {
  none,
  assuredNotStarted,
  networkUnavailable,
  securityError,
  revoked,
}

// Section-5 copy, authoritative until the UI maps these to localized strings.
const assuredNotStartedTitle = '保障服务未启动';
const assuredNotStartedDetail = '当前使用普通 CN2';
const assuredNetworkUnavailable = '网络不可用';

class AssuredFallbackDecision {
  const AssuredFallbackDecision(this.line, this.notice);

  final AssuredLine line;
  final AssuredNotice notice;

  @override
  bool operator ==(Object other) =>
      other is AssuredFallbackDecision &&
      other.line == line &&
      other.notice == notice;

  @override
  int get hashCode => Object.hash(line, notice);

  @override
  String toString() => 'AssuredFallbackDecision($line, $notice)';
}

class AssuredFallbackController {
  AssuredFallbackController({
    required bool hasEntitlement,
    required bool autoMode,
    DateTime Function()? clock,
    this.failThreshold = 3,
    this.successThreshold = 3,
    this.backupResidency = const Duration(seconds: 60),
  }) : _hasEntitlement = hasEntitlement,
       _autoMode = autoMode,
       _clock = clock ?? DateTime.now;

  final int failThreshold;
  final int successThreshold;
  final Duration backupResidency;
  final DateTime Function() _clock;

  bool _hasEntitlement;
  bool _autoMode;
  bool _manual = false;
  bool _revoked = false;
  bool _securityError = false;
  bool _snapshotValid = true;

  bool? _cn2Ok;
  int _assuredFailStreak = 0;
  int _assuredSuccessStreak = 0;

  AssuredLine _line = AssuredLine.assured;
  DateTime? _fallbackSince;

  AssuredFallbackDecision get decision {
    if (!_hasEntitlement) {
      return const AssuredFallbackDecision(AssuredLine.cn2, AssuredNotice.none);
    }
    if (_revoked) {
      final line = _cn2Ok == true ? AssuredLine.cn2 : AssuredLine.assured;
      return AssuredFallbackDecision(line, AssuredNotice.revoked);
    }
    if (_securityError) {
      return AssuredFallbackDecision(_line, AssuredNotice.securityError);
    }
    if (_line == AssuredLine.cn2) {
      return _cn2Ok == false
          ? const AssuredFallbackDecision(
              AssuredLine.cn2,
              AssuredNotice.networkUnavailable,
            )
          : const AssuredFallbackDecision(
              AssuredLine.cn2,
              AssuredNotice.assuredNotStarted,
            );
    }
    if (_assuredDown && _cn2Ok == false) {
      return const AssuredFallbackDecision(
        AssuredLine.assured,
        AssuredNotice.networkUnavailable,
      );
    }
    return const AssuredFallbackDecision(
      AssuredLine.assured,
      AssuredNotice.none,
    );
  }

  bool get _assuredDown =>
      !_snapshotValid || _assuredFailStreak >= failThreshold;

  bool get _autoActive =>
      _autoMode && _hasEntitlement && !_manual && !_revoked && !_securityError;

  void setAutoMode(bool value) => _autoMode = value;

  void setEntitlement(bool value) {
    _hasEntitlement = value;
    if (!value) _reset();
  }

  /// A manual line choice or an explicit routing rule freezes auto switching.
  void setManual(bool value) => _manual = value;

  void onAssuredProbe({required bool ok}) {
    if (ok) {
      _assuredSuccessStreak++;
      _assuredFailStreak = 0;
    } else {
      _assuredFailStreak++;
      _assuredSuccessStreak = 0;
    }
    _evaluate();
  }

  void onCn2Probe({required bool ok}) {
    _cn2Ok = ok;
    _evaluate();
  }

  /// Snapshot expired: stop assured forwarding; move only once CN2 is confirmed.
  void onSnapshotInvalid() {
    _snapshotValid = false;
    _evaluate();
  }

  void onSnapshotRefreshed() {
    _snapshotValid = true;
    _evaluate();
  }

  /// Certificate, pin or signature error: surface alone, never relax auth.
  void onSecurityError() {
    _securityError = true;
  }

  void clearSecurityError() => _securityError = false;

  /// Device revoked or entitlement lost: disable assured; CN2 on its own right.
  void onRevoked() => _revoked = true;

  void _evaluate() {
    if (!_autoActive) return;
    if (_line == AssuredLine.assured) {
      if (_assuredDown && _cn2Ok == true) {
        _line = AssuredLine.cn2;
        _fallbackSince = _clock();
        _assuredSuccessStreak = 0;
      }
      return;
    }
    final since = _fallbackSince;
    final resident = since == null ? Duration.zero : _clock().difference(since);
    if (_assuredSuccessStreak >= successThreshold &&
        resident >= backupResidency) {
      _line = AssuredLine.assured;
      _fallbackSince = null;
      _assuredFailStreak = 0;
    }
  }

  void _reset() {
    _manual = false;
    _revoked = false;
    _securityError = false;
    _snapshotValid = true;
    _cn2Ok = null;
    _assuredFailStreak = 0;
    _assuredSuccessStreak = 0;
    _line = AssuredLine.assured;
    _fallbackSince = null;
  }
}
