import 'dart:async';

import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/providers/providers.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class HealthLogRequestGate extends ConsumerStatefulWidget {
  const HealthLogRequestGate({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<HealthLogRequestGate> createState() =>
      _HealthLogRequestGateState();
}

class _HealthLogRequestGateState extends ConsumerState<HealthLogRequestGate> {
  bool _busy = false;
  String? _handledId;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _check());
  }

  Future<void> _check() async {
    if (!mounted || _busy) return;
    final request = ref.read(remoteLogRequestProvider);
    final id = request?.id;
    if (id == null || id.isEmpty || id == _handledId) return;
    final service = ref.read(healthServiceProvider.notifier);
    await service.ensureReady();
    if (!mounted || service.isLogRequestHandled(id)) return;
    _busy = true;
    try {
      final l10n = currentAppLocalizations;
      final reason = request?.reason;
      final accepted = await dialogs.showMessage(
        title: l10n.logRequestTitle,
        message: TextSpan(
          text: reason == null || reason.isEmpty
              ? l10n.logUploadPrivacyNote
              : l10n.logRequestReason(reason),
        ),
        confirmText: l10n.logRequestAgree,
        cancelText: l10n.logRequestDecline,
      );
      _handledId = id;
      await service.markLogRequestHandled(id);
      if (accepted == true) {
        final result = await service.uploadRequestedLogs(requestId: id);
        if (!mounted) return;
        if (result.isSuccess) {
          await dialogs.showAlert(
            title: l10n.logUploadSuccess,
            message: TextSpan(
              text: '${result.code}\n\n${l10n.logUploadCodeHint}',
            ),
          );
        } else if (result.error != null) {
          final export = await dialogs.showMessage(
            title: l10n.logUploadFailed(result.error!),
            message: TextSpan(text: l10n.logUploadPrivacyNote),
            confirmText: l10n.logUploadExportFallback,
            cancelText: l10n.close,
          );
          if (export == true) {
            await ref
                .read(logsProvider.notifier)
                .exportSupportReport(result.error!);
          }
        }
      }
    } finally {
      _busy = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(remoteLogRequestProvider, (_, _) {
      unawaited(_check());
    });
    return widget.child;
  }
}
