import 'dart:async';

import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/plugins/app.dart';
import 'package:fl_clash/plugins/service.dart';
import 'package:fl_clash/ui/icons/icons.dart';
import 'package:fl_clash/ui/tj/tj.dart';
import 'package:fl_clash/ui/business_style.dart';
import 'package:flutter/widgets.dart';
import 'package:prism_ui/prism_ui.dart';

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
    final status = _status;
    final go = await showSheet<bool>(
      context: context,
      props: const SheetProps(detents: [0.68]),
      builder: (_) => _AlwaysOnVpnPanel(status: status),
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
      subtitleMaxLines: 1,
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

/// The explanation a tap on the row opens: what the setting buys, what it
/// costs, and the two switches to turn on in system settings.
class _AlwaysOnVpnPanel extends StatelessWidget {
  const _AlwaysOnVpnPanel({required this.status});

  final AlwaysOnVpnStatus status;

  @override
  Widget build(BuildContext context) {
    final l10n = context.appLocalizations;
    final scheme = context.colorScheme;
    final brightness = scheme.brightness;
    final (chip, chipBack, chipInk) = switch (status) {
      AlwaysOnVpnStatus.on => (
        l10n.alwaysOnVpnStatusOn,
        BusinessPalette.connectedContainerFor(brightness),
        BusinessPalette.connectedForegroundFor(brightness),
      ),
      AlwaysOnVpnStatus.onWithoutLockdown => (
        l10n.alwaysOnVpnStatusPartial,
        BusinessPalette.warningContainerFor(brightness),
        BusinessPalette.warningForegroundFor(brightness),
      ),
      AlwaysOnVpnStatus.off => (
        l10n.alwaysOnVpnStatusOff,
        BusinessPalette.warningContainerFor(brightness),
        BusinessPalette.warningForegroundFor(brightness),
      ),
      AlwaysOnVpnStatus.unknown => (
        null,
        scheme.surface,
        scheme.onSurfaceVariant,
      ),
    };
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          TjSpace.md,
          0,
          TjSpace.md,
          TjSpace.md,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Center(child: SheetDragHandle()),
            const SizedBox(height: 14),
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 14,
                  children: [
                    Row(
                      spacing: 14,
                      children: [
                        SizedBox.square(
                          dimension: 52,
                          child: DecoratedBox(
                            decoration: ShapeDecoration(
                              color: scheme.primary.withValues(alpha: 0.16),
                              shape: AppShape.all(16),
                            ),
                            child: Center(
                              child: GlyphIcon(
                                AppGlyphs.shield,
                                size: 26,
                                color: accentInkOf(scheme),
                              ),
                            ),
                          ),
                        ),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            spacing: 6,
                            children: [
                              Text(
                                l10n.alwaysOnVpn,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TjText.title3(context),
                              ),
                              if (chip != null)
                                DecoratedBox(
                                  decoration: ShapeDecoration(
                                    color: chipBack,
                                    shape: AppShape.all(8),
                                  ),
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 9,
                                      vertical: 3,
                                    ),
                                    child: Text(
                                      chip,
                                      style: TjText.captionStrong(
                                        context,
                                      ).copyWith(color: chipInk),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    TjSection(
                      first: true,
                      gutter: 0,
                      children: [
                        TjRow(
                          leading: const GlyphIcon(AppGlyphs.shield),
                          title: l10n.alwaysOnVpnPointNoLeak,
                          subtitle: l10n.alwaysOnVpnPointNoLeakDesc,
                          subtitleMaxLines: 1,
                          titleMaxLines: 1,
                        ),
                        TjRow(
                          leading: const GlyphIcon(AppGlyphs.info),
                          title: l10n.alwaysOnVpnPointCutoff,
                          subtitle: l10n.alwaysOnVpnPointCutoffDesc,
                          subtitleMaxLines: 1,
                          titleMaxLines: 1,
                        ),
                        TjRow(
                          leading: const GlyphIcon(AppGlyphs.globe),
                          title: l10n.alwaysOnVpnPointLocation,
                          subtitle: l10n.alwaysOnVpnPointLocationDesc,
                          subtitleMaxLines: 1,
                          titleMaxLines: 1,
                        ),
                      ],
                    ),
                    DecoratedBox(
                      decoration: ShapeDecoration(
                        color: SurfaceLevel.inset.colorOf(scheme),
                        shape: AppShape.all(14),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 10,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          spacing: 4,
                          children: [
                            Text(
                              l10n.alwaysOnVpnHintTitle,
                              style: TjText.captionRegular(context),
                            ),
                            Text.rich(
                              TextSpan(
                                children: [
                                  TextSpan(text: l10n.alwaysOnVpnHintVpn),
                                  TextSpan(
                                    text: '　+　',
                                    style: TjText.bodySmall(
                                      context,
                                    ).copyWith(color: scheme.onSurfaceVariant),
                                  ),
                                  TextSpan(text: l10n.alwaysOnVpnHintLockdown),
                                ],
                              ),
                              style: TjText.bodySmallStrong(context),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 14),
            Builder(
              builder: (sheetContext) => TjButton.primary(
                label: l10n.alwaysOnVpnGoToSettings,
                onPressed: () => Navigator.of(sheetContext).pop(true),
              ),
            ),
            const SizedBox(height: TjSpace.xs),
            Builder(
              builder: (sheetContext) => TjButton.secondary(
                label: l10n.alwaysOnVpnLater,
                onPressed: () => Navigator.of(sheetContext).pop(false),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
