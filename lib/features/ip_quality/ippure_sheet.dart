import 'dart:async';
import 'dart:convert';

import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/common/tianji_api.dart';
import 'package:fl_clash/models/models.dart';
import 'package:fl_clash/providers/core.dart';
import 'package:fl_clash/ui/business_style.dart';
import 'package:fl_clash/ui/icons/icons.dart';
import 'package:fl_clash/ui/tj/tj.dart';
import 'package:fl_clash/widgets/widgets.dart';
import 'package:prism_ui/prism_ui.dart';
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
  return showSheet<void>(
    context: context,
    props: const SheetProps(detents: [0.664, 0.9]),
    builder: (_) =>
        _IpPurePanel(proxyName: proxyName, displayName: displayName),
  );
}

class _IpPurePanel extends ConsumerStatefulWidget {
  const _IpPurePanel({required this.proxyName, required this.displayName});

  final String proxyName;
  final String displayName;

  @override
  ConsumerState<_IpPurePanel> createState() => _IpPurePanelState();
}

class _IpPurePanelState extends ConsumerState<_IpPurePanel> {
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
    final mobile = context.isMobileView;
    final panel = Padding(
      padding: mobile
          ? const EdgeInsets.fromLTRB(16, 8, 16, 28)
          : const EdgeInsets.fromLTRB(20, 16, 20, 20),
      child: Column(
        mainAxisSize: mobile ? MainAxisSize.max : MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (mobile) ...[
            Center(
              child: SizedBox(
                width: 36,
                height: 5,
                child: DecoratedBox(
                  decoration: ShapeDecoration(
                    color: context.colorScheme.onSurfaceVariant.withValues(
                      alpha: 0.35,
                    ),
                    shape: AppShape.full,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 14),
          ],
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    '${l10n.ipPureTitle} · ${widget.displayName}',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TjText.title2(context),
                  ),
                ),
                const SizedBox(width: TjSpace.xs),
                _PanelCloseButton(
                  onPressed: () => Navigator.of(context).maybePop(),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          _body(context),
          const SizedBox(height: 8),
          Center(
            child: _RetryLink(
              label: l10n.ipQualityRetry,
              onPressed: _loading ? null : () => _probe(force: true),
            ),
          ),
          if (mobile) const Spacer() else const SizedBox(height: 18),
          Row(
            children: [
              Expanded(
                child: TjButton.secondary(
                  label: l10n.ipPureOpenWeb,
                  onPressed: () => dialogs.openUrl(_ipPureWebUrl),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: TjButton.primary(
                  label: l10n.confirm,
                  onPressed: () => Navigator.of(context).maybePop(),
                ),
              ),
            ],
          ),
        ],
      ),
    );
    if (!mobile) {
      return SingleChildScrollView(child: panel);
    }
    return SizedBox(height: 560, child: panel);
  }

  Widget _body(BuildContext context) {
    final l10n = context.appLocalizations;
    if (_loading) {
      return const SizedBox(
        height: 260,
        child: Center(child: ActivityIndicator()),
      );
    }
    final info = _info;
    if (_failed || info == null) {
      return _IpPureCard(
        children: [
          _IpPureRow(
            title: l10n.ipPureFailed,
            value: const SizedBox.shrink(),
            error: true,
          ),
        ],
      );
    }
    final code = info.countryCode;
    final country = code != null && code.isNotEmpty
        ? localizedRegion(l10n, code)
        : info.country ?? '';
    final region = info.city?.isNotEmpty ?? false
        ? info.city!
        : info.region ?? '';
    final location = [
      country,
      region,
    ].where((part) => part.isNotEmpty).join(' · ');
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
    final org = [
      if (info.asn != null) 'AS${info.asn}',
      if (info.organization?.isNotEmpty ?? false) info.organization!,
    ].join(' ');
    final risk = info.fraudScore != null
        ? _riskLabel(context, info.fraudScore!)
        : null;
    return _IpPureCard(
      children: [
        _IpPureRow(
          title: l10n.ipAddress,
          value: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Flexible(
                child: Text(
                  info.ip,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.end,
                  style: _valueStyle(context),
                ),
              ),
              const SizedBox(width: 6),
              Text(
                l10n.copy,
                style: AppTextStyle.custom(
                  context,
                  size: 13,
                  leading: 18,
                ).copyWith(color: accentInkOf(context.colorScheme)),
              ),
            ],
          ),
          onTap: () {
            unawaited(Clipboard.setData(ClipboardData(text: info.ip)));
            dialogs.showBanner(l10n.copySuccess);
          },
        ),
        if (location.isNotEmpty)
          _IpPureRow(title: l10n.country, text: location),
        if (attributes.isNotEmpty)
          _IpPureRow(title: l10n.ipType, text: attributes),
        if (risk != null)
          _IpPureRow(
            title: l10n.ipPureFraudScore,
            value: Text(risk.$1, style: _valueStyle(context, color: risk.$2)),
          ),
        if (org.isNotEmpty) _IpPureRow(title: l10n.ipAsn, text: org),
      ],
    );
  }

  TextStyle _valueStyle(BuildContext context, {Color? color}) =>
      AppTextStyle.custom(
        context,
        size: 14,
        leading: 20,
      ).copyWith(color: color ?? context.colorScheme.onSurfaceVariant);
}

class _PanelCloseButton extends StatelessWidget {
  const _PanelCloseButton({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;
    return Tooltip(
      message: context.appLocalizations.close,
      child: PressSurface(
        fill: SurfaceLevel.block.colorOf(scheme),
        shape: AppShape.full,
        onPressed: onPressed,
        child: SizedBox.square(
          dimension: 30,
          child: Center(
            child: GlyphIcon(
              AppGlyphs.close,
              size: 15,
              color: scheme.onSurfaceVariant,
            ),
          ),
        ),
      ),
    );
  }
}

class _IpPureCard extends StatelessWidget {
  const _IpPureCard({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;
    return ClipRSuperellipse(
      borderRadius: AppRadius.lg,
      child: DecoratedBox(
        decoration: ShapeDecoration(
          color: SurfaceLevel.page.colorOf(scheme),
          shape: AppShape.lg,
          shadows: TjElevation.card(context),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (var index = 0; index < children.length; index++) ...[
              if (index > 0)
                SizedBox(
                  height: 0.5,
                  child: ColoredBox(
                    color: scheme.onSurface.withValues(alpha: 0.08),
                  ),
                ),
              children[index],
            ],
          ],
        ),
      ),
    );
  }
}

class _IpPureRow extends StatelessWidget {
  const _IpPureRow({
    required this.title,
    this.text,
    this.value,
    this.onTap,
    this.error = false,
  });

  final String title;
  final String? text;
  final Widget? value;
  final VoidCallback? onTap;
  final bool error;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;
    final row = ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 52),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        child: Row(
          children: [
            Expanded(
              flex: 2,
              child: Text(
                title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyle.custom(
                  context,
                  size: 15,
                  leading: 20,
                ).copyWith(color: error ? scheme.error : scheme.onSurface),
              ),
            ),
            const SizedBox(width: TjSpace.sm),
            Flexible(
              flex: 3,
              child: Align(
                alignment: AlignmentDirectional.centerEnd,
                child:
                    value ??
                    Text(
                      text ?? '',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.end,
                      style: AppTextStyle.custom(
                        context,
                        size: 14,
                        leading: 20,
                      ).copyWith(color: scheme.onSurfaceVariant),
                    ),
              ),
            ),
          ],
        ),
      ),
    );
    if (onTap == null) return row;
    return PressSurface(
      fill: Colors.transparent,
      shape: AppShape.none,
      onPressed: onTap,
      child: row,
    );
  }
}

/// The design's plain "query again" link: 13 in the accent ink, no chrome.
class _RetryLink extends StatelessWidget {
  const _RetryLink({required this.label, required this.onPressed});

  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;
    return PressRegion(
      onTap: onPressed,
      shape: AppShape.full,
      overlay: PressRegion.hoverOverlay,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        child: Text(
          label,
          style: AppTextStyle.custom(context, size: 13, leading: 19).copyWith(
            color: onPressed == null
                ? scheme.onSurfaceVariant
                : accentInkOf(scheme),
          ),
        ),
      ),
    );
  }
}
