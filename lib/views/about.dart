import 'dart:async';
import 'dart:ffi' show Abi;

import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/l10n/l10n.dart';
import 'package:fl_clash/providers/providers.dart';
import 'package:fl_clash/state.dart';
import 'package:fl_clash/ui/icons/icons.dart';
import 'package:fl_clash/ui/business_brand_mark.dart';
import 'package:fl_clash/ui/tj/tj.dart';
import 'package:fl_clash/ui/ui.dart';
import 'package:fl_clash/views/dashboard/widgets/update_status.dart';
import 'package:fl_clash/views/backup_and_restore.dart';
import 'package:fl_clash/views/disclaimer.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

@immutable
class Contributor {
  final String avatar;
  final String name;

  const Contributor({required this.avatar, required this.name});
}

class AboutView extends ConsumerWidget {
  const AboutView({
    super.key,
    this.business = false,
    this.showCheckUpdate = true,
  });

  final bool business;
  final bool showCheckUpdate;

  static const _contributors = [
    Contributor(avatar: 'assets/images/avatar/june2.jpg', name: 'June2'),
    Contributor(avatar: 'assets/images/avatar/arue.jpg', name: 'Arue'),
  ];

  Future<void> _checkUpdate(BuildContext context, WidgetRef ref) async {
    if (ref.read(loadingProvider(LoadingTag.checkUpdate))) return;
    final commonAction = ref.read(commonActionProvider.notifier);
    final result = await globalState.loadingRun(
      () async => (release: await request.checkForUpdate()),
      title: context.appLocalizations.checkUpdate,
      tag: LoadingTag.checkUpdate,
    );
    if (result == null) return;
    ref.read(updateCheckResultProvider.notifier).record(result.release == null);
    unawaited(
      commonAction.checkUpdateResultHandle(data: result.release, isUser: true),
    );
  }

  Widget _buildLinkItem({
    required Glyph glyph,
    required String title,
    required String url,
    required String label,
  }) {
    return ListItem(
      leading: _LinkBadge(glyph: glyph),
      title: Text(title),
      subtitle: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis),
      trailing: const GlyphIcon(AppGlyphs.openExternal),
      onTap: () {
        dialogs.openUrl(url);
      },
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final appLocalizations = context.appLocalizations;
    final isLoading = ref.watch(loadingProvider(LoadingTag.checkUpdate));
    if (business) {
      return Consumer(
        builder: (bodyContext, ref, _) {
          final l10n = bodyContext.appLocalizations;
          final loading = ref.watch(loadingProvider(LoadingTag.checkUpdate));
          return ViewScope.isMobileOf(bodyContext)
              ? _buildBusinessMobile(bodyContext, ref, l10n, loading)
              : _buildBusinessPage(bodyContext, ref, l10n, loading);
        },
      );
    }
    final supportLinks = ref.watch(remoteSupportLinksProvider);
    return Scaffold(
      isLoading: isLoading,
      title: appLocalizations.about,
      actions: const [UpdateStatusButton()],
      body: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 16).copyWith(
          top: context.contentTopPadding,
          bottom: 32 + context.bottomInset,
        ),
        children: [
          _AboutHero(
            isCheckingUpdate: isLoading,
            onCheckUpdate: () {
              _checkUpdate(context, ref);
            },
            onEnterDeveloperMode: () {
              ref
                  .read(appSettingProvider.notifier)
                  .update((state) => state.copyWith(developerMode: true));
              dialogs.showBanner(
                appLocalizations.developerModeEnableTip,
                level: BannerLevel.success,
              );
            },
          ),
          const SizedBox(height: 8),
          generateSection(
            title: appLocalizations.more,
            items: [
              _buildLinkItem(
                glyph: AppGlyphs.code,
                title: appLocalizations.profiles,
                url: userPanelUrl,
                label: 'panel.tianjiyun.org',
              ),
              _buildLinkItem(
                glyph: AppGlyphs.code,
                title: appLocalizations.serviceStatus,
                url: statusPageUrl,
                label: 'status.tianjiyun.org',
              ),
              _buildLinkItem(
                glyph: AppGlyphs.code,
                title: appLocalizations.businessContactSupport,
                url: 'mailto:${supportLinks.email}',
                label: supportLinks.email,
              ),
              if (supportLinks.telegram != null)
                _buildLinkItem(
                  glyph: AppGlyphs.code,
                  title: appLocalizations.remoteTelegramSupport,
                  url: supportLinks.telegram!,
                  label: supportLinks.telegram!,
                ),
              _buildLinkItem(
                glyph: AppGlyphs.code,
                title: appLocalizations.project,
                url: 'https://github.com/$repository',
                label: 'github.com/$repository',
              ),
              _buildLinkItem(
                glyph: AppGlyphs.cpu,
                title: appLocalizations.core,
                url: 'https://github.com/chen08209/Clash.Meta/tree/FlClash',
                label: 'github.com/chen08209/Clash.Meta',
              ),
              _buildLinkItem(
                glyph: AppGlyphs.code,
                title: 'FlClash',
                url: 'https://github.com/chen08209/FlClash',
                label: 'github.com/chen08209/FlClash',
              ),
            ],
          ),
          generateSection(
            title: appLocalizations.otherContributors,
            items: [
              for (final contributor in _contributors)
                ListItem(
                  leading: Container(
                    width: 40,
                    height: 40,
                    foregroundDecoration: BoxDecoration(
                      shape: BoxShape.circle,
                      image: DecorationImage(
                        image: AssetImage(contributor.avatar),
                        fit: BoxFit.cover,
                      ),
                    ),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: context.colorScheme.primaryContainer,
                    ),
                  ),
                  title: Text(contributor.name),
                  subtitle: Text(appLocalizations.appIconDesign),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildBusinessPage(
    BuildContext context,
    WidgetRef ref,
    AppLocalizations l10n,
    bool isLoading,
  ) {
    final version = businessVersionLabel(
      globalState.packageInfo.version,
      isPreview: globalState.isPreview,
      previewBuild: globalState.previewBuild,
    );
    final download = ref.watch(updateDownloadStateProvider);
    final updateTag = download?.tag;
    final hasUpdate =
        updateTag != null &&
        (parsePreviewTag(updateTag) != null ||
            compareVersions(
                  updateTag.replaceFirst(RegExp(r'^v'), ''),
                  globalState.packageInfo.version,
                ) >
                0);
    return ColoredBox(
      color: SurfaceLevel.page.colorOf(context.colorScheme),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TjPageToolbar(
            leading: null,
            title: Text(
              '‹ ${l10n.settings} / ${l10n.about}',
              style: AppTextStyle.custom(
                context,
                size: 22,
                leading: 28,
                weight: FontWeight.w700,
              ).copyWith(color: context.colorScheme.onSurface),
            ),
            actions: const [],
            top: TjPageToolbar.topOf(context),
          ),
          Expanded(
            child: ListView(
              padding: EdgeInsets.fromLTRB(
                TjSpace.pageGutter(context),
                TjSpace.xs,
                TjSpace.pageGutter(context),
                context.bottomInset + TjSpace.xxl,
              ),
              children: [
                Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 760),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      spacing: 18,
                      children: [
                        _AboutDesktopHeaderCard(
                          version: version,
                          updateTag: updateTag,
                          hasUpdate: hasUpdate,
                          isLoading: isLoading,
                          onCheckUpdate: () => _checkUpdate(context, ref),
                        ),
                        TjSection(
                          first: true,
                          gutter: 0,
                          children: [
                            TjRow.nav(
                              title: l10n.onboardingOpenPanel,
                              onTap: () => dialogs.openUrl(userPanelUrl),
                            ),
                            if (kTianjiCloudBackupEnabled)
                              const _LastBackupRow(),
                          ],
                        ),
                        _AboutGroup(
                          title: l10n.businessLegal,
                          children: [
                            TjRow.nav(
                              title: l10n.businessOpenSource,
                              subtitle: l10n.businessOpenSourceProjects,
                              onTap: () => dialogs.openUrl(
                                'https://github.com/$repository',
                              ),
                            ),
                            TjRow.nav(
                              title: l10n.disclaimerPrivacyTitle,
                              onTap: () => BaseNavigator.push(
                                context,
                                const DisclaimerView(),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBusinessMobile(
    BuildContext context,
    WidgetRef ref,
    AppLocalizations l10n,
    bool isLoading,
  ) {
    final architecture = _architectureLabel();
    final version = businessVersionLabel(
      globalState.packageInfo.version,
      isPreview: globalState.isPreview,
      previewBuild: globalState.previewBuild,
    );
    final upToDate = ref.watch(updateCheckResultProvider) == true;
    final download = ref.watch(updateDownloadStateProvider);
    final updateTag = download?.tag;
    final hasUpdate =
        updateTag != null &&
        (parsePreviewTag(updateTag) != null ||
            compareVersions(
                  updateTag.replaceFirst(RegExp(r'^v'), ''),
                  globalState.packageInfo.version,
                ) >
                0);
    final versionParts = [
      '${l10n.businessVersion} $version',
      architecture,
      if (upToDate)
        l10n.alreadyLatest
      else if (hasUpdate)
        l10n.businessUpdateAvailable(updateTag.replaceFirst(RegExp(r'^v'), '')),
    ];
    const backupPage = BackupAndRestore();
    return ColoredBox(
      color: SurfaceLevel.page.colorOf(context.colorScheme),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _AboutMobileHeader(title: l10n.about),
          Expanded(
            child: ListView(
              padding: EdgeInsets.fromLTRB(
                TjSpace.sm,
                10,
                TjSpace.sm,
                context.bottomInset + TjSpace.xxl,
              ),
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: 18, bottom: 8),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const BusinessBrandMark(size: 96),
                      const SizedBox(height: 8),
                      Text(
                        appName,
                        style: AppTextStyle.custom(
                          context,
                          size: 20,
                          leading: 26,
                          weight: FontWeight.w700,
                        ).copyWith(color: context.colorScheme.onSurface),
                      ),
                      const SizedBox(height: 8),
                      SizedBox(
                        key: const ValueKey('about-update-status-slot'),
                        height: 36,
                        child: Center(
                          child: Text(
                            versionParts.join(' · '),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            textAlign: TextAlign.center,
                            style: TjText.footnote(context),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                if (kTianjiCloudBackupEnabled)
                  _AboutGroup(
                    title: l10n.backupAndRestore,
                    children: [
                      _WebDavBackupRow(
                        onTap: () => BaseNavigator.push(context, backupPage),
                      ),
                      TjRow.nav(
                        title: l10n.businessLocalExport,
                        onTap: () => BaseNavigator.push(context, backupPage),
                      ),
                      TjRow.nav(
                        title: l10n.businessRestoreFromFileWebDav,
                        onTap: () => BaseNavigator.push(context, backupPage),
                      ),
                    ],
                  ),
                const SizedBox(height: 10),
                _AboutGroup(
                  title: l10n.businessLegal,
                  children: [
                    TjRow.nav(
                      title: l10n.disclaimer,
                      onTap: () =>
                          BaseNavigator.push(context, const DisclaimerView()),
                    ),
                    TjRow.nav(
                      title: l10n.businessPrivacyTerms,
                      onTap: () =>
                          BaseNavigator.push(context, const DisclaimerView()),
                    ),
                    TjRow.nav(
                      title: l10n.businessOpenSource,
                      subtitle: l10n.businessOpenSourceDescription,
                      onTap: () =>
                          dialogs.openUrl('https://github.com/$repository'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _AboutGroup extends StatelessWidget {
  const _AboutGroup({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(TjSpace.md, 0, TjSpace.md, 6),
          child: Text(title, style: TjText.caption(context)),
        ),
        TjSection(first: true, gutter: 0, children: children),
      ],
    );
  }
}

class _AboutMobileHeader extends StatelessWidget {
  const _AboutMobileHeader({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    final canPop = Navigator.maybeOf(context)?.canPop() ?? false;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        TjSpace.sm,
        MediaQuery.paddingOf(context).top + 18,
        TjSpace.sm,
        6,
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 40),
        child: Row(
          children: [
            if (canPop) ...[
              const _AboutBackButton(),
              const SizedBox(width: 10),
            ],
            Expanded(
              child: Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyle.custom(
                  context,
                  size: 17,
                  leading: 22,
                  weight: FontWeight.w600,
                ).copyWith(color: context.colorScheme.onSurface),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AboutBackButton extends StatelessWidget {
  const _AboutBackButton();

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;
    return SizedBox.square(
      dimension: 36,
      child: DecoratedBox(
        decoration: ShapeDecoration(
          color: context.raisedSurfaceLevel.colorOf(scheme),
          shape: AppShape.all(12),
        ),
        child: IconButton(
          padding: EdgeInsets.zero,
          tooltip: context.appLocalizations.back,
          onPressed: () => context.safeNestedPop(),
          icon: const GlyphIcon(AppGlyphs.arrowBack, size: 20),
        ),
      ),
    );
  }
}

class _AboutDesktopHeaderCard extends StatelessWidget {
  const _AboutDesktopHeaderCard({
    required this.version,
    required this.updateTag,
    required this.hasUpdate,
    required this.isLoading,
    required this.onCheckUpdate,
  });

  final String version;
  final String? updateTag;
  final bool hasUpdate;
  final bool isLoading;
  final VoidCallback onCheckUpdate;

  @override
  Widget build(BuildContext context) {
    final l10n = context.appLocalizations;
    final scheme = context.colorScheme;
    return TjSection(
      first: true,
      gutter: 0,
      children: [
        Padding(
          padding: const EdgeInsets.all(TjSpace.lg),
          child: Row(
            children: [
              const BusinessBrandMark(size: 72),
              const SizedBox(width: 18),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 4,
                  children: [
                    Text.rich(
                      TextSpan(
                        children: [
                          TextSpan(
                            text: appName,
                            style: AppTextStyle.custom(
                              context,
                              size: 20,
                              leading: 26,
                              weight: FontWeight.w700,
                            ).copyWith(color: scheme.onSurface),
                          ),
                          TextSpan(
                            text: '  TIANJI CLOUD',
                            style:
                                AppTextStyle.custom(
                                  context,
                                  size: 10,
                                  leading: 14,
                                ).copyWith(
                                  color: scheme.onSurfaceVariant,
                                  letterSpacing: 1.6,
                                ),
                          ),
                        ],
                      ),
                    ),
                    Text(
                      '${l10n.businessClientVersion} $version',
                      style: TjText.footnote(context),
                    ),
                  ],
                ),
              ),
              if (hasUpdate) ...[
                const SizedBox(width: 12),
                TjChip(
                  label: l10n.businessUpdateAvailable(
                    updateTag!.replaceFirst(RegExp(r'^v'), ''),
                  ),
                  tone: TjChipTone.brand,
                ),
              ],
              const SizedBox(width: 12),
              TjButton.secondary(
                label: l10n.checkUpdate,
                busy: isLoading,
                onPressed: isLoading ? null : onCheckUpdate,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _LastBackupRow extends StatelessWidget {
  const _LastBackupRow();

  @override
  Widget build(BuildContext context) {
    final l10n = context.appLocalizations;
    return FutureBuilder<int?>(
      future: preferences.getLastBackupAt(),
      builder: (context, snapshot) => TjRow.value(
        title: l10n.lastBackupTime,
        value: _backupTimeValue(l10n, snapshot.data),
      ),
    );
  }
}

class _WebDavBackupRow extends StatelessWidget {
  const _WebDavBackupRow({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.appLocalizations;
    return TjRow.nav(
      title: l10n.businessWebDavBackup,
      value: l10n.businessNotSet,
      onTap: onTap,
    );
  }
}

String _backupTimeValue(AppLocalizations l10n, int? milliseconds) {
  if (milliseconds == null) return l10n.businessNotSet;
  final value = DateTime.fromMillisecondsSinceEpoch(milliseconds).toLocal();
  String two(int number) => number.toString().padLeft(2, '0');
  return '${two(value.month)}-${two(value.day)} '
      '${two(value.hour)}:${two(value.minute)}';
}

String _architectureLabel() =>
    Abi.current().toString().split('.').last.split('_').last;

String businessVersionLabel(
  String version, {
  required bool isPreview,
  required int previewBuild,
}) => isPreview
    ? '$version-preview.${previewBuild.toString().padLeft(10, '0')}'
    : version;

class _AboutHero extends StatelessWidget {
  final bool isCheckingUpdate;
  final VoidCallback onCheckUpdate;
  final VoidCallback onEnterDeveloperMode;

  const _AboutHero({
    required this.isCheckingUpdate,
    required this.onCheckUpdate,
    required this.onEnterDeveloperMode,
  });

  static const _logoSize = 96.0;
  static const _logoInset = 14.0;

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.colorScheme;
    final appLocalizations = context.appLocalizations;
    final logo = _DeveloperModeDetector(
      onEnterDeveloperMode: onEnterDeveloperMode,
      child: DecoratedBox(
        decoration: ShapeDecoration(
          color: context.raisedSurfaceLevel.colorOf(colorScheme),
          shape: AppShape.all(AppCorner.fit(_logoSize)),
        ),
        child: Padding(
          padding: const EdgeInsets.all(_logoInset),
          child: Image.asset(
            'assets/images/icon.png',
            width: _logoSize - _logoInset * 2,
            height: _logoSize - _logoInset * 2,
          ),
        ),
      ),
    );
    final details = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(appName, style: AppTextStyle.title2.of(context, emphasized: true)),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          alignment: WrapAlignment.center,
          children: [
            _Pill(
              label:
                  'v${installedVersionLabel(globalState.packageInfo.version, isPreview: globalState.isPreview, previewBuild: globalState.previewBuild, previewLabel: context.appLocalizations.preview)}',
              color: colorScheme.primary,
              foregroundColor: colorScheme.onPrimary,
            ),
            _Pill(
              label: 'GPL-3.0',
              color: context.raisedSurfaceLevel.colorOf(colorScheme),
              foregroundColor: colorScheme.onSurfaceVariant,
            ),
          ],
        ),
        const SizedBox(height: 16),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Text(
            appLocalizations.desc,
            textAlign: TextAlign.center,
            style: AppTextStyle.subheadline
                .of(context)
                .copyWith(color: colorScheme.onSurfaceVariant, height: 1.5),
          ),
        ),
        const SizedBox(height: 20),
        TonalButton(
          size: TonalButtonSize.bar,
          glyph: AppGlyphs.sync,
          label: appLocalizations.checkUpdate,
          onPressed: isCheckingUpdate ? null : onCheckUpdate,
        ),
      ],
    );
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
      child: LayoutBuilder(
        builder: (context, constraints) => constraints.maxWidth >= 720
            ? Row(
                mainAxisAlignment: MainAxisAlignment.center,
                spacing: 24,
                children: [
                  logo,
                  Flexible(child: details),
                ],
              )
            : Column(children: [logo, const SizedBox(height: 20), details]),
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  final String label;
  final Color color;
  final Color foregroundColor;

  const _Pill({
    required this.label,
    required this.color,
    required this.foregroundColor,
  });

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: ShapeDecoration(color: color, shape: AppShape.full),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        child: Text(
          label,
          style: AppTextStyle.caption1
              .of(context, emphasized: true)
              .copyWith(color: foregroundColor),
        ),
      ),
    );
  }
}

class _LinkBadge extends StatelessWidget {
  final Glyph glyph;

  const _LinkBadge({required this.glyph});

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.colorScheme;
    return DecoratedBox(
      decoration: ShapeDecoration(
        color: context.raisedSurfaceLevel.colorOf(colorScheme),
        shape: AppShape.md,
      ),
      child: SizedBox.square(
        dimension: 40,
        child: Center(
          child: GlyphIcon(
            glyph,
            size: 20,
            color: colorScheme.onSurfaceVariant,
          ),
        ),
      ),
    );
  }
}

class _DeveloperModeDetector extends StatefulWidget {
  final Widget child;
  final VoidCallback onEnterDeveloperMode;

  const _DeveloperModeDetector({
    required this.child,
    required this.onEnterDeveloperMode,
  });

  @override
  State<_DeveloperModeDetector> createState() => _DeveloperModeDetectorState();
}

class _DeveloperModeDetectorState extends State<_DeveloperModeDetector> {
  int _counter = 0;
  Timer? _timer;

  void _handleTap() {
    _counter++;
    if (_counter >= 5) {
      widget.onEnterDeveloperMode();
      _resetCounter();
    } else {
      _timer?.cancel();
      _timer = Timer(const Duration(seconds: 1), _resetCounter);
    }
  }

  void _resetCounter() {
    _counter = 0;
    _timer?.cancel();
    _timer = null;
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(onTap: _handleTap, child: widget.child);
  }
}
