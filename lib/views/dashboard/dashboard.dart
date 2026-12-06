import 'dart:math' as math;

import 'package:bett_box/widgets/widgets.dart';
import 'package:material_ui/material_ui.dart';

import 'tianji_dashboard.dart';

class DashboardView extends StatelessWidget {
  const DashboardView({super.key});

  @override
  Widget build(BuildContext context) {
    return const TianjiDashboardView();
  }
}

List<GridItem> packGridItems(List<GridItem> items, int totalColumns) {
  if (items.isEmpty) return const [];
  final pool = List<GridItem>.from(items);
  final packed = <GridItem>[];
  var remainingColumns = totalColumns;

  while (pool.isNotEmpty) {
    final index = pool.indexWhere(
      (item) =>
          math.min(item.crossAxisCellCount, totalColumns) <= remainingColumns,
    );
    if (index != -1) {
      final item = pool.removeAt(index);
      packed.add(item);
      remainingColumns -= math.min(item.crossAxisCellCount, totalColumns);
      if (remainingColumns <= 0) {
        remainingColumns = totalColumns;
      }
    } else {
      remainingColumns = totalColumns;
    }
  }

  return packed;
}
