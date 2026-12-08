import 'dart:io';

import 'package:fl_clash/common/package.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:package_info_plus/package_info_plus.dart';

void main() {
  group('subscription User-Agent', () {
    test('appends TianjiApp segment while keeping required prefix', () {
      expect(
        buildSubscriptionUserAgent(
          version: '1.2.3',
          operatingSystem: 'android',
          channel: 'stable',
        ),
        'FlClash/v1.2.3 clash-verge Platform/android TianjiApp/1.2.3 (stable)',
      );
    });

    test('falls back to unknown when build channel is absent or blank', () {
      expect(
        buildSubscriptionUserAgent(version: '1.2.3', operatingSystem: 'linux'),
        'FlClash/v1.2.3 clash-verge Platform/linux TianjiApp/1.2.3 (unknown)',
      );
      expect(
        buildSubscriptionUserAgent(
          version: '1.2.3',
          operatingSystem: 'macos',
          channel: '   ',
        ),
        'FlClash/v1.2.3 clash-verge Platform/macos TianjiApp/1.2.3 (unknown)',
      );
    });

    test('PackageInfo.ua preserves prefix and appends TianjiApp token', () {
      final info = PackageInfo(
        appName: 'TianjiCloud',
        packageName: 'com.follow.clash',
        version: '0.9.5',
        buildNumber: '1',
      );
      const envChannel = String.fromEnvironment('APP_ENV');
      final expectedChannel = envChannel.trim().isEmpty
          ? 'unknown'
          : envChannel.trim();
      expect(
        info.ua,
        'FlClash/v0.9.5 clash-verge Platform/${Platform.operatingSystem} '
        'TianjiApp/0.9.5 ($expectedChannel)',
      );
    });
  });
}
