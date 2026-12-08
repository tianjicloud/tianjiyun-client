import 'dart:async';

import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/common/subscription_hosts.dart';
import 'package:fl_clash/core/remote_config/remote_config.dart';
import 'package:fl_clash/core/remote_config/remote_config_client.dart';
import 'package:fl_clash/core/remote_config/remote_config_verifier.dart';
import 'package:fl_clash/core/traffic/auth.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/providers/state.dart';
import 'package:fl_clash/providers/traffic.dart';
import 'package:fl_clash/state.dart';
import 'package:flutter/widgets.dart';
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
  required Set<String> dismissed,
}) {
  final notices = config?.notices;
  if (notices == null || notices.isEmpty) return const [];
  final active = <RemoteNotice>[];
  for (final notice in notices) {
    final id = notice.id;
    if (id == null || dismissed.contains(id)) continue;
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
      _announceCritical(config);
    } catch (error) {
      commonPrint.log(
        'remoteConfig refresh failed: ${compactError(error)}',
        logLevel: LogLevel.warning,
      );
    } finally {
      _loading = false;
    }
  }

  void _announceCritical(RemoteConfig config) {
    final noticeState = ref.read(remoteNoticeStateProvider);
    final active = activeRemoteNotices(
      config,
      now: DateTime.now(),
      dismissed: noticeState.dismissed,
    );
    for (final notice in active) {
      if (notice.levelValue != RemoteNoticeLevel.critical) continue;
      final id = notice.id;
      if (id == null || noticeState.seenCritical.contains(id)) continue;
      unawaited(
        ref.read(remoteNoticeStateProvider.notifier).markCriticalSeen(id),
      );
      final title = notice.title;
      final body = notice.body;
      if (title == null && body == null) continue;
      if (globalState.navigatorKey.currentContext == null) continue;
      unawaited(
        dialogs.showAlert(
          title: title,
          message: TextSpan(text: body ?? ''),
        ),
      );
      break;
    }
  }
}

final remoteConfigProvider =
    NotifierProvider<RemoteConfigController, RemoteConfig?>(
      RemoteConfigController.new,
    );

final remoteNoticesProvider = Provider<List<RemoteNotice>>((ref) {
  final config = ref.watch(remoteConfigProvider);
  final noticeState = ref.watch(remoteNoticeStateProvider);
  return activeRemoteNotices(
    config,
    now: DateTime.now(),
    dismissed: noticeState.dismissed,
  );
});

final remoteNoticeBannerProvider = Provider<RemoteNotice?>((ref) {
  return topRemoteNotice(ref.watch(remoteNoticesProvider));
});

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
