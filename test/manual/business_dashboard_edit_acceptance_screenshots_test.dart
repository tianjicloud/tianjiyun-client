import 'dart:io';
import 'dart:ui' as ui;

import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/manager/theme_manager.dart';
import 'package:fl_clash/models/models.dart';
import 'package:fl_clash/providers/providers.dart';
import 'package:fl_clash/state.dart';
import 'package:fl_clash/ui/business_style.dart';
import 'package:fl_clash/ui/icons/icons.dart';
import 'package:fl_clash/ui/tj/tj.dart';
import 'package:fl_clash/views/dashboard/business_dashboard_edit_page.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:prism_ui/prism_ui.dart';

import '../helpers/app_paths.dart';
import '../helpers/test_app.dart';
import 'fidelity_fonts.dart';
import 'fidelity_shell.dart';

const _directory = 'build/_tmp/accept';
const _screenKey = ValueKey('business-dashboard-edit-acceptance');
const _run = bool.fromEnvironment('RUN_HOME_EDIT_ACCEPTANCE_SCREENSHOTS');
var _fontsLoaded = false;

enum _Target { windowsLight, macosDark, phoneLight }

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() async {
    final temp = Directory.systemTemp.createTempSync('home-edit-accept');
    await useAppPaths(temp);
    addTearDown(() => temp.deleteSync(recursive: true));
  });
  for (final target in _Target.values) {
    testWidgets(
      'home edit ${target.name}',
      (tester) => _capture(tester, target),
      skip: !_run,
      timeout: const Timeout(Duration(seconds: 300)),
    );
  }
  testWidgets(
    'home edit handle placement comparison',
    (tester) => _captureHandleComparison(tester),
    skip: !_run,
  );
}

Future<void> _captureHandleComparison(WidgetTester tester) async {
  await _loadFonts(tester);
  debugDisableShadows = false;
  await tester.runAsync(() => Directory(_directory).create(recursive: true));
  tester.view
    ..physicalSize = const Size(1280, 800)
    ..devicePixelRatio = 1;
  debugDefaultTargetPlatformOverride = TargetPlatform.windows;
  try {
    await tester.pumpWidget(
      RepaintBoundary(
        key: _screenKey,
        child: TestApp(
          locale: const Locale('zh', 'CN'),
          wrapInProviderScope: true,
          theme: ThemeData(fontFamily: 'Noto Sans CJK SC'),
          darkTheme: ThemeData(fontFamily: 'Noto Sans CJK SC'),
          themeMode: ThemeMode.light,
          debugShowCheckedModeBanner: false,
          child: const _HandleComparison(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final boundary = tester.renderObject<RenderRepaintBoundary>(
      find.byKey(_screenKey),
    );
    final image = await boundary.toImage(pixelRatio: 1);
    final png = await tester.runAsync(
      () => image.toByteData(format: ui.ImageByteFormat.png),
    );
    image.dispose();
    if (png == null) throw StateError('Could not encode handle comparison');
    await tester.runAsync(
      () => File(
        '$_directory/home-edit-handle-comparison.png',
      ).writeAsBytes(png.buffer.asUint8List(), flush: true),
    );
    await tester.pumpWidget(const SizedBox.shrink());
  } finally {
    debugDefaultTargetPlatformOverride = null;
    debugDisableShadows = true;
    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  }
}

class _HandleComparison extends StatelessWidget {
  const _HandleComparison();

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: SurfaceLevel.page.colorOf(context.colorScheme),
    child: const Center(
      child: SizedBox(
        width: 1120,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 24,
          children: [
            Expanded(child: _HandleOption(leftHandle: true)),
            Expanded(child: _HandleOption(leftHandle: false)),
          ],
        ),
      ),
    ),
  );
}

class _HandleOption extends StatelessWidget {
  const _HandleOption({required this.leftHandle});

  final bool leftHandle;

  @override
  Widget build(BuildContext context) {
    final title = leftHandle ? '方案 A · 左侧把手' : '方案 B · 右侧把手';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(title, style: TjText.title2(context)),
        const SizedBox(height: 16),
        for (final section in const [
          ('固定在顶部', ['状态', '出站模式']),
          ('首页显示', ['订阅与流量', '常用线路']),
          ('可添加', ['AI 可用性']),
        ]) ...[
          Padding(
            padding: const EdgeInsets.only(left: 16, bottom: 6),
            child: Text(section.$1, style: TjText.captionRegular(context)),
          ),
          DecoratedBox(
            decoration: ShapeDecoration(
              color: SurfaceLevel.card.colorOf(context.colorScheme),
              shape: AppShape.all(20),
            ),
            child: Column(
              children: [
                for (final (index, label) in section.$2.indexed)
                  _HandleOptionRow(
                    label: label,
                    glyph: _glyphForLabel(label),
                    leftHandle: leftHandle && section.$1 == '首页显示',
                    shown: section.$1 == '首页显示',
                    fixed: section.$1 == '固定在顶部',
                    addable: section.$1 == '可添加',
                    divider: index < section.$2.length - 1,
                  ),
              ],
            ),
          ),
          const SizedBox(height: 16),
        ],
      ],
    );
  }

  Glyph _glyphForLabel(String label) => switch (label) {
    '状态' => AppGlyphs.status,
    '出站模式' => AppGlyphs.split,
    '订阅与流量' => AppGlyphs.profiles,
    '常用线路' => AppGlyphs.shuffle,
    _ => AppGlyphs.verified,
  };
}

class _HandleOptionRow extends StatelessWidget {
  const _HandleOptionRow({
    required this.label,
    required this.glyph,
    required this.leftHandle,
    required this.shown,
    required this.fixed,
    required this.addable,
    required this.divider,
  });

  final String label;
  final Glyph glyph;
  final bool leftHandle;
  final bool shown;
  final bool fixed;
  final bool addable;
  final bool divider;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;
    final handle = GlyphIcon(
      AppGlyphs.grip,
      size: 18,
      color: scheme.onSurfaceVariant,
    );
    final icon = SizedBox.square(
      dimension: 30,
      child: DecoratedBox(
        decoration: ShapeDecoration(
          color: SurfaceLevel.inset.colorOf(scheme),
          shape: AppShape.all(9),
        ),
        child: Center(
          child: GlyphIcon(glyph, size: 17, color: scheme.onSurfaceVariant),
        ),
      ),
    );
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          child: Row(
            spacing: 12,
            children: [
              if (leftHandle && shown) handle,
              icon,
              Expanded(child: Text(label, style: TjText.rowTitle(context))),
              if (fixed)
                Text(
                  context.appLocalizations.docked,
                  style: TjText.captionRegular(context),
                ),
              if (shown && !leftHandle) ...[
                handle,
                const _HandleAction(glyph: AppGlyphs.close),
              ],
              if (shown && leftHandle)
                const _HandleAction(glyph: AppGlyphs.close),
              if (addable)
                _HandleAction(
                  glyph: AppGlyphs.add,
                  fill: accentSoftOf(scheme),
                  color: accentInkOf(scheme),
                ),
            ],
          ),
        ),
        if (divider)
          Padding(
            padding: const EdgeInsetsDirectional.only(start: 16),
            child: SizedBox(
              height: 0.5,
              child: ColoredBox(color: scheme.outlineVariant),
            ),
          ),
      ],
    );
  }
}

class _HandleAction extends StatelessWidget {
  const _HandleAction({required this.glyph, this.fill, this.color});

  final Glyph glyph;
  final Color? fill;
  final Color? color;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: 28,
    child: DecoratedBox(
      decoration: ShapeDecoration(
        color: fill ?? SurfaceLevel.inset.colorOf(context.colorScheme),
        shape: AppShape.full,
      ),
      child: Center(
        child: GlyphIcon(
          glyph,
          size: 14,
          color: color ?? context.colorScheme.onSurfaceVariant,
        ),
      ),
    ),
  );
}

Future<void> _capture(WidgetTester tester, _Target target) async {
  final phone = target == _Target.phoneLight;
  final macOS = target == _Target.macosDark;
  final size = phone ? const Size(390, 844) : const Size(1280, 800);
  await _loadFonts(tester);
  debugDisableShadows = false;
  await tester.runAsync(() => Directory(_directory).create(recursive: true));
  tester.view
    ..physicalSize = size
    ..devicePixelRatio = 1;
  final platform = phone
      ? TargetPlatform.android
      : macOS
      ? TargetPlatform.macOS
      : TargetPlatform.windows;
  debugDefaultTargetPlatformOverride = platform;
  system.isDesktopOverride = !phone;
  system.isAndroidOverride = phone;
  system.isWindowsOverride = !phone && !macOS;
  system.isMacOSOverride = macOS;
  try {
    final container = ProviderContainer(
      overrides: [
        themeSettingProvider.overrideWithBuild((_, _) => defaultThemeProps),
      ],
    );
    addTearDown(container.dispose);
    container.listen(themeSettingProvider, (_, _) {});
    globalState.container = container;
    container.read(viewSizeProvider.notifier).value = size;
    await tester.pumpWidget(
      RepaintBoundary(
        key: _screenKey,
        child: UncontrolledProviderScope(
          container: container,
          child: Consumer(
            builder: (_, ref, _) => TestApp(
              locale: const Locale('zh', 'CN'),
              theme: watchAppTheme(
                ref,
                Brightness.light,
              ).copyWith(fontFamily: 'Noto Sans CJK SC'),
              darkTheme: watchAppTheme(
                ref,
                Brightness.dark,
              ).copyWith(fontFamily: 'Noto Sans CJK SC'),
              themeMode: macOS ? ThemeMode.dark : ThemeMode.light,
              debugShowCheckedModeBanner: false,
              homeBuilder: (child) => phone
                  ? child
                  : fidelityDesktopShell(
                      macOS: macOS,
                      selected: PageLabel.dashboard,
                      child: child,
                    ),
              child: const BusinessDashboardEditPage(),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final boundary = tester.renderObject<RenderRepaintBoundary>(
      find.byKey(_screenKey),
    );
    final image = await boundary.toImage(pixelRatio: 1);
    final png = await tester.runAsync(
      () => image.toByteData(format: ui.ImageByteFormat.png),
    );
    image.dispose();
    if (png == null) throw StateError('Could not encode ${target.name}');
    final filename = switch (target) {
      _Target.windowsLight => 'home-edit-windows-light.png',
      _Target.macosDark => 'home-edit-macos-dark.png',
      _Target.phoneLight => 'home-edit-phone-light.png',
    };
    await tester.runAsync(
      () => File(
        '$_directory/$filename',
      ).writeAsBytes(png.buffer.asUint8List(), flush: true),
    );
    await tester.pumpWidget(const SizedBox.shrink());
  } finally {
    debugDefaultTargetPlatformOverride = null;
    system.isDesktopOverride = null;
    system.isAndroidOverride = null;
    system.isWindowsOverride = null;
    system.isMacOSOverride = null;
    debugDisableShadows = true;
    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  }
}

Future<void> _loadFonts(WidgetTester tester) async {
  if (_fontsLoaded) return;
  await loadFidelityFonts(tester);
  _fontsLoaded = true;
}
