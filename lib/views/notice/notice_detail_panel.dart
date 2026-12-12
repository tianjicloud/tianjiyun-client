import 'dart:async';

import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/ui/alert_dialog.dart';
import 'package:fl_clash/ui/tj/tj.dart';
import 'package:flutter/widgets.dart';
import 'package:prism_ui/prism_ui.dart' hide AlertDialog;

Future<void> _showFittedSheet(
  BuildContext context, {
  required String title,
  required Widget child,
}) {
  final scheme = context.colorScheme;
  return showGeneralDialog<void>(
    context: context,
    barrierDismissible: true,
    barrierLabel: UiLocalizations.of(context).close,
    barrierColor: scheme.modalScrim,
    transitionDuration: const Duration(milliseconds: 280),
    pageBuilder: (dialogContext, _, _) => Align(
      alignment: Alignment.bottomCenter,
      child: ClipRSuperellipse(
        borderRadius: AppRadius.top(AppCorner.xxl),
        child: ColoredBox(
          color: SurfaceLevel.page.colorOf(scheme),
          child: TjSheet(title: title, mobileClose: true, child: child),
        ),
      ),
    ),
    transitionBuilder: (context, animation, _, child) {
      final curved = CurvedAnimation(
        parent: animation,
        curve: Curves.easeOutCubic,
        reverseCurve: Curves.easeInCubic,
      );
      return SlideTransition(
        position: Tween(
          begin: const Offset(0, 1),
          end: Offset.zero,
        ).animate(curved),
        child: child,
      );
    },
  );
}

Future<void> showDetailPanel(
  BuildContext context, {
  required String title,
  String? body,
  Widget? chip,
  List<String> meta = const [],
  String? actionLabel,
  String? actionUrl,
  String? footerLabel,
  VoidCallback? onFooter,
}) {
  final hasAction = actionLabel != null && actionUrl != null;
  if (context.isMobileView) {
    return _showFittedSheet(
      context,
      title: title,
      child: _DetailPanelBody(
        body: body,
        chip: chip,
        meta: meta,
        actionLabel: hasAction ? actionLabel : null,
        onAction: hasAction
            ? () => unawaited(dialogs.openUrl(actionUrl))
            : null,
        footerLabel: footerLabel,
        onFooter: onFooter,
      ),
    );
  }
  return dialogs.showCommonDialog<void>(
    child: Builder(
      builder: (dialogContext) {
        return AlertDialog(
          title: title,
          header: chip,
          maxWidth: TjDialog.desktopWidth,
          actions: hasAction
              ? [
                  TextButton(
                    onPressed: () {
                      Navigator.of(dialogContext).pop();
                      unawaited(dialogs.openUrl(actionUrl));
                    },
                    child: Text(actionLabel),
                  ),
                ]
              : null,
          footer: footerLabel == null
              ? null
              : TjButton.plain(
                  label: footerLabel,
                  onPressed: () {
                    Navigator.of(dialogContext).pop();
                    onFooter?.call();
                  },
                ),
          child: _DetailPanelBody(body: body, meta: meta),
        );
      },
    ),
  );
}

class _DetailPanelBody extends StatelessWidget {
  const _DetailPanelBody({
    required this.body,
    this.chip,
    this.meta = const [],
    this.actionLabel,
    this.onAction,
    this.footerLabel,
    this.onFooter,
  });

  final String? body;
  final Widget? chip;
  final List<String> meta;
  final String? actionLabel;
  final VoidCallback? onAction;
  final String? footerLabel;
  final VoidCallback? onFooter;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;
    final body = this.body?.trim() ?? '';
    final chip = this.chip;
    final actionLabel = this.actionLabel;
    final onAction = this.onAction;
    final footerLabel = this.footerLabel;
    final onFooter = this.onFooter;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (chip != null) ...[
          Align(alignment: AlignmentDirectional.centerStart, child: chip),
          const SizedBox(height: TjSpace.sm),
        ],
        if (body.isNotEmpty)
          Text(
            body,
            style: TjText.subheadline(
              context,
            ).copyWith(color: scheme.onSurface),
          ),
        for (var index = 0; index < meta.length; index++) ...[
          SizedBox(height: index == 0 ? TjSpace.md : TjSpace.xxs),
          Text(meta[index], style: TjText.captionRegular(context)),
        ],
        if (actionLabel != null && onAction != null) ...[
          const SizedBox(height: TjSpace.lg),
          TjButton.primary(label: actionLabel, onPressed: onAction),
        ],
        if (footerLabel != null && onFooter != null) ...[
          const SizedBox(height: TjSpace.sm),
          Center(
            child: TjButton.plain(label: footerLabel, onPressed: onFooter),
          ),
        ],
        if (context.isMobileView) const SizedBox(height: TjSpace.md),
      ],
    );
  }
}
