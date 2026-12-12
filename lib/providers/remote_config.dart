import 'dart:async';

import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/common/subscription_hosts.dart';
import 'package:fl_clash/core/remote_config/notice_history.dart';
import 'package:fl_clash/core/remote_config/remote_config.dart';
import 'package:fl_clash/core/remote_config/remote_config_client.dart';
import 'package:fl_clash/core/remote_config/remote_config_verifier.dart';
import 'package:fl_clash/core/traffic/auth.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/providers/state.dart';
import 'package:fl_clash/providers/traffic.dart';
import 'package:fl_clash/state.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

String remoteConfigPlatformName() {
  if (system.isAndroid) return 'android';
  if (system.isWindows) return 'windows';
  if (system.isMacOS) return 'macos';
  return 'linux';
}

bool remoteUpdateRequired(String currentVersion, String? minVersion) {
  final floor = minVersion?.trim() ?? '';
  final current = currentVersion.trim();
  if (floor.isEmpty || current.isEmpty) return false;
  try {
    return compareVersions(
          floor.replaceFirst(RegExp(r'^v'), ''),
          current.replaceFirst(RegExp(r'^v'), ''),
        ) >
        0;
  } catch (_) {
    return false;
  }
}

List<RemoteNotice> activeRemoteNotices(
  RemoteConfig? config, {
  required DateTime now,
}) {
  final notices = config?.notices;
  if (notices == null || notices.isEmpty) return const [];
  final active = <RemoteNotice>[];
  for (final notice in notices) {
    final id = notice.id;
    if (id == null) continue;
    final startsAt = notice.startsAtTime;
    if (startsAt != null && now.isBefore(startsAt)) continue;
    final endsAt = notice.endsAtTime;
    if (endsAt != null && !now.isBefore(endsAt)) continue;
    active.add(notice);
  }
  return active;
}

RemoteNotice? topRemoteNotice(List<RemoteNotice> notices) {
  if (notices.isEmpty) return null;
  var best = notices.first;
  for (final notice in notices.skip(1)) {
    if (notice.levelValue.index > best.levelValue.index) best = notice;
  }
  return best;
}

final remoteConfigVerifierProvider = Provider<RemoteConfigVerifier>(
  (ref) => RemoteConfigVerifier(),
);

final remoteConfigTransportProvider = Provider<RemoteConfigTransport>(
  (ref) => const HttpRemoteConfigTransport(),
);

final remoteConfigStoreProvider = Provider<RemoteConfigStore>(
  (ref) => const PreferencesRemoteConfigStore(),
);

final remoteConfigClientProvider = Provider<RemoteConfigClient>((ref) {
  return RemoteConfigClient(
    transport: ref.watch(remoteConfigTransportProvider),
    verifier: ref.watch(remoteConfigVerifierProvider),
    store: ref.watch(remoteConfigStoreProvider),
  );
});

class RemoteNoticeState {
  const RemoteNoticeState({
    this.dismissed = const {},
    this.seenCritical = const {},
  });

  final Set<String> dismissed;
  final Set<String> seenCritical;

  RemoteNoticeState copyWith({
    Set<String>? dismissed,
    Set<String>? seenCritical,
  }) {
    return RemoteNoticeState(
      dismissed: dismissed ?? this.dismissed,
      seenCritical: seenCritical ?? this.seenCritical,
    );
  }
}

class RemoteNoticeStateController extends Notifier<RemoteNoticeState> {
  @override
  RemoteNoticeState build() {
    unawaited(_restore());
    return const RemoteNoticeState();
  }

  Future<void> _restore() async {
    final store = ref.read(remoteConfigStoreProvider);
    final dismissed = await store.readDismissedNoticeIds();
    final seen = await store.readSeenCriticalNoticeIds();
    state = RemoteNoticeState(dismissed: dismissed, seenCritical: seen);
  }

  Future<void> dismiss(String id) async {
    if (state.dismissed.contains(id)) return;
    state = state.copyWith(dismissed: {...state.dismissed, id});
    await ref
        .read(remoteConfigStoreProvider)
        .saveDismissedNoticeIds(state.dismissed);
  }

  Future<void> markCriticalSeen(String id) async {
    if (state.seenCritical.contains(id)) return;
    state = state.copyWith(seenCritical: {...state.seenCritical, id});
    await ref
        .read(remoteConfigStoreProvider)
        .saveSeenCriticalNoticeIds(state.seenCritical);
  }
}

final remoteNoticeStateProvider =
    NotifierProvider<RemoteNoticeStateController, RemoteNoticeState>(
      RemoteNoticeStateController.new,
    );

/// Keeps the notices this device has received for thirty days, whether or not
/// the server still sends them, and which of them the customer has read.
class RemoteNoticeHistoryController extends Notifier<List<NoticeRecord>> {
  Future<void>? _ready;

  @override
  List<NoticeRecord> build() {
    _ready = _restore();
    return const [];
  }

  Future<void> _restore() async {
    final records = await ref
        .read(remoteConfigStoreProvider)
        .readNoticeHistory();
    state = records;
  }

  Future<void> syncFromServer(List<RemoteNotice> notices, DateTime now) async {
    await _ready;
    final merged = mergeNoticeHistory(
      history: state,
      notices: notices,
      now: now,
    );
    state = merged;
    await ref.read(remoteConfigStoreProvider).saveNoticeHistory(merged);
  }

  Future<void> markRead(String id) async {
    await _ready;
    if (!state.any((record) => record.id == id && !record.read)) return;
    final next = [
      for (final record in state)
        record.id == id ? record.copyWith(read: true) : record,
    ];
    state = next;
    await ref.read(remoteConfigStoreProvider).saveNoticeHistory(next);
  }

  /// Marks every notice live right now as read; the ended history keeps the
  /// state it already shows.
  Future<void> markAllActiveRead() async {
    await _ready;
    final feed = buildNoticeFeed(
      history: state,
      serverNotices: ref.read(remoteConfigProvider)?.notices,
      now: DateTime.now(),
    );
    final ids = {
      for (final notice in feed.active)
        if (!notice.read) notice.id,
    };
    if (ids.isEmpty) return;
    final next = [
      for (final record in state)
        ids.contains(record.id) ? record.copyWith(read: true) : record,
    ];
    state = next;
    await ref.read(remoteConfigStoreProvider).saveNoticeHistory(next);
  }
}

final remoteNoticeHistoryProvider =
    NotifierProvider<RemoteNoticeHistoryController, List<NoticeRecord>>(
      RemoteNoticeHistoryController.new,
    );

DateTime _noticeNow() => DateTime.now();

final remoteNoticeFeedProvider = Provider<NoticeFeed>((ref) {
  final config = ref.watch(remoteConfigProvider);
  final history = ref.watch(remoteNoticeHistoryProvider);
  return buildNoticeFeed(
    history: history,
    serverNotices: config?.notices,
    now: _noticeNow(),
  );
});

/// The one warning or info notice that may show itself on the home page. A
/// critical notice takes the dialog instead, and a dismissible one that was
/// already shown or read stays only in the list.
final remoteNoticeBannerProvider = Provider<NoticeRecord?>((ref) {
  final feed = ref.watch(remoteNoticeFeedProvider);
  final dismissed = ref.watch(
    remoteNoticeStateProvider.select((state) => state.dismissed),
  );
  final top = topNoticeRecord(feed.active);
  if (top == null) return null;
  if (top.levelValue == RemoteNoticeLevel.critical) return null;
  if (top.dismissible == true && (top.read || dismissed.contains(top.id))) {
    return null;
  }
  return top;
});

/// The critical notice the dialog may present, highest first.
final remoteCriticalNoticeProvider = Provider<NoticeRecord?>((ref) {
  final feed = ref.watch(remoteNoticeFeedProvider);
  return topNoticeRecord(
    feed.active.where(
      (notice) => notice.levelValue == RemoteNoticeLevel.critical,
    ),
  );
});

final remoteUnreadNoticeCountProvider = Provider<int>((ref) {
  return ref.watch(remoteNoticeFeedProvider).unreadCount;
});

class RemoteConfigController extends Notifier<RemoteConfig?> {
  DateTime? _lastAttempt;
  bool _loading = false;
  bool _initialized = false;

  @override
  RemoteConfig? build() => null;

  DateTime? get lastAttempt => _lastAttempt;

  Future<void> initialize() async {
    if (_initialized) return;
    _initialized = true;
    await refresh();
  }

  Future<void> maybeRefreshOnForeground() async {
    final last = _lastAttempt;
    if (last != null &&
        DateTime.now().difference(last) <
            remoteConfigForegroundRefreshInterval) {
      return;
    }
    await refresh();
  }

  Future<void> refresh() async {
    if (_loading) return;
    final current = ref.read(currentProfileProvider);
    if (current == null || current.type != ProfileType.url) return;
    final profile = TianjiTrafficProfile.resolve(
      profileId: current.id.toString(),
      url: current.url,
    );
    if (profile == null) return;
    _loading = true;
    _lastAttempt = DateTime.now();
    try {
      final traffic = ref.read(trafficStatsProvider);
      await traffic.start();
      final installationId = traffic.installationId;
      final scopeKey = traffic.scopeKey;
      if (installationId == null ||
          installationId.isEmpty ||
          scopeKey == null ||
          scopeKey.isEmpty) {
        return;
      }
      final endpoint = remoteConfigEndpoint(
        profile,
        platform: remoteConfigPlatformName(),
        version: globalState.packageInfo.version,
      );
      final authenticator = ref.read(trafficAuthenticatorFactoryProvider)(
        profile,
      );
      if (authenticator is! TianjiTrafficAuthenticator) return;
      final config = await ref
          .read(remoteConfigClientProvider)
          .fetch(
            endpoint: endpoint,
            installationId: installationId,
            authorization: (uri) => authenticator.authorizationForEndpoint(
              uri,
              installationId: installationId,
              scopeKey: scopeKey,
            ),
            invalidate: (uri) => authenticator.invalidateEndpoint(
              endpoint: uri,
              installationId: installationId,
              scopeKey: scopeKey,
            ),
          );
      if (config == null) return;
      final entries = config.subscriptionEntries;
      if (entries != null && entries.isNotEmpty) {
        applyRemoteSubscriptionHosts(null);
        applyTianjiSubscriptionEntries(entries);
      } else {
        applyRemoteSubscriptionHosts(config.subscriptionHosts);
        applyTianjiSubscriptionEntries(null);
      }
      state = config;
      final notices = config.notices;
      if (notices != null) {
        unawaited(
          ref
              .read(remoteNoticeHistoryProvider.notifier)
              .syncFromServer(notices, DateTime.now()),
        );
      }
    } catch (error) {
      commonPrint.log(
        'remoteConfig refresh failed: ${compactError(error)}',
        logLevel: LogLevel.warning,
      );
    } finally {
      _loading = false;
    }
  }
}

final remoteConfigProvider =
    NotifierProvider<RemoteConfigController, RemoteConfig?>(
      RemoteConfigController.new,
    );

class RemoteSupportLinks {
  const RemoteSupportLinks({
    this.telegram,
    this.ticketUrl,
    required this.email,
    required this.renewUrl,
  });

  final String? telegram;
  final String? ticketUrl;
  final String email;
  final String renewUrl;
}

final remoteSupportLinksProvider = Provider<RemoteSupportLinks>((ref) {
  final config = ref.watch(remoteConfigProvider);
  final support = config?.support;
  final telegram = _nonEmpty(support?.telegram);
  final ticketUrl = _nonEmpty(support?.ticketUrl);
  final email = _nonEmpty(support?.email);
  final renewUrl = _nonEmpty(config?.renewUrl);
  return RemoteSupportLinks(
    telegram: telegram,
    ticketUrl: ticketUrl,
    email: email ?? supportEmail,
    renewUrl: renewUrl ?? userPanelUrl,
  );
});

String? _nonEmpty(String? value) {
  final trimmed = value?.trim() ?? '';
  return trimmed.isEmpty ? null : trimmed;
}

final remoteFeatureProvider = Provider.family<bool, String>((ref, name) {
  return ref.watch(remoteConfigProvider)?.features?[name] ?? false;
});

final remoteTelemetryProvider = Provider<RemoteTelemetry?>((ref) {
  return ref.watch(remoteConfigProvider)?.telemetry;
});

final remoteLogRequestProvider = Provider<RemoteLogRequest?>((ref) {
  final request = ref.watch(remoteConfigProvider)?.logRequest;
  if (request == null) return null;
  final expiresAt = request.expiresAtTime;
  if (expiresAt != null && !DateTime.now().isBefore(expiresAt)) return null;
  return request;
});

final remoteUpdateRequiredProvider = Provider<bool>((ref) {
  final config = ref.watch(remoteConfigProvider);
  return remoteUpdateRequired(
    globalState.packageInfo.version,
    config?.minVersion,
  );
});
