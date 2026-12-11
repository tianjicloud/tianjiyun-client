import 'dart:async';

import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/plugins/app.dart';
import 'package:fl_clash/providers/providers.dart';
import 'package:fl_clash/ui/icons/icons.dart';
import 'package:fl_clash/ui/tj/tj.dart';
import 'package:fl_clash/widgets/widgets.dart';
import 'package:prism_ui/prism_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:wifi_ssid/wifi_ssid.dart';

class OnDemandView extends ConsumerStatefulWidget {
  const OnDemandView({
    super.key,
    this.isAndroid,
    this.isMacOS,
    this.isWindows,
    this.business = false,
  });

  final bool? isAndroid;
  final bool? isMacOS;
  final bool? isWindows;
  final bool business;

  @override
  ConsumerState createState() => _OnDemandViewState();
}

class _OnDemandViewState extends ConsumerState<OnDemandView> {
  bool get _isAndroid => widget.isAndroid ?? system.isAndroid;

  bool get _isMacOS => widget.isMacOS ?? system.isMacOS;

  bool get _isWindows => widget.isWindows ?? system.isWindows;

  bool get _needsLocationPermission => _isAndroid || _isMacOS || _isWindows;

  void _handlePermanentlyDeniedLocationPermission() {
    if (_isMacOS) {
      final appLocalizations = context.appLocalizations;
      dialogs.showAlert(
        title: appLocalizations.locationPermissionRequired,
        message: TextSpan(
          style: AppTextStyle.subheadline.of(context),
          text: appLocalizations.locationPermissionGuide(appName),
        ),
      );
    } else if (_isAndroid) {
      app?.openAppSettings();
    } else if (_isWindows) {
      unawaited(_promptLocationSettings());
    }
  }

  Future<void> _promptLocationSettings() async {
    final appLocalizations = context.appLocalizations;
    final needGo = await dialogs.showMessage(
      title: appLocalizations.locationPermissionRequired,
      message: TextSpan(text: appLocalizations.locationPermissionDeniedMessage),
      confirmText: appLocalizations.go,
    );
    if (needGo != true) {
      return;
    }
    if (_isWindows) {
      unawaited(launchUrl(Uri.parse('ms-settings:privacy-location')));
    } else {
      unawaited(app?.openAppSettings());
    }
  }

  Future<void> _handleRequestLocationPermission() async {
    final permission = ref.read(locationPermissionsProvider);
    if (permission == WifiSsidPermission.granted) {
      return;
    }
    if (permission == WifiSsidPermission.permanentlyDenied) {
      _handlePermanentlyDeniedLocationPermission();
      return;
    }
    final WifiSsidPermission? res;
    try {
      res = await ref.read(locationPermissionsProvider.notifier).request();
    } on PlatformException catch (e) {
      commonPrint.log('requestPermission error $e', logLevel: LogLevel.warning);
      return;
    }
    if (res == null || !mounted) {
      return;
    }
    switch (res) {
      case WifiSsidPermission.granted:
        return;
      case WifiSsidPermission.permanentlyDenied:
        _handlePermanentlyDeniedLocationPermission();
        return;
      case WifiSsidPermission.denied:
        await _promptLocationSettings();
    }
  }

  void _handleRequestIgnoreBatteryOptimization() {
    if (ref.read(batteryOptimizationIgnoredProvider).value == true) {
      return;
    }
    unawaited(ref.read(batteryOptimizationIgnoredProvider.notifier).request());
  }

  Future<void> _handleAddOrUpdate([String? ssid]) async {
    final ssids = ref.read(excludeSSIDsProvider);
    final appLocalizations = context.appLocalizations;
    final newSSID = await dialogs.showCommonDialog<String>(
      child: InputDialog(
        title: ssid == null
            ? appLocalizations.addSsid
            : appLocalizations.editSsid,
        value: ssid ?? '',
        maxLength: 32,
        validator: (value) {
          if (value == null || value.isEmpty) {
            return appLocalizations.emptyTip('SSID').trim();
          }
          if (ssids.contains(value) && ssid != value) {
            return appLocalizations.existsTip('SSID').trim();
          }
          return null;
        },
      ),
    );
    if (newSSID == null || ssid == newSSID) {
      return;
    }
    ref.read(excludeSSIDsProvider.notifier).update((state) {
      final newSSIDS = state.toSet();
      if (ssid != null) {
        newSSIDS.remove(ssid);
      }
      return [...newSSIDS, newSSID];
    });
  }

  void _handleRemove(String ssid) {
    ref
        .read(excludeSSIDsProvider.notifier)
        .update((value) => value.where((item) => item != ssid).toList());
  }

  Widget _permissionRow({
    required String title,
    String? subtitle,
    required bool granted,
    required VoidCallback onTap,
  }) {
    final l10n = context.appLocalizations;
    return TjRow.nav(
      title: title,
      subtitle: subtitle,
      value: granted ? l10n.onDemandAllowed : l10n.onDemandGoAuthorize,
      onTap: onTap,
    );
  }

  Widget _buildBatteryOptimizationItem() {
    final l10n = context.appLocalizations;
    final ignored = ref.watch(batteryOptimizationIgnoredProvider);
    return _permissionRow(
      title: l10n.ignoreBatteryOptimization,
      granted: ignored.value ?? false,
      onTap: _handleRequestIgnoreBatteryOptimization,
    );
  }

  Widget _buildLocationPermissionItem() {
    final l10n = context.appLocalizations;
    final granted = ref.watch(
      locationPermissionsProvider.select(
        (state) => state == WifiSsidPermission.granted,
      ),
    );
    return _permissionRow(
      title: l10n.locationPermission,
      subtitle: l10n.onDemandLocationDesc,
      granted: granted,
      onTap: _handleRequestLocationPermission,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.appLocalizations;
    final ssids = ref.watch(excludeSSIDsProvider);
    final enabled = ref.watch(onDemandEnabledProvider);
    return TjDetailPage(
      title: l10n.businessOnDemandConnection,
      desktopCrumb: l10n.settings,
      children: [
        TjDetailGroup(
          children: [
            TjRow.toggle(
              title: l10n.businessOnDemandConnection,
              subtitle: l10n.onDemandToggleDesc,
              value: enabled,
              onChanged: (value) {
                ref.read(onDemandEnabledProvider.notifier).value = value;
              },
            ),
          ],
        ),
        TjDetailGroup(
          title: l10n.onDemandExcludeGroup,
          children: [
            for (final ssid in ssids)
              TjRow(
                key: ValueKey(ssid),
                title: ssid,
                titleMaxLines: 1,
                trailing: _RemoveButton(
                  tooltip: l10n.remove,
                  onPressed: () => _handleRemove(ssid),
                ),
                onTap: () => _handleAddOrUpdate(ssid),
              ),
            TjAddRow(label: l10n.onDemandAddWifi, onTap: _handleAddOrUpdate),
          ],
        ),
        if (ssids.isEmpty)
          TjEmpty(message: l10n.ssidsEmpty, glyph: AppGlyphs.wifi),
        if (_needsLocationPermission || _isAndroid)
          TjDetailGroup(
            title: l10n.onDemandPermissions,
            children: [
              if (_isAndroid) _buildBatteryOptimizationItem(),
              if (_needsLocationPermission) _buildLocationPermissionItem(),
            ],
          ),
      ],
    );
  }
}

/// The 28 circle that takes an SSID off the list.
class _RemoveButton extends StatelessWidget {
  const _RemoveButton({required this.tooltip, required this.onPressed});

  final String tooltip;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;
    return Tooltip(
      message: tooltip,
      child: SizedBox.square(
        dimension: 28,
        child: PressSurface(
          fill: SurfaceLevel.inset.colorOf(scheme),
          shape: AppShape.circle,
          onPressed: onPressed,
          child: Center(
            child: GlyphIcon(
              AppGlyphs.close,
              size: 14,
              color: scheme.onSurfaceVariant,
            ),
          ),
        ),
      ),
    );
  }
}
