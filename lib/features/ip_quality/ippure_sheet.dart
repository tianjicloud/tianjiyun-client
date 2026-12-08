import 'dart:async';
import 'dart:convert';

import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/models/models.dart';
import 'package:fl_clash/providers/core.dart';
import 'package:fl_clash/ui/business_style.dart';
import 'package:fl_clash/ui/icons/icons.dart';
import 'package:fl_clash/ui/tj/tj.dart';
import 'package:fl_clash/widgets/widgets.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

const _ipPureInfoUrl = 'https://my.ippure.com/v1/info';
const _ipPureWebUrl = 'https://ippure.com/';

final Map<String, _IpPureInfo> _sessionCache = {};

class _IpPureInfo {
  const _IpPureInfo({
    required this.ip,
    this.asn,
    this.organization,
    this.country,
    this.countryCode,
    this.region,
    this.city,
    this.fraudScore,
    this.isResidential,
    this.isBroadcast,
  });

  final String ip;
  final int? asn;
  final String? organization;
  final String? country;
  final String? countryCode;
  final String? region;
  final String? city;
  final int? fraudScore;
  final bool? isResidential;
  final bool? isBroadcast;

  static _IpPureInfo? tryParse(String body) {
    try {
      final decoded = jsonDecode(body);
      if (decoded is! Map<String, dynamic>) return null;
      final ip = decoded['ip'];
      if (ip is! String || ip.isEmpty) return null;
      final asn = decoded['asn'];
      final score = decoded['fraudScore'];
      return _IpPureInfo(
        ip: ip,
        asn: asn is num ? asn.toInt() : null,
        organization: decoded['asOrganization'] as String?,
        country: decoded['country'] as String?,
        countryCode: decoded['countryCode'] as String?,
        region: decoded['region'] as String?,
        city: decoded['city'] as String?,
        fraudScore: score is num ? score.toInt() : null,
        isResidential: decoded['isResidential'] as bool?,
        isBroadcast: decoded['isBroadcast'] as bool?,
      );
    } catch (_) {
      return null;
    }
  }
}

Future<void> showNodeIpPureSheet(
  BuildContext context, {
  required String proxyName,
  required String displayName,
}) {
  return showTjSheet<void>(
    context,
    title: '${context.appLocalizations.ipPureTitle} · $displayName',
    child: _IpPureSheetBody(proxyName: proxyName),
    secondary: Builder(
      builder: (sheetContext) => TjButton.secondary(
        label: sheetContext.appLocalizations.ipPureOpenWeb,
        onPressed: () => dialogs.openUrl(_ipPureWebUrl),
      ),
    ),
    primary: Builder(
      builder: (sheetContext) => TjButton.primary(
        label: sheetContext.appLocalizations.confirm,
        onPressed: () => Navigator.of(sheetContext).pop(),
      ),
    ),
  );
}

class _IpPureSheetBody extends ConsumerStatefulWidget {
  const _IpPureSheetBody({required this.proxyName});

  final String proxyName;

  @override
  ConsumerState<_IpPureSheetBody> createState() => _IpPureSheetBodyState();
}

class _IpPureSheetBodyState extends ConsumerState<_IpPureSheetBody> {
  _IpPureInfo? _info;
  bool _loading = false;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    final cached = _sessionCache[widget.proxyName];
    if (cached != null) {
      _info = cached;
    } else {
      unawaited(_probe());
    }
  }

  Future<void> _probe({bool force = false}) async {
    if (_loading) return;
    setState(() {
      _loading = true;
      _failed = false;
      if (force) _info = null;
    });
    try {
      final core = ref.read(coreHandlerProvider);
      final result = await core.outboundIp(
        OutboundIpParams(
          proxyName: widget.proxyName,
          urls: const [_ipPureInfoUrl],
          timeout: 6000,
        ),
      );
      final parsed = result.error == null && result.body.isNotEmpty
          ? _IpPureInfo.tryParse(result.body)
          : null;
      if (!mounted) return;
      if (parsed != null) {
        _sessionCache[widget.proxyName] = parsed;
      }
      setState(() {
        _info = parsed;
        _failed = parsed == null;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _failed = true;
        _loading = false;
      });
    }
  }

  (String, Color) _riskLabel(BuildContext context, int score) {
    final l10n = context.appLocalizations;
    final brightness = context.colorScheme.brightness;
    if (score < 30) {
      return (
        '$score · ${l10n.ipPureRiskLow}',
        BusinessPalette.connectedForegroundFor(brightness),
      );
    }
    if (score < 70) {
      return (
        '$score · ${l10n.ipPureRiskMedium}',
        BusinessPalette.warningForegroundFor(brightness),
      );
    }
    return (
      '$score · ${l10n.ipPureRiskHigh}',
      BusinessPalette.errorForegroundFor(brightness),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.appLocalizations;
    if (_loading) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: TjSpace.xl),
        child: Center(child: ActivityIndicator()),
      );
    }
    final info = _info;
    if (_failed || info == null) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: TjSpace.sm,
        children: [
          Text(
            l10n.ipPureFailed,
            style: TjText.body(
              context,
            ).copyWith(color: context.colorScheme.error),
          ),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: TjButton.plain(
              icon: const GlyphIcon(AppGlyphs.refresh, size: 14),
              label: l10n.ipQualityRetry,
              size: TjButtonSize.small,
              onPressed: () => _probe(force: true),
            ),
          ),
        ],
      );
    }
    final location = [
      if (info.countryCode?.isNotEmpty ?? false) info.countryCode!,
      if (info.city?.isNotEmpty ?? false)
        info.city!
      else if (info.region?.isNotEmpty ?? false)
        info.region!,
    ].join(' · ');
    final org = [
      if (info.asn != null) 'AS${info.asn}',
      if (info.organization?.isNotEmpty ?? false) info.organization!,
    ].join(' · ');
    final attributes = [
      if (info.isResidential == true)
        l10n.businessResidential
      else if (info.isResidential == false)
        l10n.businessDatacenter,
      if (info.isBroadcast == true)
        l10n.ipPureBroadcast
      else if (info.isBroadcast == false)
        l10n.ipPureNative,
    ].join(' · ');
    final risk = info.fraudScore != null
        ? _riskLabel(context, info.fraudScore!)
        : null;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: TjSpace.xs,
      children: [
        TjSection(
          first: true,
          gutter: 0,
          children: [
            TjRow(
              title: l10n.ipAddress,
              trailing: Text(info.ip, style: TjText.bodyStrong(context)),
              onTap: () {
                unawaited(Clipboard.setData(ClipboardData(text: info.ip)));
                dialogs.showBanner(l10n.copySuccess);
              },
            ),
            if (location.isNotEmpty)
              TjRow(
                title: l10n.country,
                trailing: Text(location, style: TjText.body(context)),
              ),
            if (attributes.isNotEmpty)
              TjRow(
                title: l10n.ipType,
                trailing: Text(attributes, style: TjText.body(context)),
              ),
            if (risk != null)
              TjRow(
                title: l10n.ipPureFraudScore,
                trailing: Text(
                  risk.$1,
                  style: TjText.bodyStrong(context).copyWith(color: risk.$2),
                ),
              ),
            if (org.isNotEmpty)
              TjRow(
                title: 'ASN',
                subtitle: org,
              ),
          ],
        ),
        Align(
          alignment: AlignmentDirectional.centerEnd,
          child: TjButton.plain(
            icon: const GlyphIcon(AppGlyphs.refresh, size: 14),
            label: l10n.ipQualityRetry,
            size: TjButtonSize.small,
            onPressed: () => _probe(force: true),
          ),
        ),
      ],
    );
  }
}
