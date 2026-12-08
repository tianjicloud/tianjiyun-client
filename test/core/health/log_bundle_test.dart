import 'dart:convert';
import 'dart:io';

import 'package:fl_clash/core/health/log_bundle.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/models/models.dart';
import 'package:flutter_test/flutter_test.dart';

const _header = LogBundleHeader(
  version: '0.9.30',
  platform: 'android',
  architecture: 'arm64',
  osVersion: 'Android 15',
  lineName: '香港 02',
  coreStatus: 'connected',
  lastError: 'TimeoutException',
);

Log _log(String payload, {LogLevel level = LogLevel.warning}) {
  return Log(payload: payload, dateTime: '10:00:00', logLevel: level);
}

void main() {
  test('drops connection target lines', () {
    final lines = filterLogLines([
      _log('Tcp: 10.0.0.1:1234 --> example.com:443 match Rule using HK'),
      _log('dial target (match DOMAIN) 1.2.3.4:80 --> example.com:443'),
      _log('normal warning keeps this line'),
    ]);
    expect(lines, hasLength(1));
    expect(lines.single, contains('normal warning keeps this line'));
  });

  test('drops rule match lines even without an arrow', () {
    final lines = filterLogLines([
      _log('match domain example.com using HK'),
      _log('connection switched to HK-02'),
    ]);
    expect(lines, hasLength(1));
    expect(lines.single, contains('connection switched'));
  });

  test('replaces IPv4 and IPv6 addresses', () {
    final text = buildLogBundle(
      logs: [
        _log('local address 192.168.1.10 and 10.0.0.5'),
        _log('peer 2001:db8::1 and fe80::1'),
      ],
      header: _header,
    );
    expect(text, contains('<ip>'));
    expect(text, isNot(contains('192.168.1.10')));
    expect(text, isNot(contains('10.0.0.5')));
    expect(text, isNot(contains('2001:db8::1')));
    expect(text, isNot(contains('fe80::1')));
  });

  test('redacts the subscription token in a URL', () {
    final text = buildLogBundle(
      logs: [
        _log(
          'subscription https://sub1.tianjiyun.org/s/AbCdEf123456789 update',
        ),
      ],
      header: _header,
    );
    expect(text, isNot(contains('AbCdEf123456789')));
  });

  test('keeps warning lines and event lines, drops other info lines', () {
    final text = buildLogBundle(
      logs: [
        _log('warning survives'),
        _log('info: changeProxy to HK-02', level: LogLevel.info),
        _log('info: unrelated chatter', level: LogLevel.info),
      ],
      header: _header,
    );
    expect(text, contains('warning survives'));
    expect(text, contains('changeProxy'));
    expect(text, isNot(contains('unrelated chatter')));
  });

  test('truncates to 2 MB and keeps the newest lines', () {
    final payload = 'x' * 400;
    final logs = [
      for (var index = 0; index < 6000; index++)
        _log('warning $index $payload'),
    ];
    final text = buildLogBundle(logs: logs, header: _header);
    expect(utf8.encode(text).length, lessThanOrEqualTo(maxLogBundleBytes));
    expect(text, contains('warning 5999'));
    expect(text, isNot(contains('warning 0 $payload')));
    expect(text, contains('App version: 0.9.30'));
  });

  test('crash bundle contains only the failure and stack', () {
    final text = buildCrashBundle(
      error: 'core start failed',
      stack: '#0 main',
      header: _header,
    );
    expect(text, contains('core start failed'));
    expect(text, contains('#0 main'));
    expect(text, isNot(contains('-->')));
    expect(text, isNot(contains('Application log tail')));
  });

  test('gzip output is base64 and round-trips', () {
    final encoded = gzipBase64('hello');
    final decoded = gzip.decode(base64Decode(encoded));
    expect(utf8.decode(decoded), 'hello');
  });

  test('renders runtime snapshot diagnostics and redacts IPs', () {
    final text = buildLogBundle(
      logs: const [],
      appLogs: [
        _log('[APP] [BOOT] initData done (120ms)', level: LogLevel.info),
        _log(
          '[APP] [SETUP] _setupConfig done (mode=profileBase)',
          level: LogLevel.info,
        ),
        _log(
          '[APP] [GROUPS] updateGroups done (15ms, count=4)',
          level: LogLevel.info,
        ),
        _log(
          '[APP] [PROBE] outboundIp done (320ms, ok=true)',
          level: LogLevel.info,
        ),
      ],
      header: const LogBundleHeader(
        version: '0.9.77',
        platform: 'windows',
        architecture: 'x86_64',
        osVersion: 'Windows 10.0.26200',
        coreStatus: 'connected',
        diagnostics: {
          'Core owner': 'helper',
          'TUN': 'enabled=true tunPerm=authorized',
          'Leak check': '192.168.1.99',
        },
      ),
    );
    expect(text, contains('Runtime snapshot:'));
    expect(text, contains('Core owner: helper'));
    expect(text, contains('TUN: enabled=true tunPerm=authorized'));
    expect(text, isNot(contains('192.168.1.99')));
    expect(text, contains('Diagnostic timeline:'));
    expect(text, contains('[BOOT] initData done'));
    expect(text, contains('[SETUP] _setupConfig done'));
    expect(text, contains('[GROUPS] updateGroups done'));
    expect(text, contains('[PROBE] outboundIp done'));
  });
}
