import 'dart:async';

import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/core/health/log_uploader.dart';
import 'package:fl_clash/providers/providers.dart';
import 'package:fl_clash/ui/tj/tj.dart';
import 'package:fl_clash/ui/ui.dart';
import 'package:fl_clash/widgets/widgets.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

Future<void> showLogUploadSheet({
  required BuildContext context,
  required WidgetRef ref,
  LogUploadKind kind = LogUploadKind.user,
  String? requestId,
  String? note,
}) {
  return dialogs.showCommonDialog<void>(
    context: rootNavigatorKey.currentContext ?? context,
    child: _LogUploadDialog(
      ref: ref,
      kind: kind,
      requestId: requestId,
      initialNote: note,
    ),
  );
}

/// Shown when every subscription entry failed: the only actionable step left
/// is uploading logs for support.
void showSubscriptionAllEntriesFailedDialog() {
  final context = rootNavigatorKey.currentContext;
  if (context == null) return;
  dialogs.showCommonDialog<void>(
    context: context,
    child: const _AllEntriesFailedDialog(),
  );
}

class _AllEntriesFailedDialog extends ConsumerWidget {
  const _AllEntriesFailedDialog();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.appLocalizations;
    return AlertDialog(
      title: l10n.tip,
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.close),
        ),
        TextButton(
          onPressed: () {
            Navigator.of(context).pop();
            unawaited(showLogUploadSheet(context: context, ref: ref));
          },
          child: Text(l10n.logUploadFeedbackSubmit),
        ),
      ],
      child: Text(l10n.subscriptionAllEntriesFailed),
    );
  }
}

class _LogUploadDialog extends StatefulWidget {
  const _LogUploadDialog({
    required this.ref,
    required this.kind,
    required this.requestId,
    this.initialNote,
  });

  final WidgetRef ref;
  final LogUploadKind kind;
  final String? requestId;
  final String? initialNote;

  @override
  State<_LogUploadDialog> createState() => _LogUploadDialogState();
}

class _LogUploadDialogState extends State<_LogUploadDialog> {
  late final _noteController = TextEditingController(text: widget.initialNote);
  bool _uploading = false;
  String? _code;
  String? _error;

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _upload() async {
    if (_uploading) return;
    setState(() {
      _uploading = true;
      _error = null;
    });
    final service = widget.ref.read(healthServiceProvider.notifier);
    final result = widget.kind == LogUploadKind.requested
        ? await service.uploadRequestedLogs(
            requestId: widget.requestId ?? '',
            note: _noteController.text.trim(),
          )
        : await service.uploadUserLogs(note: _noteController.text.trim());
    if (!mounted) return;
    if (result.isSuccess) {
      final code = result.code!;
      await Clipboard.setData(ClipboardData(text: code));
      if (!mounted) return;
      setState(() {
        _uploading = false;
        _code = code;
      });
      dialogs.showBanner(context.appLocalizations.logUploadCopied);
      return;
    }
    setState(() {
      _uploading = false;
      _error = result.error;
    });
  }

  Future<void> _copy(String code) async {
    await Clipboard.setData(ClipboardData(text: code));
    if (mounted) {
      dialogs.showBanner(context.appLocalizations.logUploadCopied);
    }
  }

  Future<void> _export() async {
    final saved = await widget.ref
        .read(logsProvider.notifier)
        .exportSupportReport(_error ?? '');
    if (!mounted || !saved) return;
    dialogs.showBanner(context.appLocalizations.exportSuccess);
  }

  String? _ticketUrl(String code) {
    final ticket = widget.ref.read(remoteSupportLinksProvider).ticketUrl;
    if (ticket == null || ticket.isEmpty) return null;
    final separator = ticket.contains('?') ? '&' : '?';
    return '$ticket${separator}log_code=${Uri.encodeQueryComponent(code)}';
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.appLocalizations;
    final code = _code;
    if (code != null) {
      final ticketUrl = _ticketUrl(code);
      return AlertDialog(
        title: l10n.logUploadSuccess,
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(l10n.close),
          ),
        ],
        child: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: 12,
          children: [
            SelectableText(
              code,
              textAlign: TextAlign.center,
              style: AppTextStyle.largeTitle
                  .of(context, emphasized: true)
                  .copyWith(fontFamily: 'JetBrainsMono', letterSpacing: 2),
            ),
            Text(l10n.logUploadCodeGuidance, textAlign: TextAlign.center),
            TextButton(
              onPressed: () => _copy(code),
              child: Text(l10n.logUploadCopyCode),
            ),
            if (ticketUrl != null)
              TextButton(
                onPressed: () => dialogs.openUrl(ticketUrl),
                child: Text(l10n.logUploadContactSupport),
              ),
          ],
        ),
      );
    }
    return AlertDialog(
      title: l10n.logUploadSheetTitle,
      hasFields: true,
      actions: [
        TextButton(
          onPressed: _uploading ? null : () => Navigator.of(context).pop(),
          child: Text(l10n.cancel),
        ),
        TextButton(
          onPressed: _uploading ? null : _upload,
          child: Text(l10n.logUploadSubmit),
        ),
      ],
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 10,
        children: [
          Text(
            l10n.logUploadPrivacyNote,
            style: AppTextStyle.footnote.of(context),
          ),
          TextField(
            controller: _noteController,
            maxLines: 3,
            maxLength: 500,
            decoration: InputDecoration(hintText: l10n.logUploadNoteLabel),
          ),
          if (_error != null) ...[
            Text(
              l10n.logUploadFailed(_error ?? ''),
              style: AppTextStyle.footnote
                  .of(context)
                  .copyWith(color: context.colorScheme.error),
            ),
            TextButton(
              onPressed: _uploading ? null : _upload,
              child: Text(l10n.retry),
            ),
            TextButton(
              onPressed: _export,
              child: Text(l10n.logUploadExportFallback),
            ),
          ],
          if (_uploading) const Center(child: ActivityIndicator()),
        ],
      ),
    );
  }
}

class LogUploadButton extends ConsumerWidget {
  const LogUploadButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return TjButton.secondary(
      label: context.appLocalizations.logUploadAction,
      onPressed: () => showLogUploadSheet(context: context, ref: ref),
    );
  }
}
