import 'dart:async';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:fl_clash/common/context.dart';
import 'package:fl_clash/common/system.dart';
import 'package:fl_clash/core/controller.dart';
import 'package:fl_clash/core/interface.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/features/ip_quality/ippure_sheet.dart';
import 'package:fl_clash/manager/theme_manager.dart';
import 'package:fl_clash/models/models.dart';
import 'package:fl_clash/providers/providers.dart';
import 'package:fl_clash/providers/selection_check.dart';
import 'package:fl_clash/providers/selection_verification.dart';
import 'package:fl_clash/views/proxies/business_lines.dart';
import 'package:fl_clash/widgets/business_navigation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:prism_ui/prism_ui.dart';

import '../helpers/test_app.dart';
import '../helpers/test_profiles.dart';

const _acceptanceDirectory = 'build/_tmp/accept';
const _screenKey = ValueKey('lines-second-batch-capture');
const _runAcceptanceScreenshots = bool.fromEnvironment(
  'RUN_LINES_SECOND_BATCH_SCREENSHOTS',
);
const _probeUrl = 'https://lines.invalid/ping';
const _profileUrl = 'https://sub1.tianjiyun.org/s/lines_second_batch';

var _chineseFontLoaded = false;

class _MockCore extends Mock implements CoreHandlerInterface {}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  _addCase(
    'phone search results',
    size: const Size(390, 844),
    desktop: false,
    dark: true,
    macOS: false,
    scene: _Scene.search,
    filename: 'lines-search-phone.png',
  );
  _addCase(
    'phone search no match',
    size: const Size(390, 844),
    desktop: false,
    dark: false,
    macOS: false,
    scene: _Scene.noMatch,
    filename: 'lines-nomatch-phone.png',
  );
  _addCase(
    'phone exit mismatch notice',
    size: const Size(390, 844),
    desktop: false,
    dark: false,
    macOS: false,
    scene: _Scene.exit,
    filename: 'lines-exit-phone.png',
  );
  _addCase(
    'phone IPPure panel',
    size: const Size(390, 844),
    desktop: false,
    dark: true,
    macOS: false,
    scene: _Scene.ipPure,
    filename: 'lines-ippure-phone.png',
  );
  _addCase(
    'desktop more menu',
    size: const Size(1280, 800),
    desktop: true,
    dark: false,
    macOS: false,
    scene: _Scene.menu,
    filename: 'lines-menu-win.png',
  );
}

enum _Scene { search, noMatch, exit, ipPure, menu }

void _addCase(
  String description, {
  required Size size,
  required bool desktop,
  required bool dark,
  required bool macOS,
  required _Scene scene,
  required String filename,
}) {
  testWidgets(
    description,
    (tester) async {
      await _renderCase(
        tester,
        size: size,
        desktop: desktop,
        dark: dark,
        macOS: macOS,
        scene: scene,
        filename: filename,
      );
    },
    skip: !_runAcceptanceScreenshots,
    timeout: const Timeout(Duration(seconds: 300)),
  );
}

Future<void> _renderCase(
  WidgetTester tester, {
  required Size size,
  required bool desktop,
  required bool dark,
  required bool macOS,
  required _Scene scene,
  required String filename,
}) async {
  await _loadChineseFont(tester);
  await tester.runAsync(
    () => Directory(_acceptanceDirectory).create(recursive: true),
  );
  final samples = _samples();
  final core = _MockCore();
  registerFallbackValue(const OutboundIpParams(timeout: 1));
  when(() => core.outboundIp(any())).thenAnswer(
    (_) async => const OutboundIpResult(
      body:
          '{"ip":"203.0.113.9","asn":17676,"asOrganization":"SoftBank",'
          '"country":"Japan","countryCode":"JP","region":"Tokyo",'
          '"city":"东京","fraudScore":12,"isResidential":true,'
          '"isBroadcast":false}',
    ),
  );
  addTearDown(() => CoreController.resetInstance());
  final container = ProviderContainer(
    overrides: [
      coreHandlerProvider.overrideWithValue(CoreController.scoped(core)),
      tianjiApiEnabledProvider.overrideWithValue(false),
      profilesProvider.overrideWith(() => TestProfiles([_profile])),
      currentProfileIdProvider.overrideWithBuild((_, _) => _profile.id),
      groupsProvider.overrideWithValue(samples.groups),
      currentGroupsStateProvider.overrideWithValue(
        GroupsState(value: samples.groups),
      ),
      selectedProxyNameProvider('家宽').overrideWithValue('JP · 东京家宽 · 04'),
      delayDataSourceProvider.overrideWithBuild(
        (_, _) => {_probeUrl: samples.delays},
      ),
      networkSettingProvider.overrideWithValue(
        const NetworkProps(
          appProxyPresetIds: [],
          appProxyCustomEntries: [
            AppProxyCustomEntry(
              id: 'chatgpt',
              label: 'ChatGPT',
              pattern: 'chatgpt',
            ),
            AppProxyCustomEntry(
              id: 'claude',
              label: 'Claude',
              pattern: 'claude',
            ),
            AppProxyCustomEntry(
              id: 'gemini',
              label: 'Gemini',
              pattern: 'gemini',
            ),
          ],
        ),
      ),
      for (final entry in samples.nodes.entries)
        tianjiNodeProvider(entry.key).overrideWithValue(entry.value),
    ],
  );
  container.read(viewSizeProvider.notifier).value = size;
  system.isDesktopOverride = desktop;
  system.isAndroidOverride = !desktop;
  addTearDown(() {
    system.isDesktopOverride = null;
    system.isAndroidOverride = null;
  });

  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  tester.view
    ..physicalSize = size
    ..devicePixelRatio = 1;

  if (scene == _Scene.exit || scene == _Scene.ipPure) {
    final notifier = container.read(selectionCheckProvider.notifier);
    notifier.egressMismatchCountries = (actual: 'SG', expected: 'JP');
    notifier.state = SelectionVerdict.egressMismatch;
  }

  await tester.pumpWidget(
    RepaintBoundary(
      key: _screenKey,
      child: UncontrolledProviderScope(
        container: container,
        child: Consumer(
          builder: (context, ref, _) {
            final platform = desktop
                ? (macOS ? TargetPlatform.macOS : TargetPlatform.windows)
                : TargetPlatform.android;
            final light = watchAppTheme(
              ref,
              Brightness.light,
            ).copyWith(fontFamily: 'Noto Sans CJK SC', platform: platform);
            final darkTheme = watchAppTheme(
              ref,
              Brightness.dark,
            ).copyWith(fontFamily: 'Noto Sans CJK SC', platform: platform);
            return TestApp(
              locale: const Locale('zh', 'CN'),
              theme: light,
              darkTheme: darkTheme,
              themeMode: dark ? ThemeMode.dark : ThemeMode.light,
              debugShowCheckedModeBanner: false,
              child: _LinesFrame(desktop: desktop),
            );
          },
        ),
      ),
    ),
  );
  await tester.pump(const Duration(milliseconds: 500));
  await tester.pump();

  expect(find.byType(BusinessLinesPage), findsOneWidget);
  final l10n = tester.element(find.byType(BusinessLinesPage)).appLocalizations;

  switch (scene) {
    case _Scene.search:
      await tester.tap(find.byTooltip(l10n.search));
      await tester.pump();
      await tester.enterText(find.byType(TextField), '大阪');
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.text(l10n.businessSearchResultCount(2)), findsOneWidget);
      expect(find.text(l10n.businessSearchFilterHint), findsOneWidget);
    case _Scene.noMatch:
      await tester.tap(find.byTooltip(l10n.search));
      await tester.pump();
      await tester.enterText(find.byType(TextField), '火星');
      FocusManager.instance.primaryFocus?.unfocus();
      await tester.pump(const Duration(milliseconds: 200));
      expect(find.text(l10n.noSearchResults), findsOneWidget);
      expect(find.text(l10n.businessSearchNoMatchHint), findsOneWidget);
    case _Scene.exit:
      expect(find.text(l10n.selectionRecheck), findsOneWidget);
      expect(
        find.text(
          l10n.businessExitMismatchNotice(
            l10n.businessRegionJP,
            l10n.businessRegionSG,
          ),
        ),
        findsOneWidget,
      );
    case _Scene.ipPure:
      final pageContext = tester.element(find.byType(BusinessLinesPage));
      unawaited(
        showNodeIpPureSheet(
          pageContext,
          proxyName: 'JP · 东京家宽 · 04',
          displayName: '东京家宽 · 04',
        ),
      );
      for (var frame = 0; frame < 12; frame++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      expect(find.text('IPPure 纯净度 · 东京家宽 · 04'), findsOneWidget);
      expect(find.text('AS17676 SoftBank'), findsOneWidget);
    case _Scene.menu:
      await tester.tap(find.byTooltip(l10n.more));
      for (var frame = 0; frame < 8; frame++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      expect(find.text(l10n.businessLineLayoutTitle), findsOneWidget);
      final gesture = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await gesture.addPointer(location: Offset.zero);
      addTearDown(gesture.removePointer);
      await gesture.moveTo(
        tester.getCenter(find.text(l10n.businessLineLayoutTitle)),
      );
      await tester.pump(const Duration(milliseconds: 300));
  }

  final boundary = tester.renderObject<RenderRepaintBoundary>(
    find.byKey(_screenKey),
  );
  final image = await boundary.toImage(pixelRatio: 1);
  final png = await tester.runAsync(
    () => image.toByteData(format: ui.ImageByteFormat.png),
  );
  image.dispose();
  if (png == null) throw StateError('Could not encode $filename');
  await tester.runAsync(
    () => File(
      '$_acceptanceDirectory/$filename',
    ).writeAsBytes(png.buffer.asUint8List(), flush: true),
  );
  await tester.pumpWidget(const SizedBox.shrink());
  container.dispose();
}

class _LinesFrame extends StatelessWidget {
  const _LinesFrame({required this.desktop});

  final bool desktop;

  @override
  Widget build(BuildContext context) {
    return Surface(
      color: SurfaceLevel.page.colorOf(context.colorScheme),
      child: desktop
          ? Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(
                  width: 220,
                  child: ColoredBox(color: context.colorScheme.chromeSurface),
                ),
                const Expanded(child: BusinessLinesPage()),
              ],
            )
          : Consumer(
              builder: (context, ref, _) {
                // Mount the real floating dock over the mobile page, as home does.
                final items = ref
                    .watch(currentNavigationItemsStateProvider)
                    .value;
                final selected = items.indexWhere(
                  (item) => item.label == PageLabel.proxies,
                );
                return Stack(
                  children: [
                    const Positioned.fill(child: BusinessLinesPage()),
                    if (selected >= 0)
                      PositionedDirectional(
                        start: 0,
                        end: 0,
                        bottom: 0,
                        child: BusinessNavigationDock(
                          items: items,
                          selectedIndex: selected,
                          onSelected: (_) {},
                        ),
                      ),
                  ],
                );
              },
            ),
    );
  }
}

class _Samples {
  const _Samples({
    required this.groups,
    required this.nodes,
    required this.delays,
  });

  final List<Group> groups;
  final Map<String, TianjiNode> nodes;
  final Map<String, int> delays;
}

final _profile = Profile.normal(
  url: _profileUrl,
).copyWith(label: 'AI 住宅原生 IP · 年付', currentGroupName: '家宽');

List<Proxy> _fill(String prefix, int count) => [
  for (var index = 0; index < count; index++)
    Proxy(name: '$prefix · 线路 $index', type: 'ss'),
];

_Samples _samples() {
  const lines = [
    ('JP', '东京家宽 · 04', 0.5, 'residential', 37),
    ('JP', '东京家宽 · 02', 0.5, 'residential', 41),
    ('HK', '香港家宽 · 01', 1.5, 'residential', 42),
    ('JP', '大阪 01', 1.0, 'datacenter', 58),
    ('SG', '新加坡 01', 1.0, 'datacenter', 159),
    ('TW', '台北家宽', 1.5, 'residential', 188),
    ('US', '洛杉矶住宅', 1.5, 'residential', 342),
    ('US', '圣何塞 02', 1.0, 'datacenter', null),
    ('GB', '伦敦 01', 2.0, 'datacenter', -1),
  ];
  final proxies = [
    for (final (code, name, _, _, _) in lines)
      Proxy(name: '$code · $name', type: 'ss'),
  ];
  const osakaHome = ('JP', '大阪家宽 02', 0.5, 'residential', 64);
  final japan = [
    Proxy(name: '${osakaHome.$1} · ${osakaHome.$2}', type: 'ss'),
    ..._fill('JP', 13),
  ];
  final nodes = {
    for (final (code, name, multiplier, kind, _) in lines)
      '$code · $name': TianjiNode(
        name: '$code · $name',
        countryCode: code,
        multiplier: multiplier,
        expectedExit: EgressExit(kind: kind, countryCode: code),
      ),
    '${osakaHome.$1} · ${osakaHome.$2}': TianjiNode(
      name: '${osakaHome.$1} · ${osakaHome.$2}',
      countryCode: osakaHome.$1,
      multiplier: osakaHome.$3,
      expectedExit: EgressExit(kind: osakaHome.$4, countryCode: osakaHome.$1),
    ),
  };
  final delays = {
    for (final (code, name, _, _, delay) in lines) '$code · $name': ?delay,
    '${osakaHome.$1} · ${osakaHome.$2}': osakaHome.$5,
  };
  return _Samples(
    groups: [
      Group(name: 'AI 专用', type: GroupType.Selector, all: _fill('AI', 12)),
      Group(
        name: '家宽',
        type: GroupType.Selector,
        testUrl: _probeUrl,
        all: proxies,
      ),
      Group(
        name: '日本',
        type: GroupType.Selector,
        testUrl: _probeUrl,
        all: japan,
      ),
      Group(name: '香港', type: GroupType.Selector, all: _fill('HK', 10)),
      Group(name: '美国', type: GroupType.Selector, all: _fill('US', 9)),
      Group(name: '新加坡', type: GroupType.Selector, all: _fill('SG', 6)),
    ],
    nodes: nodes,
    delays: delays,
  );
}

Future<void> _loadChineseFont(WidgetTester tester) async {
  if (_chineseFontLoaded) return;
  if (!Platform.isLinux) {
    throw UnsupportedError('The manual screenshot test expects Linux Noto CJK');
  }
  const fontPath = 'test/manual/assets/NotoSansCJKSC-Acceptance.ttf';
  final fontExists = await tester.runAsync(() => File(fontPath).exists());
  if (fontExists != true) {
    throw StateError('The manual screenshot font fixture is missing');
  }
  final font = await tester.runAsync(() async {
    return File(fontPath).readAsBytes();
  });
  if (font == null) throw StateError('Could not load Noto Sans CJK SC');
  final loader = FontLoader('Noto Sans CJK SC')
    ..addFont(Future<ByteData>.value(ByteData.sublistView(font)));
  await tester.runAsync(loader.load);
  _chineseFontLoaded = true;
}
