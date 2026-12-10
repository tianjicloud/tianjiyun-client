import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/ui/business_style.dart';
import 'package:fl_clash/ui/icons/icons.dart';
import 'package:fl_clash/ui/tj/tj.dart';
import 'package:flutter/widgets.dart';
import 'package:prism_ui/prism_ui.dart';

enum BusinessExitWarningKind { probeFailed, tunUnauthorized, tunStartFailed }

class BusinessExitWarningBanner extends StatelessWidget {
  const BusinessExitWarningBanner({
    super.key,
    required this.kind,
    this.onRetry,
    this.onAuthorize,
    this.usingSystemProxy = true,
    this.onDiagnostics,
  });

  final BusinessExitWarningKind? kind;
  final bool usingSystemProxy;
  final VoidCallback? onRetry;
  final VoidCallback? onAuthorize;
  final VoidCallback? onDiagnostics;

  @override
  Widget build(BuildContext context) {
    final strings = context.appLocalizations;
    if (kind == BusinessExitWarningKind.tunUnauthorized ||
        kind == BusinessExitWarningKind.tunStartFailed) {
      final failed = kind == BusinessExitWarningKind.tunStartFailed;
      return TjRow.nav(
        title: failed
            ? strings.tunStartFailedFallback
            : usingSystemProxy
            ? strings.tunAuthorizationFallback
            : strings.businessTunUnauthorizedTitle,
        value: failed ? strings.retry : strings.businessAuthorizeTun,
        onTap: onAuthorize,
      );
    }
    return AnimatedSize(
      alignment: Alignment.topCenter,
      duration: context.motionDuration(commonDuration),
      child: kind == null
          ? const SizedBox.shrink()
          : LayoutBuilder(
              builder: (context, constraints) {
                final compact = constraints.maxWidth < 680;
                final accent = BusinessPalette.warningForegroundFor(
                  context.colorScheme.brightness,
                );
                final details = Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      strings.businessExitProbeUnavailable,
                      style: TjText.bodyStrong(context),
                    ),
                    Text(
                      strings.businessExitProbeDescription,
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
                      label: strings.selectionRecheck,
                      onPressed: onRetry,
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
}
