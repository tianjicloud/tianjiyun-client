import 'dart:convert';
import 'dart:io';

import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/common/residential.dart';
import 'package:fl_clash/core/device/app_integrity.dart';
import 'package:fl_clash/core/device/device_binding.dart';
import 'package:fl_clash/core/device/device_info.dart';
import 'package:fl_clash/core/device/mac_keychain_key_store.dart';
import 'package:fl_clash/core/device/sealed_cache_key.dart';
import 'package:fl_clash/core/device/gateway_certificate.dart';
import 'package:fl_clash/core/device/sealed_profile.dart';
import 'package:fl_clash/core/device/secret_service_key_store.dart';
import 'package:fl_clash/core/device/software_key_store.dart';
import 'package:fl_clash/core/device/windows_key_store.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/l10n/l10n.dart';
import 'package:fl_clash/providers/action.dart';
import 'package:fl_clash/providers/core.dart';
import 'package:fl_clash/providers/database.dart';
import 'package:fl_clash/providers/state.dart';
import 'package:fl_clash/state.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final deviceBindingClientProvider = Provider<DeviceBindingClient>(
  (ref) => DeviceBindingClient(integrityProbe: _integrityProbeForPlatform()),
);

AppIntegrityProbe _integrityProbeForPlatform() {
  if (Platform.isAndroid) return const PlatformAppIntegrityProbe();
  return const TrustedAppIntegrityProbe();
}

final deviceKeyProvider = Provider<DeviceKeyProvider>((ref) {
  if (Platform.isAndroid) {
    return AndroidKeystoreDeviceKeyProvider();
  }
  if (Platform.isLinux) {
    return LinuxDeviceKeyProvider();
  }
  if (Platform.isMacOS) {
    return MacDeviceKeyProvider();
  }
  if (Platform.isWindows) {
    return WindowsDeviceKeyProvider();
  }
  return SoftwareDeviceKeyProvider(store: FileSoftwareKeyStore());
});

final sealedCacheKeyProvider = Provider<SealedCacheKeyProvider>(
  (ref) => createSealedCacheKeyProvider(ref.read(deviceKeyProvider)),
);

final sealedProfileServiceProvider = Provider<SealedProfileService>(
  (ref) => SealedProfileService(
    core: CoreSealedAdapter(ref.read(coreHandlerProvider)),
    transport: const HttpDeviceBindingTransport(),
    directTransport: const HttpDeviceBindingTransport(direct: true),
    proxied: () => ref.read(isStartProvider),
    keyProvider: ref.read(deviceKeyProvider),
    cacheKeyProvider: ref.read(sealedCacheKeyProvider),
  ),
);

final gatewayCertificateServiceProvider = Provider<GatewayCertificateService>(
  (ref) => GatewayCertificateService(
    bindingClient: ref.read(deviceBindingClientProvider),
    keyProvider: ref.read(deviceKeyProvider),
    store: GatewayCertificateStore(),
  ),
);

final boundDeviceIdProvider = FutureProvider<String?>(
  (ref) => preferences.getBoundDeviceId(),
);

final deviceBindingControllerProvider = Provider<DeviceBindingController>(
  (ref) => DeviceBindingController(ref),
);

typedef DeviceInfoCollector = Future<DeviceInfo> Function();

final deviceInfoCollectorProvider = Provider<DeviceInfoCollector>(
  (ref) => collectDeviceInfo,
);

String deviceBindingErrorMessage(
  DeviceBindingException error,
  AppLocalizations l10n,
) {
  return switch (error.kind) {
    DeviceBindingErrorKind.codeInvalid => l10n.bindCodeInvalidError,
    DeviceBindingErrorKind.deviceLimit => l10n.bindDeviceLimitError(
      error.used ?? 0,
      error.limit ?? 0,
    ),
    DeviceBindingErrorKind.rateLimited => l10n.bindRateLimitedError,
    DeviceBindingErrorKind.network => l10n.bindNetworkError,
    DeviceBindingErrorKind.adminRequired => l10n.assuredDeviceAdminRequired,
    _ => error.message,
  };
}

class DeviceBindingController {
  DeviceBindingController(this._ref);

  final Ref _ref;

  String _platformName() {
    if (Platform.isAndroid) return 'android';
    if (Platform.isWindows) return 'windows';
    if (Platform.isMacOS) return 'macos';
    if (Platform.isLinux) return 'linux';
    return Platform.operatingSystem;
  }

  String _deviceName() {
    try {
      final host = Platform.localHostname.trim();
      if (host.isNotEmpty) return host;
    } catch (_) {}
    return _platformName();
  }

  String _appVersion() {
    try {
      return globalState.packageInfo.version;
    } catch (_) {
      return 'unknown';
    }
  }

  Future<DeviceInfo> _collectDeviceInfo() async {
    return _ref.read(deviceInfoCollectorProvider)();
  }

  Future<void> _releaseExistingBinding(
    DeviceBindingClient client,
    DeviceKeyProvider keyProvider,
    AppLocalizations l10n,
  ) async {
    final deviceId = await preferences.getBoundDeviceId();
    if (deviceId == null || deviceId.isEmpty) return;
    try {
      final revoked = await client.unbindSelf(
        deviceId: deviceId,
        keyProvider: keyProvider,
      );
      if (!revoked) {
        throw MessageException(l10n.bindExistingNeedsUnbindError);
      }
    } on DeviceBindingException catch (error) {
      if (error.kind != DeviceBindingErrorKind.deviceRevoked) {
        throw MessageException(l10n.bindExistingNeedsUnbindError);
      }
    } catch (_) {
      throw MessageException(l10n.bindExistingNeedsUnbindError);
    }
    await keyProvider.deleteKey();
    await preferences.setBoundDeviceId(null);
    _ref.invalidate(boundDeviceIdProvider);
  }

  Future<DeviceBindResult> bindWithCode(String rawInput) async {
    final l10n = currentAppLocalizations;
    final code = parseBindingCodeInput(rawInput);
    if (code == null) {
      throw MessageException(l10n.bindCodeInvalidError);
    }
    final client = _ref.read(deviceBindingClientProvider);
    final keyProvider = _ref.read(deviceKeyProvider);
    await _releaseExistingBinding(client, keyProvider, l10n);
    final deviceInfo = await _collectDeviceInfo();
    final DeviceBindResult result;
    try {
      result = await client.bind(
        rawCode: code,
        platform: _platformName(),
        deviceName: _deviceName(),
        appVersion: _appVersion(),
        keyProvider: keyProvider,
        deviceInfo: deviceInfo,
      );
    } on DeviceBindingException catch (error) {
      throw MessageException(deviceBindingErrorMessage(error, l10n));
    }
    await preferences.setBoundDeviceId(result.deviceId);
    await preferences.setReportedDeviceInfo(json.encode(deviceInfo.toJson()));
    _ref.invalidate(boundDeviceIdProvider);

    final importError = await _ref
        .read(profilesActionProvider.notifier)
        .addProfileFromLink(result.subscriptionUrl, keepDialogOpen: true);
    if (importError != null) {
      throw MessageException(importError);
    }
    return result;
  }

  /// Runs once at launch for a bound device: reports the current fields only
  /// when they differ from the last value the server accepted, and records them
  /// only after a 200. Any failure, including 429, is silent to the user.
  Future<void> syncDeviceInfo() async {
    try {
      final deviceId = await preferences.getBoundDeviceId();
      if (deviceId == null || deviceId.isEmpty) return;
      final deviceInfo = await _collectDeviceInfo();
      final info = deviceInfo.toJson();
      if (info.isEmpty) return;
      final encoded = json.encode(info);
      if (await preferences.getReportedDeviceInfo() == encoded) return;
      final reported = await _ref
          .read(deviceBindingClientProvider)
          .reportDeviceInfo(
            deviceId: deviceId,
            keyProvider: _ref.read(deviceKeyProvider),
            deviceInfo: deviceInfo,
          );
      if (reported) {
        await preferences.setReportedDeviceInfo(encoded);
      } else {
        commonPrint.log(
          'device info report not applied (HTTP non-200)',
          logLevel: LogLevel.debug,
        );
      }
    } catch (error) {
      commonPrint.log(
        'device info report failed: ${compactError(error)}',
        logLevel: LogLevel.debug,
      );
    }
  }

  Future<void> unbindCurrentDevice() async {
    final l10n = currentAppLocalizations;
    final deviceId = await preferences.getBoundDeviceId();
    final keyProvider = _ref.read(deviceKeyProvider);
    if (deviceId != null && deviceId.isNotEmpty) {
      final client = _ref.read(deviceBindingClientProvider);
      try {
        await client.unbindSelf(deviceId: deviceId, keyProvider: keyProvider);
      } on DeviceBindingException catch (error) {
        if (error.kind != DeviceBindingErrorKind.deviceRevoked) {
          throw MessageException(deviceBindingErrorMessage(error, l10n));
        }
      }
    }
    await keyProvider.deleteKey();
    await preferences.setBoundDeviceId(null);
    _ref.invalidate(boundDeviceIdProvider);

    final tianjiProfiles = [
      for (final profile in _ref.read(profilesProvider))
        if (isTianjiSubscriptionProfile(profile)) profile.id,
    ];
    final profilesAction = _ref.read(profilesActionProvider.notifier);
    for (final id in tianjiProfiles) {
      await profilesAction.deleteProfile(id);
    }
  }
}
