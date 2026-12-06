import 'dart:async';

import 'package:bett_box/common/common.dart';
import 'package:bett_box/enum/enum.dart';
import 'package:bett_box/pages/scan.dart';
import 'package:bett_box/state.dart';
import 'package:bett_box/widgets/widgets.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'tv_qr_import_dialog.dart';

class AddProfileView extends StatefulWidget {
  final BuildContext context;

  const AddProfileView({super.key, required this.context});

  @override
  State<AddProfileView> createState() => _AddProfileViewState();
}

class _AddProfileViewState extends State<AddProfileView> {
  static const _panelUrl = 'https://panel.tianjiyun.org';
  static const _tianjiBlue = Color(0xFF0A55F5);

  final TextEditingController _urlController = TextEditingController();
  String? _errorText;

  @override
  void dispose() {
    _urlController.dispose();
    super.dispose();
  }

  Future<void> _handlePaste() async {
    try {
      final clipboardData = await Clipboard.getData(Clipboard.kTextPlain);
      final text = clipboardData?.text?.trim() ?? '';
      if (text.isEmpty) {
        if (!mounted) return;
        setState(() {
          _errorText = appLocalizations.emptyTip(appLocalizations.clipboard);
        });
        return;
      }
      _urlController
        ..text = text
        ..selection = TextSelection.collapsed(offset: text.length);
      if (_errorText != null && mounted) {
        setState(() {
          _errorText = null;
        });
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorText = e.toString();
      });
    }
  }

  void _handleImport() {
    final url = _urlController.text.trim();
    if (!url.isUrl) {
      setState(() {
        _errorText = appLocalizations.urlTip(appLocalizations.url);
      });
      return;
    }
    Navigator.of(context).pop();
    unawaited(globalState.appController.addProfileFormURL(url));
  }

  Future<void> _toScan() async {
    if (system.isDesktop) {
      if (mounted) Navigator.of(context).pop();
      unawaited(globalState.appController.addProfileFormQrCode());
      return;
    }
    if (globalState.isAndroidTV) {
      await showDialog<void>(
        context: context,
        builder: (_) => const TvQrImportDialog(),
      );
      return;
    }
    final url = await BaseNavigator.push<String>(context, const ScanPage());
    final trimmed = url?.trim();
    if (trimmed != null && trimmed.isNotEmpty) {
      if (mounted) Navigator.of(context).pop();
      unawaited(globalState.appController.addProfileFormURL(trimmed));
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.colorScheme;
    final isLight = colorScheme.brightness == Brightness.light;
    final dividerColor = colorScheme.outlineVariant.withValues(
      alpha: isLight ? 0.6 : 0.45,
    );

    return ScrollEdgeRise(
      builder: (_, rise) => ListView(
        padding: EdgeInsets.fromLTRB(16, 12 + rise, 16, 16),
        children: [
          CommonCard(
            type: CommonCardType.filled,
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextField(
                  controller: _urlController,
                  keyboardType: TextInputType.url,
                  textInputAction: TextInputAction.done,
                  onSubmitted: (_) => _handleImport(),
                  onChanged: (_) {
                    if (_errorText != null) {
                      setState(() {
                        _errorText = null;
                      });
                    }
                  },
                  decoration: InputDecoration(
                    hintText: '粘贴天机云订阅链接 (https://...)',
                    errorText: _errorText,
                    filled: true,
                    fillColor: isLight
                        ? const Color(0xFFF6F7FA)
                        : const Color(0xFF0E141D),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 14,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(
                        color: isLight
                            ? const Color(0x260E1726)
                            : const Color(0x33FFFFFF),
                      ),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(
                        color: isLight
                            ? const Color(0x260E1726)
                            : const Color(0x33FFFFFF),
                      ),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(
                        color: _tianjiBlue,
                        width: 1.5,
                      ),
                    ),
                    errorBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: colorScheme.error),
                    ),
                    focusedErrorBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(
                        color: colorScheme.error,
                        width: 1.5,
                      ),
                    ),
                    suffixIcon: Padding(
                      padding: const EdgeInsets.only(right: 6),
                      child: TextButton(
                        style: TextButton.styleFrom(
                          minimumSize: const Size(52, 36),
                          padding: const EdgeInsets.symmetric(horizontal: 10),
                        ),
                        onPressed: _handlePaste,
                        child: const Text(
                          '粘贴',
                          style: TextStyle(fontWeight: FontWeight.w600),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                SizedBox(
                  height: 46,
                  child: FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: _tianjiBlue,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onPressed: _handleImport,
                    child: const Text(
                      '立即导入',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          CommonCard(
            type: CommonCardType.filled,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ListItem(
                  leading: const AppIcon(Icons.qr_code_scanner_rounded),
                  title: const Text('扫码导入'),
                  subtitle: Text(appLocalizations.qrcodeDesc),
                  onTap: _toScan,
                ),
                Divider(
                  height: 1,
                  thickness: 1,
                  color: dividerColor,
                  indent: 16,
                  endIndent: 16,
                ),
                ListItem(
                  leading: const AppIcon(Icons.open_in_new_rounded),
                  title: const Text('前往用户面板获取订阅'),
                  subtitle: const Text('panel.tianjiyun.org'),
                  onTap: () => globalState.openUrl(_panelUrl),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
