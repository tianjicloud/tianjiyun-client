import 'dart:io';

import 'package:dio/dio.dart';
import 'package:fl_clash/common/print.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/models/models.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

void main() {
  test('compactError compacts DioException to type and status code', () {
    final error = DioException(
      requestOptions: RequestOptions(path: '/'),
      type: DioExceptionType.badResponse,
      response: Response(
        requestOptions: RequestOptions(path: '/'),
        statusCode: 403,
      ),
    );
    expect(compactError(error), 'DioException(badResponse, HTTP 403)');
  });

  test('compactError omits the status code when the response is missing', () {
    final error = DioException(
      requestOptions: RequestOptions(path: '/'),
      type: DioExceptionType.connectionError,
    );
    expect(compactError(error), 'DioException(connectionError)');
  });

  test('compactError keeps other exception messages', () {
    expect(compactError(StateError('boom')), contains('boom'));
  });

  test('diagnostic_logs.txt redacts secrets before writing to disk', () async {
    final dir = await Directory.systemTemp.createTemp('flclash_print_test_');
    addTearDown(() => dir.delete(recursive: true));

    final printer = CommonPrint.scoped();
    await printer.attachPersistence(dir.path);
    printer.log(
      'fetch https://bslvn.divinations.top/s/secretSubToken99 '
      'TJ-App-Sig: superSecretSig99 Bearer secretSessionJwt99',
    );
    await printer.flushDiskForTest();

    final content = await File(
      p.join(dir.path, 'diagnostic_logs.txt'),
    ).readAsString();
    expect(content, contains('https://bslvn.divinations.top/s/***'));
    expect(content, contains('Bearer ***'));
    expect(content, isNot(contains('secretSubToken99')));
    expect(content, isNot(contains('superSecretSig99')));
    expect(content, isNot(contains('secretSessionJwt99')));
  });

  test('lines a log bundle drops cannot push out ones it keeps', () {
    final printer = CommonPrint.scoped();
    printer.log('[ASSURED] unavailable, prompting to switch node');
    for (var i = 0; i < 5000; i++) {
      printer.log('tick $i');
    }
    final kept = printer.diagnosticLogs.map((l) => l.payload).toList();
    expect(kept.any((l) => l.contains('[ASSURED] unavailable')), isTrue);
    expect(kept.any((l) => l.contains('tick')), isFalse);
  });

  test('a burst of core warnings cannot push out app events', () {
    final printer = CommonPrint.scoped();
    printer.log('[ASSURED] system notification sent=true');
    for (var i = 0; i < 5000; i++) {
      printer.recordCoreLog(
        Log(
          payload: 'dial failed $i',
          logLevel: LogLevel.warning,
          dateTime: '',
        ),
      );
    }
    final kept = printer.diagnosticLogs.map((l) => l.payload).toList();
    expect(kept.any((l) => l.contains('notification sent=true')), isTrue);
    expect(kept.where((l) => l.startsWith('[CORE] ')).length, 800);
    expect(kept.last, '[CORE] dial failed 4999');
  });
}
