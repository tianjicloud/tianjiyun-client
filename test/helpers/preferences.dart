import 'package:fl_clash/common/preferences.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_platform_interface.dart';

SharedPreferencesStorePlatform? _processStore;

/// Backs [preferences] with a fresh in-memory store holding [values]. After
/// the test the plugin and [preferences] return to the state a new process
/// starts in, so the mock cannot leak into the next file of a shared isolate.
Future<void> mockPreferences([Map<String, Object> values = const {}]) async {
  _processStore ??= SharedPreferencesStorePlatform.instance;
  SharedPreferences.setMockInitialValues(values);
  await preferences.rebind();
  addTearDown(() {
    SharedPreferencesStorePlatform.instance = _processStore!;
    SharedPreferences.resetStatic();
    preferences.resetForTest();
  });
}
