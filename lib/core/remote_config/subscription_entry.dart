import 'dart:io';

enum SubscriptionEntryKind { domain, ipNodes }

/// One way the server says the client may reach a Tianji subscription.
/// [domain] entries stay on HTTPS port 443; [ipNodes] entries address a node
/// by IP literal so a client can still update when DNS or the domain path is
/// unreachable.
class SubscriptionEntry {
  const SubscriptionEntry({
    required this.origin,
    required this.kind,
    this.region,
  });

  final Uri origin;
  final SubscriptionEntryKind kind;
  final String? region;

  bool get isIpNodes => kind == SubscriptionEntryKind.ipNodes;

  /// The origin without a trailing slash, so it is stable to persist and
  /// compare.
  String get originString => origin.toString();

  static SubscriptionEntry? fromJson(Object? json) {
    if (json is! Map) return null;
    final rawOrigin = json['origin'];
    final rawKind = json['kind'];
    if (rawOrigin is! String || rawKind is! String) return null;
    final kind = switch (rawKind) {
      'domain' => SubscriptionEntryKind.domain,
      'ip_nodes' => SubscriptionEntryKind.ipNodes,
      _ => null,
    };
    if (kind == null) return null;
    final uri = Uri.tryParse(rawOrigin.trim());
    if (uri == null || !_validOrigin(uri, kind)) return null;
    final region = json['region'];
    return SubscriptionEntry(
      origin: _normalize(uri),
      kind: kind,
      region: region is String && region.trim().isNotEmpty
          ? region.trim()
          : null,
    );
  }

  static bool _validOrigin(Uri uri, SubscriptionEntryKind kind) {
    if (!uri.isScheme('https')) return false;
    if (uri.host.isEmpty) return false;
    if (uri.userInfo.isNotEmpty) return false;
    if (uri.fragment.isNotEmpty) return false;
    if (uri.query.isNotEmpty) return false;
    if (uri.path.isNotEmpty && uri.path != '/') return false;
    return switch (kind) {
      SubscriptionEntryKind.domain => !uri.hasPort || uri.port == 443,
      SubscriptionEntryKind.ipNodes =>
        InternetAddress.tryParse(uri.host) != null,
    };
  }

  static Uri _normalize(Uri uri) {
    final port = uri.hasPort && uri.port != 443 ? uri.port : null;
    return Uri(scheme: 'https', host: uri.host.toLowerCase(), port: port);
  }

  @override
  String toString() => 'SubscriptionEntry($origin, ${kind.name})';
}

/// Parses a server-sent entry list, dropping every invalid item. A list that
/// ended up empty is treated as "not sent", so the caller falls back to the
/// built-in defaults.
List<SubscriptionEntry>? parseSubscriptionEntries(Object? value) {
  if (value is! List) return null;
  final entries = <SubscriptionEntry>[
    for (final item in value) ?SubscriptionEntry.fromJson(item),
  ];
  return entries.isEmpty ? null : List.unmodifiable(entries);
}
