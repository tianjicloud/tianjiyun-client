import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/core/desktop/helper_client.dart';
import 'package:fl_clash/ui/business_style.dart';
import 'package:fl_clash/ui/icons/icons.dart';
import 'package:fl_clash/ui/tj/tj.dart';
import 'package:fl_clash/widgets/widgets.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

typedef HelperReadinessNameReader = Future<String> Function();

final systemServiceReadinessNameProvider = Provider<HelperReadinessNameReader>((
  ref,
) {
  return () async => (await helperClient.readiness()).name;
});

final systemServiceReadinessProvider = FutureProvider<String>((ref) async {
  return ref.watch(systemServiceReadinessNameProvider)();
});

enum HelperServiceStatus { running, notReady, abnormal }

HelperServiceStatus helperServiceStatusForName(String name) => switch (name) {
  'ready' => HelperServiceStatus.running,
  'notReady' => HelperServiceStatus.notReady,
  'manifestMissing' => HelperServiceStatus.abnormal,
  _ => HelperServiceStatus.abnormal,
};

class SystemServiceView extends ConsumerStatefulWidget {
  const SystemServiceView({super.key, this.readinessNameReader});

  final HelperReadinessNameReader? readinessNameReader;

  @override
  ConsumerState<SystemServiceView> createState() => _SystemServiceViewState();
}

class _SystemServiceViewState extends ConsumerState<SystemServiceView> {
  String? _readinessName;
  bool _loading = true;
  bool _installing = false;

  Future<void> _refresh() async {
    setState(() => _loading = true);
    try {
      final HelperReadinessNameReader readReadiness =
          widget.readinessNameReader ??
          ref.read(systemServiceReadinessNameProvider);
      final readinessName = await readReadiness();
      if (mounted) setState(() => _readinessName = readinessName);
    } catch (_) {
      if (mounted) setState(() => _readinessName = null);
    } finally {
      if (mounted) {
        ref.invalidate(systemServiceReadinessProvider);
        setState(() => _loading = false);
      }
    }
  }

  Future<void> _install() async {
    setState(() => _installing = true);
    try {
      await system.authorizeCore();
      await _refresh();
    } finally {
      if (mounted) setState(() => _installing = false);
    }
  }

  @override
  void initState() {
    super.initState();
    _refresh();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.appLocalizations;
    final readinessName = _readinessName;
    final status = readinessName == null
        ? HelperServiceStatus.abnormal
        : helperServiceStatusForName(readinessName);
    final brightness = context.colorScheme.brightness;
    final statusLabel = switch (status) {
      HelperServiceStatus.running => l10n.systemServiceRunning,
      HelperServiceStatus.notReady => l10n.systemServiceNotInstalled,
      HelperServiceStatus.abnormal =>
        readinessName == null
            ? l10n.systemServiceAbnormal
            : '${l10n.systemServiceAbnormal} ($readinessName)',
    };
    final statusColor = switch (status) {
      HelperServiceStatus.running => BusinessPalette.connectedForegroundFor(
        brightness,
      ),
      HelperServiceStatus.notReady => BusinessPalette.disconnectedForegroundFor(
        brightness,
      ),
      HelperServiceStatus.abnormal => BusinessPalette.warningForegroundFor(
        brightness,
      ),
    };
    final statusGlyph = status == HelperServiceStatus.running
        ? AppGlyphs.verified
        : status == HelperServiceStatus.abnormal
        ? AppGlyphs.warning
        : AppGlyphs.cpu;
    final accent = accentInkOf(context.colorScheme);
    return TjDetailPage(
      title: l10n.systemService,
      actions: [
        IconButtonData(
          glyph: AppGlyphs.refresh,
          tooltip: l10n.systemServiceRefresh,
          onPressed: _loading ? null : _refresh,
        ),
      ],
      children: [
        TjDetailGroup(
          children: [
            TjRow(
              leading: GlyphIcon(statusGlyph, color: statusColor),
              title: appHelperService,
              subtitle: l10n.systemServiceDescription,
              subtitleMaxLines: 3,
              trailing: Text(
                _loading ? l10n.loading : statusLabel,
                style: TjText.footnote(
                  context,
                ).copyWith(color: _loading ? null : statusColor),
              ),
            ),
            if (status != HelperServiceStatus.running)
              TjRowContent(
                leading: GlyphIcon(AppGlyphs.wrench, size: 20, color: accent),
                title: Text(
                  status == HelperServiceStatus.notReady
                      ? l10n.systemServiceInstall
                      : l10n.systemServiceRepair,
                  style: TjText.body(context).copyWith(color: accent),
                ),
                onTap: _installing || _loading ? null : _install,
              ),
          ],
        ),
      ],
    );
  }
}
