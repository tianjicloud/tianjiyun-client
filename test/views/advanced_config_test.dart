import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/l10n/l10n.dart';
import 'package:fl_clash/models/models.dart';
import 'package:fl_clash/providers/providers.dart';
import 'package:fl_clash/state.dart';
import 'package:fl_clash/ui/tj/tj.dart';
import 'package:fl_clash/views/config/advanced.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/test_app.dart';
import '../helpers/test_database_providers.dart';
import '../helpers/test_profiles.dart';

const _profile = Profile(
  id: 1,
  type: ProfileType.url,
  label: '天机云',
  url: 'https://sub1.tianjiyun.org/s/acceptance',
  autoUpdateDuration: Duration(days: 1),
);

Future<ProviderContainer> _pump(
  WidgetTester tester, {
  Profile profile = _profile,
  List<Script> scripts = const [],
}) async {
  const size = Size(390, 844);
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  final container = ProviderContainer(
    overrides: [
      profilesProvider.overrideWith(() => TestProfiles([profile])),
      currentProfileProvider.overrideWithValue(profile),
      scriptsProvider.overrideWith(() => TestScripts(scripts)),
    ],
  );
  addTearDown(container.dispose);
  globalState.container = container;
  container.read(viewSizeProvider.notifier).value = size;
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: const TestApp(
        locale: Locale('zh', 'CN'),
        child: BusinessAdvancedConfigView(),
      ),
    ),
  );
  await tester.pump();
  return container;
}

void main() {
  setUpAll(() => AppLocalizations.load(const Locale('zh', 'CN')));

  testWidgets('renders the notice, override group and config group', (
    tester,
  ) async {
    await _pump(tester);
    expect(find.text('这里的改动可能导致无法连接，建议只在客服指导下修改。'), findsOneWidget);
    expect(find.text('覆写'), findsOneWidget);
    expect(find.text('覆写配置'), findsOneWidget);
    expect(find.text('用自己的 YAML 片段覆盖订阅里的设置'), findsOneWidget);
    expect(find.text('编辑覆写内容'), findsOneWidget);
    expect(find.text('脚本'), findsOneWidget);
    expect(find.text('未启用'), findsOneWidget);
    expect(find.text('配置'), findsOneWidget);
    expect(find.text('查看运行时配置'), findsOneWidget);
    expect(find.text('当前实际生效的完整配置（只读）'), findsOneWidget);
    expect(find.text('恢复默认设置'), findsOneWidget);
  });

  testWidgets('names the selected script and reflects script mode', (
    tester,
  ) async {
    final script = Script(id: 7, label: '家庭优化', lastUpdateTime: DateTime(2026));
    await _pump(
      tester,
      profile: _profile.copyWith(extendType: ExtendType.script, scriptId: 7),
      scripts: [script],
    );
    expect(find.text('家庭优化'), findsOneWidget);
    final toggle = tester.widget<TjSwitch>(find.byType(TjSwitch).first);
    expect(toggle.value, isTrue);
  });
}
