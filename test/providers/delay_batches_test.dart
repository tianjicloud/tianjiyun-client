import 'package:fl_clash/models/models.dart';
import 'package:fl_clash/providers/providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('counts a repeated identical delay batch as a new measurement', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    final sub = container.listen(delayDataSourceProvider, (_, _) {});
    addTearDown(sub.close);
    final source = container.read(delayDataSourceProvider.notifier);
    const failed = [
      Delay(name: 'A', value: -1, url: 'u'),
      Delay(name: 'B', value: -1, url: 'u'),
    ];

    source.setDelays(failed);
    final firstMap = container.read(delayDataSourceProvider);
    source.setDelays(failed);

    expect(source.resultBatches, 2);
    // The map itself does not change, which is why the monitor cannot rely
    // on its identity to tell two tests apart.
    expect(
      identical(container.read(delayDataSourceProvider), firstMap),
      isTrue,
    );
    source.setDelays(const []);
    expect(source.resultBatches, 2);
  });
}
