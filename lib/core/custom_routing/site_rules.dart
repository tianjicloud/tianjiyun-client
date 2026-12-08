import 'package:flutter_riverpod/flutter_riverpod.dart';

enum SiteRulesUnavailableReason { notBound, notEligible, comingSoon, offline }

sealed class SiteRulesState {
  const SiteRulesState();

  const factory SiteRulesState.unavailable(SiteRulesUnavailableReason reason) =
      SiteRulesUnavailable;

  const factory SiteRulesState.loaded({
    required List<SiteRule> rules,
    required int version,
  }) = SiteRulesLoaded;
}

final class SiteRulesUnavailable extends SiteRulesState {
  const SiteRulesUnavailable(this.reason);

  final SiteRulesUnavailableReason reason;
}

final class SiteRulesLoaded extends SiteRulesState {
  const SiteRulesLoaded({required this.rules, required this.version});

  final List<SiteRule> rules;
  final int version;
}

class SiteRule {
  const SiteRule({required this.site, required this.targets});

  final String site;
  final List<String> targets;
}

final siteRulesProvider = Provider<SiteRulesState>(
  (ref) =>
      const SiteRulesState.unavailable(SiteRulesUnavailableReason.comingSoon),
);
