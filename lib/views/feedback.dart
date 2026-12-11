import 'dart:async';

import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/core/health/feedback.dart';
import 'package:fl_clash/core/health/log_uploader.dart';
import 'package:fl_clash/providers/providers.dart';
import 'package:fl_clash/ui/feedback/feedback.dart';
import 'package:fl_clash/ui/tj/tj.dart';
import 'package:fl_clash/ui/ui.dart';
import 'package:fl_clash/views/log_upload.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

typedef FeedbackSubmitter =
    Future<FeedbackResult> Function(
      FeedbackKind kind,
      String text,
      String? logCode,
    );

typedef FeedbackLogUploader = Future<LogUploadResult> Function(String text);

typedef FeedbackIssueFallback =
    Future<void> Function(String text, String? logCode);

Future<void> showFeedbackSheet({required BuildContext context}) {
  return showFormSheet<void>(
    context: context,
    builder: (_) => const FeedbackForm(),
  );
}

class FeedbackForm extends ConsumerStatefulWidget {
  const FeedbackForm({
    super.key,
    @visibleForTesting this.submit,
    @visibleForTesting this.uploadLogs,
    @visibleForTesting this.onIssueFallback,
  });

  final FeedbackSubmitter? submit;
  final FeedbackLogUploader? uploadLogs;
  final FeedbackIssueFallback? onIssueFallback;

  @override
  ConsumerState<FeedbackForm> createState() => _FeedbackFormState();
}

class _FeedbackFormState extends ConsumerState<FeedbackForm> {
  final _textController = TextEditingController();
  FeedbackKind _kind = FeedbackKind.issue;
  bool _uploadLogs = true;
  bool _showFallback = false;
  String? _error;
  FeedbackResult? _success;
  Timer? _successTimer;

  @override
  void dispose() {
    _successTimer?.cancel();
    _textController.dispose();
    super.dispose();
  }

  void _setKind(FeedbackKind kind) {
    if (kind == _kind) return;
    setState(() {
      _kind = kind;
      _error = null;
      _showFallback = false;
    });
  }

  Future<LogUploadResult> _uploadUserLogs(String text) {
    return ref.read(healthServiceProvider.notifier).uploadUserLogs(note: text);
  }

  Future<FeedbackResult> _submitFeedback(
    FeedbackKind kind,
    String text,
    String? logCode,
  ) {
    return ref
        .read(healthServiceProvider.notifier)
        .submitFeedback(kind: kind, text: text, logCode: logCode);
  }

  bool _isNoSubscription(String? error) =>
      error == 'no tianji subscription' || error == 'no session';

  String _tooFrequent(Duration? retryAfter) {
    final l10n = context.appLocalizations;
    if (retryAfter == null) return l10n.feedbackTooFrequent;
    final minutes = (retryAfter.inSeconds / 60).ceil().clamp(1, 24 * 60);
    return l10n.feedbackTooFrequentMinutes(minutes);
  }

  Future<bool> _handleSubmit() async {
    final l10n = context.appLocalizations;
    final text = _textController.text.trim();
    if (text.isEmpty) {
      setState(() => _error = l10n.feedbackTextRequired);
      return false;
    }
    setState(() {
      _error = null;
      _showFallback = false;
    });
    String? logCode;
    if (_kind == FeedbackKind.issue && _uploadLogs) {
      final upload = await (widget.uploadLogs ?? _uploadUserLogs)(text);
      if (!mounted) return false;
      if (upload.isSuccess) {
        logCode = upload.code;
      } else if (_isNoSubscription(upload.error)) {
        setState(() => _error = l10n.logUploadNoSubscription);
        return false;
      }
    }
    final result = await (widget.submit ?? _submitFeedback)(
      _kind,
      text,
      logCode,
    );
    if (!mounted) return false;
    final failure = result.failure;
    if (failure == null) {
      _successTimer?.cancel();
      _successTimer = Timer(FeedbackTokens.resultHold, () {
        if (mounted) setState(() => _success = result);
      });
      return true;
    }
    switch (failure) {
      case FeedbackFailureKind.unavailable:
        if (_kind == FeedbackKind.issue) {
          setState(() => _error = l10n.feedbackUnavailable);
          unawaited(
            (widget.onIssueFallback ?? _fallbackToLogUpload)(text, logCode),
          );
        } else {
          setState(() => _error = l10n.feedbackUnavailable);
        }
      case FeedbackFailureKind.forbidden:
        setState(() {
          _error = result.message ?? l10n.feedbackUnavailable;
          _showFallback = true;
        });
      case FeedbackFailureKind.serverError:
        setState(() => _error = result.message ?? l10n.feedbackUnavailable);
      case FeedbackFailureKind.tooManyRequests:
        setState(() => _error = _tooFrequent(result.retryAfter));
      case FeedbackFailureKind.unauthorized:
        setState(() => _error = l10n.diagnosticsImportSubscription);
      case FeedbackFailureKind.noSession:
        setState(() => _error = l10n.logUploadNoSubscription);
      case FeedbackFailureKind.invalidText:
        setState(() => _error = result.message ?? l10n.feedbackTextInvalid);
      case FeedbackFailureKind.other:
        setState(() => _error = result.message ?? l10n.feedbackSubmitFailed);
    }
    return false;
  }

  Future<void> _openLogUploadSheet() {
    return showLogUploadSheet(
      context: context,
      ref: ref,
      note: _textController.text.trim(),
    );
  }

  Future<void> _fallbackToLogUpload(String text, String? logCode) async {
    if (logCode == null || logCode.isEmpty) {
      await _openLogUploadSheet();
      return;
    }
    final l10n = context.appLocalizations;
    final support = ref.read(remoteSupportLinksProvider).ticketUrl;
    final separator = support != null && support.contains('?') ? '&' : '?';
    final ticketUrl = support == null || support.isEmpty
        ? null
        : '$support${separator}log_code=${Uri.encodeQueryComponent(logCode)}';
    final open = await dialogs.showMessage(
      title: l10n.logUploadSuccess,
      message: TextSpan(text: '$logCode\n\n${l10n.logUploadCodeGuidance}'),
      confirmText: l10n.logUploadContactSupport,
      cancelText: l10n.close,
    );
    if (open == true && ticketUrl != null) {
      unawaited(dialogs.openUrl(ticketUrl));
    }
  }

  Widget _buildForm(BuildContext context) {
    final l10n = context.appLocalizations;
    final count = _textController.text.characters.length;
    final error = _error;
    return Scaffold(
      title: l10n.feedbackTitle,
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: EdgeInsets.only(
                top: context.contentTopPadding + TjSpace.md,
              ),
              children: [
                if (error != null)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(
                      TjSpace.md,
                      0,
                      TjSpace.md,
                      TjSpace.md,
                    ),
                    child: TjNotice(
                      level: TjNoticeLevel.danger,
                      title: error,
                      actionLabel: _showFallback
                          ? l10n.logUploadFeedbackSubmit
                          : null,
                      onAction: _showFallback ? _openLogUploadSheet : null,
                    ),
                  ),
                TjSection(
                  first: true,
                  gutter: TjSpace.md,
                  title: l10n.feedbackType,
                  children: [
                    TjRow.check(
                      title: l10n.feedbackIssue,
                      selected: _kind == FeedbackKind.issue,
                      onTap: () => _setKind(FeedbackKind.issue),
                    ),
                    TjRow.check(
                      title: l10n.feedbackIdea,
                      selected: _kind == FeedbackKind.idea,
                      onTap: () => _setKind(FeedbackKind.idea),
                    ),
                  ],
                ),
                TjSection(
                  gutter: TjSpace.md,
                  title: l10n.feedbackContent,
                  footer: '$count/1000',
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(TjSpace.md),
                      child: TextField(
                        controller: _textController,
                        minLines: 5,
                        maxLines: null,
                        keyboardType: TextInputType.multiline,
                        inputFormatters: TextInputLimits.limit(
                          TextInputLimits.feedback,
                        ),
                        onChanged: (_) => setState(() {}),
                        decoration: InputDecoration(
                          hintText: l10n.feedbackContentHint,
                        ),
                      ),
                    ),
                  ],
                ),
                if (_kind == FeedbackKind.issue)
                  TjSection(
                    gutter: TjSpace.md,
                    children: [
                      TjRow.toggle(
                        title: l10n.feedbackUploadLogs,
                        subtitle: l10n.feedbackUploadLogsDesc,
                        value: _uploadLogs,
                        onChanged: (value) =>
                            setState(() => _uploadLogs = value),
                      ),
                    ],
                  ),
              ],
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                TjSpace.md,
                TjSpace.xs,
                TjSpace.md,
                TjSpace.md,
              ),
              child: BusyAction(
                action: _handleSubmit,
                builder: (context, phase, onPressed) => SizedBox(
                  width: double.infinity,
                  child: TjButton.primary(
                    label: l10n.feedbackSubmit,
                    phase: phase,
                    onPressed: onPressed,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSuccess(BuildContext context, FeedbackResult success) {
    final l10n = context.appLocalizations;
    final url = success.ticketUrl;
    return Scaffold(
      title: l10n.feedbackTitle,
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: EdgeInsets.only(
                top: context.contentTopPadding + TjSpace.md,
              ),
              children: [
                TjSection(
                  first: true,
                  gutter: TjSpace.md,
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(TjSpace.md),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        spacing: TjSpace.sm,
                        children: [
                          DrawnCheck(
                            circled: true,
                            size: 22,
                            color: FeedbackTokens.success(context),
                          ),
                          Expanded(
                            child: Text(
                              l10n.feedbackSuccess,
                              style: TjText.body(context),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                TjSpace.md,
                TjSpace.xs,
                TjSpace.md,
                TjSpace.md,
              ),
              child: SizedBox(
                width: double.infinity,
                child: url == null
                    ? TjButton.secondary(
                        label: l10n.close,
                        onPressed: () => Navigator.of(context).pop(),
                      )
                    : TjButton.primary(
                        label: l10n.feedbackViewReply,
                        onPressed: () => dialogs.openUrl(url),
                      ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final success = _success;
    return success == null
        ? _buildForm(context)
        : _buildSuccess(context, success);
  }
}
