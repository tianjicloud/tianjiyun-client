import 'package:fl_clash/common/preferences.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final subscriptionUpdateIntervalProvider = FutureProvider.family<int?, int>((
  ref,
  profileId,
) {
  return preferences.getSubscriptionUpdateIntervalHours('$profileId');
});
