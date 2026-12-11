import 'package:fl_clash/core/controller.dart';
import 'package:fl_clash/core/interface.dart';
import 'package:fl_clash/features/ip_quality/ippure_sheet.dart';
import 'package:fl_clash/models/models.dart';
import 'package:fl_clash/providers/core.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../helpers/test_app.dart';

class _MockCore extends Mock implements CoreHandlerInterface {}

const _body = '''
{
  "ip": "203.0.113.9",
  "asn": 17676,
  "asOrganization": "SoftBank",
  "country": "Japan",
  "countryCode": "JP",
  "region": "Tokyo",
  "city": "东京",
  "fraudScore": 12,
  "isResidential": true,
  "isBroadcast": false
}
''';

void main() {
  testWidgets('ippure panel shows every purity row and risk tint', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    registerFallbackValue(const OutboundIpParams(timeout: 1));
    final core = _MockCore();
    when(
      () => core.outboundIp(any()),
    ).thenAnswer((_) async => const OutboundIpResult(body: _body));
    addTearDown(() => CoreController.resetInstance());

    final container = ProviderContainer(
      overrides: [
        coreHandlerProvider.overrideWithValue(CoreController.scoped(core)),
      ],
    );
    addTearDown(container.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: TestApp(
          locale: const Locale('zh', 'CN'),
          child: Builder(
            builder: (context) => GestureDetector(
              onTap: () => showNodeIpPureSheet(
                context,
                proxyName: 'JP · 东京家宽 · 04',
                displayName: '东京家宽 · 04',
              ),
              child: const Text('open'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    for (var frame = 0; frame < 12; frame++) {
      await tester.pump(const Duration(milliseconds: 100));
    }

    expect(find.text('IPPure 纯净度 · 东京家宽 · 04'), findsOneWidget);
    expect(find.byTooltip('关闭'), findsOneWidget);
    expect(find.text('IP 地址'), findsOneWidget);
    expect(find.text('203.0.113.9'), findsOneWidget);
    expect(find.text('复制'), findsOneWidget);
    expect(find.text('区域'), findsOneWidget);
    expect(find.text('日本 · 东京'), findsOneWidget);
    expect(find.text('类型'), findsOneWidget);
    expect(find.text('住宅 · 原生 IP'), findsOneWidget);
    expect(find.text('风险评分'), findsOneWidget);
    expect(find.text('12 · 低风险'), findsOneWidget);
    expect(find.text('ASN'), findsOneWidget);
    expect(find.text('AS17676 SoftBank'), findsOneWidget);
    expect(find.text('重新查询'), findsOneWidget);
    expect(find.text('在 IPPure 查看'), findsOneWidget);
    expect(find.text('确定'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 1));
  });
}
