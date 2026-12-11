import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/core/app_proxy.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/providers/providers.dart';
import 'package:fl_clash/ui/business_style.dart';
import 'package:fl_clash/widgets/icon.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:prism_ui/prism_ui.dart';

Future<bool> confirmAndEnableAppProxyTun(
  BuildContext context,
  WidgetRef ref,
) async {
  final l10n = context.appLocalizations;
  final confirmed = await dialogs.showMessage(
    context: context,
    title: l10n.appProxyTunPromptTitle,
    message: TextSpan(text: l10n.appProxyTunPromptMessage),
    confirmText: l10n.appProxyTunPromptConfirm,
    cancelText: l10n.cancel,
  );
  if (confirmed != true || !context.mounted) return false;
  ref.read(systemActionProvider.notifier).setTakeover(DesktopTakeover.tun);
  ref
      .read(networkSettingProvider.notifier)
      .update((state) => state.copyWith(appProxyEnabled: true));
  return true;
}

/// The tile colors of the services the design shows by name; any other app
/// takes a color from the palette by its seed.
const _brandColors = <String, Color>{
  'chatgpt': Color(0xFF10A37F),
  'claude': Color(0xFFD97757),
  'cursor': Color(0xFF1E1E1E),
  'wechat': Color(0xFF07C160),
  'tencent.mm': Color(0xFF07C160),
  'gemini': Color(0xFF4285F4),
  'perplexity': Color(0xFF20808D),
  'grok': Color(0xFF111111),
  'poe': Color(0xFF5D5CDE),
  'telegram': Color(0xFF2AABEE),
  'youtube': Color(0xFFFF0033),
  'netflix': Color(0xFFE50914),
};

class CustomRoutingAppIcon extends StatelessWidget {
  const CustomRoutingAppIcon({
    super.key,
    required this.label,
    required this.seed,
    this.iconPath,
    this.packageName,
    this.size = 36,
  });

  final String label;
  final String seed;
  final String? iconPath;
  final String? packageName;
  final double size;

  @override
  Widget build(BuildContext context) {
    const fallback = '?';
    final displayInitial = label.isEmpty
        ? fallback
        : String.fromCharCode(label.runes.first).toUpperCase();
    var hash = 0x811c9dc5;
    for (final rune in seed.runes) {
      hash = ((hash ^ rune) * 0x01000193) & 0xffffffff;
    }
    const colors = BusinessPalette.connectionAppColors;
    final brand =
        _brandColors[seed.toLowerCase()] ??
        _brandColors.entries
            .where((entry) => seed.toLowerCase().contains(entry.key))
            .map((entry) => entry.value)
            .firstOrNull;
    return SizedBox.square(
      dimension: size,
      child: ClipRSuperellipse(
        borderRadius: AppRadius.all(size >= 32 ? 10 : 8),
        child: Stack(
          fit: StackFit.expand,
          children: [
            ColoredBox(
              color: brand ?? colors[hash % colors.length],
              child: Center(
                child: Text(
                  displayInitial,
                  style: AppTextStyle.custom(
                    context,
                    size: size * 0.47,
                    leading: size * 0.6,
                    weight: FontWeight.w700,
                  ).copyWith(color: BusinessPalette.onBlue),
                ),
              ),
            ),
            if (packageName case final package? when package.isNotEmpty)
              PackageIcon(packageName: package, size: size),
            if (iconPath case final path? when path.isNotEmpty)
              Image(
                image: ResizeImage(
                  FileImage(File(path)),
                  width: 72,
                  height: 72,
                ),
                fit: BoxFit.contain,
                gaplessPlayback: true,
                errorBuilder: (_, _, _) => const SizedBox.shrink(),
              ),
          ],
        ),
      ),
    );
  }
}

Future<String?> pickAppProxyPath(AppProxyPlatform platform) async {
  if (platform == AppProxyPlatform.macos) {
    return FilePicker.getDirectoryPath(initialDirectory: '/Applications');
  }
  if (platform == AppProxyPlatform.windows) {
    return (await FilePicker.pickFile(
      type: FileType.custom,
      allowedExtensions: const ['exe'],
    ))?.path;
  }
  return (await FilePicker.pickFile())?.path;
}
