import 'dart:async';

import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/core/health/feedback.dart';
import 'package:fl_clash/core/health/log_uploader.dart';
import 'package:fl_clash/providers/providers.dart';
import 'package:fl_clash/ui/business_style.dart';
import 'package:fl_clash/ui/feedback/feedback.dart';
import 'package:fl_clash/ui/icons/icons.dart';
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
  if (context.isMobileView) {
    return BaseNavigator.push<void>(context, const FeedbackForm());
  }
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
  bool _successWithLog = false;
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
        if (!mounted) return;
        setState(() {
          _successWithLog = logCode != null;
          _success = result;
        });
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

  Widget _buildSubmitButton() {
    final l10n = context.appLocalizations;
    return BusyAction(
      action: _handleSubmit,
      builder: (context, phase, onPressed) => TjButton.primary(
        label: l10n.feedbackSubmit,
        phase: phase,
        onPressed: onPressed,
      ),
    );
  }

  Widget _buildFormContent(BuildContext context) {
    final l10n = context.appLocalizations;
    final error = _error;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 10,
      children: [
        _FeedbackTypeSection(kind: _kind, onSelected: _setKind),
        _FeedbackContentSection(controller: _textController),
        if (_kind == FeedbackKind.issue)
          TjSection(
            first: true,
            gutter: 0,
            children: [
              TjRow.toggle(
                title: l10n.feedbackUploadLogs,
                subtitle: l10n.feedbackUploadLogsDesc,
                value: _uploadLogs,
                onChanged: (value) => setState(() => _uploadLogs = value),
              ),
            ],
          ),
        if (error != null)
          _FeedbackErrorBanner(
            message: error,
            actionLabel: _showFallback ? l10n.logUploadFeedbackSubmit : null,
            onAction: _showFallback ? _openLogUploadSheet : null,
          ),
      ],
    );
  }

  Widget _buildForm(BuildContext context) {
    final l10n = context.appLocalizations;
    if (!context.isMobileView) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(
          TjSpace.lg,
          TjSpace.lg + TjSpace.xxs,
          TjSpace.lg,
          TjSpace.xl,
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _FeedbackPanelTitle(
                title: l10n.feedbackTitle,
                onClose: () => Navigator.of(context).maybePop(),
              ),
              const SizedBox(height: 14),
              _buildFormContent(context),
              const SizedBox(height: 14),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                spacing: 10,
                children: [
                  TjButton.secondary(
                    label: l10n.cancel,
                    onPressed: () => Navigator.of(context).maybePop(),
                  ),
                  _buildSubmitButton(),
                ],
              ),
            ],
          ),
        ),
      );
    }
    return ColoredBox(
      color: SurfaceLevel.page.colorOf(context.colorScheme),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _FeedbackPageHeader(title: l10n.feedbackTitle),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(
                TjSpace.sm,
                10,
                TjSpace.sm,
                10,
              ),
              child: _buildFormContent(context),
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                TjSpace.sm,
                TjSpace.xs,
                TjSpace.sm,
                TjSpace.xl,
              ),
              child: SizedBox(
                width: double.infinity,
                child: _buildSubmitButton(),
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
    final description = _successWithLog
        ? l10n.feedbackSuccessDescWithLog
        : l10n.feedbackSuccessDesc;
    final content = _FeedbackSuccessContent(
      title: l10n.feedbackSuccess,
      description: description,
    );
    if (!context.isMobileView) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(
          TjSpace.lg,
          TjSpace.lg + TjSpace.xxs,
          TjSpace.lg,
          TjSpace.xl,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _FeedbackPanelTitle(
              title: l10n.feedbackTitle,
              onClose: () => Navigator.of(context).maybePop(),
            ),
            const SizedBox(height: 14),
            content,
            const SizedBox(height: 14),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              spacing: 10,
              children: [
                TjButton.secondary(
                  label: l10n.close,
                  onPressed: () => Navigator.of(context).maybePop(),
                ),
                if (url != null)
                  TjButton.primary(
                    label: l10n.feedbackViewReply,
                    onPressed: () => dialogs.openUrl(url),
                  ),
              ],
            ),
          ],
        ),
      );
    }
    return ColoredBox(
      color: SurfaceLevel.page.colorOf(context.colorScheme),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _FeedbackPageHeader(title: l10n.feedbackTitle),
          Expanded(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: TjSpace.xl,
                  vertical: TjSpace.md,
                ),
                child: content,
              ),
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                TjSpace.sm,
                TjSpace.xs,
                TjSpace.sm,
                TjSpace.xl,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: TjSpace.xs,
                children: [
                  if (url != null)
                    TjButton.primary(
                      label: l10n.feedbackViewReply,
                      onPressed: () => dialogs.openUrl(url),
                    ),
                  TjButton.secondary(
                    label: l10n.close,
                    onPressed: () => Navigator.of(context).maybePop(),
                  ),
                ],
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

class _FeedbackPageHeader extends StatelessWidget {
  const _FeedbackPageHeader({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    final canPop = Navigator.maybeOf(context)?.canPop() ?? false;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        TjSpace.sm,
        MediaQuery.paddingOf(context).top + 18,
        TjSpace.sm,
        6,
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 40),
        child: Row(
          children: [
            if (canPop) ...[
              const _FeedbackBackButton(),
              const SizedBox(width: 10),
            ],
            Expanded(
              child: Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyle.custom(
                  context,
                  size: 17,
                  leading: 22,
                  weight: FontWeight.w600,
                ).copyWith(color: context.colorScheme.onSurface),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FeedbackBackButton extends StatelessWidget {
  const _FeedbackBackButton();

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;
    return SizedBox.square(
      dimension: 36,
      child: DecoratedBox(
        decoration: ShapeDecoration(
          color: context.raisedSurfaceLevel.colorOf(scheme),
          shape: AppShape.all(12),
        ),
        child: IconButton(
          padding: EdgeInsets.zero,
          tooltip: context.appLocalizations.back,
          onPressed: () => context.safeNestedPop(),
          icon: const GlyphIcon(AppGlyphs.arrowBack, size: 20),
        ),
      ),
    );
  }
}

class _FeedbackPanelTitle extends StatelessWidget {
  const _FeedbackPanelTitle({required this.title, required this.onClose});

  final String title;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;
    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TjText.title2(context),
          ),
        ),
        SizedBox.square(
          dimension: 30,
          child: DecoratedBox(
            decoration: ShapeDecoration(
              color: SurfaceLevel.inset.colorOf(scheme),
              shape: AppShape.circle,
            ),
            child: IconButton(
              padding: EdgeInsets.zero,
              tooltip: context.appLocalizations.close,
              onPressed: onClose,
              icon: const GlyphIcon(AppGlyphs.close, size: 15),
            ),
          ),
        ),
      ],
    );
  }
}

class _FeedbackGroupLabel extends StatelessWidget {
  const _FeedbackGroupLabel(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(TjSpace.md, 0, TjSpace.md, 6),
      child: Text(label, style: TjText.caption(context)),
    );
  }
}

class _FeedbackTypeSection extends StatelessWidget {
  const _FeedbackTypeSection({required this.kind, required this.onSelected});

  final FeedbackKind kind;
  final ValueChanged<FeedbackKind> onSelected;

  @override
  Widget build(BuildContext context) {
    final l10n = context.appLocalizations;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _FeedbackGroupLabel(l10n.feedbackType),
        TjSection(
          first: true,
          gutter: 0,
          children: [
            TjRow(
              title: l10n.feedbackIssue,
              trailing: _FeedbackSelection(
                selected: kind == FeedbackKind.issue,
              ),
              onTap: () => onSelected(FeedbackKind.issue),
            ),
            TjRow(
              title: l10n.feedbackIdea,
              trailing: _FeedbackSelection(selected: kind == FeedbackKind.idea),
              onTap: () => onSelected(FeedbackKind.idea),
            ),
          ],
        ),
      ],
    );
  }
}

class _FeedbackSelection extends StatelessWidget {
  const _FeedbackSelection({required this.selected});

  final bool selected;

  @override
  Widget build(BuildContext context) {
    if (selected) {
      return BusinessSelectionBadge(
        outlineColor: context.surfaceLevel.colorOf(context.colorScheme),
      );
    }
    return SizedBox.square(
      dimension: 22,
      child: DecoratedBox(
        decoration: ShapeDecoration(
          shape: AppShape.circle.copyWith(
            side: BorderSide(
              color: context.colorScheme.onSurfaceVariant.withValues(
                alpha: 0.55,
              ),
              width: 2,
            ),
          ),
        ),
      ),
    );
  }
}

class _FeedbackContentSection extends StatelessWidget {
  const _FeedbackContentSection({required this.controller});

  final TextEditingController controller;

  @override
  Widget build(BuildContext context) {
    final l10n = context.appLocalizations;
    final scheme = context.colorScheme;
    final shape = AppShape.all(TjSpace.md);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _FeedbackGroupLabel(l10n.feedbackContent),
        DecoratedBox(
          decoration: ShapeDecoration(
            color: context.raisedSurfaceLevel.colorOf(scheme),
            shape: shape,
            shadows: TjElevation.card(context),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: TjSpace.md,
              vertical: 14,
            ),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 102),
              child: ValueListenableBuilder<TextEditingValue>(
                valueListenable: controller,
                builder: (context, value, _) {
                  final count = value.text.characters.length;
                  return Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Stack(
                        children: [
                          if (count == 0)
                            IgnorePointer(
                              child: Text(
                                l10n.feedbackContentHint,
                                style: AppTextStyle.custom(
                                  context,
                                  size: 15,
                                  leading: 22,
                                ).copyWith(color: scheme.onSurfaceVariant),
                              ),
                            ),
                          TextField(
                            controller: controller,
                            minLines: 4,
                            maxLines: null,
                            keyboardType: TextInputType.multiline,
                            style: AppTextStyle.custom(
                              context,
                              size: 15,
                              leading: 22,
                            ).copyWith(color: scheme.onSurface),
                            inputFormatters: TextInputLimits.limit(
                              TextInputLimits.feedback,
                            ),
                            decoration: const InputDecoration.collapsed(
                              hintText: '',
                            ),
                          ),
                        ],
                      ),
                      Align(
                        alignment: AlignmentDirectional.centerEnd,
                        child: Text(
                          '$count/1000',
                          style: TjText.caption(context),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _FeedbackErrorBanner extends StatelessWidget {
  const _FeedbackErrorBanner({
    required this.message,
    this.actionLabel,
    this.onAction,
  });

  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;
    final error = BusinessPalette.errorForegroundFor(scheme.brightness);
    final actionLabel = this.actionLabel;
    return DecoratedBox(
      decoration: ShapeDecoration(
        color: BusinessPalette.error.withValues(alpha: 0.10),
        shape: AppShape.all(TjRadius.button),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              message,
              style: AppTextStyle.custom(
                context,
                size: 13,
                leading: 18,
              ).copyWith(color: error),
            ),
            if (actionLabel != null)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: TjButton.plain(
                  label: actionLabel,
                  size: TjButtonSize.small,
                  onPressed: onAction,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _FeedbackSuccessContent extends StatelessWidget {
  const _FeedbackSuccessContent({
    required this.title,
    required this.description,
  });

  final String title;
  final String description;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox.square(
          dimension: 72,
          child: DecoratedBox(
            decoration: ShapeDecoration(
              color: scheme.primary.withValues(alpha: 0.16),
              shape: AppShape.circle,
            ),
            child: Center(
              child: DrawnCheck(
                size: 36,
                strokeWidth: 2.6,
                color: FeedbackTokens.success(context),
              ),
            ),
          ),
        ),
        const SizedBox(height: 14),
        Text(
          title,
          textAlign: TextAlign.center,
          style: AppTextStyle.custom(
            context,
            size: 20,
            leading: 26,
            weight: FontWeight.w700,
          ).copyWith(color: scheme.onSurface),
        ),
        const SizedBox(height: 14),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 280),
          child: Text(
            description,
            textAlign: TextAlign.center,
            style: AppTextStyle.custom(
              context,
              size: 14,
              leading: 20,
            ).copyWith(color: scheme.onSurfaceVariant),
          ),
        ),
      ],
    );
  }
}
