import 'package:fl_clash/core/remote_config/remote_config.dart';
import 'package:fl_clash/core/remote_config/subscription_entry.dart';
import 'package:fl_clash/core/traffic/auth.dart';
import 'package:fl_clash/common/subscription_hosts.dart';
import 'package:fl_clash/common/preferences.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/preferences.dart';

void main() {
  group('subscription entry parsing', () {
    test('accepts a domain entry on 443 and an ip_nodes entry', () {
      final entries = parseSubscriptionEntries([
        {'origin': 'https://sub1.tianjiyun.org', 'kind': 'domain'},
        {
          'origin': 'https://216.195.196.25:2053',
          'kind': 'ip_nodes',
          'region': '新加坡',
        },
      ]);

      expect(entries, hasLength(2));
      expect(entries!.first.kind, SubscriptionEntryKind.domain);
      expect(entries.first.origin.port, 443);
      expect(entries.last.kind, SubscriptionEntryKind.ipNodes);
      expect(entries.last.region, '新加坡');
      expect(entries.last.origin.hasPort, isTrue);
    });

    test('drops invalid origins and kinds instead of failing the list', () {
      final entries = parseSubscriptionEntries([
        {'origin': 'http://sub1.tianjiyun.org', 'kind': 'domain'},
        {'origin': 'https://sub1.tianjiyun.org/path', 'kind': 'domain'},
        {'origin': 'https://sub1.tianjiyun.org:8443', 'kind': 'domain'},
        {'origin': 'https://example.com', 'kind': 'ip_nodes'},
        {'origin': 'https://216.195.196.25:2053', 'kind': 'unknown'},
        {'origin': 'https://216.195.196.25', 'kind': 'ip_nodes'},
      ]);

      expect(entries, hasLength(1));
      expect(entries!.single.origin.host, '216.195.196.25');
    });

    test('a list with no valid item is treated as not sent', () {
      expect(parseSubscriptionEntries(const []), isNull);
      expect(parseSubscriptionEntries(['nope']), isNull);
      expect(parseSubscriptionEntries(null), isNull);
    });
  });

  group('remote config entries', () {
    test('parses subscription_entries and keeps the old field', () {
      final config = RemoteConfig.fromJson({
        'subscription_hosts': ['legacy.example'],
        'subscription_entries': [
          {'origin': 'https://sub1.tianjiyun.org', 'kind': 'domain'},
        ],
      });

      expect(config.subscriptionHosts, ['legacy.example']);
      expect(config.subscriptionEntries, hasLength(1));
    });
  });

  group('active entry list', () {
    tearDown(() {
      applyTianjiSubscriptionEntries(null);
      applyRemoteSubscriptionHosts(null);
    });

    test('defaults are used when the server sends no entries', () {
      applyTianjiSubscriptionEntries(null);
      expect(
        tianjiSubscriptionEntries.map((entry) => entry.origin.host),
        containsAll(['sub1.tianjiyun.org', 's.divinations.top']),
      );
      expect(tianjiIpNodesEntries.single.origin.host, '216.195.196.25');
    });

    test('a sent ip_nodes origin joins the allow list', () {
      applyTianjiSubscriptionEntries(
        parseSubscriptionEntries([
          {'origin': 'https://203.0.113.9:2053', 'kind': 'ip_nodes'},
        ]),
      );

      final uri = Uri.parse('https://203.0.113.9:2053/s/abcdefgh1234');
      expect(
        TianjiTrafficProfile.resolve(profileId: '1', url: uri.toString()),
        isNotNull,
      );
      expect(isTianjiSubscriptionHost('203.0.113.9'), isTrue);
    });

    test('the winning origin is stored per profile', () async {
      await mockPreferences();
      await preferences.savePreferredSubscriptionOrigin(
        '7',
        'https://s.divinations.top',
      );

      expect(
        await preferences.getPreferredSubscriptionOrigin('7'),
        'https://s.divinations.top',
      );
      expect(await preferences.getPreferredSubscriptionOrigin('8'), isNull);
    });
  });
}
