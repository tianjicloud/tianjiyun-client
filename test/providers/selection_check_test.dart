import 'package:fl_clash/providers/selection_check.dart';
import 'package:fl_clash/providers/selection_verification.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:riverpod/riverpod.dart';

void main() {
  test('selectionCheckProvider stays untouched and does not warn on start', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    expect(container.read(selectionCheckProvider), SelectionVerdict.untouched);
    expect(
      container.read(selectionCheckProvider.notifier).egressMismatchCountries,
      isNull,
    );
  });
}
