import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/ui/business_style.dart';
import 'package:fl_clash/ui/icons/icons.dart';
import 'package:fl_clash/ui/tj/tj.dart';
import 'package:fl_clash/widgets/business_dialog.dart';
import 'package:flutter/widgets.dart';
import 'package:prism_ui/prism_ui.dart';

/// Asks once, before the system VPN dialog, whether the customer wants to
/// continue. Returns true only when they tap 继续.
Future<bool> showVpnAuthorizationSheet(BuildContext context) async {
  final result = await showGeneralDialog<bool>(
    context: context,
    barrierDismissible: true,
    barrierLabel: UiLocalizations.of(context).close,
    barrierColor: context.colorScheme.alertScrim,
    transitionDuration: context.motionDuration(
      const Duration(milliseconds: 260),
    ),
    pageBuilder: (_, _, _) => const VpnAuthorizationSheet(),
    transitionBuilder: (context, animation, _, child) => SlideTransition(
      position: Tween<Offset>(begin: const Offset(0, 1), end: Offset.zero)
          .animate(
            CurvedAnimation(
              parent: animation,
              curve: Curves.easeOutCubic,
              reverseCurve: Curves.easeInCubic,
            ),
          ),
      child: child,
    ),
  );
  return result == true;
}

/// Runs [start] once an Android build has VPN permission. A permission check
/// that cannot answer is treated as granted, so it never blocks a connection.
Future<void> runWithVpnAuthorization({
  required bool isAndroid,
  required Future<bool> Function() permissionGranted,
  required Future<bool> Function() requestAuthorization,
  required VoidCallback start,
}) async {
  if (isAndroid) {
    var granted = true;
    try {
      granted = await permissionGranted();
    } catch (_) {
      granted = true;
    }
    if (!granted) {
      final proceed = await requestAuthorization();
      if (!proceed) return;
    }
  }
  start();
}

class VpnAuthorizationSheet extends StatelessWidget {
  const VpnAuthorizationSheet({super.key});

  @override
  Widget build(BuildContext context) {
    final strings = context.appLocalizations;
    final scheme = context.colorScheme;
    final level = SurfaceLevel.floatingOf(scheme);
    final bottomInset = MediaQuery.paddingOf(context).bottom;
    return Align(
      alignment: Alignment.bottomCenter,
      child: SizedBox(
        width: double.infinity,
        child: SurfaceScope(
          level: level,
          child: DecoratedBox(
            decoration: ShapeDecoration(
              color: level.colorOf(scheme),
              shape: AppShape.top(AppCorner.xxl),
            ),
            child: SizedBox(
              height: 430,
              child: Padding(
                padding: EdgeInsets.fromLTRB(
                  TjSpace.md,
                  TjSpace.xs,
                  TjSpace.md,
                  28 + bottomInset,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 14,
                  children: [
                    Align(
                      alignment: Alignment.center,
                      child: DecoratedBox(
                        decoration: ShapeDecoration(
                          color: scheme.onSurfaceVariant.withValues(
                            alpha: 0.35,
                          ),
                          shape: AppShape.full,
                        ),
                        child: const SizedBox(width: 36, height: 5),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: TjSpace.xs,
                        vertical: 6,
                      ),
                      child: Column(
                        children: [
                          SizedBox.square(
                            dimension: 64,
                            child: DecoratedBox(
                              decoration: ShapeDecoration(
                                color: scheme.primary.withValues(alpha: 0.12),
                                shape: AppShape.all(AppCorner.lg),
                              ),
                              child: Center(
                                child: IconTheme(
                                  data: IconThemeData(
                                    size: 30,
                                    color: accentInkOf(scheme),
                                  ),
                                  child: const GlyphIcon(AppGlyphs.vpn),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: TjSpace.sm),
                          Text(
                            strings.onboardingVpnTitle,
                            textAlign: TextAlign.center,
                            style: TjText.title3(context),
                          ),
                          const SizedBox(height: TjSpace.sm),
                          Text(
                            strings.onboardingVpnDescription,
                            textAlign: TextAlign.center,
                            style: TjText.bodySmall(
                              context,
                            ).copyWith(color: scheme.onSurfaceVariant),
                          ),
                        ],
                      ),
                    ),
                    const Spacer(),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      spacing: TjSpace.xs,
                      children: [
                        BusinessDialogButton.primary(
                          label: strings.onboardingContinue,
                          height: 48,
                          onPressed: () => Navigator.of(context).pop(true),
                        ),
                        BusinessDialogButton.secondary(
                          label: strings.onboardingNotNow,
                          height: 48,
                          onPressed: () => Navigator.of(context).pop(false),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
