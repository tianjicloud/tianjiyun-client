import 'package:fl_clash/core/device/device_info.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('an all-empty device info serializes to an empty object', () {
    const info = DeviceInfo();
    expect(info.isEmpty, isTrue);
    expect(info.toJson(), isEmpty);
  });

  test('blank fields are trimmed away', () {
    const info = DeviceInfo(
      manufacturer: '  ',
      model: ' 23127PN0CC ',
      os: 'android',
      osVersion: '  ',
    );
    expect(info.toJson(), {'model': '23127PN0CC', 'os': 'android'});
  });

  test('fields longer than 64 characters are truncated', () {
    final info = DeviceInfo(model: 'm' * 100, os: 'android');
    expect(info.toJson()['model'], 'm' * 64);
  });

  test('every provided field is kept', () {
    const info = DeviceInfo(
      manufacturer: 'Xiaomi',
      model: '23127PN0CC',
      os: 'android',
      osVersion: '15 (SDK 35)',
    );
    expect(info.toJson(), {
      'manufacturer': 'Xiaomi',
      'model': '23127PN0CC',
      'os': 'android',
      'os_version': '15 (SDK 35)',
    });
  });
}
