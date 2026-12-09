import 'dart:async';
import 'dart:collection';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:fl_clash/common/report_redaction.dart';
import 'package:fl_clash/core/health/log_bundle.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/models/models.dart';
import 'package:fl_clash/providers/app.dart';
import 'package:fl_clash/state.dart';
import 'package:flutter/widgets.dart';
import 'package:path/path.dart' as p;

const _maxPendingLogs = 256;
const _maxDiagnosticLogs = 3000;
// Core warnings come in bursts (every refused connection logs one); they get
// a share of the history so they cannot push out the app's own events.
const _maxCoreDiagnosticLogs = 800;
const _maxPreviousSessionLines = 300;
const _maxDiagnosticFileBytes = 256 * 1024;
const _flushInterval = Duration(milliseconds: 500);

String compactError(Object error) {
  if (error is DioException) {
    final statusCode = error.response?.statusCode;
    return statusCode != null
        ? 'DioException(${error.type.name}, HTTP $statusCode)'
        : 'DioException(${error.type.name})';
  }
  return error.toString();
}

String _diagnosticTimestamp() {
  final now = DateTime.now();
  String two(int value) => value.toString().padLeft(2, '0');
  final ms = now.millisecond.toString().padLeft(3, '0');
  return '${now.year}-${two(now.month)}-${two(now.day)} '
      '${two(now.hour)}:${two(now.minute)}:${two(now.second)}.$ms';
}

class CommonPrint {
  static CommonPrint? _instance;

  final Queue<Log> _pendingLogs = Queue<Log>();
  final List<Log> _diagnosticHistory = <Log>[];
  int _coreDiagnosticCount = 0;
  final List<String> _diskBuffer = <String>[];
  File? _diagnosticFile;
  Timer? _flushTimer;
  bool _flushing = false;

  CommonPrint._internal();

  @visibleForTesting
  CommonPrint.scoped();

  @visibleForTesting
  Future<void> flushDiskForTest() async {
    _flushTimer?.cancel();
    _flushTimer = null;
    await _flushToDisk();
  }

  factory CommonPrint() {
    _instance ??= CommonPrint._internal();
    return _instance!;
  }

  List<Log> get diagnosticLogs => List<Log>.unmodifiable(_diagnosticHistory);

  Future<void> attachPersistence(String dirPath) async {
    if (dirPath.isEmpty || _diagnosticFile != null) {
      return;
    }
    try {
      final file = File(p.join(dirPath, 'diagnostic_logs.txt'));
      final previous = <Log>[];
      if (await file.exists()) {
        final raw = await file.readAsString();
        final lines = raw
            .split('\n')
            .map((line) => line.trim())
            .where((line) => line.isNotEmpty)
            .toList();
        final start = lines.length > _maxPreviousSessionLines
            ? lines.length - _maxPreviousSessionLines
            : 0;
        if (lines.isNotEmpty) {
          previous.add(
            const Log(
              payload: '--- Previous session ---',
              logLevel: LogLevel.info,
              dateTime: '',
            ),
          );
          for (var i = start; i < lines.length; i++) {
            previous.add(
              Log(payload: lines[i], logLevel: LogLevel.info, dateTime: ''),
            );
          }
          previous.add(
            const Log(
              payload: '--- Current session ---',
              logLevel: LogLevel.info,
              dateTime: '',
            ),
          );
        }
      }
      if (previous.isNotEmpty) {
        final current = _diagnosticHistory.toList();
        _diagnosticHistory
          ..clear()
          ..addAll(previous)
          ..addAll(current);
        if (_diagnosticHistory.length > _maxDiagnosticLogs) {
          _diagnosticHistory.removeRange(
            0,
            _diagnosticHistory.length - _maxDiagnosticLogs,
          );
        }
        _coreDiagnosticCount = _diagnosticHistory.where(_isCoreEntry).length;
      }
      _diagnosticFile = file;
      for (final entry in _diagnosticHistory) {
        if (entry.dateTime.isNotEmpty) {
          _diskBuffer.add(
            redactReport(
              '${entry.dateTime} ${entry.logLevel.name} ${entry.payload}',
            ),
          );
        }
      }
      _scheduleFlush();
    } catch (_) {}
  }

  void _recordDiagnostic(Log entry) {
    // Lines the bundle would drop must not push out ones it keeps: on the
    // Mac a busy stretch evicted the moment of an assured-line notification.
    if (!keepInLogBundle(entry)) return;
    final core = _isCoreEntry(entry);
    if (core && _coreDiagnosticCount >= _maxCoreDiagnosticLogs) {
      final oldest = _diagnosticHistory.indexWhere(_isCoreEntry);
      if (oldest >= 0) {
        _diagnosticHistory.removeAt(oldest);
        _coreDiagnosticCount--;
      }
    }
    if (_diagnosticHistory.length >= _maxDiagnosticLogs) {
      if (_isCoreEntry(_diagnosticHistory.first)) _coreDiagnosticCount--;
      _diagnosticHistory.removeAt(0);
    }
    _diagnosticHistory.add(entry);
    if (core) _coreDiagnosticCount++;
    if (_diagnosticFile != null) {
      _diskBuffer.add(
        redactReport(
          '${entry.dateTime} ${entry.logLevel.name} ${entry.payload}',
        ),
      );
      _scheduleFlush();
    }
  }

  static bool _isCoreEntry(Log entry) => entry.payload.startsWith('[CORE] ');

  void _scheduleFlush() {
    if (_flushTimer != null || _diskBuffer.isEmpty || _diagnosticFile == null) {
      return;
    }
    _flushTimer = Timer(_flushInterval, () {
      _flushTimer = null;
      unawaited(_flushToDisk());
    });
  }

  Future<void> _flushToDisk() async {
    final file = _diagnosticFile;
    if (_flushing || file == null || _diskBuffer.isEmpty) {
      return;
    }
    _flushing = true;
    try {
      final batch = '${_diskBuffer.join('\n')}\n';
      _diskBuffer.clear();
      if (await file.exists() &&
          await file.length() > _maxDiagnosticFileBytes) {
        final prev = File('${file.path}.prev');
        if (await prev.exists()) {
          await prev.delete();
        }
        await file.rename(prev.path);
      }
      await file.writeAsString(batch, mode: FileMode.append, flush: true);
    } catch (_) {
    } finally {
      _flushing = false;
      if (_diskBuffer.isNotEmpty) {
        _scheduleFlush();
      }
    }
  }

  void recordCoreLog(Log entry) {
    _recordDiagnostic(
      Log(
        payload: '[CORE] ${entry.payload}',
        logLevel: entry.logLevel,
        dateTime: _diagnosticTimestamp(),
      ),
    );
  }

  void flushPendingLogs() {
    if (!globalState.isAttach || _pendingLogs.isEmpty) {
      return;
    }
    final notifier = globalState.container.read(logsProvider.notifier);
    while (_pendingLogs.isNotEmpty) {
      notifier.add(_pendingLogs.removeFirst());
    }
  }

  void log(String? text, {LogLevel logLevel = LogLevel.info}) {
    final payload = '[APP] $text';
    debugPrint(payload);
    _recordDiagnostic(
      Log(
        payload: payload,
        logLevel: logLevel,
        dateTime: _diagnosticTimestamp(),
      ),
    );
    final entry = Log.app(payload).copyWith(logLevel: logLevel);
    if (!globalState.isAttach) {
      if (_pendingLogs.length >= _maxPendingLogs) {
        _pendingLogs.removeFirst();
      }
      _pendingLogs.addLast(entry);
      return;
    }
    if (_pendingLogs.isNotEmpty) {
      flushPendingLogs();
    }
    globalState.container.read(logsProvider.notifier).add(entry);
  }
}

final commonPrint = CommonPrint();
