import 'dart:async';

import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/core/health/log_uploader.dart';
import 'package:fl_clash/providers/providers.dart';
import 'package:fl_clash/ui/business_style.dart';
import 'package:fl_clash/ui/feedback/feedback.dart';
import 'package:fl_clash/ui/tj/tj.dart';
import 'package:fl_clash/ui/ui.dart';
import 'package:fl_clash/widgets/business_dialog.dart';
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
    child: LogUploadDialog(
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
      messageAlign: alertMessageAlignOf(l10n.subscriptionAllEntriesFailed),
      child: Text(l10n.subscriptionAllEntriesFailed),
    );
  }
}

class LogUploadDialog extends StatefulWidget {
  const LogUploadDialog({
    super.key,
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
  State<LogUploadDialog> createState() => _LogUploadDialogState();
}

class _LogUploadDialogState extends State<LogUploadDialog> {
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
      setState(() {
        _uploading = false;
        _code = result.code;
      });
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

  void _contactSupport(String code) {
    final ticket = _ticketUrl(code);
    if (ticket != null) {
      dialogs.openUrl(ticket);
      return;
    }
    final links = widget.ref.read(remoteSupportLinksProvider);
    dialogs.openUrl(links.telegram ?? 'mailto:${links.email}');
  }

  @override
  Widget build(BuildContext context) {
    final code = _code;
    if (code != null) {
      return LogUploadDoneDialog(
        code: code,
        onCopy: () => _copy(code),
        onContact: () => _contactSupport(code),
      );
    }
    return _UploadDialog(
      controller: _noteController,
      uploading: _uploading,
      error: _error,
      onRetry: _upload,
      onExport: _export,
      onCancel: () => Navigator.of(context).pop(),
      onUpload: _upload,
    );
  }
}

class _UploadDialog extends StatelessWidget {
  const _UploadDialog({
    required this.controller,
    required this.uploading,
    required this.error,
    required this.onRetry,
    required this.onExport,
    required this.onCancel,
    required this.onUpload,
  });

  final TextEditingController controller;
  final bool uploading;
  final String? error;
  final VoidCallback onRetry;
  final VoidCallback onExport;
  final VoidCallback onCancel;
  final VoidCallback onUpload;

  @override
  Widget build(BuildContext context) {
    final l10n = context.appLocalizations;
    final scheme = context.colorScheme;
    final error = this.error;
    return BusinessDialogCard(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: TjDialog.gap,
        children: [
          BusinessDialogTitle(l10n.logUploadSheetTitle),
          BusinessDialogBody(l10n.logUploadPrivacyNote),
          SizedBox(
            height: 96,
            child: TextField(
              controller: controller,
              minLines: null,
              maxLines: null,
              expands: true,
              maxLength: 500,
              textAlignVertical: TextAlignVertical.top,
              style: TjText.subheadline(context),
              decoration: InputDecoration(
                counterText: '',
                hintText: l10n.logUploadNoteLabel,
                hintStyle: TjText.subheadline(
                  context,
                ).copyWith(color: scheme.onSurfaceVariant),
                filled: true,
                fillColor: context.raisedSurfaceLevel.colorOf(scheme),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 12,
                ),
                border: AppInputBorder(
                  borderSide: BorderSide.none,
                  borderRadius: AppRadius.all(TjRadius.button),
                ),
                enabledBorder: AppInputBorder(
                  borderSide: BorderSide.none,
                  borderRadius: AppRadius.all(TjRadius.button),
                ),
                focusedBorder: AppInputBorder(
                  borderSide: BorderSide(color: scheme.primary),
                  borderRadius: AppRadius.all(TjRadius.button),
                ),
              ),
            ),
          ),
          if (error != null) ...[
            Text(
              l10n.logUploadFailed(error),
              style: TjText.footnote(context).copyWith(
                color: BusinessPalette.errorForegroundFor(scheme.brightness),
              ),
            ),
            Row(
              spacing: TjSpace.lg,
              children: [
                _TextAction(label: l10n.retry, onPressed: onRetry),
                _TextAction(
                  label: l10n.logUploadExportFallback,
                  onPressed: onExport,
                ),
                if (uploading)
                  const Padding(
                    padding: EdgeInsetsDirectional.only(start: TjSpace.xxs),
                    child: ActivityIndicator(size: 16),
                  ),
              ],
            ),
          ],
          BusinessDialogActions(
            secondary: BusinessDialogButton.secondary(
              label: l10n.cancel,
              onPressed: uploading ? null : onCancel,
            ),
            primary: BusinessDialogButton.primary(
              label: l10n.logUploadSubmit,
              onPressed: uploading ? null : onUpload,
            ),
          ),
        ],
      ),
    );
  }
}

class LogUploadDoneDialog extends StatelessWidget {
  const LogUploadDoneDialog({
    super.key,
    required this.code,
    required this.onCopy,
    required this.onContact,
  });

  final String code;
  final VoidCallback onCopy;
  final VoidCallback onContact;

  @override
  Widget build(BuildContext context) {
    final l10n = context.appLocalizations;
    final scheme = context.colorScheme;
    return BusinessDialogCard(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: TjDialog.gap,
        children: [
          BusinessDialogTitle(l10n.logUploadSuccess),
          Align(
            alignment: Alignment.center,
            child: SizedBox.square(
              key: const ValueKey('log-upload-done-check'),
              dimension: 56,
              child: DecoratedBox(
                decoration: ShapeDecoration(
                  color: scheme.primary.withValues(alpha: 0.08),
                  shape: AppShape.circle,
                ),
                child: Center(
                  child: DrawnCheck(
                    size: 28,
                    color: BusinessPalette.okForegroundFor(scheme.brightness),
                  ),
                ),
              ),
            ),
          ),
          Text(
            code,
            textAlign: TextAlign.center,
            style: TjText.number(TjText.codeLarge(context)),
          ),
          BusinessDialogBody(l10n.logUploadDoneNote),
          BusinessDialogActions(
            secondary: BusinessDialogButton.secondary(
              label: l10n.logUploadCopyCode,
              onPressed: onCopy,
            ),
            primary: BusinessDialogButton.primary(
              label: l10n.businessContactSupport,
              onPressed: onContact,
            ),
          ),
        ],
      ),
    );
  }
}

class _TextAction extends StatelessWidget {
  const _TextAction({required this.label, required this.onPressed});

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => PressSurface(
    fill: const Color(0x00000000),
    shape: AppShape.sm,
    look: PressLook.tint,
    onPressed: onPressed,
    padding: const EdgeInsets.symmetric(horizontal: 2),
    child: Text(
      label,
      style: TjText.footnoteStrong(
        context,
      ).copyWith(color: accentInkOf(context.colorScheme)),
    ),
  );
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
