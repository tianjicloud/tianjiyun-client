import 'package:fl_clash/views/remote/remote_update_required.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/test_app.dart';

void main() {
  testWidgets('the update page cannot be popped', (tester) async {
    final navigatorKey = GlobalKey<NavigatorState>();
    await tester.pumpWidget(
      ProviderScope(
        child: HostApp(
          navigatorKey: navigatorKey,
          builder: (context, child) => wrapAppScopes(context, child!),
          home: const SizedBox.shrink(),
        ),
      ),
    );
    navigatorKey.currentState!.push(
      HostPageRoute<void>(
        builder: (_) => const RemoteUpdateRequiredPage(message: 'too old'),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('too old'), findsOneWidget);
    expect(find.text('Update required'), findsOneWidget);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    expect(find.text('too old'), findsOneWidget);
    expect(navigatorKey.currentState!.canPop(), isTrue);
  });
}
