import 'dart:async';

import 'package:fl_clash/ui/feedback/busy_icon.dart';
import 'package:fl_clash/ui/feedback/feedback_tokens.dart';
import 'package:flutter/foundation.dart';

/// The timing side of a busy action: the phase it shows, the shortest time the
/// spinner stays, the result it holds, and the timers behind both. A widget
/// only renders [phase] and calls [run]; disposal cancels every timer.
class BusyController extends ChangeNotifier {
  BusyController({
    this.minimum = FeedbackTokens.busyMin,
    this.hold = FeedbackTokens.resultHold,
  });

  final Duration minimum;
  final Duration hold;

  BusyPhase _phase = BusyPhase.idle;
  BusyPhase get phase => _phase;

  var _working = false;
  bool get working => _working;

  Timer? _resultTimer;
  Timer? _minimumTimer;
  Completer<void>? _minimumDone;
  var _disposed = false;

  Future<void> run(
    Future<bool> Function() action, {
    required bool reduced,
  }) async {
    if (_working) return;
    final watch = Stopwatch()..start();
    _resultTimer?.cancel();
    _working = true;
    _phase = BusyPhase.busy;
    notifyListeners();
    var success = false;
    try {
      success = await action();
    } catch (_) {
      success = false;
    } finally {
      _working = false;
      final remaining = minimum - watch.elapsed;
      if (!reduced && remaining > Duration.zero) {
        await _waitMinimum(remaining);
      }
    }
    if (_disposed) return;
    _phase = success ? BusyPhase.success : BusyPhase.failure;
    notifyListeners();
    _resultTimer?.cancel();
    _resultTimer = Timer(hold, () {
      if (_disposed) return;
      _phase = BusyPhase.idle;
      notifyListeners();
    });
  }

  Future<void> _waitMinimum(Duration remaining) {
    final completer = Completer<void>();
    _minimumDone = completer;
    _minimumTimer = Timer(remaining, () {
      if (!completer.isCompleted) {
        completer.complete();
      }
    });
    return completer.future;
  }

  @override
  void dispose() {
    _disposed = true;
    _resultTimer?.cancel();
    _minimumTimer?.cancel();
    final minimum = _minimumDone;
    if (minimum != null && !minimum.isCompleted) {
      minimum.complete();
    }
    super.dispose();
  }
}
