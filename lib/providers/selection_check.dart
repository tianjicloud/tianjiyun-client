import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'selection_verification.dart';
import 'state.dart';

class ManualSelectionPending extends Notifier<Map<String, int>> {
  @override
  Map<String, int> build() {
    ref.watch(
      currentProfileProvider.select((profile) => (profile?.id, profile?.url)),
    );
    return const {};
  }

  void begin(String group, int sequence) => state = {...state, group: sequence};

  void finish(int? sequence) {
    if (state.containsValue(sequence)) {
      state = Map.of(state)..removeWhere((_, value) => value == sequence);
    }
  }
}

final manualSelectionPendingProvider =
    NotifierProvider<ManualSelectionPending, Map<String, int>>(
      ManualSelectionPending.new,
    );

class ResidentialSelectionRejection extends Notifier<bool> {
  @override
  bool build() {
    ref.watch(
      currentProfileProvider.select(
        (profile) =>
            (profile?.id, profile?.url, profile?.overrides.residentialExit),
      ),
    );
    return false;
  }

  void reject() => state = true;
}

final residentialSelectionRejectionProvider =
    NotifierProvider<ResidentialSelectionRejection, bool>(
      ResidentialSelectionRejection.new,
    );

class SelectionCheck extends Notifier<SelectionVerdict> {
  ({String actual, String expected})? egressMismatchCountries;

  @override
  SelectionVerdict build() {
    egressMismatchCountries = null;
    return SelectionVerdict.untouched;
  }
}

final selectionCheckProvider =
    NotifierProvider<SelectionCheck, SelectionVerdict>(SelectionCheck.new);
