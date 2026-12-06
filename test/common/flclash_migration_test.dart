import 'dart:convert';
import 'dart:io';

import 'package:bett_box/common/flclash_migration.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

void main() {
  test('migrates profiles from a real FlClash database.sqlite', () async {
    final tempDir = await Directory.systemTemp.createTemp('flclash_mig_test_');
    addTearDown(() async {
      if (await tempDir.exists()) {
        await tempDir.delete(recursive: true);
      }
    });

    final dbPath = p.join(tempDir.path, 'database.sqlite');
    final subInfoJson = json.encode({
      'upload': 1024,
      'download': 2048,
      'total': 107374182400,
      'expire': 1800000000,
    });
    final selectedMapJson = json.encode({'Proxy': 'JP-01'});
    final unfoldSetJson = json.encode(['Proxy']);

    final py = await Process.run('python3', [
      '-c',
      '''
import sqlite3, sys
conn = sqlite3.connect(sys.argv[1])
conn.execute("""
CREATE TABLE profiles (
  id INTEGER NOT NULL PRIMARY KEY,
  type TEXT NOT NULL,
  label TEXT NOT NULL,
  current_group_name TEXT,
  url TEXT NOT NULL,
  age_secret_key TEXT,
  last_update_date INTEGER,
  extend_type TEXT NOT NULL,
  script_id INTEGER,
  match_target TEXT,
  auto_update_duration_millis INTEGER NOT NULL,
  subscription_info TEXT,
  auto_update INTEGER NOT NULL,
  selected_map TEXT NOT NULL,
  unfold_set TEXT NOT NULL,
  "order" INTEGER,
  overrides TEXT
)
""")
conn.execute(
  "INSERT INTO profiles VALUES (?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)",
  (101, "url", "天机云主订阅", "Proxy", "https://sub.tianjiyun.org/api/v1/client/subscribe?token=abc123",
   None, 1765000000, "none", None, None, 86400000, sys.argv[2], 1, sys.argv[3], sys.argv[4], 2, None)
)
conn.execute(
  "INSERT INTO profiles VALUES (?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)",
  (102, "url", "备用订阅", None, "https://sub.tianjiyun.org/api/v1/client/subscribe?token=xyz789",
   None, 1765000100, "none", None, None, 43200000, None, 0, "{}", "[]", 1, None)
)
conn.commit()
conn.close()
''',
      dbPath,
      subInfoJson,
      selectedMapJson,
      unfoldSetJson,
    ]);
    expect(py.exitCode, 0, reason: '${py.stderr}');

    final result = await readLegacyFlClashProfiles(
      homeDirPath: tempDir.path,
      legacyConfigJson: json.encode({'currentProfileId': 101}),
    );

    expect(result, isNotNull);
    expect(result!.profiles.length, 2);
    // Ordered by "order" column: 102 (order=1), then 101 (order=2)
    expect(result.profiles[0].id, '102');
    expect(result.profiles[0].label, '备用订阅');
    expect(result.profiles[0].autoUpdate, isFalse);

    final primary = result.profiles[1];
    expect(primary.id, '101');
    expect(primary.label, '天机云主订阅');
    expect(
      primary.url,
      'https://sub.tianjiyun.org/api/v1/client/subscribe?token=abc123',
    );
    expect(primary.currentGroupName, 'Proxy');
    expect(primary.autoUpdate, isTrue);
    expect(primary.autoUpdateDuration, const Duration(hours: 24));
    expect(primary.subscriptionInfo?.upload, 1024);
    expect(primary.subscriptionInfo?.download, 2048);
    expect(primary.subscriptionInfo?.total, 107374182400);
    expect(primary.subscriptionInfo?.expire, 1800000000);
    expect(primary.selectedMap, {'Proxy': 'JP-01'});
    expect(primary.unfoldSet, {'Proxy'});
    expect(result.currentProfileId, '101');
  });

  test('returns null cleanly when database.sqlite does not exist', () async {
    final tempDir = await Directory.systemTemp.createTemp('flclash_mig_empty_');
    addTearDown(() => tempDir.delete(recursive: true));
    final result = await readLegacyFlClashProfiles(homeDirPath: tempDir.path);
    expect(result, isNull);
  });
}
