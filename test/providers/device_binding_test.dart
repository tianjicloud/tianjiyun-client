import 'dart:convert';
import 'dart:typed_data';

import 'package:fl_clash/common/exception.dart';
import 'package:fl_clash/common/preferences.dart';
import 'package:fl_clash/core/device/device_binding.dart';
import 'package:fl_clash/core/device/device_info.dart';
import 'package:fl_clash/l10n/l10n.dart';
import 'package:fl_clash/providers/device_binding.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/preferences.dart';

class _RecordingClient extends DeviceBindingClient {
  _RecordingClient({
    required this.calls,
    this.unbindError,
    this.bindError,
    this.reportResult = true,
    this.reportError,
  });

  final List<String> calls;
  final Exception? unbindError;
  final Exception? bindError;
  final bool reportResult;
  final Exception? reportError;
  final List<DeviceInfo> reportedInfos = [];
  DeviceInfo? boundDeviceInfo;

  @override
  Future<bool> reportDeviceInfo({
    required String deviceId,
    required DeviceKeyProvider keyProvider,
    required DeviceInfo deviceInfo,
    List<String>? hostCandidates,
  }) async {
    calls.add('reportDeviceInfo');
    reportedInfos.add(deviceInfo);
    final error = reportError;
    if (error != null) throw error;
    return reportResult;
  }

  @override
  Future<bool> unbindSelf({
    required String deviceId,
    required DeviceKeyProvider keyProvider,
    List<String>? hostCandidates,
  }) async {
    calls.add('unbind');
    final error = unbindError;
    if (error != null) throw error;
    return true;
  }

  @override
  Future<DeviceBindResult> bind({
    required String rawCode,
    required String platform,
    required String deviceName,
    required String appVersion,
    required DeviceKeyProvider keyProvider,
    List<String>? hostCandidates,
    DeviceInfo? deviceInfo,
  }) async {
    calls.add('bind');
    boundDeviceInfo = deviceInfo;
    final error = bindError;
    if (error != null) throw error;
    return const DeviceBindResult(
      deviceId: 'dv_new',
      subscriptionUrl: 'https://example.com/s/token',
      limit: 1,
      used: 1,
    );
  }
}

class _RecordingKeyProvider implements DeviceKeyProvider {
  _RecordingKeyProvider(this.calls);

  final List<String> calls;

  @override
  Future<bool> hasKey() async => true;

  @override
  Future<void> deleteKey() async {
    calls.add('deleteKey');
  }

  @override
  Future<DeviceKeyMaterial> ensureKey({
    required Uint8List attestationChallenge,
  }) {
    throw UnimplementedError();
  }

  @override
  Future<Uint8List> signMessageSha256(Uint8List message) {
    throw UnimplementedError();
  }
}

const _bindStop = DeviceBindingException(
  kind: DeviceBindingErrorKind.unknown,
  message: 'stop after bind',
);

DeviceBindingController _controllerWith({
  required _RecordingClient client,
  required _RecordingKeyProvider keyProvider,
  DeviceInfo deviceInfo = const DeviceInfo(),
}) {
  final container = ProviderContainer(
    overrides: [
      deviceBindingClientProvider.overrideWithValue(client),
      deviceKeyProvider.overrideWithValue(keyProvider),
      deviceInfoCollectorProvider.overrideWithValue(() async => deviceInfo),
    ],
  );
  addTearDown(container.dispose);
  return container.read(deviceBindingControllerProvider);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    await AppLocalizations.load(const Locale('zh', 'CN'));
  });

  setUp(() async {
    await mockPreferences({'boundDeviceId': 'dv_old'});
  });

  test('an already bound device unbinds before binding again', () async {
    final calls = <String>[];
    final controller = _controllerWith(
      client: _RecordingClient(calls: calls, bindError: _bindStop),
      keyProvider: _RecordingKeyProvider(calls),
    );

    await expectLater(
      controller.bindWithCode('ABCD-EFGH'),
      throwsA(isA<MessageException>()),
    );
    expect(calls, ['unbind', 'deleteKey', 'bind']);
    expect(await preferences.getBoundDeviceId(), isNull);
  });

  test('a failed unbind keeps the key and never binds', () async {
    final calls = <String>[];
    final controller = _controllerWith(
      client: _RecordingClient(
        calls: calls,
        unbindError: const DeviceBindingException(
          kind: DeviceBindingErrorKind.network,
          message: 'offline',
        ),
        bindError: _bindStop,
      ),
      keyProvider: _RecordingKeyProvider(calls),
    );

    await expectLater(
      controller.bindWithCode('ABCD-EFGH'),
      throwsA(isA<MessageException>()),
    );
    expect(calls, ['unbind']);
    expect(await preferences.getBoundDeviceId(), 'dv_old');
  });

  test('a revoked unbind counts as success and binding continues', () async {
    final calls = <String>[];
    final controller = _controllerWith(
      client: _RecordingClient(
        calls: calls,
        unbindError: const DeviceBindingException(
          kind: DeviceBindingErrorKind.deviceRevoked,
          message: 'revoked',
        ),
        bindError: _bindStop,
      ),
      keyProvider: _RecordingKeyProvider(calls),
    );

    await expectLater(
      controller.bindWithCode('ABCD-EFGH'),
      throwsA(isA<MessageException>()),
    );
    expect(calls, ['unbind', 'deleteKey', 'bind']);
    expect(await preferences.getBoundDeviceId(), isNull);
  });

  const deviceInfo = DeviceInfo(
    manufacturer: 'Xiaomi',
    model: '23127PN0CC',
    os: 'android',
    osVersion: '15 (SDK 35)',
  );

  test('startup reports only when the value changed', () async {
    await mockPreferences({
      'boundDeviceId': 'dv_old',
      'reportedDeviceInfo': json.encode(deviceInfo.toJson()),
    });
    final calls = <String>[];
    final client = _RecordingClient(calls: calls);
    await _controllerWith(
      client: client,
      keyProvider: _RecordingKeyProvider(calls),
      deviceInfo: deviceInfo,
    ).syncDeviceInfo();
    expect(calls, isEmpty);
  });

  test('startup reports a changed value and persists it on success', () async {
    await mockPreferences({'boundDeviceId': 'dv_old'});
    final calls = <String>[];
    final client = _RecordingClient(calls: calls);
    await _controllerWith(
      client: client,
      keyProvider: _RecordingKeyProvider(calls),
      deviceInfo: deviceInfo,
    ).syncDeviceInfo();
    expect(calls, ['reportDeviceInfo']);
    expect(client.reportedInfos.single, deviceInfo);
    expect(
      await preferences.getReportedDeviceInfo(),
      json.encode(deviceInfo.toJson()),
    );
  });

  test('a non-200 report is not persisted', () async {
    await mockPreferences({'boundDeviceId': 'dv_old'});
    final calls = <String>[];
    final client = _RecordingClient(calls: calls, reportResult: false);
    await _controllerWith(
      client: client,
      keyProvider: _RecordingKeyProvider(calls),
      deviceInfo: deviceInfo,
    ).syncDeviceInfo();
    expect(calls, ['reportDeviceInfo']);
    expect(await preferences.getReportedDeviceInfo(), isNull);
  });

  test('a failed report is swallowed and not persisted', () async {
    await mockPreferences({'boundDeviceId': 'dv_old'});
    final calls = <String>[];
    final client = _RecordingClient(
      calls: calls,
      reportError: const DeviceBindingException(
        kind: DeviceBindingErrorKind.network,
        message: 'offline',
      ),
    );
    await _controllerWith(
      client: client,
      keyProvider: _RecordingKeyProvider(calls),
      deviceInfo: deviceInfo,
    ).syncDeviceInfo();
    expect(calls, ['reportDeviceInfo']);
    expect(await preferences.getReportedDeviceInfo(), isNull);
  });

  test('startup does nothing when no device is bound', () async {
    await mockPreferences({});
    final calls = <String>[];
    final client = _RecordingClient(calls: calls);
    await _controllerWith(
      client: client,
      keyProvider: _RecordingKeyProvider(calls),
      deviceInfo: deviceInfo,
    ).syncDeviceInfo();
    expect(calls, isEmpty);
  });
}
