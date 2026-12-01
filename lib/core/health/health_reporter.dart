import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:fl_clash/common/print.dart';
import 'package:fl_clash/core/health/health_models.dart';
import 'package:fl_clash/enum/enum.dart';

const maxPendingHealthReports = 6;

bool shouldSendHealthReport({
  required bool consent,
  required bool remoteEnabled,
  required bool tianjiSubscription,
}) => consent && remoteEnabled && tianjiSubscription;

class HealthReportTarget {
  const HealthReportTarget({
    required this.endpoint,
    required this.authorization,
    required this.invalidate,
  });

  final Uri endpoint;
  final Future<String?> Function(Uri endpoint) authorization;
  final void Function(Uri endpoint) invalidate;
}

enum HealthSendOutcome { sent, unauthorized, failed }

abstract interface class HealthReportTransport {
  Future<int> post({
    required Uri endpoint,
    required String authorization,
    required List<int> body,
    required Duration timeout,
  });
}

class HttpHealthReportTransport implements HealthReportTransport {
  const HttpHealthReportTransport();

  @override
  Future<int> post({
    required Uri endpoint,
    required String authorization,
    required List<int> body,
    required Duration timeout,
  }) async {
    final client = HttpClient()..connectionTimeout = timeout;
    try {
      final request = await client.postUrl(endpoint).timeout(timeout);
      request.followRedirects = false;
      request.headers.contentType = ContentType.json;
      request.headers.set(HttpHeaders.authorizationHeader, authorization);
      request.headers.set(HttpHeaders.cacheControlHeader, 'no-store');
      request.contentLength = body.length;
      request.add(body);
      final response = await request.close().timeout(timeout);
      await response.drain<void>().timeout(timeout);
      return response.statusCode;
    } finally {
      client.close(force: true);
    }
  }
}

abstract interface class HealthBacklogStore {
  Future<List<Map<String, Object?>>> read();

  Future<void> write(List<Map<String, Object?>> reports);
}

class HealthReporter {
  HealthReporter({
    required this.collector,
    required this.store,
    required this.transport,
    DateTime Function()? clock,
    this.timeout = const Duration(seconds: 15),
    this.maxPending = maxPendingHealthReports,
  }) : _clock = clock ?? DateTime.now;

  final HealthCollector collector;
  final HealthBacklogStore store;
  final HealthReportTransport transport;
  final Duration timeout;
  final int maxPending;
  final DateTime Function() _clock;
  final List<Map<String, Object?>> _pending = [];
  bool _loaded = false;
  bool _flushing = false;

  List<Map<String, Object?>> get pending => List.unmodifiable(_pending);

  Future<void> load() async {
    if (_loaded) return;
    _loaded = true;
    try {
      final stored = await store.read();
      _pending
        ..clear()
        ..addAll(stored.take(maxPending));
    } catch (_) {}
  }

  Future<void> clear() async {
    _pending.clear();
    await _persist();
  }

  Future<void> tick({
    required bool enabled,
    required HealthReportTarget? target,
    required Duration windowDuration,
    required String appVersion,
    required String platform,
    required String osVersion,
  }) async {
    await load();
    final now = _clock();
    if (collector.isDue(now)) {
      final finished = collector.rotate(now: now, duration: windowDuration);
      if (enabled && target != null) {
        _pending.add(
          finished.toBody(
            appVersion: appVersion,
            platform: platform,
            osVersion: osVersion,
          ),
        );
        while (_pending.length > maxPending) {
          _pending.removeAt(0);
        }
        await _persist();
      }
    }
    if (!enabled || target == null) return;
    await _flush(
      target: target,
      appVersion: appVersion,
      platform: platform,
      osVersion: osVersion,
    );
  }

  Future<void> _flush({
    required HealthReportTarget target,
    required String appVersion,
    required String platform,
    required String osVersion,
  }) async {
    if (_flushing) return;
    _flushing = true;
    try {
      for (final report in List<Map<String, Object?>>.of(_pending)) {
        final body = encodeHealthMap({
          ...report,
          'app_version': appVersion,
          'platform': platform,
          'os_version': osVersion,
        });
        final String? authorization;
        try {
          authorization = await target.authorization(target.endpoint);
        } catch (_) {
          return;
        }
        if (authorization == null || authorization.isEmpty) return;
        HealthSendOutcome outcome;
        try {
          final status = await transport.post(
            endpoint: target.endpoint,
            authorization: authorization,
            body: body,
            timeout: timeout,
          );
          outcome = switch (status) {
            HttpStatus.unauthorized => HealthSendOutcome.unauthorized,
            >= 200 && < 300 => HealthSendOutcome.sent,
            _ => HealthSendOutcome.failed,
          };
        } catch (error) {
          commonPrint.log(
            'health report failed: ${compactError(error)}',
            logLevel: LogLevel.warning,
          );
          outcome = HealthSendOutcome.failed;
        }
        if (outcome == HealthSendOutcome.sent) {
          _pending.remove(report);
          continue;
        }
        if (outcome == HealthSendOutcome.unauthorized) {
          target.invalidate(target.endpoint);
          _pending.remove(report);
        }
        break;
      }
      await _persist();
    } finally {
      _flushing = false;
    }
  }

  Future<void> _persist() async {
    try {
      await store.write(List<Map<String, Object?>>.of(_pending));
    } catch (_) {}
  }
}

class PreferencesHealthBacklogStore implements HealthBacklogStore {
  const PreferencesHealthBacklogStore({
    required Future<String?> Function() read,
    required Future<void> Function(String?) write,
  }) : _read = read,
       _write = write;

  final Future<String?> Function() _read;
  final Future<void> Function(String?) _write;

  @override
  Future<List<Map<String, Object?>>> read() async {
    final raw = await _read();
    if (raw == null || raw.isEmpty) return const [];
    final decoded = json.decode(raw);
    if (decoded is! List) return const [];
    return [
      for (final item in decoded)
        if (item is Map)
          <String, Object?>{
            for (final entry in item.entries)
              if (entry.key is String) entry.key as String: entry.value,
          },
    ];
  }

  @override
  Future<void> write(List<Map<String, Object?>> reports) {
    return _write(reports.isEmpty ? null : json.encode(reports));
  }
}
