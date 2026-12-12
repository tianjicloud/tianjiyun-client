import 'package:fl_clash/common/service_probe.dart';
import 'package:fl_clash/common/system.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/models/models.dart';
import 'package:fl_clash/providers/outbound_ip.dart';
import 'package:fl_clash/providers/providers.dart';
import 'package:fl_clash/providers/routed_probe.dart';
import 'package:fl_clash/providers/service_status.dart';
import 'package:fl_clash/state.dart';
import 'package:fl_clash/ui/tj/tj.dart';
import 'package:fl_clash/views/diagnostics.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:prism_ui/prism_ui.dart' show ThemeData, ViewScope;

import '../helpers/test_app.dart';
import '../helpers/test_profiles.dart';

class _RecordingSystemAction extends SystemAction {
  final calls = <DesktopTakeover>[];

  @override
  void setTakeover(DesktopTakeover value) => calls.add(value);
}

class _MutableServices extends ServiceStatus {
  @override
  RoutedProbeState<ServiceTarget, ServiceCheck> build() =>
      const RoutedProbeState();

  @override
  void watch(ServiceTarget target) {}

  @override
  void unwatch(ServiceTarget target) {}

  void setPhase(ServiceTarget target, ProbePhase phase) {
    state = RoutedProbeState({
      ...state.entries,
      target: ProbeEntry(
        phase: phase,
        value: phase == ProbePhase.fresh
            ? const ServiceCheck(ServiceProbeStatus.available, delay: 85)
            : null,
      ),
    });
  }
}

class _MutableOutbound extends OutboundIpProbe {
  @override
  RoutedProbeState<String, IpInfo> build() => const RoutedProbeState();

  @override
  void watch(String target) {}

  @override
  void unwatch(String target) {}

  @override
  void refresh(Iterable<String> targets) {}

  void setPhase(ProbePhase phase) {
    state = RoutedProbeState({
      ...state.entries,
      routedOutbound: ProbeEntry(
        phase: phase,
        value: phase == ProbePhase.fresh ? const IpInfo(ip: '192.0.2.1') : null,
      ),
    });
  }
}

void main() {
  for (final size in [const Size(1280, 800), const Size(1600, 1000)]) {
    testWidgets('desktop diagnostic content and action align at $size', (
      tester,
    ) async {
      tester.view
        ..physicalSize = size
        ..devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final oldDesktop = system.isDesktopOverride;
      final oldAndroid = system.isAndroidOverride;
      system.isDesktopOverride = true;
      system.isAndroidOverride = false;
      addTearDown(() {
        system.isDesktopOverride = oldDesktop;
        system.isAndroidOverride = oldAndroid;
      });
      final container = ProviderContainer(
        overrides: [profilesProvider.overrideWith(TestProfiles.new)],
      );
      addTearDown(container.dispose);
      container.read(viewSizeProvider.notifier).value = size;
      globalState.container = container;
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: TestApp(
            theme: ThemeData(platform: TargetPlatform.windows),
            homeBuilder: (child) =>
                ViewScope(size: size, isMobile: false, child: child),
            child: const DiagnosticsView(desktopCrumb: '账户'),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final summary = tester.getRect(
        find.byKey(const ValueKey('diagnostics-summary')),
      );
      final card = tester.getRect(
        find.byKey(const ValueKey('diagnostics-checks-card')),
      );
      final action = tester.getRect(
        find.byKey(const ValueKey('diagnosticsRunButtonLabel')),
      );
      final back = tester.getRect(find.byType(TjDesktopBackChevron));
      expect(summary.left, 32);
      expect(card.left, summary.left);
      expect(action.left, card.left);
      expect(action.width, card.width);
      expect(back.left, card.left);
      expect(card.width, TjSpace.contentMaxWidth);
      expect(tester.takeException(), isNull);
    });
  }

  test(
    'IPv6 diagnostic distinguishes missing network, takeover and proxy-only',
    () {
      expect(
        ipv6DiagnosticResult(hasGlobalAddress: false, tunActive: false),
        DiagnosticResult.passed,
      );
      expect(
        ipv6DiagnosticResult(hasGlobalAddress: true, tunActive: true),
        DiagnosticResult.passed,
      );
      expect(
        ipv6DiagnosticResult(hasGlobalAddress: true, tunActive: false),
        DiagnosticResult.failed,
      );
      expect(
        ipv6DiagnosticResult(hasGlobalAddress: null, tunActive: false),
        DiagnosticResult.unverified,
      );
    },
  );

  test('Android judges IPv6 takeover by the VPN, never by tun.enable', () {
    bool android({
      bool running = true,
      bool vpnEnabled = true,
      bool vpnIpv6 = true,
    }) => ipv6TakenOver(
      android: true,
      running: running,
      safeMode: false,
      vpnEnabled: vpnEnabled,
      vpnIpv6: vpnIpv6,
      tunConfigured: false,
      tunAuthorized: false,
      tunStartFailed: false,
    );

    expect(android(), isTrue);
    expect(
      ipv6DiagnosticResult(hasGlobalAddress: true, tunActive: android()),
      DiagnosticResult.passed,
    );
    expect(android(vpnIpv6: false), isFalse);
    expect(
      ipv6DiagnosticResult(
        hasGlobalAddress: true,
        tunActive: android(vpnIpv6: false),
      ),
      DiagnosticResult.failed,
    );
    expect(android(vpnEnabled: false), isFalse);
    expect(android(running: false), isFalse);
  });

  test(
    'desktop IPv6 takeover needs an authorized, started virtual adapter',
    () {
      bool desktop({
        bool tunConfigured = true,
        bool tunAuthorized = true,
        bool tunStartFailed = false,
      }) => ipv6TakenOver(
        android: false,
        running: true,
        safeMode: false,
        vpnEnabled: false,
        vpnIpv6: false,
        tunConfigured: tunConfigured,
        tunAuthorized: tunAuthorized,
        tunStartFailed: tunStartFailed,
      );

      expect(desktop(), isTrue);
      expect(desktop(tunConfigured: false), isFalse);
      expect(desktop(tunAuthorized: false), isFalse);
      expect(desktop(tunStartFailed: true), isFalse);
    },
  );

  const route = RouteState(
    coreEpoch: 2,
    routeVersion: 5,
    hostEpoch: 3,
    proxied: true,
    synced: true,
    live: true,
  );
  const freshStamp = RouteStamp(
    coreEpoch: 2,
    routeVersion: 5,
    hostEpoch: 3,
    proxied: true,
  );

  test('a cached success is unverified while stopped', () {
    const entry = ProbeEntry<ServiceCheck>(
      phase: ProbePhase.fresh,
      value: ServiceCheck(ServiceProbeStatus.available),
      stamp: freshStamp,
    );

    expect(
      serviceDiagnosticResult(active: false, entry: entry, route: route),
      DiagnosticResult.unverified,
    );
  });

  test('a success from an old route epoch is unverified', () {
    const entry = ProbeEntry<ServiceCheck>(
      phase: ProbePhase.fresh,
      value: ServiceCheck(ServiceProbeStatus.available),
      stamp: RouteStamp(
        coreEpoch: 1,
        routeVersion: 5,
        hostEpoch: 3,
        proxied: true,
      ),
    );

    expect(
      serviceDiagnosticResult(active: true, entry: entry, route: route),
      DiagnosticResult.unverified,
    );
  });

  test('a fresh timeout is a failed check', () {
    const entry = ProbeEntry<ServiceCheck>(
      phase: ProbePhase.fresh,
      value: ServiceCheck(ServiceProbeStatus.timeout),
      stamp: freshStamp,
    );

    expect(
      serviceDiagnosticResult(active: true, entry: entry, route: route),
      DiagnosticResult.failed,
    );
  });

  test('an active failed probe is reported as failed', () {
    const entry = ProbeEntry<ServiceCheck>(phase: ProbePhase.failed);

    expect(
      serviceDiagnosticResult(active: true, entry: entry, route: route),
      DiagnosticResult.failed,
    );
  });

  test('a stamped service failure from an old route is unverified', () {
    const entry = ProbeEntry<ServiceCheck>(
      phase: ProbePhase.failed,
      stamp: RouteStamp(
        coreEpoch: 1,
        routeVersion: 5,
        hostEpoch: 3,
        proxied: true,
      ),
    );

    expect(
      serviceDiagnosticResult(active: true, entry: entry, route: route),
      DiagnosticResult.unverified,
    );
  });

  test('an unstamped outbound failure is reported as failed', () {
    const entry = ProbeEntry<IpInfo>(phase: ProbePhase.failed);

    expect(
      outboundDiagnosticResult(active: true, entry: entry, route: route),
      DiagnosticResult.failed,
    );
  });

  test('a stamped outbound failure from an old route is unverified', () {
    const entry = ProbeEntry<IpInfo>(
      phase: ProbePhase.failed,
      stamp: RouteStamp(
        coreEpoch: 1,
        routeVersion: 5,
        hostEpoch: 3,
        proxied: true,
      ),
    );

    expect(
      outboundDiagnosticResult(active: true, entry: entry, route: route),
      DiagnosticResult.unverified,
    );
  });

  testWidgets('shows real checks without unsupported-check notices', (
    tester,
  ) async {
    final container = ProviderContainer(
      overrides: [profilesProvider.overrideWith(TestProfiles.new)],
    );
    addTearDown(container.dispose);
    globalState.container = container;

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const TestApp(child: DiagnosticsView()),
      ),
    );

    expect(find.text('Line matches your choice'), findsOneWidget);
    expect(
      find.text('DNS exit, browser WebRTC and NTP checks are not available.'),
      findsNothing,
    );
    expect(find.text('Start'), findsOneWidget);
  });

  testWidgets('running lists the eight checks, then the result shows actions', (
    tester,
  ) async {
    final previousPlatform = debugDefaultTargetPlatformOverride;
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    const size = Size(390, 844);
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final container = ProviderContainer(
      overrides: [
        profilesProvider.overrideWith(TestProfiles.new),
        serviceStatusProvider.overrideWith(_MutableServices.new),
        outboundIpProbeProvider.overrideWith(_MutableOutbound.new),
        globalIpv6Provider.overrideWith((ref) async => false),
      ],
    );
    addTearDown(container.dispose);
    container.read(viewSizeProvider.notifier).update((_) => size);
    globalState.container = container;
    for (final target in [
      ServiceTarget.chatgpt,
      ServiceTarget.claude,
      ServiceTarget.gemini,
    ]) {
      (container.read(serviceStatusProvider.notifier) as _MutableServices)
          .setPhase(target, ProbePhase.probing);
    }
    (container.read(outboundIpProbeProvider.notifier) as _MutableOutbound)
        .setPhase(ProbePhase.probing);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const TestApp(child: DiagnosticsView()),
      ),
    );
    await tester.pump();

    final rows = find.byWidgetPredicate(
      (widget) =>
          widget.key is ValueKey<String> &&
          (widget.key! as ValueKey<String>).value.startsWith('diagnostic-row:'),
    );
    final runLabel = find.byKey(const ValueKey('diagnosticsRunButtonLabel'));
    expect(rows, findsNWidgets(8));
    expect(runLabel, findsOneWidget);
    expect(
      find.text('Checking each item. This takes about 10 seconds.'),
      findsOneWidget,
    );
    expect(find.text('Diagnosing…'), findsOneWidget);
    expect(find.text('Upload logs to support'), findsOneWidget);
    expect(tester.takeException(), isNull);

    for (final target in [
      ServiceTarget.chatgpt,
      ServiceTarget.claude,
      ServiceTarget.gemini,
    ]) {
      (container.read(serviceStatusProvider.notifier) as _MutableServices)
          .setPhase(target, ProbePhase.fresh);
    }
    (container.read(outboundIpProbeProvider.notifier) as _MutableOutbound)
        .setPhase(ProbePhase.fresh);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(rows, findsNWidgets(8));
    expect(runLabel, findsOneWidget);
    expect(find.text('Run again'), findsOneWidget);
    expect(find.text('Upload logs to support'), findsOneWidget);
    expect(find.textContaining('Failed '), findsOneWidget);
    expect(
      find.text(
        'Proxy domains are resolved by the line · Mainland domains by the local DNS',
      ),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);

    await tester.pumpWidget(const SizedBox.shrink());
    debugDefaultTargetPlatformOverride = previousPlatform;
  });

  testWidgets('enabling the virtual adapter acts in place without navigating', (
    tester,
  ) async {
    system.isDesktopOverride = true;
    system.isAndroidOverride = false;
    addTearDown(() {
      system.isDesktopOverride = null;
      system.isAndroidOverride = null;
    });
    final action = _RecordingSystemAction();
    final container = ProviderContainer(
      overrides: [
        profilesProvider.overrideWith(TestProfiles.new),
        globalIpv6Provider.overrideWith((ref) async => true),
        systemActionProvider.overrideWith(() => action),
      ],
    );
    addTearDown(container.dispose);
    globalState.container = container;

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const TestApp(child: DiagnosticsView()),
      ),
    );
    await tester.pump();
    await tester.pump();
    final navigator = globalState.navigatorKey.currentState!;
    expect(navigator.canPop(), isFalse);

    final enable = find.text('Enable virtual network adapter');
    expect(enable, findsOneWidget);
    await tester.tap(enable);
    await tester.pump();

    expect(action.calls, [DesktopTakeover.tun]);
    expect(navigator.canPop(), isFalse);
    expect(find.byType(DiagnosticsView), findsOneWidget);
  });
}
