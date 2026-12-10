import 'dart:io';

import 'package:device_info_plus/device_info_plus.dart';

const _maxFieldLength = 64;

/// The device model and system fields a bound device reports to the server.
///
/// Every field is optional: [toJson] trims each value, drops it when empty and
/// truncates it to 64 characters, so an all-empty instance serializes to `{}`.
class DeviceInfo {
  const DeviceInfo({
    this.manufacturer = '',
    this.model = '',
    this.os = '',
    this.osVersion = '',
  });

  final String manufacturer;
  final String model;
  final String os;
  final String osVersion;

  Map<String, String> toJson() {
    final result = <String, String>{};
    void add(String key, String value) {
      final trimmed = value.trim();
      if (trimmed.isEmpty) return;
      // Cut by code point: the server counts runes, and a UTF-16 cut can
      // leave half a surrogate pair that no longer encodes as valid UTF-8.
      final runes = trimmed.runes;
      result[key] = runes.length > _maxFieldLength
          ? String.fromCharCodes(runes.take(_maxFieldLength))
          : trimmed;
    }

    add('manufacturer', manufacturer);
    add('model', model);
    add('os', os);
    add('os_version', osVersion);
    return result;
  }

  bool get isEmpty => toJson().isEmpty;
}

typedef DeviceInfoTextReader = Future<String?> Function(String path);

Future<String?> _readTextFile(String path) async {
  try {
    final content = (await File(path).readAsString()).trim();
    return content.isEmpty ? null : content;
  } catch (_) {
    return null;
  }
}

/// Collects the fields once at launch. A platform or plugin failure degrades
/// the affected fields to empty instead of throwing to the caller.
Future<DeviceInfo> collectDeviceInfo({
  DeviceInfoPlugin? plugin,
  DeviceInfoTextReader? readText,
}) async {
  final devices = plugin ?? DeviceInfoPlugin();
  final read = readText ?? _readTextFile;
  try {
    if (Platform.isAndroid) {
      final info = await devices.androidInfo;
      return DeviceInfo(
        manufacturer: info.manufacturer,
        model: info.model,
        os: 'android',
        osVersion: '${info.version.release} (SDK ${info.version.sdkInt})',
      );
    }
    if (Platform.isMacOS) {
      final info = await devices.macOsInfo;
      final release = info.osRelease.trim();
      return DeviceInfo(
        manufacturer: 'Apple',
        model: info.model,
        os: 'macos',
        osVersion: release.isNotEmpty
            ? release
            : '${info.majorVersion}.${info.minorVersion}.${info.patchVersion}',
      );
    }
    if (Platform.isWindows) {
      final info = await devices.windowsInfo;
      return DeviceInfo(
        model: info.productName,
        os: 'windows',
        osVersion: '${info.displayVersion} ${info.buildNumber}',
      );
    }
    if (Platform.isLinux) {
      final info = await devices.linuxInfo;
      final manufacturer = await read('/sys/class/dmi/id/sys_vendor') ?? '';
      final model = await read('/sys/class/dmi/id/product_name') ?? '';
      return DeviceInfo(
        manufacturer: manufacturer,
        model: model,
        os: 'linux',
        osVersion: info.prettyName,
      );
    }
  } catch (_) {
    return DeviceInfo(os: Platform.operatingSystem);
  }
  return DeviceInfo(os: Platform.operatingSystem);
}
