import 'dart:io';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/common/subscription_hosts.dart';
import 'package:fl_clash/core/health/health_events.dart';
import 'package:fl_clash/core/traffic/auth.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

import 'clash_config.dart';

part 'generated/profile.freezed.dart';
part 'generated/profile.g.dart';

/// Why the config at the path cannot be used, or null.
typedef ValidateConfig =
    Future<String?> Function(String path, String ageSecretKey);

@freezed
abstract class SubscriptionInfo with _$SubscriptionInfo {
  const factory SubscriptionInfo({
    @Default(0) int upload,
    @Default(0) int download,
    @Default(0) int total,
    @Default(0) int expire,
  }) = _SubscriptionInfo;

  factory SubscriptionInfo.fromJson(Map<String, Object?> json) =>
      _$SubscriptionInfoFromJson(json);

  factory SubscriptionInfo.formHString(String? info) {
    if (info == null) return const SubscriptionInfo();
    final Map<String, int> map = {};
    for (final field in info.split(';')) {
      final separator = field.indexOf('=');
      if (separator == -1) continue;
      final value = _parseCount(field.substring(separator + 1).trim());
      if (value != null) {
        map[field.substring(0, separator).trim().toLowerCase()] = value;
      }
    }
    return SubscriptionInfo(
      upload: map['upload'] ?? 0,
      download: map['download'] ?? 0,
      total: map['total'] ?? 0,
      expire: map['expire'] ?? 0,
    );
  }

  static int? _parseCount(String value) {
    final count = int.tryParse(value);
    if (count != null) return count;
    final decimal = double.tryParse(value);
    return decimal != null && decimal.isFinite ? decimal.truncate() : null;
  }
}

extension SubscriptionInfoExt on SubscriptionInfo {
  double? get usage =>
      total > 0 ? ((upload + download) / total).clamp(0.0, 1.0) : null;

  DateTime? get expireDate =>
      expire > 0 ? DateTime.fromMillisecondsSinceEpoch(expire * 1000) : null;
}

@freezed
abstract class Profile with _$Profile {
  const factory Profile({
    required int id,
    @Default(ProfileType.file) ProfileType type,
    @Default('') String label,
    String? currentGroupName,
    @Default('') String url,
    @Default('') String ageSecretKey,
    DateTime? lastUpdateDate,
    required Duration autoUpdateDuration,
    SubscriptionInfo? subscriptionInfo,
    @Default(true) bool autoUpdate,
    @Default(true) bool showSubscriptionInfo,
    @Default(true) bool subscriptionExpiryNotifications,
    @Default(ProfileUserAgent.tianji) ProfileUserAgent subscriptionUserAgent,
    @Default({}) Map<String, String> selectedMap,
    @Default({}) Set<String> unfoldSet,
    @Default(ExtendType.standard) ExtendType extendType,
    int? scriptId,
    String? matchTarget,
    int? order,
    @Default(false) bool sealed,
    @Default(ProfileOverrides())
    @JsonKey(fromJson: ProfileOverrides.safeFromJson)
    ProfileOverrides overrides,
  }) = _Profile;

  factory Profile.fromJson(Map<String, Object?> json) =>
      _$ProfileFromJson(json);

  factory Profile.normal({String? label, String url = ''}) {
    final id = snowflake.id;
    return Profile(
      type: url.isEmpty ? ProfileType.file : ProfileType.url,
      label: label ?? '',
      url: url,
      id: id,
      autoUpdateDuration: defaultUpdateDuration,
    );
  }

  factory Profile.custom({String? label}) {
    return Profile(
      id: snowflake.id,
      type: ProfileType.custom,
      label: label ?? '',
      lastUpdateDate: DateTime.now(),
      autoUpdate: false,
      autoUpdateDuration: defaultUpdateDuration,
    );
  }
}

/// A profile leaving out one of the global rules its extension would add.
@freezed
abstract class DisabledRule with _$DisabledRule {
  const factory DisabledRule({required int profileId, required int ruleId}) =
      _DisabledRule;
}

extension ProfilesExt on List<Profile> {
  Profile? getProfile(int? profileId) {
    final index = indexWhere((profile) => profile.id == profileId);
    return index == -1 ? null : this[index];
  }

  Profile optimizeLabel(Profile profile) {
    return profile.copyWith(
      label: uniqueLabelFor(
        profile.label,
        fallback: profile.defaultLabel,
        taken: (label) =>
            any((item) => item.label == label && item.id != profile.id),
      ),
    );
  }
}

extension ProfileExtension on Profile {
  String subscriptionUserAgentValue({
    required String defaultUserAgent,
    String mihomoVersion = mihomoFallbackVersion,
  }) =>
      subscriptionUserAgent == ProfileUserAgent.mihomo &&
          !isTianjiSubscriptionUrl(url)
      ? 'mihomo/$mihomoVersion'
      : defaultUserAgent;

  bool get realAutoUpdate => type == ProfileType.url && autoUpdate;

  String get realLabel => label.takeFirstValid([defaultLabel]);

  String get defaultLabel => url.webUri?.host ?? id.toString();

  String get fileName => '$id.yaml';

  String get sealedFileName => '$id.tjs';

  bool get allowsSourceAccess => !this.sealed;

  String get exportFileName {
    final label = realLabel;
    final lower = label.toLowerCase();
    if (lower.endsWith('.yaml') || lower.endsWith('.yml')) {
      return label;
    }
    return '$label.yaml';
  }

  String get updatingKey => 'profile_$id';

  Future<Profile?> checkAndUpdateAndCopy({
    required ValidateConfig validate,
  }) async {
    if (type != ProfileType.url || this.sealed) {
      return null;
    }
    final mFile = await _getFile(false);
    if (await mFile.exists()) {
      return null;
    }
    return update(validate: validate);
  }

  Future<File> _getFile([bool autoCreate = true]) async {
    if (this.sealed) {
      throw StateError('a protected profile has no writable YAML');
    }
    final path = await appPath.getProfilePath(id.toString());
    final file = File(path);
    final isExists = await file.exists();
    if (!isExists && autoCreate) {
      return file.create(recursive: true);
    }
    return file;
  }

  Future<File> get file async {
    return _getFile();
  }

  Future<Profile> update({
    required ValidateConfig validate,
    String? userAgent,
    Uri? fetchUrlOverride,
    bool singleOrigin = false,
  }) async {
    final watch = Stopwatch()..start();
    final host = Uri.tryParse(url)?.host ?? '';
    final resolved = TianjiTrafficProfile.resolve(
      profileId: id.toString(),
      url: url,
    );
    commonPrint.log('[SUB] update start host=$host tianji=${resolved != null}');
    if (resolved == null) {
      try {
        final response = await request.getFileResponseForUrl(
          url,
          userAgent: userAgent,
          retryDirect: true,
        );
        final saved = await _saveResponse(response, validate: validate);
        commonPrint.log(
          '[SUB] update done (${watch.elapsedMilliseconds}ms, '
          'host=$host, status=${response.statusCode}, '
          'bytes=${response.data?.length ?? 0})',
        );
        return saved;
      } catch (error) {
        commonPrint.log(
          '[SUB] update failed (${watch.elapsedMilliseconds}ms, host=$host): '
          '${compactError(error)}',
          logLevel: LogLevel.warning,
        );
        rethrow;
      }
    }
    final profileId = id.toString();
    final etag = fetchUrlOverride == null
        ? await preferences.getSubscriptionEtag(profileId)
        : null;
    healthTelemetry.subscriptionAttempt();
    final preferredOrigin = fetchUrlOverride == null
        ? await preferences.getPreferredSubscriptionOrigin(profileId)
        : null;
    final ({Response<Uint8List> response, bool switched, Uri origin}) result;
    try {
      result = await fetchSubscription(
        request: request,
        url: fetchUrlOverride ?? Uri.parse(url),
        etag: etag,
        userAgent: userAgent,
        preferredOrigin: preferredOrigin,
        singleOrigin: singleOrigin || fetchUrlOverride != null,
      );
    } catch (error) {
      commonPrint.log(
        '[SUB] update failed (${watch.elapsedMilliseconds}ms, host=$host): '
        '${compactError(error)}',
        logLevel: LogLevel.warning,
      );
      healthTelemetry.subscriptionFailure(classifySubscriptionFailure(error));
      rethrow;
    }
    final response = result.response;
    recordSubscriptionHostSwitch(profileId, result.switched);
    if (result.switched) healthTelemetry.subscriptionHostFallback();
    if (fetchUrlOverride == null) {
      await preferences.savePreferredSubscriptionOrigin(
        profileId,
        result.origin.toString(),
      );
    }
    final interval = parseProfileUpdateInterval(
      response.headers.value('profile-update-interval'),
    );
    if (response.statusCode == HttpStatus.notModified) {
      commonPrint.log(
        '[SUB] update notModified (${watch.elapsedMilliseconds}ms, '
        'host=$host, switched=${result.switched})',
      );
      healthTelemetry.subscriptionNotModified();
      if (interval != null) {
        await preferences.saveSubscriptionUpdateIntervalHours(
          profileId,
          interval,
        );
      }
      final userinfo = response.headers.value('subscription-userinfo');
      return copyWith(
        subscriptionInfo: userinfo == null
            ? subscriptionInfo
            : SubscriptionInfo.formHString(userinfo),
        lastUpdateDate: DateTime.now(),
      );
    }
    final Profile saved;
    try {
      saved = await _saveResponse(response, validate: validate);
    } catch (error) {
      commonPrint.log(
        '[SUB] validate/save failed (${watch.elapsedMilliseconds}ms, '
        'host=$host): ${compactError(error)}',
        logLevel: LogLevel.warning,
      );
      healthTelemetry.subscriptionFailure(classifySubscriptionFailure(error));
      rethrow;
    }
    commonPrint.log(
      '[SUB] update done (${watch.elapsedMilliseconds}ms, host=$host, '
      'status=${response.statusCode}, switched=${result.switched}, '
      'bytes=${response.data?.length ?? 0})',
    );
    healthTelemetry.subscriptionSuccess();
    if (interval != null) {
      await preferences.saveSubscriptionUpdateIntervalHours(
        profileId,
        interval,
      );
    }
    final etagValue = response.headers.value('etag');
    if (etagValue != null && etagValue.isNotEmpty) {
      await preferences.saveSubscriptionEtag(profileId, etagValue);
    }
    return saved;
  }

  Future<Profile> _saveResponse(
    Response<Uint8List> response, {
    required ValidateConfig validate,
  }) {
    final disposition = response.headers.value('content-disposition');
    final userinfo = response.headers.value('subscription-userinfo');
    return copyWith(
      label: label.takeFirstValid([
        getFileNameForDisposition(disposition),
        defaultLabel,
      ]),
      subscriptionInfo: SubscriptionInfo.formHString(userinfo),
    ).saveFile(
      decompressUnlabeled(response.data ?? Uint8List(0)),
      validate: validate,
    );
  }

  Future<Profile> saveFile(
    Uint8List bytes, {
    required ValidateConfig validate,
  }) async {
    final path = await appPath.tempFilePath;
    final tempFile = File(path);
    await tempFile.safeWriteAsBytes(bytes);
    if (await validate(path, ageSecretKey) case final issue?) {
      throw MessageException(issue);
    }
    final mFile = await file;
    await tempFile.copy(mFile.path);
    await tempFile.safeDelete();
    return copyWith(lastUpdateDate: DateTime.now());
  }
}
