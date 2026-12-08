import 'package:fl_clash/common/migration.dart';
import 'package:fl_clash/core/app_proxy.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/models/models.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const disabled = NetworkProps(
    appProxyPresetIds: ['chatgpt'],
    appProxyCustomEntries: [
      AppProxyCustomEntry(id: 'custom', label: 'App', pattern: 'app.exe'),
    ],
    appProxyTargets: {
      'preset:chatgpt': ['DIRECT'],
    },
  );
  test('clears disabled rules', () {
    final result = migrateAppProxySettings(disabled);
    expect(result.appProxyPresetIds, isEmpty);
    expect(result.appProxyCustomEntries, isEmpty);
    expect(result.appProxyTargets, isEmpty);
  });

  test('turns off the generated Android allow list', () {
    const network = NetworkProps(
      appProxyEnabled: true,
      appProxyPresetIds: ['chatgpt'],
    );
    const access = AccessControlProps(
      enable: true,
      mode: AccessControlMode.acceptSelected,
      acceptList: ['com.openai.chatgpt'],
    );
    expect(migrateLegacyAppProxyAccessControl(network, access).enable, isFalse);
  });

  test('turns off the generated Android direct list', () {
    const network = NetworkProps(
      appProxyEnabled: true,
      appProxyPresetIds: ['chatgpt'],
      appProxyTargets: {
        'preset:chatgpt': ['DIRECT'],
      },
    );
    const access = AccessControlProps(
      enable: true,
      mode: AccessControlMode.rejectSelected,
      rejectList: ['com.openai.chatgpt'],
    );
    expect(migrateLegacyAppProxyAccessControl(network, access).enable, isFalse);
  });

  test('preserves a user configured access control list', () {
    const network = NetworkProps(
      appProxyEnabled: true,
      appProxyPresetIds: ['chatgpt'],
    );
    const access = AccessControlProps(
      enable: true,
      mode: AccessControlMode.acceptSelected,
      acceptList: ['com.openai.chatgpt', 'com.example.other'],
    );
    expect(migrateLegacyAppProxyAccessControl(network, access), access);
  });

  test('new install preset defaults are empty', () {
    expect(const NetworkProps().appProxyPresetIds, isEmpty);
    expect(defaultAppProxyPresetIds, isEmpty);
  });
}
