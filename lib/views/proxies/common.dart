import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/models/models.dart';
import 'package:fl_clash/state.dart';
import 'package:fl_clash/ui/macos_style.dart';
import 'package:fl_clash/ui/tj/tj.dart';
import 'package:flutter/widgets.dart';

const proxyGridSpacing = 8.0;

double businessListItemHeight(BuildContext context) => MacOSStyle.of(context)
    ? MacOSMetrics.singleLineRowHeight(context, fallback: 30) +
          globalState.measure.lineHeight(TjText.captionRegular) +
          12
    : 48;

/// The group header of the list layout: the group name over its summary
/// line, inside the header's insets.
double get listHeaderHeight {
  final measure = globalState.measure;
  return 20 +
      measure.lineHeight(proxyGroupNameStyle) +
      2 +
      measure.lineHeight(proxyGroupSummaryStyle) +
      2;
}

/// A group header's name in the list layout.
const TjTextStep proxyGroupNameStyle = TjText.bodyStrong;

/// The line under a group header's name: its availability, or the proxy in
/// use, which share one slot.
const TjTextStep proxyGroupSummaryStyle = TjText.captionRegular;

/// A proxy card's name, on one line in the compact card and two otherwise.
const TjTextStep proxyNameStyle = TjText.rowTitle;

/// A proxy card's protocol line.
const TjTextStep proxyTypeStyle = TjText.footnote;

/// A proxy card's delay, and the size of the bolt that stands in for it.
const TjTextStep proxyDelayStyle = TjText.microStrong;

double getItemHeight(ProxyCardType proxyCardType) {
  final measure = globalState.measure;
  final baseHeight =
      16 +
      measure.lineHeight(proxyNameStyle) * 2 +
      measure.lineHeight(proxyTypeStyle) +
      8 +
      4;
  return switch (proxyCardType) {
    ProxyCardType.loose => baseHeight + measure.lineHeight(proxyDelayStyle) + 6,
    ProxyCardType.standard => baseHeight,
    ProxyCardType.compact => baseHeight - measure.lineHeight(proxyNameStyle),
  };
}

double getRowExtent(ProxyCardType proxyCardType) =>
    getItemHeight(proxyCardType) + proxyGridSpacing;

({int available, int total})? proxySetHealth(
  List<Proxy> proxies,
  Map<String, int?>? delays,
) {
  if (delays == null || !proxies.any((proxy) => delays[proxy.name] != null)) {
    return null;
  }
  return (
    available: proxies.where((proxy) => (delays[proxy.name] ?? 0) > 0).length,
    total: proxies.length,
  );
}

class GroupOffsets {
  const GroupOffsets(this.groups, this.offsets);

  static const empty = GroupOffsets(<Group>[], <double>[]);

  final List<Group> groups;
  final List<double> offsets;

  bool get isEmpty => offsets.isEmpty;

  double offsetOf(String groupName) {
    final index = groups.indexWhere((group) => group.name == groupName);
    if (index < 0 || index >= offsets.length) {
      return 0;
    }
    return offsets[index];
  }
}

double? selectedRowOffset({
  required List<Proxy> proxies,
  required String? selectedProxyName,
  required int columns,
  required double rowExtent,
}) {
  final index = proxies.indexWhere((proxy) => proxy.name == selectedProxyName);
  if (index < 0) {
    return null;
  }
  return (index ~/ columns) * rowExtent;
}

void animateScrollTo(ScrollController controller, double offset) {
  if (!controller.hasClients) {
    return;
  }
  final position = controller.position;
  controller.animateTo(
    offset.clamp(position.minScrollExtent, position.maxScrollExtent),
    duration: const Duration(milliseconds: 300),
    curve: Curves.easeOutCubic,
  );
}
