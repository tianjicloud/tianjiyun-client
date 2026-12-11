import 'dart:async';

import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/plugins/app.dart';
import 'package:fl_clash/plugins/service.dart';
import 'package:fl_clash/ui/icons/icons.dart';
import 'package:fl_clash/ui/tj/tj.dart';
import 'package:flutter/widgets.dart';

enum AlwaysOnVpnStatus { unknown, off, on, onWithoutLockdown }

typedef VpnLockdownStatusReader =
    Future<({bool alwaysOn, bool lockdown})?> Function();

class AlwaysOnVpnRow extends StatefulWidget {
  const AlwaysOnVpnRow({super.key, this.readStatus, this.openSettings});

  final VpnLockdownStatusReader? readStatus;
  final Future<void> Function()? openSettings;

  @override
  State<AlwaysOnVpnRow> createState() => _AlwaysOnVpnRowState();
}

class _AlwaysOnVpnRowState extends State<AlwaysOnVpnRow>
    with WidgetsBindingObserver {
  AlwaysOnVpnStatus _status = AlwaysOnVpnStatus.unknown;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    unawaited(_load());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      unawaited(_load());
    }
  }

  Future<void> _load() async {
    final read = widget.readStatus ?? _readNativeStatus;
    ({bool alwaysOn, bool lockdown})? raw;
    try {
      raw = await read();
    } catch (_) {
      raw = null;
    }
    if (!mounted) {
      return;
    }
    setState(() => _status = _statusOf(raw));
  }

  Future<void> _onTap() async {
    final l10n = context.appLocalizations;
    final go = await showTjSheet<bool>(
      context,
      title: l10n.alwaysOnVpn,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.alwaysOnVpnIntroConnected, style: TjText.body(context)),
          const SizedBox(height: TjSpace.sm),
          Text(l10n.alwaysOnVpnIntroLocation, style: TjText.body(context)),
        ],
      ),
      secondary: Builder(
        builder: (sheetContext) => TjButton.secondary(
          label: l10n.cancel,
          onPressed: () => Navigator.of(sheetContext).pop(false),
        ),
      ),
      primary: Builder(
        builder: (sheetContext) => TjButton.primary(
          label: l10n.alwaysOnVpnGoToSettings,
          onPressed: () => Navigator.of(sheetContext).pop(true),
        ),
      ),
    );
    if (go == true) {
      await (widget.openSettings ?? _openNativeSettings)();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.appLocalizations;
    return TjRow.nav(
      leading: const GlyphIcon(AppGlyphs.businessShield),
      title: l10n.alwaysOnVpn,
      subtitle: switch (_status) {
        AlwaysOnVpnStatus.on => l10n.alwaysOnVpnProtected,
        AlwaysOnVpnStatus.onWithoutLockdown => l10n.alwaysOnVpnAlwaysOnOnly,
        AlwaysOnVpnStatus.off => l10n.alwaysOnVpnRecommended,
        AlwaysOnVpnStatus.unknown => l10n.alwaysOnVpnDescription,
      },
      subtitleMaxLines: 3,
      onTap: _onTap,
    );
  }
}

AlwaysOnVpnStatus _statusOf(({bool alwaysOn, bool lockdown})? raw) {
  if (raw == null) {
    return AlwaysOnVpnStatus.unknown;
  }
  if (!raw.alwaysOn) {
    return AlwaysOnVpnStatus.off;
  }
  return raw.lockdown
      ? AlwaysOnVpnStatus.on
      : AlwaysOnVpnStatus.onWithoutLockdown;
}

Future<({bool alwaysOn, bool lockdown})?> _readNativeStatus() async {
  return service?.getVpnLockdownStatus();
}

Future<void> _openNativeSettings() async {
  await app?.openVpnSettings();
}
