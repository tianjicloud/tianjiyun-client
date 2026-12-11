import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/models/config.dart'
    show platformDefaultBusinessDashboardCards;
import 'package:fl_clash/providers/providers.dart';
import 'package:fl_clash/ui/business_style.dart';
import 'package:fl_clash/ui/icons/icons.dart';
import 'package:fl_clash/ui/tj/tj.dart';
import 'package:fl_clash/views/dashboard/edit.dart';
import 'package:fl_clash/views/dashboard/style.dart';
import 'package:fl_clash/widgets/widgets.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class BusinessDashboardEditPage extends ConsumerWidget {
  const BusinessDashboardEditPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cards = ref.watch(
      appSettingProvider.select((state) => state.businessDashboardCards),
    );
    final strings = context.appLocalizations;
    final desktop = MediaQuery.sizeOf(context).width >= 720;
    final gutter = TjSpace.pageGutter(context);
    final top = MediaQuery.paddingOf(context).top;
    void reset() => ref
        .read(appSettingProvider.notifier)
        .update(
          (state) => state.copyWith(
            businessDashboardCards: platformDefaultBusinessDashboardCards,
          ),
        );
    return ColoredBox(
      color: SurfaceLevel.page.colorOf(context.colorScheme),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(
              desktop ? gutter : 12,
              desktop ? 10 : top + 20,
              desktop ? gutter : 12,
              0,
            ),
            child: desktop
                ? _DesktopHeader(onReset: reset)
                : _MobileHeader(
                    title: strings.homeCardsTitle,
                    resetLabel: strings.reset,
                    onReset: reset,
                  ),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(
              desktop ? gutter : 16,
              desktop ? 12 : 18,
              desktop ? gutter : 16,
              0,
            ),
            child: Text(
              strings.businessDashboardEditorHint,
              style: AppTextStyle.custom(
                context,
                size: 13,
                leading: 18,
              ).copyWith(color: context.colorScheme.onSurfaceVariant),
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(
                desktop ? gutter : 12,
                desktop ? 16 : 10,
                desktop ? gutter : 12,
                context.bottomInset + TjSpace.xxl,
              ),
              child: BusinessDashboardEditor(cards: cards),
            ),
          ),
        ],
      ),
    );
  }
}

class _MobileHeader extends StatelessWidget {
  const _MobileHeader({
    required this.title,
    required this.resetLabel,
    required this.onReset,
  });

  final String title;
  final String resetLabel;
  final VoidCallback onReset;

  @override
  Widget build(BuildContext context) {
    final card = DashboardColors.of(context).card;
    return Row(
      spacing: 10,
      children: [
        FocusRing(
          shape: AppShape.all(12),
          child: PressRegion(
            onTap: () => context.safeNestedPop(),
            shape: AppShape.all(12),
            overlay: PressRegion.hoverOverlay,
            child: Container(
              width: 36,
              height: 36,
              decoration: ShapeDecoration(
                color: card,
                shape: AppShape.all(12),
                shadows: TjElevation.card(context),
              ),
              child: Center(
                child: GlyphIcon(
                  AppGlyphs.chevronBack,
                  size: 20,
                  color: context.colorScheme.onSurface,
                ),
              ),
            ),
          ),
        ),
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
            ),
          ),
        ),
        FocusRing(
          shape: AppShape.all(8),
          child: PressRegion(
            onTap: onReset,
            shape: AppShape.all(8),
            overlay: PressRegion.hoverOverlay,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
              child: Text(
                resetLabel,
                style: AppTextStyle.custom(
                  context,
                  size: 15,
                  leading: 20,
                  weight: FontWeight.w600,
                ).copyWith(color: accentInkOf(context.colorScheme)),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _DesktopHeader extends StatelessWidget {
  const _DesktopHeader({required this.onReset});

  final VoidCallback onReset;

  @override
  Widget build(BuildContext context) {
    final strings = context.appLocalizations;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      spacing: 12,
      children: [
        Expanded(
          child: Text(
            '‹ ${strings.businessHome} / ${strings.homeCardsTitle}',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: BusinessText.pageTitle(context),
          ),
        ),
        if (!MacOSStyle.of(context))
          FocusRing(
            shape: AppShape.all(12),
            child: PressRegion(
              onTap: onReset,
              shape: AppShape.all(12),
              overlay: PressRegion.hoverOverlay,
              child: Container(
                height: 36,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                decoration: ShapeDecoration(
                  color: DashboardColors.of(context).card,
                  shape: AppShape.all(12),
                  shadows: TjElevation.card(context),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  spacing: 6,
                  children: [
                    GlyphIcon(
                      AppGlyphs.reset,
                      size: 16,
                      color: context.colorScheme.onSurfaceVariant,
                    ),
                    Text(
                      strings.reset,
                      style: AppTextStyle.custom(
                        context,
                        size: 13,
                        leading: 18,
                      ).copyWith(color: context.colorScheme.onSurface),
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}
