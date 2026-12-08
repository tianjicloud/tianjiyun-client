import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/core/app_proxy.dart';
import 'package:fl_clash/core/app_proxy_discovery.dart';
import 'package:fl_clash/models/models.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yaml/yaml.dart';

void main() {
  group('app proxy presets and matching specs', () {
    test('resolves platform-specific presets and custom entries', () {
      final macSpecs = resolveForcedAppMatchSpecs(
        enabled: true,
        presetIds: const ['cursor', 'chatgpt'],
        customEntries: const [
          (
            matchType: AppProxyMatchType.processPathWildcard,
            pattern: '*/Zed.app/*',
          ),
        ],
        platform: AppProxyPlatform.macos,
      );
      expect(
        macSpecs,
        containsAll([
          'PROCESS-PATH-WILDCARD,*/Cursor.app/*',
          'PROCESS-PATH-WILDCARD,*/ChatGPT.app/*',
          'PROCESS-PATH-WILDCARD,*/Zed.app/*',
        ]),
      );

      final winSpecs = resolveForcedAppMatchSpecs(
        enabled: true,
        presetIds: const ['cursor', 'ai_cli'],
        customEntries: const [
          (matchType: AppProxyMatchType.processName, pattern: 'Trae.exe'),
          // Commas or empty patterns are ignored so rule syntax stays valid.
          (matchType: AppProxyMatchType.processName, pattern: 'bad,name.exe'),
          (matchType: AppProxyMatchType.processName, pattern: '   '),
        ],
        platform: AppProxyPlatform.windows,
      );
      expect(
        winSpecs,
        containsAll([
          'PROCESS-NAME,Cursor.exe',
          'PROCESS-NAME,claude.exe',
          'PROCESS-NAME,codex.exe',
          'PROCESS-NAME,Trae.exe',
        ]),
      );
      expect(winSpecs.join('\n'), isNot(contains('bad,name.exe')));

      final androidSpecs = resolveForcedAppMatchSpecs(
        enabled: true,
        presetIds: const ['chatgpt', 'claude', 'cursor'],
        customEntries: const [],
        platform: AppProxyPlatform.android,
      );
      expect(androidSpecs, [
        'PROCESS-NAME,com.openai.chatgpt',
        'PROCESS-NAME,com.anthropic.claude',
      ]);
    });

    test('returns empty when disabled', () {
      expect(
        resolveForcedAppMatchSpecs(
          enabled: false,
          presetIds: defaultAppProxyPresetIds,
          customEntries: const [
            (matchType: AppProxyMatchType.processName, pattern: 'Cursor.exe'),
          ],
          platform: AppProxyPlatform.windows,
        ),
        isEmpty,
      );
    });
  });

  group('target resolution and rule ordering', () {
    test('prefers valid match target or root exit and ignores DIRECT', () {
      final config = {
        'proxy-groups': [
          {'name': '直接连接', 'type': 'direct'},
          {'name': '总出口', 'type': 'select'},
          {'name': 'AI模式', 'type': 'select'},
        ],
      };

      expect(resolveAppProxyTarget(config, matchTarget: 'DIRECT'), '总出口');
      expect(resolveAppProxyTarget(config, matchTarget: 'AI模式'), 'AI模式');
      expect(resolveAppProxyTarget(const {}, matchTarget: 'Proxy'), 'Proxy');
    });

    test(
      'makeRealProfileTask prepends forced app rules and forces find-process',
      () async {
        TestWidgetsFlutterBinding.ensureInitialized();
        final result = await makeRealProfileTask(
          const MakeRealProfileState(
            profilesPath: '/tmp',
            profileId: 1,
            rawConfig: {
              'proxy-groups': [
                {
                  'name': '总出口',
                  'type': 'select',
                  'proxies': ['JP-1'],
                },
              ],
              'proxies': [
                {
                  'name': 'JP-1',
                  'type': 'ss',
                  'server': '1.2.3.4',
                  'port': 443,
                },
              ],
              'rules': ['GEOIP,CN,DIRECT', 'MATCH,总出口'],
            },
            realPatchConfig: PatchClashConfig(),
            appendSystemDns: false,
            proxyGroups: [],
            rules: [],
            addedRules: [],
            defaultUA: 'TianjiCloud/test',
            antiLeakMode: true,
            forcedAppMatchSpecs: [
              'PROCESS-NAME,Cursor.exe',
              'PROCESS-NAME,ChatGPT.exe',
            ],
            hasAppProxyRules: true,
          ),
        );

        final parsed = loadYaml(result.yaml) as YamlMap;
        expect(parsed['find-process-mode'], 'always');
        final rules = (parsed['rules'] as YamlList).cast<String>().toList();
        final antiLeakIdx = rules.indexWhere((r) => r.contains('REJECT'));
        final loopbackIdx = rules.indexWhere((r) => r.contains('127.0.0.0/8'));
        final cursorIdx = rules.indexOf('PROCESS-NAME,Cursor.exe,总出口');
        final geoipIdx = rules.indexOf('GEOIP,CN,DIRECT');
        expect(antiLeakIdx, greaterThanOrEqualTo(0));
        expect(loopbackIdx, greaterThan(antiLeakIdx));
        expect(cursorIdx, greaterThan(loopbackIdx));
        expect(geoipIdx, greaterThan(cursorIdx));
      },
    );
  });

  group('NetworkProps serialization', () {
    test(
      'round-trips new app proxy fields and defaults safely for old JSON',
      () {
        final legacy = NetworkProps.fromJson(const {'systemProxy': true});
        expect(legacy.appProxyEnabled, isFalse);
        expect(legacy.appProxyPresetIds, isEmpty);
        expect(legacy.appProxyCustomEntries, isEmpty);

        const custom = NetworkProps(
          appProxyEnabled: true,
          appProxyPresetIds: ['chatgpt', 'cursor'],
          appProxyCustomEntries: [
            AppProxyCustomEntry(
              id: 'custom-1',
              label: 'Trae',
              pattern: 'Trae.exe',
            ),
          ],
        );
        final roundTrip = NetworkProps.fromJson(custom.toJson());
        expect(roundTrip, custom);
      },
    );

    test(
      'buildAppProxyRouting pins single exit, synthesizes hidden url-test for multi-exit, supports DIRECT, and falls back on stale exits',
      () {
        final rawConfig = <String, dynamic>{
          'proxies': [
            {'name': '🇯🇵 东京家宽 · 01', 'type': 'hysteria2'},
            {'name': '🇺🇸 美国家宽 · 01', 'type': 'hysteria2'},
            {'name': '🇸🇬 新加坡 · 01', 'type': 'vless'},
          ],
          'proxy-groups': [
            {
              'name': '天机 TIANJI',
              'type': 'select',
              'proxies': ['🇸🇬 新加坡 · 01'],
            },
          ],
        };
        final routes = resolveForcedAppRoutes(
          enabled: true,
          presetIds: const ['chatgpt'],
          customEntries: const [
            (
              matchType: AppProxyMatchType.processName,
              pattern: 'com.google.android.youtube',
            ),
            (
              matchType: AppProxyMatchType.processName,
              pattern: 'com.tencent.mm',
            ),
            (
              matchType: AppProxyMatchType.processName,
              pattern: 'com.stale.app',
            ),
          ],
          targetsByKey: {
            appProxyPresetRouteKey('chatgpt'): const [
              '🇯🇵 东京家宽 · 01',
              '🇺🇸 美国家宽 · 01',
            ],
            appProxyCustomRouteKey(
              AppProxyMatchType.processName,
              'com.google.android.youtube',
            ): const [
              '🇸🇬 新加坡 · 01',
            ],
            appProxyCustomRouteKey(
              AppProxyMatchType.processName,
              'com.tencent.mm',
            ): const [
              appProxyDirectTarget,
            ],
            appProxyCustomRouteKey(
              AppProxyMatchType.processName,
              'com.stale.app',
            ): const [
              '已下线节点',
            ],
          },
          platform: AppProxyPlatform.android,
        );
        final routing = buildAppProxyRouting(
          routes: routes,
          rawConfig: rawConfig,
          defaultTarget: '天机 TIANJI',
        );

        expect(routing.extraGroups, hasLength(1));
        final synth = routing.extraGroups.single;
        expect(synth['type'], 'url-test');
        expect(synth['hidden'], true);
        expect(synth['proxies'], ['🇯🇵 东京家宽 · 01', '🇺🇸 美国家宽 · 01']);
        final synthName = synth['name'] as String;

        expect(
          routing.topRules,
          containsAll([
            'PROCESS-NAME,com.openai.chatgpt,$synthName',
            'PROCESS-NAME,com.google.android.youtube,🇸🇬 新加坡 · 01',
            'PROCESS-NAME,com.tencent.mm,DIRECT',
            'PROCESS-NAME,com.stale.app,天机 TIANJI',
          ]),
        );
      },
    );
  });

  group('app proxy discovery parsers', () {
    test('collapses macOS Helper process paths to app bundle wildcard', () {
      final candidates = candidatesFromRequests([
        TrackerInfo(
          id: '1',
          metadata: const Metadata(
            process: 'Cursor Helper (Renderer)',
            processPath:
                '/Applications/Cursor.app/Contents/Frameworks/Cursor Helper (Renderer).app/Contents/MacOS/Cursor Helper (Renderer)',
          ),
          chains: const ['总出口'],
          rule: 'MATCH',
          rulePayload: '',
          start: DateTime(2026),
        ),
        TrackerInfo(
          id: '2',
          metadata: const Metadata(
            process: 'TianjiCloud',
            processPath:
                '/Applications/TianjiCloud.app/Contents/MacOS/TianjiCloud',
          ),
          chains: const ['DIRECT'],
          rule: 'MATCH',
          rulePayload: '',
          start: DateTime(2026),
        ),
      ], platform: AppProxyPlatform.macos);

      expect(candidates, hasLength(1));
      expect(candidates.first.label, 'Cursor');
      expect(candidates.first.matchType, AppProxyMatchType.processPathWildcard);
      expect(candidates.first.pattern, '*/Cursor.app/*');
    });

    test('parses picked paths, macOS bundles, Windows JSON/CSV, and Linux comm', () {
      final macPick = candidateFromPickedPath(
        '/Applications/Claude.app',
        AppProxyPlatform.macos,
      );
      expect(macPick?.pattern, '*/Claude.app/*');
      expect(macPick?.matchType, AppProxyMatchType.processPathWildcard);

      final winPick = candidateFromPickedPath(
        r'C:\Users\dev\AppData\Local\Programs\Windsurf\Windsurf.exe',
        AppProxyPlatform.windows,
      );
      expect(winPick?.label, 'Windsurf');
      expect(winPick?.pattern, 'Windsurf.exe');
      expect(winPick?.matchType, AppProxyMatchType.processName);

      final bundles = parseMacOsAppBundles(const [
        'Cursor.app',
        'ChatGPT.app',
        'TianjiCloud.app',
      ]);
      expect(bundles.map((e) => e.label), ['ChatGPT', 'Cursor']);

      final winJson = parseWindowsProcessJson(
        '[{"Name":"Cursor","Path":"C:\\\\Apps\\\\Cursor.exe","Icon":"C:\\\\tmp\\\\cursor.png","Source":"installed"},{"ProcessName":"mihomo","Path":"C:\\\\Apps\\\\mihomo.exe"}]',
      );
      expect(winJson.map((e) => e.pattern), ['Cursor.exe']);
      expect(winJson.first.label, 'Cursor');
      expect(winJson.first.iconPath, r'C:\tmp\cursor.png');
      expect(
        matchPresetIdForCandidate(winJson.first, AppProxyPlatform.windows),
        'cursor',
      );

      final macJson = parseMacOsAppsJson(
        '[{"name":"ChatGPT","bundle":"ChatGPT.app","icon":"/tmp/ChatGPT.png"},{"name":"TianjiCloud","bundle":"TianjiCloud.app","icon":""}]',
      );
      expect(macJson, hasLength(1));
      expect(macJson.first.label, 'ChatGPT');
      expect(macJson.first.iconPath, '/tmp/ChatGPT.png');
      expect(
        matchPresetIdForCandidate(macJson.first, AppProxyPlatform.macos),
        'chatgpt',
      );

      final linuxDesktop = parseLinuxDesktopEntry(
        '[Desktop Entry]\nName=Cursor\nExec=/usr/bin/cursor %F\nIcon=/usr/share/pixmaps/cursor.png\n',
      );
      expect(linuxDesktop?.label, 'Cursor');
      expect(linuxDesktop?.pattern, 'cursor');
      expect(linuxDesktop?.iconPath, '/usr/share/pixmaps/cursor.png');

      final winCsv = parseWindowsTasklistCsv(
        '"Claude.exe","1234","Console","1","120,000 K"\n"fl_clash.exe","12","Console","1","10,000 K"',
      );
      expect(winCsv.map((e) => e.pattern), ['Claude.exe']);

      final linux = parseLinuxCommOutput('cursor\nmihomo\nclaude\n');
      expect(linux.map((e) => e.pattern), ['claude', 'cursor']);
    });
  });
}
