import 'package:fl_clash/ui/tj/tj_empty.dart';
import 'package:flutter/widgets.dart';
import 'package:prism_ui/prism_ui.dart' as prism;

/// prism's switcher with its search "no results", drawn at 17/600 out of a
/// theme's reach, handed over as a [TjNullStatus] (16/600 and 13).
class NullStatusSwitcher extends StatelessWidget {
  final bool isLoading;
  final bool isEmpty;
  final bool isSearching;

  final Widget? loadingStatus;
  final prism.NullStatus? nullStatus;
  final Widget child;

  final bool holdsArrival;

  const NullStatusSwitcher({
    super.key,
    this.isLoading = false,
    this.isEmpty = false,
    this.isSearching = false,
    this.holdsArrival = true,
    this.loadingStatus,
    this.nullStatus,
    required this.child,
  }) : assert(!isEmpty || nullStatus != null);

  @override
  Widget build(BuildContext context) {
    final noResults = isEmpty && isSearching;
    return prism.NullStatusSwitcher(
      isLoading: isLoading,
      isEmpty: isEmpty,
      isSearching: false,
      holdsArrival: holdsArrival,
      loadingStatus: loadingStatus,
      nullStatus: noResults
          ? TjNullStatus(
              key: const ValueKey('null-status-no-results'),
              label: prism.UiLocalizations.of(context).noSearchResults,
              illustration: prism.Illustration.search,
            )
          : nullStatus,
      child: child,
    );
  }
}
