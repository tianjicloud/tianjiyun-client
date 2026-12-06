import 'dart:async';
import 'dart:math' as math;

import 'package:bett_box/common/common.dart';
import 'package:bett_box/enum/enum.dart';
import 'package:bett_box/models/models.dart';
import 'package:bett_box/pages/scan.dart';
import 'package:bett_box/providers/providers.dart';
import 'package:bett_box/state.dart';
import 'package:bett_box/views/config/network.dart' show showVpnRestartTip;
import 'package:bett_box/views/dashboard/widgets/profile_info.dart'
    show refreshProfileSubscription;
import 'package:bett_box/views/profiles/tv_qr_import_dialog.dart';
import 'package:bett_box/widgets/widgets.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:material_ui/material_ui.dart';

class _TianjiPalette {
  final bool isDark;
  final Color canvas;
  final Color card;
  final Color border;
  final Color primary;
  final Color primaryTint;
  final Color connected;
  final Color connectedTint;
  final Color textPrimary;
  final Color textSecondary;

  const _TianjiPalette({
    required this.isDark,
    required this.canvas,
    required this.card,
    required this.border,
    required this.primary,
    required this.primaryTint,
    required this.connected,
    required this.connectedTint,
    required this.textPrimary,
    required this.textSecondary,
  });

  factory _TianjiPalette.of(bool isDark) {
    if (isDark) {
      return const _TianjiPalette(
        isDark: true,
        canvas: Color(0xFF0E141D),
        card: Color(0xFF161E2B),
        border: Color(0x1FFFFFFF),
        primary: Color(0xFF4C8DFF),
        primaryTint: Color(0xFF163264),
        connected: Color(0xFF5ADBB1),
        connectedTint: Color(0xFF17352D),
        textPrimary: Color(0xFFF1F5F9),
        textSecondary: Color(0xFF94A3B8),
      );
    }
    return const _TianjiPalette(
      isDark: false,
      canvas: Color(0xFFF2F2F7),
      card: Color(0xFFFFFFFF),
      border: Color(0x140E1726),
      primary: Color(0xFF0A55F5),
      primaryTint: Color(0xFFE6EEFE),
      connected: Color(0xFF0E8A5F),
      connectedTint: Color(0xFFE7F5EF),
      textPrimary: Color(0xFF0E1726),
      textSecondary: Color(0xFF56616F),
    );
  }

  Color get subtleSurface =>
      isDark ? const Color(0xFF1D2738) : const Color(0xFFF6F7FA);

  Color get neutralRing =>
      isDark ? const Color(0xFF2B374B) : const Color(0xFFD5DCE6);

  Color get error => isDark ? const Color(0xFFF87171) : const Color(0xFFD92D20);

  Color get errorTint =>
      isDark ? const Color(0xFF3A1D22) : const Color(0xFFFEECEB);
}

class TianjiDashboardView extends ConsumerStatefulWidget {
  const TianjiDashboardView({super.key});

  @override
  ConsumerState<TianjiDashboardView> createState() =>
      _TianjiDashboardViewState();
}

class _TianjiDashboardViewState extends ConsumerState<TianjiDashboardView> {
  bool _isToggling = false;
  bool? _optimisticStart;

  Future<void> _handleTogglePower() async {
    final hasProfile = ref.read(
      startButtonSelectorStateProvider.select((state) => state.hasProfile),
    );
    if (!hasProfile) {
      globalState.appController.toProfiles();
      return;
    }
    if (_isToggling || ref.read(isRestartingCoreProvider)) return;
    final newState =
        ref.read(isSmartStoppedProvider) || ref.read(runTimeProvider) == null;
    setState(() {
      _isToggling = true;
      _optimisticStart = newState;
    });
    try {
      await globalState.appController.updateStatus(newState);
    } catch (e) {
      commonPrint.error('${newState ? 'Start' : 'Stop'} failed: $e');
    } finally {
      if (mounted) {
        setState(() {
          _isToggling = false;
          _optimisticStart = null;
        });
      }
    }
  }

  Future<void> _handleCheckUpdate() async {
    final data = await globalState.appController.safeRun<Map<String, dynamic>?>(
      request.checkForUpdate,
      title: appLocalizations.checkUpdate,
      needLoading: true,
    );
    unawaited(
      globalState.appController.checkUpdateResultHandle(
        data: data,
        handleError: true,
      ),
    );
  }

  Future<void> _handleRestartCore() async {
    if (ref.read(isRestartingCoreProvider)) return;
    await globalState.appController.restartCore();
    globalState.showNotifier(appLocalizations.success);
  }

  void _toggleTheme(bool isDark) {
    final nextThemeMode = isDark ? ThemeMode.light : ThemeMode.dark;
    ref
        .read(themeSettingProvider.notifier)
        .updateState((state) => state.copyWith(themeMode: nextThemeMode));
    final label = isDark ? appLocalizations.light : appLocalizations.dark;
    globalState.showNotifier('${appLocalizations.themeMode}: $label');
  }

  Group? _resolvePrimaryGroup(List<Group> groups) {
    if (groups.isEmpty) return null;
    for (final group in groups) {
      if (group.type == GroupType.Selector &&
          group.name != GroupName.GLOBAL.name) {
        return group;
      }
    }
    return groups.firstOrNull;
  }

  @override
  Widget build(BuildContext context) {
    final isDark = ref.watch(
      currentBrightnessProvider.select((state) => state == Brightness.dark),
    );
    final palette = _TianjiPalette.of(isDark);
    final isMobileView = ref.watch(isMobileViewProvider);
    final (isInit, hasProfile) = ref.watch(
      startButtonSelectorStateProvider.select(
        (state) => (state.isInit, state.hasProfile),
      ),
    );
    final isRestarting = ref.watch(isRestartingCoreProvider);
    final isSmartStopped = ref.watch(isSmartStoppedProvider);
    final isStart = ref.watch(runTimeProvider.select((state) => state != null));
    final isConnected = !isSmartStopped && (_optimisticStart ?? isStart);
    final isTransitioning = _isToggling || isRestarting || !isInit;

    final profiles = ref.watch(profilesProvider);
    final profile = ref.watch(currentProfileProvider);
    final groups = ref.watch(groupsProvider);
    final primaryGroup = _resolvePrimaryGroup(groups);
    final mode = ref.watch(
      patchClashConfigProvider.select((state) => state.mode),
    );
    final tunEnable = ref.watch(
      patchClashConfigProvider.select((state) => state.tun.enable),
    );
    final desktopSystemProxy = ref.watch(
      networkSettingProvider.select((state) => state.systemProxy),
    );
    final (vpnEnable, androidSystemProxy) = ref.watch(
      vpnSettingProvider.select((state) => (state.enable, state.systemProxy)),
    );

    final bottomReserve = isMobileView
        ? getFloatingBottomBarReserveHeight(context)
        : 0.0;

    return CommonScaffold(
      backgroundColor: palette.canvas,
      title: '天机云',
      titleWidget: _HeaderTitle(palette: palette),
      actions: [
        IconButton(
          tooltip: isDark ? appLocalizations.light : appLocalizations.dark,
          onPressed: () => _toggleTheme(isDark),
          icon: AppIcon(
            isDark ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
            color: palette.textSecondary,
          ),
        ),
        IconButton(
          tooltip: appLocalizations.checkUpdate,
          onPressed: _handleCheckUpdate,
          icon: AppIcon(Icons.system_update_alt, color: palette.textSecondary),
        ),
        IconButton(
          tooltip: appLocalizations.restartCoreTitle,
          onPressed: isRestarting ? null : _handleRestartCore,
          icon: AppIcon(Icons.restart_alt, color: palette.textSecondary),
        ),
      ],
      body: profiles.isEmpty
          ? LayoutBuilder(
              builder: (context, constraints) => SingleChildScrollView(
                padding: EdgeInsets.fromLTRB(16, 20, 16, 20 + bottomReserve),
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minHeight: math.max(
                      0,
                      constraints.maxHeight - 40 - bottomReserve,
                    ),
                  ),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 560),
                      child: _TianjiEmptyOnboarding(palette: palette),
                    ),
                  ),
                ),
              ),
            )
          : SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(16, 16, 16, 16 + bottomReserve),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 960),
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final isWide = constraints.maxWidth >= 680;
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _HeroConnectionCard(
                            palette: palette,
                            isWide: isWide,
                            hasProfile: hasProfile,
                            isConnected: isConnected,
                            isTransitioning: isTransitioning,
                            isSmartStopped: isSmartStopped,
                            primaryGroup: primaryGroup,
                            mode: mode,
                            tunEnable: tunEnable,
                            desktopSystemProxy: desktopSystemProxy,
                            vpnEnable: vpnEnable,
                            androidSystemProxy: androidSystemProxy,
                            onTogglePower: _handleTogglePower,
                          ),
                          const SizedBox(height: 14),
                          if (isWide)
                            IntrinsicHeight(
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  Expanded(
                                    child: _QuickProxyCard(
                                      palette: palette,
                                      hasProfile: hasProfile,
                                      mode: mode,
                                      primaryGroup: primaryGroup,
                                    ),
                                  ),
                                  const SizedBox(width: 14),
                                  Expanded(
                                    child: _SubscriptionCard(
                                      palette: palette,
                                      profile: profile,
                                    ),
                                  ),
                                ],
                              ),
                            )
                          else ...[
                            _QuickProxyCard(
                              palette: palette,
                              hasProfile: hasProfile,
                              mode: mode,
                              primaryGroup: primaryGroup,
                            ),
                            const SizedBox(height: 14),
                            _SubscriptionCard(
                              palette: palette,
                              profile: profile,
                            ),
                          ],
                        ],
                      );
                    },
                  ),
                ),
              ),
            ),
    );
  }
}

class _HeaderTitle extends ConsumerWidget {
  final _TianjiPalette palette;

  const _HeaderTitle({required this.palette});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final (status, progress) = ref.watch(
      appUpdateStateProvider.select(
        (state) => (state?.status, state?.progress ?? 0.0),
      ),
    );
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(7),
          child: Image.asset('assets/images/icon.png', width: 26, height: 26),
        ),
        const SizedBox(width: 8),
        Text(
          '天机云',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: context.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w700,
            color: palette.textPrimary,
            letterSpacing: 0.2,
          ),
        ),
        if (status != null) ...[
          const SizedBox(width: 8),
          _UpdatePill(status: status, progress: progress, palette: palette),
        ],
      ],
    );
  }
}

class _UpdatePill extends StatelessWidget {
  final AppUpdateStatus status;
  final double progress;
  final _TianjiPalette palette;

  const _UpdatePill({
    required this.status,
    required this.progress,
    required this.palette,
  });

  @override
  Widget build(BuildContext context) {
    final isReady = status == AppUpdateStatus.ready;
    final bg = isReady ? palette.connectedTint : palette.primaryTint;
    final fg = isReady ? palette.connected : palette.primary;
    final label = switch (status) {
      AppUpdateStatus.downloading => '${(progress * 100).floor()}%',
      AppUpdateStatus.ready => '更新就绪',
      AppUpdateStatus.available => '发现新版本',
    };
    return Material(
      color: bg,
      borderRadius: BorderRadius.circular(999),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: globalState.appController.handleAppUpdate,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: fg,
            ),
          ),
        ),
      ),
    );
  }
}

class _HeroConnectionCard extends ConsumerWidget {
  final _TianjiPalette palette;
  final bool isWide;
  final bool hasProfile;
  final bool isConnected;
  final bool isTransitioning;
  final bool isSmartStopped;
  final Group? primaryGroup;
  final Mode mode;
  final bool tunEnable;
  final bool desktopSystemProxy;
  final bool vpnEnable;
  final bool androidSystemProxy;
  final VoidCallback onTogglePower;

  const _HeroConnectionCard({
    required this.palette,
    required this.isWide,
    required this.hasProfile,
    required this.isConnected,
    required this.isTransitioning,
    required this.isSmartStopped,
    required this.primaryGroup,
    required this.mode,
    required this.tunEnable,
    required this.desktopSystemProxy,
    required this.vpnEnable,
    required this.androidSystemProxy,
    required this.onTogglePower,
  });

  String _activeNodeLabel(WidgetRef ref) {
    if (!hasProfile) return '尚未导入订阅配置';
    if (mode == Mode.direct) return '直连模式 (不经过代理)';
    final group = primaryGroup;
    if (group == null) return '正在等待节点列表';
    final resolved = ref.watch(
      getProxyCardStateProvider(group.name).select((state) => state.proxyName),
    );
    if (resolved.isNotEmpty) return resolved;
    final selected = ref.watch(getSelectedProxyNameProvider(group.name));
    if (selected != null && selected.isNotEmpty) return selected;
    return group.name;
  }

  Widget _buildStatusPill() {
    final (Color bg, Color fg, String text) = isTransitioning
        ? (palette.primaryTint, palette.primary, '连接切换中')
        : isConnected
        ? (palette.connectedTint, palette.connected, '已连接')
        : isSmartStopped
        ? (palette.subtleSurface, palette.textSecondary, '已休眠暂停')
        : !hasProfile
        ? (palette.subtleSurface, palette.textSecondary, '未配置')
        : (palette.subtleSurface, palette.textSecondary, '未连接');

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 7,
            height: 7,
            decoration: BoxDecoration(color: fg, shape: BoxShape.circle),
          ),
          const SizedBox(width: 6),
          Text(
            text,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: fg,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNodeTitle(BuildContext context, String label) {
    return InkWell(
      borderRadius: BorderRadius.circular(10),
      onTap: () {
        if (!hasProfile) {
          globalState.appController.toProfiles();
        } else {
          globalState.appController.toPage(PageLabel.proxies);
        }
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(
              child: EmojiText(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: context.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: palette.textPrimary,
                  height: 1.2,
                ),
              ),
            ),
            const SizedBox(width: 4),
            AppIcon(
              Icons.chevron_right_rounded,
              size: 20,
              color: palette.textSecondary,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildControlPills(WidgetRef ref) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        _ModeSegmentedControl(
          palette: palette,
          currentMode: mode,
          onSelect: (nextMode) =>
              globalState.appController.changeMode(nextMode),
        ),
        if (system.isAndroid) ...[
          _TogglePill(
            palette: palette,
            icon: Icons.vpn_lock_rounded,
            label: 'VPN',
            selected: vpnEnable,
            onTap: () {
              ref
                  .read(vpnSettingProvider.notifier)
                  .updateState((state) => state.copyWith(enable: !vpnEnable));
            },
          ),
          _TogglePill(
            palette: palette,
            icon: Icons.settings_ethernet_rounded,
            label: '系统代理',
            selected: androidSystemProxy,
            onTap: () {
              ref
                  .read(vpnSettingProvider.notifier)
                  .updateState(
                    (state) => state.copyWith(systemProxy: !androidSystemProxy),
                  );
              if (!showVpnRestartTip(ref)) {
                unawaited(globalState.appController.updateClashConfig());
              }
            },
          ),
        ] else ...[
          _TogglePill(
            palette: palette,
            icon: Icons.settings_ethernet_rounded,
            label: '系统代理',
            selected: desktopSystemProxy,
            onTap: () {
              ref
                  .read(networkSettingProvider.notifier)
                  .updateState(
                    (state) => state.copyWith(systemProxy: !desktopSystemProxy),
                  );
            },
          ),
          _TogglePill(
            palette: palette,
            icon: Icons.vpn_lock_rounded,
            label: 'TUN 模式',
            selected: tunEnable,
            onTap: () {
              ref
                  .read(patchClashConfigProvider.notifier)
                  .updateState(
                    (state) => state.copyWith.tun(enable: !tunEnable),
                  );
            },
          ),
        ],
      ],
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final nodeLabel = _activeNodeLabel(ref);
    return Container(
      decoration: BoxDecoration(
        color: palette.card,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: palette.border),
      ),
      padding: EdgeInsets.all(isWide ? 24 : 18),
      child: isWide
          ? Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ValueListenableBuilder<int>(
                        valueListenable: dashboardRefreshManager.tick1s,
                        builder: (_, _, _) {
                          final runTime = ref.read(runTimeProvider);
                          final durationText = isConnected
                              ? utils.getTimeText(runTime)
                              : '00:00:00';
                          return Row(
                            children: [
                              _buildStatusPill(),
                              const SizedBox(width: 10),
                              Text(
                                durationText,
                                style: context.textTheme.bodyMedium?.copyWith(
                                  color: palette.textSecondary,
                                  fontWeight: FontWeight.w500,
                                  fontFeatures: const [
                                    FontFeature.tabularFigures(),
                                  ],
                                ),
                              ),
                            ],
                          );
                        },
                      ),
                      const SizedBox(height: 12),
                      _buildNodeTitle(context, nodeLabel),
                      const SizedBox(height: 14),
                      _LiveSpeedRow(palette: palette, isConnected: isConnected),
                      const SizedBox(height: 18),
                      _buildControlPills(ref),
                    ],
                  ),
                ),
                const SizedBox(width: 24),
                _PowerButtonColumn(
                  palette: palette,
                  size: 132,
                  hasProfile: hasProfile,
                  isConnected: isConnected,
                  isTransitioning: isTransitioning,
                  showLabel: true,
                  onPressed: onTogglePower,
                ),
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          ValueListenableBuilder<int>(
                            valueListenable: dashboardRefreshManager.tick1s,
                            builder: (_, _, _) {
                              final runTime = ref.read(runTimeProvider);
                              return Row(
                                children: [
                                  _buildStatusPill(),
                                  if (isConnected) ...[
                                    const SizedBox(width: 8),
                                    Text(
                                      utils.getTimeText(runTime),
                                      style: context.textTheme.bodySmall
                                          ?.copyWith(
                                            color: palette.textSecondary,
                                            fontFeatures: const [
                                              FontFeature.tabularFigures(),
                                            ],
                                          ),
                                    ),
                                  ],
                                ],
                              );
                            },
                          ),
                          const SizedBox(height: 8),
                          _buildNodeTitle(context, nodeLabel),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    _PowerButtonColumn(
                      palette: palette,
                      size: 72,
                      hasProfile: hasProfile,
                      isConnected: isConnected,
                      isTransitioning: isTransitioning,
                      showLabel: false,
                      onPressed: onTogglePower,
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                _LiveSpeedRow(palette: palette, isConnected: isConnected),
                const SizedBox(height: 14),
                _buildControlPills(ref),
              ],
            ),
    );
  }
}

class _LiveSpeedRow extends ConsumerWidget {
  final _TianjiPalette palette;
  final bool isConnected;

  const _LiveSpeedRow({required this.palette, required this.isConnected});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ValueListenableBuilder<int>(
      valueListenable: dashboardRefreshManager.tick1s,
      builder: (_, _, _) {
        final traffics = ref.read(trafficsProvider).list;
        final traffic = traffics.isEmpty ? Traffic() : traffics.last;
        return Wrap(
          spacing: 20,
          runSpacing: 8,
          children: [
            _SpeedMetric(
              palette: palette,
              icon: Icons.arrow_downward_rounded,
              iconColor: isConnected
                  ? palette.connected
                  : palette.textSecondary,
              label: '下载',
              value: traffic.down,
            ),
            _SpeedMetric(
              palette: palette,
              icon: Icons.arrow_upward_rounded,
              iconColor: isConnected ? palette.primary : palette.textSecondary,
              label: '上传',
              value: traffic.up,
            ),
          ],
        );
      },
    );
  }
}

class _SpeedMetric extends StatelessWidget {
  final _TianjiPalette palette;
  final IconData icon;
  final Color iconColor;
  final String label;
  final TrafficValue value;

  const _SpeedMetric({
    required this.palette,
    required this.icon,
    required this.iconColor,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.baseline,
      textBaseline: TextBaseline.alphabetic,
      children: [
        AppIcon(icon, size: 15, color: iconColor),
        const SizedBox(width: 4),
        Text(
          label,
          style: TextStyle(fontSize: 12, color: palette.textSecondary),
        ),
        const SizedBox(width: 6),
        Text(
          value.showValue,
          style: context.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w700,
            color: palette.textPrimary,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
        const SizedBox(width: 2),
        Text(
          '${value.showUnit}/s',
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w500,
            color: palette.textSecondary,
          ),
        ),
      ],
    );
  }
}

class _PowerButtonColumn extends StatelessWidget {
  final _TianjiPalette palette;
  final double size;
  final bool hasProfile;
  final bool isConnected;
  final bool isTransitioning;
  final bool showLabel;
  final VoidCallback onPressed;

  const _PowerButtonColumn({
    required this.palette,
    required this.size,
    required this.hasProfile,
    required this.isConnected,
    required this.isTransitioning,
    required this.showLabel,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    final Color ringColor;
    final Color fillColor;
    final Color iconColor;
    if (isTransitioning) {
      ringColor = palette.primary;
      fillColor = palette.primaryTint;
      iconColor = palette.primary;
    } else if (isConnected) {
      ringColor = palette.connected;
      fillColor = palette.connectedTint;
      iconColor = palette.connected;
    } else {
      ringColor = palette.neutralRing;
      fillColor = palette.subtleSurface;
      iconColor = palette.textSecondary;
    }

    final statusLabel = isTransitioning
        ? '切换中'
        : isConnected
        ? '已连接'
        : hasProfile
        ? '点击连接'
        : '导入配置';

    final button = AnimatedContainer(
      duration: midDuration,
      curve: Curves.easeOutCubic,
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: fillColor,
        border: Border.all(
          color: ringColor,
          width: isConnected || isTransitioning ? 2.5 : 1.5,
        ),
        boxShadow: isConnected
            ? [
                BoxShadow(
                  color: palette.connected.withValues(
                    alpha: palette.isDark ? 0.24 : 0.18,
                  ),
                  blurRadius: size * 0.22,
                  spreadRadius: 2,
                ),
              ]
            : null,
      ),
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: isTransitioning ? null : onPressed,
          child: Center(
            child: isTransitioning
                ? SizedBox.square(
                    dimension: size * 0.3,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.5,
                      color: iconColor,
                    ),
                  )
                : AppIcon(
                    Icons.power_settings_new_rounded,
                    size: size * 0.36,
                    color: iconColor,
                  ),
          ),
        ),
      ),
    );

    if (!showLabel) return button;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        button,
        const SizedBox(height: 10),
        Text(
          statusLabel,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: isConnected
                ? palette.connected
                : isTransitioning
                ? palette.primary
                : palette.textSecondary,
          ),
        ),
      ],
    );
  }
}

class _ModeSegmentedControl extends StatelessWidget {
  final _TianjiPalette palette;
  final Mode currentMode;
  final ValueChanged<Mode> onSelect;

  const _ModeSegmentedControl({
    required this.palette,
    required this.currentMode,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    const items = [(Mode.rule, '规则'), (Mode.global, '全局'), (Mode.direct, '直连')];
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: palette.subtleSurface,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: palette.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final (mode, label) in items)
            _ModeSegmentItem(
              label: label,
              selected: mode == currentMode,
              palette: palette,
              onTap: () => onSelect(mode),
            ),
        ],
      ),
    );
  }
}

class _ModeSegmentItem extends StatelessWidget {
  final String label;
  final bool selected;
  final _TianjiPalette palette;
  final VoidCallback onTap;

  const _ModeSegmentItem({
    required this.label,
    required this.selected,
    required this.palette,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? palette.primary : Colors.transparent,
      borderRadius: BorderRadius.circular(7),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 5),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
              color: selected ? Colors.white : palette.textSecondary,
            ),
          ),
        ),
      ),
    );
  }
}

class _TogglePill extends StatelessWidget {
  final _TianjiPalette palette;
  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _TogglePill({
    required this.palette,
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final bg = selected ? palette.primaryTint : palette.subtleSurface;
    final fg = selected ? palette.primary : palette.textSecondary;
    final borderColor = selected
        ? palette.primary.withValues(alpha: 0.32)
        : palette.border;
    return Material(
      color: bg,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: BorderSide(color: borderColor),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              AppIcon(icon, size: 15, color: fg),
              const SizedBox(width: 6),
              Text(
                label,
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                  color: fg,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _QuickProxyCard extends ConsumerWidget {
  final _TianjiPalette palette;
  final bool hasProfile;
  final Mode mode;
  final Group? primaryGroup;

  const _QuickProxyCard({
    required this.palette,
    required this.hasProfile,
    required this.mode,
    required this.primaryGroup,
  });

  void _selectProxy(Group group, String proxyName) {
    globalState.appController.updateCurrentSelectedMap(group.name, proxyName);
    unawaited(
      globalState.appController
          .changeProxy(groupName: group.name, proxyName: proxyName)
          .then((_) => globalState.appController.updateGroups()),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final group = primaryGroup;
    final selectedName = group == null
        ? null
        : ref.watch(getSelectedProxyNameProvider(group.name));
    final resolvedName = group == null
        ? null
        : ref.watch(
            getProxyCardStateProvider(group.name)
                .select((state) => state.proxyName),
          );
    final delay = group == null
        ? null
        : ref.watch(
            getDelayProvider(proxyName: group.name, testUrl: group.testUrl),
          );

    final quickItems = group == null
        ? const <Proxy>[]
        : group.all.take(6).toList();
    final displayNodeName = mode == Mode.direct
        ? '直连模式'
        : (resolvedName != null && resolvedName.isNotEmpty)
        ? resolvedName
        : (selectedName != null && selectedName.isNotEmpty)
        ? selectedName
        : (group?.name ?? '暂无可用线路');

    return Container(
      decoration: BoxDecoration(
        color: palette.card,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: palette.border),
      ),
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                '当前线路',
                style: context.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: palette.textPrimary,
                ),
              ),
              const Spacer(),
              TextButton(
                style: TextButton.styleFrom(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  foregroundColor: palette.primary,
                ),
                onPressed: () =>
                    globalState.appController.toPage(PageLabel.proxies),
                child: const Text(
                  '全部节点 ›',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (!hasProfile || group == null)
            Text(
              hasProfile ? '暂无可切换的策略组，请前往全部节点查看。' : '导入订阅后即可在此快速切换常用线路。',
              style: TextStyle(fontSize: 13, color: palette.textSecondary),
            )
          else ...[
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        group.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 12,
                          color: palette.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      EmojiText(
                        displayNodeName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: palette.textPrimary,
                        ),
                      ),
                    ],
                  ),
                ),
                if (delay != null) ...[
                  const SizedBox(width: 8),
                  _DelayBadge(delay: delay, palette: palette),
                ],
              ],
            ),
            if (quickItems.isNotEmpty) ...[
              const SizedBox(height: 14),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final item in quickItems)
                    _QuickProxyChip(
                      label: item.name,
                      selected: item.name == selectedName,
                      palette: palette,
                      onTap: () => _selectProxy(group, item.name),
                    ),
                ],
              ),
            ],
          ],
        ],
      ),
    );
  }
}

class _DelayBadge extends StatelessWidget {
  final int delay;
  final _TianjiPalette palette;

  const _DelayBadge({required this.delay, required this.palette});

  @override
  Widget build(BuildContext context) {
    final isTimeout = delay <= 0;
    final color = isTimeout
        ? palette.error
        : (utils.getDelayColor(delay) ?? palette.connected);
    final bg = isTimeout
        ? palette.errorTint
        : delay < 600
        ? palette.connectedTint
        : palette.subtleSurface;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        isTimeout ? '超时' : '$delay ms',
        style: TextStyle(
          fontSize: 11.5,
          fontWeight: FontWeight.w600,
          color: color,
          fontFeatures: const [FontFeature.tabularFigures()],
        ),
      ),
    );
  }
}

class _QuickProxyChip extends StatelessWidget {
  final String label;
  final bool selected;
  final _TianjiPalette palette;
  final VoidCallback onTap;

  const _QuickProxyChip({
    required this.label,
    required this.selected,
    required this.palette,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? palette.primary : palette.subtleSurface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: BorderSide(color: selected ? palette.primary : palette.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 180),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
            child: EmojiText(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
                color: selected ? Colors.white : palette.textPrimary,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SubscriptionCard extends ConsumerWidget {
  static const _panelUrl = 'https://panel.tianjiyun.org';

  final _TianjiPalette palette;
  final Profile? profile;

  const _SubscriptionCard({required this.palette, required this.profile});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final current = profile;
    final isProviderUpdating = ref.watch(
      providersProvider.select(
        (providers) =>
            providers.any((item) => item.type == 'Proxy' && item.isUpdating),
      ),
    );
    final canRefresh =
        current != null &&
        (current.type != ProfileType.file ||
            current.providerSubscriptions.isNotEmpty);
    final isRefreshing =
        current != null && (current.isUpdating || isProviderUpdating);

    return Container(
      decoration: BoxDecoration(
        color: palette.card,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: palette.border),
      ),
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                '套餐与订阅',
                style: context.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: palette.textPrimary,
                ),
              ),
              const Spacer(),
              if (canRefresh)
                SizedBox.square(
                  dimension: 28,
                  child: isRefreshing
                      ? Padding(
                          padding: const EdgeInsets.all(6),
                          child: SyncedLoading(
                            size: 16,
                            child: SpinKitFadingCircle(
                              color: palette.primary,
                              size: 16,
                            ),
                          ),
                        )
                      : IconButton(
                          padding: EdgeInsets.zero,
                          tooltip: appLocalizations.update,
                          onPressed: () =>
                              refreshProfileSubscription(context, ref, current),
                          icon: AppIcon(
                            Icons.refresh_rounded,
                            size: 18,
                            color: palette.textSecondary,
                          ),
                        ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          if (current == null) ...[
            Text(
              '尚未添加天机云订阅，请先导入订阅配置或前往用户面板获取。',
              style: TextStyle(fontSize: 13, color: palette.textSecondary),
            ),
            const SizedBox(height: 18),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: palette.primary,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  onPressed: globalState.appController.toProfiles,
                  child: const Text('导入订阅'),
                ),
                OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: palette.textPrimary,
                    side: BorderSide(color: palette.border),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  onPressed: () => globalState.openUrl(_panelUrl),
                  child: const Text('前往用户面板'),
                ),
              ],
            ),
          ] else
            _SubscriptionDetails(
              palette: palette,
              profile: current,
              panelUrl: _panelUrl,
            ),
        ],
      ),
    );
  }
}

class _SubscriptionDetails extends StatelessWidget {
  final _TianjiPalette palette;
  final Profile profile;
  final String panelUrl;

  const _SubscriptionDetails({
    required this.palette,
    required this.profile,
    required this.panelUrl,
  });

  @override
  Widget build(BuildContext context) {
    final usage = ProfileUsage.of(profile);
    final daysLeft = usage?.daysLeft;
    final isExpired = usage?.isExpired ?? false;
    final (String badgeText, Color badgeBg, Color badgeFg) = isExpired
        ? ('已过期', palette.errorTint, palette.error)
        : daysLeft != null
        ? ('剩余 $daysLeft 天', palette.primaryTint, palette.primary)
        : (
            usage != null ? '长期有效' : '本地配置',
            palette.subtleSurface,
            palette.textSecondary,
          );
    final progressValue = usage == null
        ? 0.0
        : usage.unlimited
        ? 0.0
        : (usage.ratio ?? 0.0);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: EmojiText(
                profile.label ?? profile.id,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: context.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: palette.textPrimary,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: badgeBg,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                badgeText,
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w600,
                  color: badgeFg,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Text(
          usage?.usageText ?? appLocalizations.noUsageData,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w500,
            color: palette.textSecondary,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: LinearProgressIndicator(
            value: progressValue,
            minHeight: 8,
            backgroundColor: palette.primaryTint,
            valueColor: AlwaysStoppedAnimation<Color>(
              isExpired ? palette.error : palette.primary,
            ),
          ),
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            OutlinedButton(
              style: OutlinedButton.styleFrom(
                foregroundColor: palette.textPrimary,
                side: BorderSide(color: palette.border),
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 8,
                ),
                minimumSize: Size.zero,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              onPressed: globalState.appController.toProfiles,
              child: const Text(
                '管理订阅',
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
              ),
            ),
            const SizedBox(width: 10),
            TextButton(
              style: TextButton.styleFrom(
                foregroundColor: palette.primary,
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                minimumSize: Size.zero,
              ),
              onPressed: () => globalState.openUrl(panelUrl),
              child: const Text(
                '用户面板',
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _TianjiEmptyOnboarding extends StatefulWidget {
  final _TianjiPalette palette;

  const _TianjiEmptyOnboarding({required this.palette});

  @override
  State<_TianjiEmptyOnboarding> createState() => _TianjiEmptyOnboardingState();
}

class _TianjiEmptyOnboardingState extends State<_TianjiEmptyOnboarding> {
  static const _panelUrl = 'https://panel.tianjiyun.org';
  static const _tianjiBlue = Color(0xFF0A55F5);

  final TextEditingController _urlController = TextEditingController();
  String? _errorText;
  bool _isImporting = false;

  @override
  void dispose() {
    _urlController.dispose();
    super.dispose();
  }

  Future<void> _handlePaste() async {
    if (_isImporting) return;
    try {
      final clipboardData = await Clipboard.getData(Clipboard.kTextPlain);
      final text = clipboardData?.text?.trim() ?? '';
      if (text.isEmpty) {
        if (!mounted) return;
        setState(() {
          _errorText = appLocalizations.emptyTip(appLocalizations.clipboard);
        });
        return;
      }
      _urlController
        ..text = text
        ..selection = TextSelection.collapsed(offset: text.length);
      if (_errorText != null && mounted) {
        setState(() {
          _errorText = null;
        });
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorText = e.toString();
      });
    }
  }

  Future<void> _importUrl(String url) async {
    setState(() {
      _errorText = null;
      _isImporting = true;
    });
    try {
      await globalState.appController.addProfileFormURL(url);
    } finally {
      if (mounted) {
        setState(() {
          _isImporting = false;
        });
      }
    }
  }

  Future<void> _handleImport() async {
    if (_isImporting) return;
    final url = _urlController.text.trim();
    if (!url.isUrl) {
      setState(() {
        _errorText = appLocalizations.urlTip(appLocalizations.url);
      });
      return;
    }
    await _importUrl(url);
  }

  Future<void> _handleScan() async {
    if (_isImporting) return;
    if (system.isDesktop) {
      unawaited(globalState.appController.addProfileFormQrCode());
      return;
    }
    if (globalState.isAndroidTV) {
      await showDialog<void>(
        context: context,
        builder: (_) => const TvQrImportDialog(),
      );
      return;
    }
    final url = await BaseNavigator.push<String>(context, const ScanPage());
    final trimmed = url?.trim();
    if (trimmed == null || trimmed.isEmpty) return;
    if (!trimmed.isUrl) {
      if (!mounted) return;
      setState(() {
        _errorText = appLocalizations.urlTip(appLocalizations.url);
      });
      return;
    }
    await _importUrl(trimmed);
  }

  @override
  Widget build(BuildContext context) {
    final palette = widget.palette;
    final fieldBorder = OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: BorderSide(color: palette.border),
    );
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Center(
          child: Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              boxShadow: [
                BoxShadow(
                  color: palette.primary.withValues(
                    alpha: palette.isDark ? 0.34 : 0.22,
                  ),
                  blurRadius: 24,
                  spreadRadius: 4,
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: Image.asset(
                'assets/images/icon.png',
                width: 56,
                height: 56,
              ),
            ),
          ),
        ),
        const SizedBox(height: 20),
        Text(
          '欢迎使用天机云',
          textAlign: TextAlign.center,
          style: context.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.w700,
            color: palette.textPrimary,
            letterSpacing: -0.2,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          '粘贴订阅链接或扫码导入，即可一键连接高速网络',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 13.5,
            height: 1.45,
            color: palette.textSecondary,
          ),
        ),
        const SizedBox(height: 24),
        Container(
          decoration: BoxDecoration(
            color: palette.card,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: palette.border),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(
                  alpha: palette.isDark ? 0.24 : 0.05,
                ),
                blurRadius: 24,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          padding: const EdgeInsets.all(22),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextField(
                controller: _urlController,
                enabled: !_isImporting,
                keyboardType: TextInputType.url,
                textInputAction: TextInputAction.done,
                autocorrect: false,
                style: TextStyle(fontSize: 14, color: palette.textPrimary),
                onSubmitted: (_) => _handleImport(),
                onChanged: (_) {
                  if (_errorText != null) {
                    setState(() {
                      _errorText = null;
                    });
                  }
                },
                decoration: InputDecoration(
                  filled: true,
                  fillColor: palette.subtleSurface,
                  hintText: 'https://... 粘贴天机云订阅链接',
                  hintStyle: TextStyle(
                    fontSize: 13.5,
                    color: palette.textSecondary.withValues(alpha: 0.78),
                  ),
                  errorText: _errorText,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 14,
                  ),
                  border: fieldBorder,
                  enabledBorder: fieldBorder,
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide(color: palette.primary, width: 1.4),
                  ),
                  errorBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide(color: palette.error),
                  ),
                  focusedErrorBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide(color: palette.error, width: 1.4),
                  ),
                  suffixIcon: Padding(
                    padding: const EdgeInsets.only(right: 6),
                    child: TextButton(
                      onPressed: _isImporting ? null : _handlePaste,
                      child: Text(
                        '粘贴',
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          color: palette.primary,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              SizedBox(
                height: 48,
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: _tianjiBlue,
                    disabledBackgroundColor: _tianjiBlue.withValues(alpha: 0.6),
                    foregroundColor: Colors.white,
                    disabledForegroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  onPressed: _isImporting ? null : _handleImport,
                  child: _isImporting
                      ? const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            SizedBox.square(
                              dimension: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            ),
                            SizedBox(width: 10),
                            Text(
                              '正在导入...',
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        )
                      : const Text(
                          '立即导入并开始',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                ),
              ),
              const SizedBox(height: 18),
              Row(
                children: [
                  Expanded(child: Divider(height: 1, color: palette.border)),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: Text(
                      '或',
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w500,
                        color: palette.textSecondary,
                      ),
                    ),
                  ),
                  Expanded(child: Divider(height: 1, color: palette.border)),
                ],
              ),
              const SizedBox(height: 18),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: palette.textPrimary,
                        backgroundColor: palette.subtleSurface,
                        side: BorderSide(color: palette.border),
                        minimumSize: const Size.fromHeight(44),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onPressed: _isImporting ? null : _handleScan,
                      icon: const AppIcon(
                        Icons.qr_code_scanner_rounded,
                        size: 18,
                      ),
                      label: const Text(
                        '扫码导入',
                        style: TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: palette.textPrimary,
                        backgroundColor: palette.subtleSurface,
                        side: BorderSide(color: palette.border),
                        minimumSize: const Size.fromHeight(44),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onPressed: _isImporting
                          ? null
                          : () => globalState.openUrl(_panelUrl),
                      icon: const AppIcon(Icons.open_in_new_rounded, size: 18),
                      label: const Text(
                        '前往用户面板',
                        style: TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        Text(
          '① 复制订阅链接  →  ② 一键导入  →  ③ 开启连接',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w500,
            color: palette.textSecondary,
          ),
        ),
      ],
    );
  }
}
