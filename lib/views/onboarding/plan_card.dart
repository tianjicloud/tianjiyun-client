import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/models/models.dart';
import 'package:fl_clash/ui/tj/tj.dart';
import 'package:fl_clash/widgets/widgets.dart';
import 'package:flutter/widgets.dart';

class OnboardingPlanCard extends StatelessWidget {
  const OnboardingPlanCard({super.key, required this.info});

  final SubscriptionInfo? info;

  @override
  Widget build(BuildContext context) {
    final summary = subscriptionSummaryOf(info);
    if (summary.isEmpty) return const SizedBox.shrink();
    final remaining = summary.remaining;
    final expire = summary.expire;
    final appLocalizations = context.appLocalizations;
    final colorScheme = context.colorScheme;
    return DecoratedBox(
      decoration: ShapeDecoration(
        color: SurfaceLevel.card.colorOf(colorScheme),
        shape: TjRadius.cardShape,
        shadows: TjElevation.card(context),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (remaining != null) ...[
            TjRow.value(
              title: appLocalizations.onboardingRemainingTraffic,
              value: remaining.traffic.show,
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                TjSpace.md,
                0,
                TjSpace.md,
                TjSpace.md,
              ),
              child: LinearProgressIndicator(
                value: info?.usage ?? 0,
                minHeight: 6,
                backgroundColor: SurfaceLevel.inset.colorOf(colorScheme),
              ),
            ),
          ],
          if (remaining != null && expire != null) const TjSectionDivider(),
          if (expire != null)
            TjRow.value(
              title: appLocalizations.onboardingExpireDate,
              value: expire.show,
            ),
        ],
      ),
    );
  }
}
