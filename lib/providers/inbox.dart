import 'dart:async';
import 'dart:convert';

import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/core/inbox/inbox_client.dart';
import 'package:fl_clash/core/inbox/inbox_message.dart';
import 'package:fl_clash/core/traffic/auth.dart';
import 'package:fl_clash/providers/state.dart';
import 'package:fl_clash/providers/traffic.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class InboxSession {
  const InboxSession({
    required this.endpoint,
    required this.readEndpoint,
    required this.authorization,
    required this.invalidate,
  });

  final Uri endpoint;
  final Uri readEndpoint;
  final Future<String?> Function() authorization;
  final void Function() invalidate;
}

final inboxTransportProvider = Provider<InboxTransport>(
  (ref) => const HttpInboxTransport(),
);

final inboxStoreProvider = Provider<InboxStore>(
  (ref) => const PreferencesInboxStore(),
);

final inboxClientProvider = Provider<InboxClient>((ref) {
  return InboxClient(
    transport: ref.watch(inboxTransportProvider),
    store: ref.watch(inboxStoreProvider),
  );
});

final inboxSessionProvider = FutureProvider<InboxSession?>((ref) async {
  final current = ref.watch(currentProfileProvider);
  if (current == null) return null;
  final profile = TianjiTrafficProfile.resolve(
    profileId: current.id.toString(),
    url: current.url,
  );
  if (profile == null) return null;
  final traffic = ref.read(trafficStatsProvider);
  await traffic.start();
  final installationId = traffic.installationId;
  final scopeKey = traffic.scopeKey;
  if (installationId == null ||
      installationId.isEmpty ||
      scopeKey == null ||
      scopeKey.isEmpty) {
    return null;
  }
  final authenticator = ref.read(trafficAuthenticatorFactoryProvider)(profile);
  if (authenticator is! TianjiTrafficAuthenticator) return null;
  Future<String?> authorization(Uri endpoint) {
    return authenticator.authorizationForEndpoint(
      endpoint,
      installationId: installationId,
      scopeKey: scopeKey,
    );
  }

  final endpoint = profile.origin.replace(path: inboxPath);
  final readEndpoint = profile.origin.replace(path: inboxReadPath);
  return InboxSession(
    endpoint: endpoint,
    readEndpoint: readEndpoint,
    authorization: () => authorization(endpoint),
    invalidate: () => authenticator.invalidateEndpoint(
      endpoint: endpoint,
      installationId: installationId,
      scopeKey: scopeKey,
    ),
  );
});

@immutable
class InboxState {
  const InboxState({this.messages = const [], this.loaded = false});

  final List<InboxMessage> messages;
  final bool loaded;

  InboxState copyWith({List<InboxMessage>? messages, bool? loaded}) {
    return InboxState(
      messages: messages ?? this.messages,
      loaded: loaded ?? this.loaded,
    );
  }
}

class InboxController extends Notifier<InboxState> {
  Future<void>? _ready;
  DateTime? _lastAttempt;
  bool _loading = false;
  bool _initialized = false;

  @override
  InboxState build() {
    _ready = _restore();
    return const InboxState();
  }

  Future<void> _restore() async {
    final raw = await ref.read(inboxStoreProvider).readCache();
    state = InboxState(
      messages: parseCachedInboxMessages(raw, now: DateTime.now()) ?? const [],
      loaded: true,
    );
  }

  Future<void> initialize() async {
    if (_initialized) return;
    _initialized = true;
    await refresh();
  }

  Future<void> maybeRefreshOnForeground() async {
    final last = _lastAttempt;
    if (last != null &&
        DateTime.now().difference(last) < inboxForegroundRefreshInterval) {
      return;
    }
    await refresh();
  }

  Future<void> refresh() async {
    if (_loading) return;
    _loading = true;
    try {
      await _ready;
      final session = await ref.read(inboxSessionProvider.future);
      if (session == null) return;
      _lastAttempt = DateTime.now();
      final result = await ref
          .read(inboxClientProvider)
          .fetch(
            endpoint: session.endpoint,
            authorization: session.authorization,
            invalidate: session.invalidate,
          );
      switch (result.status) {
        case InboxFetchStatus.updated:
        case InboxFetchStatus.disabled:
          state = InboxState(messages: result.messages, loaded: true);
        case InboxFetchStatus.notModified:
        case InboxFetchStatus.failed:
          break;
      }
    } catch (_) {
      // The cache stays as it is; the next refresh asks the server again.
    } finally {
      _loading = false;
    }
  }

  Future<void> markRead(String id) => _markRead(ids: [id], all: false);

  Future<void> markAllRead() => _markRead(ids: null, all: true);

  Future<void> _markRead({List<String>? ids, required bool all}) async {
    await _ready;
    final now = DateTime.now().millisecondsSinceEpoch ~/ 1000;
    var changed = false;
    final next = <InboxMessage>[];
    for (final message in state.messages) {
      final target = all ? !message.read : ids?.contains(message.id) ?? false;
      if (target && !message.read) {
        next.add(message.copyWith(readAt: now));
        changed = true;
      } else {
        next.add(message);
      }
    }
    if (!changed) return;
    state = state.copyWith(messages: next);
    await ref
        .read(inboxStoreProvider)
        .saveCache(json.encode([for (final message in next) message.toJson()]));
    try {
      final session = await ref.read(inboxSessionProvider.future);
      if (session == null) return;
      await ref
          .read(inboxClientProvider)
          .markRead(
            endpoint: session.readEndpoint,
            authorization: session.authorization,
            ids: ids,
            all: all,
          );
    } catch (_) {
      // A failed request keeps the local mark; the next refresh trusts server.
    }
  }
}

final inboxProvider = NotifierProvider<InboxController, InboxState>(
  InboxController.new,
);

final inboxLoadedProvider = Provider<bool>((ref) {
  return ref.watch(inboxProvider).loaded;
});

final inboxItemsProvider = Provider<List<InboxMessage>>((ref) {
  final now = DateTime.now();
  return [
    for (final message in ref.watch(inboxProvider).messages)
      if (!message.isExpiredAt(now)) message,
  ];
});

final inboxUnreadCountProvider = Provider<int>((ref) {
  return ref.watch(inboxItemsProvider).where((message) => !message.read).length;
});

final inboxBannerMessageProvider = Provider<InboxMessage?>((ref) {
  for (final message in ref.watch(inboxItemsProvider)) {
    if (!message.read && message.action != null) return message;
  }
  return null;
});
