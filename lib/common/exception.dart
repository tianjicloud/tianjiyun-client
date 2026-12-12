final class MessageException implements Exception {
  final String message;

  const MessageException(this.message);

  @override
  String toString() => message;
}

final class AgeSecretKeyRequiredException implements Exception {
  const AgeSecretKeyRequiredException();
}

/// [reason] is DownloadManager's COLUMN_REASON, null without a download.
final class SystemDownloadException implements Exception {
  final int? reason;

  const SystemDownloadException(this.reason);

  @override
  String toString() => 'SystemDownloadException: $reason';
}

/// GitHub answered an update check with 403 and no quota left for this IP.
final class UpdateRateLimitedException implements Exception {
  const UpdateRateLimitedException();
}

final class ReleaseNotVerifiedException implements Exception {
  final String name;

  const ReleaseNotVerifiedException(this.name);

  @override
  String toString() => 'ReleaseNotVerifiedException: $name';
}

class SubscriptionAllEntriesFailed implements Exception {
  const SubscriptionAllEntriesFailed(this.failures);

  /// Each tried origin mapped to the failure type only, for example
  /// `timeout`, `tls` or `5xx`, so the caller can report without leaking
  /// response bodies.
  final Map<String, String> failures;

  @override
  String toString() =>
      'SubscriptionAllEntriesFailed(${failures.length} origins)';
}
