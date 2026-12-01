import 'package:fl_clash/common/subscription_hosts.dart';
import 'package:fl_clash/core/remote_config/remote_config.dart';
import 'package:fl_clash/providers/remote_config.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('subscription hosts', () {
    tearDown(() => applyRemoteSubscriptionHosts(null));

    test('a remote host list replaces the built-in list', () {
      applyRemoteSubscriptionHosts(['edge.one', 'https://edge.two/s/token']);
      final hosts = subscriptionHostCandidates(
        Uri.parse('https://primary.example/s/abcdefgh12345678'),
      );
      expect(hosts, ['primary.example', 'edge.one', 'edge.two']);
    });

    test('clearing the remote list falls back to the built-in hosts', () {
      applyRemoteSubscriptionHosts(['edge.one']);
      applyRemoteSubscriptionHosts(null);
      final hosts = subscriptionHostCandidates(
        Uri.parse('https://primary.example/s/abcdefgh12345678'),
      );
      expect(hosts, containsAll(['primary.example', 'sub1.tianjiyun.org']));
      expect(hosts, isNot(contains('edge.one')));
    });
  });

  group('subscription update interval', () {
    const local = Duration(hours: 6);

    test('the response header wins over the remote and local values', () {
      expect(
        resolveSubscriptionUpdateInterval(
          local: local,
          headerHours: 2,
          remoteHours: 3,
        ),
        const Duration(hours: 2),
      );
    });

    test('the remote value is used when the header is absent', () {
      expect(
        resolveSubscriptionUpdateInterval(local: local, remoteHours: 3),
        const Duration(hours: 3),
      );
    });

    test('the local value is used when neither server value exists', () {
      expect(resolveSubscriptionUpdateInterval(local: local), local);
    });
  });

  group('notices', () {
    final now = DateTime.utc(2026, 12, 1, 12);

    RemoteNotice notice(
      String id,
      String level, {
      DateTime? startsAt,
      DateTime? endsAt,
    }) {
      int? seconds(DateTime? value) =>
          value == null ? null : value.millisecondsSinceEpoch ~/ 1000;
      return RemoteNotice(
        id: id,
        level: level,
        startsAt: seconds(startsAt),
        endsAt: seconds(endsAt),
      );
    }

    test('higher level wins and expired or dismissed notices are gone', () {
      final config = RemoteConfig(
        notices: [
          notice('info', 'info'),
          notice(
            'expired',
            'warning',
            endsAt: now.subtract(const Duration(seconds: 1)),
          ),
          notice(
            'future',
            'critical',
            startsAt: now.add(const Duration(hours: 1)),
          ),
          notice('critical', 'critical'),
        ],
      );
      final active = activeRemoteNotices(config, now: now, dismissed: {'info'});
      expect(active.map((item) => item.id), ['critical']);
      expect(topRemoteNotice(active)?.id, 'critical');
    });

    test('topRemoteNotice orders critical over warning over info', () {
      final notices = [
        notice('info', 'info'),
        notice('warning', 'warning'),
        notice('critical', 'critical'),
      ];
      expect(topRemoteNotice(notices)?.id, 'critical');
      expect(topRemoteNotice([notices[0], notices[1]])?.id, 'warning');
      expect(topRemoteNotice([notices[0]])?.id, 'info');
      expect(topRemoteNotice(const []), isNull);
    });

    test('a notice is hidden once it is dismissed', () {
      final config = RemoteConfig(
        notices: [notice('a', 'info'), notice('b', 'critical')],
      );
      final active = activeRemoteNotices(config, now: now, dismissed: {'b'});
      expect(active.map((item) => item.id), ['a']);
      expect(topRemoteNotice(active)?.id, 'a');
    });
  });

  group('minimum version', () {
    test('a newer minimum forces an update', () {
      expect(remoteUpdateRequired('0.9.0', '0.9.29'), isTrue);
      expect(remoteUpdateRequired('0.9.29', '0.9.29'), isFalse);
      expect(remoteUpdateRequired('0.9.30', '0.9.29'), isFalse);
    });

    test('a missing minimum never forces an update', () {
      expect(remoteUpdateRequired('0.9.0', null), isFalse);
      expect(remoteUpdateRequired('0.9.0', '  '), isFalse);
    });
  });
}
