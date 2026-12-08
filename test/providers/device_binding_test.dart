import 'dart:typed_data';

import 'package:fl_clash/common/exception.dart';
import 'package:fl_clash/common/preferences.dart';
import 'package:fl_clash/core/device/device_binding.dart';
import 'package:fl_clash/l10n/l10n.dart';
import 'package:fl_clash/providers/device_binding.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/preferences.dart';

class _RecordingClient extends DeviceBindingClient {
  _RecordingClient({required this.calls, this.unbindError, this.bindError});

  final List<String> calls;
  final Exception? unbindError;
  final Exception? bindError;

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
  }) async {
    calls.add('bind');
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
}) {
  final container = ProviderContainer(
    overrides: [
      deviceBindingClientProvider.overrideWithValue(client),
      deviceKeyProvider.overrideWithValue(keyProvider),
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
}
