import 'dart:async';

import 'package:fl_clash/l10n/l10n.dart';
import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/pages/scan.dart';
import 'package:fl_clash/state.dart';
import 'package:fl_clash/ui/icons/icons.dart';
import 'package:fl_clash/ui/ui.dart';
import 'package:fl_clash/widgets/widgets.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'bind_code.dart';

export 'bind_code.dart' show showBindCodeDialog;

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
  return submitBindCode(ref, scanned);
}
