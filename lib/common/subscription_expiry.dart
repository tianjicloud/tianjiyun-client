import 'dart:math' as math;

import 'package:fl_clash/models/profile.dart';

DateTime? profileExpiryOf(Profile? profile) {
  final expire = profile?.subscriptionInfo?.expire ?? 0;
  return expire > 0 ? DateTime.fromMillisecondsSinceEpoch(expire * 1000) : null;
}

int profileDaysLeft(DateTime expiry) =>
    math.max(0, expiry.difference(DateTime.now()).inDays);

({bool expired, int? daysLeft}) profileExpiryStatus(Profile? profile) {
  final expiry = profileExpiryOf(profile);
  final now = DateTime.now();
  return (
    expired: expiry != null && expiry.isBefore(now),
    daysLeft: expiry == null
        ? null
        : math.max(0, expiry.difference(now).inDays),
  );
}

bool profileExpiryDue(Profile? profile) {
  final status = profileExpiryStatus(profile);
  return status.expired || (status.daysLeft != null && status.daysLeft! <= 7);
}
