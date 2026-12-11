import 'dart:convert';
import 'dart:ffi' show Abi;
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:fl_clash/common/app_update.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('selfUpdateAssetSuffix', () {
    test('names the APK built for the running ABI', () {
      expect(
        selfUpdateAssetSuffix(Abi.androidArm64, windowsInstalled: false),
        'android-arm64-v8a.apk',
      );
      expect(
        selfUpdateAssetSuffix(Abi.androidArm, windowsInstalled: false),
        'android-armeabi-v7a.apk',
      );
      expect(
        selfUpdateAssetSuffix(Abi.androidX64, windowsInstalled: false),
        'android-x86_64.apk',
      );
    });

    test('names the Windows installer only for an installed build', () {
      expect(
        selfUpdateAssetSuffix(Abi.windowsX64, windowsInstalled: true),
        'windows-amd64-setup.exe',
      );
      expect(
        selfUpdateAssetSuffix(Abi.windowsArm64, windowsInstalled: true),
        'windows-arm64-setup.exe',
      );
      expect(
        selfUpdateAssetSuffix(Abi.windowsX64, windowsInstalled: false),
        isNull,
      );
    });

    test('names the macOS DMG only for an installed .app build', () {
      expect(
        selfUpdateAssetSuffix(
          Abi.macosArm64,
          windowsInstalled: false,
          macosInstalled: true,
        ),
        'macos-arm64.dmg',
      );
      expect(
        selfUpdateAssetSuffix(
          Abi.macosX64,
          windowsInstalled: false,
          macosInstalled: true,
        ),
        'macos-amd64.dmg',
      );
      expect(
        selfUpdateAssetSuffix(
          Abi.macosArm64,
          windowsInstalled: false,
          macosInstalled: false,
        ),
        isNull,
      );
      expect(
        macosAppBundlePath(
          '/Applications/TianjiCloud.app/Contents/MacOS/TianjiCloud',
        ),
        '/Applications/TianjiCloud.app',
      );
      expect(
        macosAppBundlePath(
          '/Volumes/TianjiCloud/TianjiCloud.app/Contents/MacOS/TianjiCloud',
        ),
        isNull,
      );
    });

    test('leaves Linux to the release page', () {
      for (final abi in [Abi.linuxX64, Abi.linuxArm64]) {
        expect(selfUpdateAssetSuffix(abi, windowsInstalled: true), isNull);
      }
    });
  });

  test('releaseAssetName drops the tag prefix', () {
    expect(
      releaseAssetName('v0.9.3', 'android-arm64-v8a.apk'),
      'TianjiCloud-0.9.3-android-arm64-v8a.apk',
    );
  });

  test('releaseAssetName drops the preview suffix', () {
    expect(
      releaseAssetName('v0.9.103-preview.2026121101', 'android-arm64-v8a.apk'),
      'TianjiCloud-0.9.103-android-arm64-v8a.apk',
    );
  });

  group('parsePreviewTag', () {
    test('reads a strict preview tag', () {
      final tag = parsePreviewTag('v0.9.103-preview.2026121101');

      expect(tag, isNotNull);
      expect(tag!.version, '0.9.103');
      expect(tag.build, 2026121101);
    });

    test('ignores stable and malformed tags', () {
      for (final tag in [
        'v0.9.103',
        '0.9.103-preview.2026121101',
        'v0.9.103-preview.20261211',
        'v0.9.103-preview.20261211011',
        'v0.9.103-preview.2026131101',
        'v0.9.103-preview.2026123201',
        'v0.9.103-beta.2026121101',
        'v0.9-preview.2026121101',
        'preview-2026121101',
      ]) {
        expect(parsePreviewTag(tag), isNull, reason: tag);
      }
    });
  });

  group('releaseChecksum', () {
    const digest =
        'ff6a953c0f5c12e6bdc97b49428b565b64c4a62d85e50081823ba297407529b1';

    test('reads the entry sha256sum wrote for a file', () {
      final sums =
          '$digest  ./FlClash-0.9.2-android-arm64-v8a.apk\n'
          '${'0' * 64}  ./FlClash-0.9.2-windows-amd64-setup.exe\n';

      expect(
        releaseChecksum(sums, 'FlClash-0.9.2-android-arm64-v8a.apk'),
        digest,
      );
    });

    test('accepts the binary marker, upper case and CRLF', () {
      final sums = '${digest.toUpperCase()} *FlClash.apk\r\n';

      expect(releaseChecksum(sums, 'FlClash.apk'), digest);
    });

    test('answers null for a file the listing does not name', () {
      expect(releaseChecksum('$digest  ./other.apk\n', 'FlClash.apk'), isNull);
      expect(releaseChecksum('not a listing', 'FlClash.apk'), isNull);
    });
  });

  test('fileSha256 hashes the file on disk', () async {
    final directory = await Directory.systemTemp.createTemp('app_update');
    addTearDown(() => directory.delete(recursive: true));
    final file = File('${directory.path}/package');
    await file.writeAsString('package');

    expect(
      await fileSha256(file.path),
      sha256.convert(utf8.encode('package')).toString(),
    );
  });

  test('windowsUpdateArguments installs silently on behalf of a pid', () {
    final arguments = windowsUpdateArguments(4242).split(' ');

    expect(arguments, containsAll(['/SILENT', '/SUPPRESSMSGBOXES']));
    expect(arguments, contains('/updatefrom=4242'));
  });
}
