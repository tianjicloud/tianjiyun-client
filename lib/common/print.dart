import 'dart:collection';

import 'package:dio/dio.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/models/models.dart';
import 'package:fl_clash/providers/app.dart';
import 'package:fl_clash/state.dart';
import 'package:flutter/widgets.dart';

const _maxPendingLogs = 256;
const _maxDiagnosticLogs = 1500;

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
  final Queue<Log> _diagnosticHistory = Queue<Log>();

  CommonPrint._internal();

  factory CommonPrint() {
    _instance ??= CommonPrint._internal();
    return _instance!;
  }

  List<Log> get diagnosticLogs => List<Log>.unmodifiable(_diagnosticHistory);

  void _recordDiagnostic(Log entry) {
    if (_diagnosticHistory.length >= _maxDiagnosticLogs) {
      _diagnosticHistory.removeFirst();
    }
    _diagnosticHistory.addLast(entry);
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
