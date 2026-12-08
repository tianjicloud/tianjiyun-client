/// One measurement of every node the client has a delay for.
class DelayRound {
  const DelayRound({required this.at, required this.delays});

  final DateTime at;
  final List<int?> delays;
}

const ipNodesFailureRatio = 0.9;
const ipNodesMinimumNodes = 5;
const ipNodesRoundInterval = Duration(seconds: 60);

bool _failed(int? delay) => delay == null || delay < 0;

/// Whether a round failed the bar: at least five nodes, and at least 90% of
/// them failed or timed out. `delayTimedOutValue` (a negative) and a missing
/// measurement both count as failures.
bool delayRoundMostlyFailed(List<int?> delays) {
  if (delays.length < ipNodesMinimumNodes) return false;
  final failed = delays.where(_failed).length;
  return failed / delays.length >= ipNodesFailureRatio;
}

/// Two rounds at least a minute apart, both failing the bar, are what it takes
/// to move a profile to its IP-node subscription.
bool shouldSwitchToIpNodes(List<DelayRound> rounds) {
  if (rounds.length < 2) return false;
  final latest = rounds[rounds.length - 1];
  final previous = rounds[rounds.length - 2];
  if (latest.at.difference(previous.at).inSeconds <
      ipNodesRoundInterval.inSeconds) {
    return false;
  }
  return delayRoundMostlyFailed(previous.delays) &&
      delayRoundMostlyFailed(latest.delays);
}

const ipNodesSwitchBackAfter = Duration(hours: 24);

bool ipNodesExpired(DateTime activeSince, DateTime now) =>
    now.difference(activeSince) >= ipNodesSwitchBackAfter;
