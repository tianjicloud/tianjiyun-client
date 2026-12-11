import 'dart:io';
import 'dart:ui' as ui;

import 'package:fl_clash/common/app_update.dart';
import 'package:fl_clash/common/service_probe.dart';
import 'package:fl_clash/common/system.dart';
import 'package:fl_clash/core/health/log_records.dart';
import 'package:fl_clash/core/health/log_uploader.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/manager/theme_manager.dart';
import 'package:fl_clash/models/models.dart';
import 'package:fl_clash/providers/outbound_ip.dart';
import 'package:fl_clash/providers/providers.dart';
import 'package:fl_clash/providers/routed_probe.dart';
import 'package:fl_clash/providers/selection_check.dart';
import 'package:fl_clash/providers/selection_verification.dart';
import 'package:fl_clash/providers/service_status.dart';
import 'package:fl_clash/state.dart';
import 'package:fl_clash/ui/ui.dart' hide SelectionCheck;
import 'package:fl_clash/views/diagnostics.dart';
import 'package:fl_clash/views/log_records.dart';
import 'package:fl_clash/views/log_upload.dart';
import 'package:fl_clash/views/remote/remote_update_required.dart';
import 'package:fl_clash/widgets/update_release_dialog.dart';
import 'package:fl_clash/widgets/vpn_authorization_sheet.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart' show Override;
import 'package:package_info_plus/package_info_plus.dart';

import '../helpers/test_app.dart';

const _acceptanceDirectory = 'build/_tmp/accept';
const _screenKey = ValueKey('dialogs-help-acceptance-capture');
const _runAcceptanceScreenshots = bool.fromEnvironment(
  'RUN_DIALOGS_HELP_ACCEPTANCE_SCREENSHOTS',
);
const _stamp = RouteStamp(
  coreEpoch: 2,
  routeVersion: 5,
  hostEpoch: 3,
  proxied: true,
);
const _previewTag = 'v0.9.104-preview.2026121101';

const _payload =
    '{"schemaVersion":2,"versions":[{"version":"0.9.104",'
    '"tag":"v0.9.104-preview.2026121101","date":"2026-12-11","prerelease":true,'
    '"groups":[{"type":"feat","entries":[{"id":"a","text":'
    '"外观与个性化全新改版，支持主题套装"},{"id":"b","text":'
    '"深浅色可跟随日出日落"}]},{"type":"fix","entries":[{"id":"c","text":'
    '"线路页测速图标大小"},{"id":"d","text":"启动画面过渡更顺滑"}]}]}]}';

const _releaseBody =
    '<!-- flclash:changelog:begin -->\n\n'
    '<!-- flclash:changelog:end -->\n'
    '<!-- flclash:changelog:json\n$_payload\n-->\n';

var _chineseFontLoaded = false;

void _noop() {}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() {
    resolveSelfUpdateSuffix = () => 'android-arm64-v8a.apk';
    globalState.packageInfo = PackageInfo(
      appName: 'FlClash',
      packageName: 'com.follow.clash',
      version: '0.9.103',
      buildNumber: '1',
    );
  });

  tearDownAll(() {
    resolveSelfUpdateSuffix = () => null;
  });

  _addCase(
    'update found',
    size: const Size(390, 844),
    dark: false,
    desktop: false,
    filename: 'update-found.png',
    content: (context) => _dialogLayer(
      context,
      const UpdateReleaseDialog(
        tag: _previewTag,
        body: _releaseBody,
        noLongerRemind: true,
      ),
    ),
  );
  _addCase(
    'update downloading',
    size: const Size(390, 844),
    dark: true,
    desktop: false,
    filename: 'update-downloading.png',
    extraOverrides: [
      updateDownloadStateProvider.overrideWithValue(
        const UpdateDownloading(
          _previewTag,
          received: 31 * 1024 * 1024,
          total: 50 * 1024 * 1024,
        ),
      ),
    ],
    content: (context) => _dialogLayer(
      context,
      const UpdateReleaseDialog(tag: _previewTag, body: _releaseBody),
    ),
  );
  _addCase(
    'update forced',
    size: const Size(390, 844),
    dark: false,
    desktop: false,
    filename: 'update-forced.png',
    content: (context) => const RemoteUpdateRequiredPage(),
  );
  _addCase(
    'vpn authorization',
    size: const Size(390, 844),
    dark: true,
    desktop: false,
    filename: 'vpn-auth.png',
    content: (context) => Stack(
      fit: StackFit.expand,
      children: [
        ColoredBox(color: SurfaceLevel.page.colorOf(context.colorScheme)),
        ColoredBox(color: context.colorScheme.alertScrim),
        const Align(
          alignment: Alignment.bottomCenter,
          child: VpnAuthorizationSheet(),
        ),
      ],
    ),
  );
  _addCase(
    'update ready desktop',
    size: const Size(1280, 800),
    dark: false,
    desktop: true,
    filename: 'update-ready-desktop.png',
    extraOverrides: [
      updateDownloadStateProvider.overrideWithValue(
        const UpdateReady(_previewTag, '/tmp/update.apk'),
      ),
    ],
    content: (context) =>
        _dialogLayer(context, const UpdateReleaseDialog(tag: _previewTag)),
  );
  _addCase(
    'diagnostics running',
    size: const Size(390, 844),
    dark: false,
    desktop: false,
    filename: 'diag-running.png',
    extraOverrides: [..._diagnosticOverrides(running: true)],
    content: (context) => const DiagnosticsView(),
  );
  _addCase(
    'diagnostics result',
    size: const Size(390, 844),
    dark: true,
    desktop: false,
    filename: 'diag-result.png',
    extraOverrides: [..._diagnosticOverrides(running: false)],
    content: (context) => const DiagnosticsView(),
  );
  _addCase(
    'log records',
    size: const Size(390, 844),
    dark: false,
    desktop: false,
    filename: 'log-records.png',
    extraOverrides: [_logRecordsOverride()],
    content: (context) => const LogRecordsView(),
  );
  _addCase(
    'log upload',
    size: const Size(390, 844),
    dark: true,
    desktop: false,
    filename: 'log-upload.png',
    extraOverrides: [_logRecordsOverride()],
    content: (context) => Stack(
      fit: StackFit.expand,
      children: [
        const LogRecordsView(),
        ColoredBox(color: context.colorScheme.alertScrim),
        Consumer(
          builder: (context, ref, _) => LogUploadDialog(
            ref: ref,
            kind: LogUploadKind.user,
            requestId: null,
          ),
        ),
      ],
    ),
  );
  _addCase(
    'log done',
    size: const Size(390, 844),
    dark: false,
    desktop: false,
    filename: 'log-done.png',
    extraOverrides: [_logRecordsOverride()],
    content: (context) => Stack(
      fit: StackFit.expand,
      children: [
        const LogRecordsView(),
        ColoredBox(color: context.colorScheme.alertScrim),
        const LogUploadDoneDialog(
          code: 'TJ-7K3M-Q9',
          onCopy: _noop,
          onContact: _noop,
        ),
      ],
    ),
  );
}

List<Override> _diagnosticOverrides({required bool running}) => [
  currentProfileProvider.overrideWithValue(
    const Profile(
      id: 1,
      label: 'AI 住宅原生 IP · 年付',
      autoUpdateDuration: const Duration(days: 1),
    ),
  ),
  isStartProvider.overrideWithValue(true),
  suspendProvider.overrideWithValue(false),
  coreStatusProvider.overrideWithValue(CoreStatus.connected),
  globalIpv6Provider.overrideWith((ref) async => null),
  routeTrackerProvider.overrideWith(_FreshRouteTracker.new),
  serviceStatusProvider.overrideWith(
    running ? _RunningServices.new : _ResultServices.new,
  ),
  outboundIpProbeProvider.overrideWith(
    running ? _RunningOutbound.new : _PassedOutbound.new,
  ),
  selectionCheckProvider.overrideWith(
    running ? _ConsistentSelection.new : _FailedSelection.new,
  ),
];

Override _logRecordsOverride() => logRecordsProvider.overrideWith(
  (ref) async => LogRecordsData(
    items: [
      LogRecord(
        code: 'TJ-7K3M-Q9',
        platform: 'Android',
        appVersion: '0.9.104',
        note: '线路页测速没反应',
        receivedAt: DateTime.now().subtract(const Duration(hours: 2)),
      ),
      LogRecord(
        code: 'TJ-2D8P-LX',
        platform: 'Android',
        appVersion: '0.9.103',
        receivedAt: DateTime(2026, 12, 9, 11, 2),
      ),
      LogRecord(
        code: 'TJ-9WQ4-HC',
        platform: 'Windows',
        appVersion: '0.9.101',
        note: '打不开 ChatGPT',
        receivedAt: DateTime(2026, 12, 2, 18, 30),
      ),
    ],
    remoteFailed: false,
  ),
);

Widget _dialogLayer(BuildContext context, Widget dialog) => Stack(
  fit: StackFit.expand,
  children: [
    ColoredBox(color: SurfaceLevel.page.colorOf(context.colorScheme)),
    ColoredBox(color: context.colorScheme.alertScrim),
    dialog,
  ],
);

class _ConsistentSelection extends SelectionCheck {
  @override
  SelectionVerdict build() => SelectionVerdict.consistent;
}

class _FailedSelection extends SelectionCheck {
  @override
  SelectionVerdict build() => SelectionVerdict.failed;
}

class _FreshRouteTracker extends RouteTracker {
  @override
  RouteState build() => const RouteState(
    coreEpoch: 2,
    routeVersion: 5,
    hostEpoch: 3,
    proxied: true,
    synced: true,
    live: true,
  );
}

class _RunningServices extends ServiceStatus {
  @override
  RoutedProbeState<ServiceTarget, ServiceCheck> build() =>
      const RoutedProbeState({
        ServiceTarget.chatgpt: ProbeEntry(phase: ProbePhase.probing),
        ServiceTarget.claude: ProbeEntry(phase: ProbePhase.probing),
        ServiceTarget.gemini: ProbeEntry(phase: ProbePhase.probing),
      });

  @override
  void watch(ServiceTarget target) {}

  @override
  void unwatch(ServiceTarget target) {}
}

class _ResultServices extends ServiceStatus {
  @override
  RoutedProbeState<ServiceTarget, ServiceCheck> build() =>
      const RoutedProbeState({
        ServiceTarget.chatgpt: ProbeEntry(
          phase: ProbePhase.fresh,
          value: ServiceCheck(ServiceProbeStatus.available),
          stamp: _stamp,
        ),
        ServiceTarget.claude: ProbeEntry(
          phase: ProbePhase.fresh,
          value: ServiceCheck(ServiceProbeStatus.available),
          stamp: _stamp,
        ),
        ServiceTarget.gemini: ProbeEntry(
          phase: ProbePhase.failed,
          stamp: _stamp,
        ),
      });

  @override
  void watch(ServiceTarget target) {}

  @override
  void unwatch(ServiceTarget target) {}
}

class _RunningOutbound extends OutboundIpProbe {
  @override
  RoutedProbeState<String, IpInfo> build() => const RoutedProbeState({
    routedOutbound: ProbeEntry(phase: ProbePhase.probing),
  });

  @override
  void watch(String target) {}

  @override
  void unwatch(String target) {}

  @override
  void refresh(Iterable<String> targets) {}
}

class _PassedOutbound extends OutboundIpProbe {
  @override
  RoutedProbeState<String, IpInfo> build() => const RoutedProbeState({
    routedOutbound: ProbeEntry(
      phase: ProbePhase.fresh,
      value: IpInfo(ip: '60.66.1.43'),
      stamp: _stamp,
    ),
  });

  @override
  void watch(String target) {}

  @override
  void unwatch(String target) {}

  @override
  void refresh(Iterable<String> targets) {}
}

void _addCase(
  String description, {
  required Size size,
  required bool dark,
  required bool desktop,
  required String filename,
  required Widget Function(BuildContext context) content,
  List<Override> extraOverrides = const [],
}) {
  testWidgets(description, (tester) async {
    await _renderCase(
      tester,
      size: size,
      dark: dark,
      desktop: desktop,
      filename: filename,
      content: content,
      extraOverrides: extraOverrides,
    );
  }, skip: !_runAcceptanceScreenshots);
}

Future<void> _renderCase(
  WidgetTester tester, {
  required Size size,
  required bool dark,
  required bool desktop,
  required String filename,
  required Widget Function(BuildContext context) content,
  required List<Override> extraOverrides,
}) async {
  await _loadChineseFont(tester);
  // Automated tests paint BoxShadow without its blur by default, which turns
  // the dialog's one soft shadow into what reads as a second card.
  debugDisableShadows = false;
  final container = ProviderContainer(overrides: extraOverrides);
  addTearDown(container.dispose);
  globalState.container = container;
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
  await tester.runAsync(
    () => Directory(_acceptanceDirectory).create(recursive: true),
  );

  await tester.pumpWidget(
    RepaintBoundary(
      key: _screenKey,
      child: UncontrolledProviderScope(
        container: container,
        child: Consumer(
          builder: (context, ref, _) => TestApp(
            locale: const Locale('zh', 'CN'),
            theme: watchAppTheme(
              ref,
              Brightness.light,
            ).copyWith(fontFamily: 'Noto Sans CJK SC'),
            darkTheme: watchAppTheme(
              ref,
              Brightness.dark,
            ).copyWith(fontFamily: 'Noto Sans CJK SC'),
            themeMode: dark ? ThemeMode.dark : ThemeMode.light,
            debugShowCheckedModeBanner: false,
            child: Builder(builder: content),
          ),
        ),
      ),
    ),
  );
  await tester.pump(const Duration(milliseconds: 300));
  await tester.pump();

  if (filename.startsWith('vpn-auth') || filename.startsWith('log-upload')) {
    await tester.tapAt(tester.getCenter(find.byKey(_screenKey)));
    await tester.pump(const Duration(milliseconds: 450));
    await tester.pump();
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
  debugDisableShadows = true;
  await tester.pumpWidget(const SizedBox.shrink());
}

Future<void> _loadChineseFont(WidgetTester tester) async {
  if (_chineseFontLoaded) return;
  const fontPath = 'test/manual/assets/NotoSansCJKSC-Acceptance.ttf';
  final font = await tester.runAsync(() => File(fontPath).readAsBytes());
  if (font == null) {
    throw StateError('The manual screenshot font fixture is missing');
  }
  final loader = FontLoader('Noto Sans CJK SC')
    ..addFont(Future<ByteData>.value(ByteData.sublistView(font)));
  await tester.runAsync(loader.load);
  _chineseFontLoaded = true;
}
