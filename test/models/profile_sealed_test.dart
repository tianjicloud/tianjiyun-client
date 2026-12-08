import 'dart:io';

import 'package:fl_clash/common/path.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/models/models.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/app_paths.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'a protected profile uses a .tjs file and never a writable YAML',
    () async {
      final directory = await Directory.systemTemp.createTemp(
        'sealed_profile_model_test_',
      );
      addTearDown(() => directory.delete(recursive: true));
      await useAppPaths(directory);

      final profile = Profile.normal(
        url: 'https://sub1.tianjiyun.org/s/test_subscription_001',
      ).copyWith(sealed: true);

      expect(profile.type, ProfileType.url);
      expect(profile.sealedFileName, '${profile.id}.tjs');
      expect(profile.allowsSourceAccess, isFalse);

      final path = await appPath.getSealedProfilePath(profile.id.toString());
      expect(path, endsWith('${profile.id}.tjs'));

      expect(
        await profile.checkAndUpdateAndCopy(
          validate: (path, key) async => null,
        ),
        isNull,
      );
      await expectLater(profile.file, throwsA(isA<StateError>()));
      expect(directory.listSync(), isEmpty);
      expect(await File(await appPath.configFilePath).exists(), isFalse);
    },
  );
}
