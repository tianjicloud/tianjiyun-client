import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/ui/business_style.dart';
import 'package:fl_clash/ui/icons/icons.dart';
import 'package:fl_clash/ui/tj/tj.dart';
import 'package:flutter/widgets.dart';
import 'package:prism_ui/prism_ui.dart';

enum BusinessExitWarningKind { probeFailed, tunUnauthorized }

BusinessExitWarningKind? businessExitWarningKind({
  required bool active,
  required bool coreConnected,
  required bool probeFailed,
  required bool tunEnabled,
  required bool tunAuthorized,
}) {
  if (!active || !coreConnected) return null;
  if (probeFailed) return BusinessExitWarningKind.probeFailed;
  if (tunEnabled && !tunAuthorized) {
    return BusinessExitWarningKind.tunUnauthorized;
  }
  return null;
}

class BusinessExitWarningBanner extends StatelessWidget {
  const BusinessExitWarningBanner({
    super.key,
    required this.kind,
    required this.onRetry,
    required this.onAuthorize,
    required this.onDiagnostics,
  });

  final BusinessExitWarningKind? kind;
  final VoidCallback onRetry;
  final VoidCallback onAuthorize;
  final VoidCallback onDiagnostics;

  @override
  Widget build(BuildContext context) => AnimatedSize(
    alignment: Alignment.topCenter,
    duration: context.motionDuration(commonDuration),
    child: kind == null
        ? const SizedBox.shrink()
        : LayoutBuilder(
            builder: (context, constraints) {
              final compact = constraints.maxWidth < 680;
              final strings = context.appLocalizations;
              final title = switch (kind!) {
                BusinessExitWarningKind.probeFailed =>
                  strings.businessExitProbeUnavailable,
                BusinessExitWarningKind.tunUnauthorized =>
                  strings.businessExitMismatch,
              };
              final description = switch (kind!) {
                BusinessExitWarningKind.probeFailed =>
                  strings.businessExitProbeDescription,
                BusinessExitWarningKind.tunUnauthorized =>
                  strings.businessExitTunDescription,
              };
              final primary = switch (kind!) {
                BusinessExitWarningKind.probeFailed => strings.selectionRecheck,
                BusinessExitWarningKind.tunUnauthorized =>
                  strings.businessAuthorizeTun,
              };
              final action = switch (kind!) {
                BusinessExitWarningKind.probeFailed => onRetry,
                BusinessExitWarningKind.tunUnauthorized => onAuthorize,
              };
              final accent = BusinessPalette.warningForegroundFor(
                context.colorScheme.brightness,
              );
              final details = Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: TjText.bodyStrong(context)),
                  Text(
                    description,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TjText.footnote(context),
                  ),
                ],
              );
              final actions = Wrap(
                spacing: TjSpace.xs,
                runSpacing: TjSpace.xs,
                children: [
                  TjButton.secondary(
                    label: primary,
                    onPressed: action,
                    size: TjButtonSize.small,
                  ),
                  TjButton.plain(
                    label: strings.businessViewDiagnostics,
                    onPressed: onDiagnostics,
                    size: TjButtonSize.small,
                  ),
                ],
              );
              final icon = IconTheme(
                data: IconThemeData(size: 20, color: accent),
                child: const GlyphIcon(AppGlyphs.warning),
              );
              return DecoratedBox(
                decoration: ShapeDecoration(
                  color: accent.withValues(alpha: 0.10),
                  shape: TjRadius.cardShape,
                ),
                child: Padding(
                  padding: const EdgeInsets.all(TjSpace.md),
                  child: compact
                      ? Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          spacing: TjSpace.sm,
                          children: [
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                icon,
                                const SizedBox(width: TjSpace.sm),
                                Expanded(child: details),
                              ],
                            ),
                            Align(
                              alignment: AlignmentDirectional.centerEnd,
                              child: actions,
                            ),
                          ],
                        )
                      : Row(
                          children: [
                            icon,
                            const SizedBox(width: TjSpace.sm),
                            Expanded(child: details),
                            const SizedBox(width: TjSpace.sm),
                            actions,
                          ],
                        ),
                ),
              );
            },
          ),
  );
}
