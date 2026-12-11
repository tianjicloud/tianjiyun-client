import 'dart:async';

import 'package:fl_clash/l10n/l10n.dart';
import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/core/device/device_binding.dart';
import 'package:fl_clash/pages/scan.dart';
import 'package:fl_clash/providers/device_binding.dart';
import 'package:fl_clash/state.dart';
import 'package:fl_clash/ui/icons/icons.dart';
import 'package:fl_clash/ui/ui.dart';
import 'package:fl_clash/widgets/widgets.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class AddProfileMenu extends ConsumerWidget {
  const AddProfileMenu({super.key, required this.builder});

  final Widget Function(PopupOpen open) builder;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.appLocalizations;
    return PopupAnchor(
      targetBuilder: builder,
      popupBuilder: (_) => PopupMenu(
        items: [
          if (canScanBindQr)
            PopupMenuItem(
              glyph: AppGlyphs.qrCode,
              label: scanBindLabel(l10n),
              onPressed: () => scanAndBindDevice(context, ref),
            ),
          PopupMenuItem(
            glyph: AppGlyphs.key,
            label: l10n.enterBindCode,
            onPressed: () => showBindCodeDialog(context, ref),
          ),
        ],
      ),
    );
  }
}

/// Reading a QR image needs mobile_scanner's image analysis, which has no
/// Windows or Linux implementation; there the button would only raise a
/// MissingPluginException, so it is not offered and the code is typed instead.
bool get canScanBindQr => !system.isTV && !system.isWindows && !system.isLinux;

/// Desktop has no camera page; its scan reads a saved QR image.
String scanBindLabel(AppLocalizations l10n) =>
    system.isDesktop ? l10n.bindFromQrImage : l10n.scanBindQr;

Future<bool> scanAndBindDevice(BuildContext context, WidgetRef ref) async {
  String? scanned;
  if (system.isDesktop) {
    scanned = await globalState.safeRun<String?>(picker.pickerConfigQRCode);
  } else {
    scanned = await BaseNavigator.push<String>(context, const ScanPage());
    if (scanned != null && context.mounted) {
      await whenRouteUncovered(context);
    }
  }
  if (scanned == null || !context.mounted) return false;
  return _submitBindCode(ref, scanned);
}

Future<bool> showBindCodeDialog(BuildContext context, WidgetRef ref) async {
  final l10n = context.appLocalizations;
  final raw = await dialogs.showCommonDialog<String>(
    child: InputDialog(
      title: l10n.enterBindCode,
      value: '',
      labelText: l10n.enterBindCode,
      hintText: l10n.bindCodeHint,
      validator: (value) {
        if (value == null || value.trim().isEmpty) {
          return l10n.emptyTip(l10n.enterBindCode);
        }
        if (parseBindingCodeInput(value) == null) {
          return l10n.bindCodeInvalidError;
        }
        return null;
      },
    ),
  );
  if (raw == null || !context.mounted) return false;
  return _submitBindCode(ref, raw);
}

Future<bool> _submitBindCode(WidgetRef ref, String rawCode) async {
  final res = await globalState.safeRun<bool>(() async {
    await ref.read(deviceBindingControllerProvider).bindWithCode(rawCode);
    dialogs.showBanner(
      currentAppLocalizations.bindDeviceSuccess,
      level: BannerLevel.success,
    );
    return true;
  });
  return res == true;
}
