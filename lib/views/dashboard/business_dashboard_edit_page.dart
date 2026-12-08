import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/providers/providers.dart';
import 'package:fl_clash/ui/tj/tj.dart';
import 'package:fl_clash/views/dashboard/edit.dart';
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
    final gutter = TjSpace.pageGutter(context);
    return ColoredBox(
      color: SurfaceLevel.page.colorOf(context.colorScheme),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TjPageHeader(title: context.appLocalizations.dashboardCardsTitle),
          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(
                gutter,
                0,
                gutter,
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
