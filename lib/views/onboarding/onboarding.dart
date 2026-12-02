import 'dart:async';
import 'dart:math' as math;

import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/common/residential.dart';
import 'package:fl_clash/common/service_probe.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/models/models.dart';
import 'package:fl_clash/pages/scan.dart';
import 'package:fl_clash/providers/outbound_ip.dart';
import 'package:fl_clash/providers/providers.dart';
import 'package:fl_clash/providers/routed_probe.dart';
import 'package:fl_clash/state.dart';
import 'package:fl_clash/ui/business_brand_mark.dart';
import 'package:fl_clash/ui/icons/icons.dart';
import 'package:fl_clash/ui/tj/tj.dart';
import 'package:fl_clash/views/dashboard/business_theme.dart';
import 'package:fl_clash/views/dashboard/probe_start_hold.dart';
import 'package:fl_clash/widgets/widgets.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'plan_card.dart';

class OnboardingView extends ConsumerWidget {
  const OnboardingView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(onboardingProvider);
    final useDesktopSplit =
        MediaQuery.sizeOf(context).width >= 1100 &&
        MediaQuery.sizeOf(context).height >= 620 &&
        MediaQuery.textScalerOf(context).scale(1) < 1.25 &&
        !context.isMobileView;
    return Surface(
      color: SurfaceLevel.page.colorOf(context.colorScheme),
      child: _OnboardingBackdrop(
        child: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              if (BusinessTheme.of(context) &&
                  context.isMobileView &&
                  state is OnboardingFailed) {
                return _BusinessFailedMobileView(
                  failure: state.failure,
                  url: state.url,
                );
              }
              final gutter = TjSpace.pageGutter(context);
              return SingleChildScrollView(
                padding: useDesktopSplit
                    ? EdgeInsets.zero
                    : EdgeInsets.symmetric(
                        horizontal: gutter,
                        vertical: TjSpace.xl,
                      ),
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minHeight: math.max(
                      0,
                      constraints.maxHeight -
                          (useDesktopSplit ? 0 : TjSpace.xl * 2),
                    ),
                  ),
                  child: useDesktopSplit
                      ? _DesktopOnboardingLayout(
                          state: state,
                          content: _onboardingContent(state),
                          minHeight: constraints.maxHeight,
                        )
                      : Center(
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 520),
                            child: _onboardingContent(state),
                          ),
                        ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

Widget _onboardingContent(OnboardingState state) => switch (state) {
  OnboardingWelcome() || OnboardingDone() => const _WelcomeView(),
  OnboardingConfirm(:final url) => _ConfirmView(url: url),
  OnboardingImporting() => const _ProgressView(
    titleKey: _ProgressTitle.importing,
  ),
  OnboardingImported(:final profileId, :final proxyCount) => _ImportedView(
    profileId: profileId,
    proxyCount: proxyCount,
  ),
  OnboardingFailed(:final failure, :final url) => _FailedView(
    failure: failure,
    url: url,
  ),
  OnboardingConnecting() || OnboardingConnected() => const _ConnectView(),
};

class _DesktopOnboardingLayout extends StatelessWidget {
  const _DesktopOnboardingLayout({
    required this.state,
    required this.content,
    required this.minHeight,
  });

  final OnboardingState state;
  final Widget content;
  final double minHeight;

  @override
  Widget build(BuildContext context) {
    final activeStep = _onboardingActiveStep(state);
    final business = BusinessTheme.of(context) && system.isDesktop;
    return ConstrainedBox(
      constraints: BoxConstraints(minHeight: minHeight),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(
              width: 460,
              child: _OnboardingBrandPanel(business: business),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 56,
                  vertical: 36,
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _OnboardingSteps(activeStep: activeStep),
                    const SizedBox(height: TjSpace.xxl),
                    Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 520),
                        child: content,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _OnboardingBrandPanel extends StatelessWidget {
  const _OnboardingBrandPanel({required this.business});

  final bool business;

  @override
  Widget build(BuildContext context) {
    final l10n = context.appLocalizations;
    final scheme = context.colorScheme;
    final facts = [
      l10n.businessOnboardingFactImport,
      l10n.businessOnboardingFactStatus,
      l10n.businessOnboardingFactDashboard,
    ];
    return ColoredBox(
      color: Color.alphaBlend(
        scheme.primary.withValues(alpha: 0.10),
        SurfaceLevel.card.colorOf(scheme),
      ),
      child: Padding(
        padding: const EdgeInsets.all(TjSpace.xxl),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const BusinessBrandMark(size: 48),
            const SizedBox(height: TjSpace.xl),
            Text(appName, style: TjText.title2(context)),
            const SizedBox(height: TjSpace.sm),
            Text(
              business
                  ? l10n.businessOnboardingHeroTitle
                  : l10n.onboardingTitle,
              style: TjText.title1(context),
            ),
            const SizedBox(height: TjSpace.sm),
            if (business)
              for (final fact in facts)
                Padding(
                  padding: const EdgeInsets.only(bottom: TjSpace.sm),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('•', style: TjText.body(context)),
                      const SizedBox(width: TjSpace.xs),
                      Expanded(child: Text(fact, style: TjText.body(context))),
                    ],
                  ),
                )
            else
              Text(l10n.onboardingDescription, style: TjText.body(context)),
            const Spacer(),
            TjButton.plain(
              label: l10n.onboardingNoSubscription,
              onPressed: () => dialogs.openUrl(userPanelUrl),
            ),
          ],
        ),
      ),
    );
  }
}

class _OnboardingSteps extends StatelessWidget {
  const _OnboardingSteps({required this.activeStep});

  final int activeStep;

  @override
  Widget build(BuildContext context) {
    final l10n = context.appLocalizations;
    final labels = [
      l10n.onboardingPasteFromClipboard,
      l10n.onboardingConfirmTitle,
      l10n.onboardingConnect,
    ];
    return Wrap(
      alignment: WrapAlignment.center,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: TjSpace.sm,
      runSpacing: TjSpace.xs,
      children: [
        for (var i = 0; i < labels.length; i++)
          _OnboardingStep(index: i, activeStep: activeStep, label: labels[i]),
      ],
    );
  }
}

class _OnboardingStep extends StatelessWidget {
  const _OnboardingStep({
    required this.index,
    required this.activeStep,
    required this.label,
  });

  final int index;
  final int activeStep;
  final String label;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;
    final selected = index == activeStep;
    final done = index < activeStep;
    final foreground = done
        ? scheme.onPrimary
        : selected
        ? scheme.primary
        : scheme.onSurfaceVariant;
    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: TjSpace.xs,
      children: [
        DecoratedBox(
          decoration: ShapeDecoration(
            color: done ? scheme.primary : SurfaceLevel.inset.colorOf(scheme),
            shape: AppShape.circle,
          ),
          child: SizedBox.square(
            dimension: 26,
            child: Center(
              child: Text(
                done ? '✓' : '${index + 1}',
                style: TjText.caption(context).copyWith(color: foreground),
              ),
            ),
          ),
        ),
        Text(
          label,
          style: TjText.caption(context).copyWith(
            color: done || selected
                ? scheme.onSurface
                : scheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

class _OnboardingBackdrop extends StatelessWidget {
  const _OnboardingBackdrop({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final isDark = context.colorScheme.brightness == Brightness.dark;
    final primary = context.colorScheme.primary;
    return Stack(
      fit: StackFit.expand,
      children: [
        Positioned.fill(
          child: IgnorePointer(
            child: RepaintBoundary(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: RadialGradient(
                    center: const Alignment(-0.9, -0.85),
                    radius: 1.05,
                    colors: [
                      primary.withValues(alpha: isDark ? 0.22 : 0.13),
                      primary.withValues(alpha: 0),
                    ],
                  ),
                ),
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: RadialGradient(
                      center: const Alignment(0.95, 0.7),
                      radius: 0.95,
                      colors: [
                        primary.withValues(alpha: isDark ? 0.14 : 0.10),
                        primary.withValues(alpha: 0),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        child,
      ],
    );
  }
}

Future<void> _importUrl(WidgetRef ref, String url) async {
  final onboarding = ref.read(onboardingProvider.notifier);
  final profiles = ref.read(profilesActionProvider.notifier);
  final core = ref.read(coreHandlerProvider);
  onboarding.importing();
  Profile? saved;
  try {
    saved = await profiles.importForOnboarding(url);
    final config = await core.readConfig(saved.id);
    final proxies = config['proxies'];
    final proxyCount = proxies is List ? proxies.length : 0;
    if (proxyCount == 0) {
      await profiles.deleteProfile(saved.id);
      onboarding.failed(ImportFailure.empty, url: url);
      return;
    }
    onboarding.imported(profileId: saved.id, proxyCount: proxyCount);
  } catch (error) {
    // A profile saved before the failure would surface as a stray entry once
    // the user leaves the flow.
    if (saved != null) {
      await profiles.deleteProfile(saved.id);
    }
    onboarding.failed(classifyImportError(error), url: url);
  }
}

void _finishTo(WidgetRef ref, PageLabel page) {
  ref.read(onboardingProvider.notifier).finish();
  ref.read(currentPageLabelProvider.notifier).toPage(page);
}

class _WelcomeView extends ConsumerWidget {
  const _WelcomeView();

  Future<void> _paste(BuildContext context, WidgetRef ref) async {
    final emptyMessage = context.appLocalizations.onboardingClipboardEmpty;
    String? text;
    try {
      text = (await Clipboard.getData('text/plain'))?.text?.trim();
    } catch (_) {
      text = null;
    }
    if (text == null || text.isEmpty) {
      dialogs.showBanner(emptyMessage);
      return;
    }
    final url = subscriptionUrlFromText(text);
    if (url == null) {
      ref
          .read(onboardingProvider.notifier)
          .failed(ImportFailure.notSubscription);
      return;
    }
    ref.read(onboardingProvider.notifier).confirm(url);
  }

  Future<void> _scan(BuildContext context, WidgetRef ref) async {
    String? text;
    if (system.isDesktop) {
      text = await globalState.safeRun<String?>(picker.pickerConfigQRCode);
    } else {
      text = await BaseNavigator.push<String>(context, const ScanPage());
      if (text != null && context.mounted) {
        await whenRouteUncovered(context);
      }
    }
    if (text == null) return;
    final url = subscriptionUrlFromText(text);
    if (url == null) {
      ref
          .read(onboardingProvider.notifier)
          .failed(ImportFailure.notSubscription);
      return;
    }
    ref.read(onboardingProvider.notifier).confirm(url);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (BusinessTheme.of(context) && system.isDesktop) {
      return _BusinessOnboardingImport(onScan: () => _scan(context, ref));
    }
    final appLocalizations = context.appLocalizations;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Center(child: BusinessBrandMark(size: 56)),
        const SizedBox(height: TjSpace.xxl),
        Text(
          appLocalizations.onboardingTitle,
          textAlign: TextAlign.center,
          style: TjText.title1(context),
        ),
        const SizedBox(height: TjSpace.sm),
        Text(
          appLocalizations.onboardingDescription,
          textAlign: TextAlign.center,
          style: TjText.footnote(context),
        ),
        const SizedBox(height: TjSpace.xxl),
        TjButton.primary(
          label: appLocalizations.onboardingPasteFromClipboard,
          onPressed: () => _paste(context, ref),
        ),
        const SizedBox(height: TjSpace.xs),
        TjButton.secondary(
          label: appLocalizations.onboardingScanQr,
          icon: const GlyphIcon(AppGlyphs.qrCode),
          onPressed: () => _scan(context, ref),
        ),
        const SizedBox(height: TjSpace.xl),
        Text(
          appLocalizations.onboardingPrivacyNote,
          textAlign: TextAlign.center,
          style: TjText.footnote(context),
        ),
        const SizedBox(height: TjSpace.md),
        TjButton.plain(
          label: appLocalizations.onboardingNoSubscription,
          onPressed: () => dialogs.openUrl(userPanelUrl),
        ),
      ],
    );
  }
}

class _BusinessOnboardingImport extends ConsumerStatefulWidget {
  const _BusinessOnboardingImport({required this.onScan});

  final Future<void> Function() onScan;

  @override
  ConsumerState<_BusinessOnboardingImport> createState() =>
      _BusinessOnboardingImportState();
}

class _BusinessOnboardingImportState
    extends ConsumerState<_BusinessOnboardingImport> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _continue() {
    final url = subscriptionUrlFromText(_controller.text.trim());
    if (url == null) {
      ref
          .read(onboardingProvider.notifier)
          .failed(ImportFailure.notSubscription);
      return;
    }
    ref.read(onboardingProvider.notifier).confirm(url);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.appLocalizations;
    final colorScheme = context.colorScheme;
    return TjSection(
      first: true,
      gutter: 0,
      children: [
        Padding(
          padding: const EdgeInsets.all(TjSpace.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(l.businessOnboardingUrlLabel, style: TjText.title2(context)),
              const SizedBox(height: TjSpace.sm),
              DecoratedBox(
                decoration: ShapeDecoration(
                  color: SurfaceLevel.inset.colorOf(colorScheme),
                  shape: AppShape.all(TjRadius.field),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: TjSpace.md),
                  child: TextField(
                    controller: _controller,
                    keyboardType: TextInputType.url,
                    autocorrect: false,
                    decoration: InputDecoration(
                      hintText: l.businessOnboardingUrlHint,
                      contentPadding: const EdgeInsets.symmetric(
                        vertical: TjSpace.md,
                      ),
                    ),
                    style: TjText.body(context).toJetBrainsMono,
                    onSubmitted: (_) => _continue(),
                  ),
                ),
              ),
              const SizedBox(height: TjSpace.xl),
              TjButton.primary(
                label: l.businessOnboardingImportConnect,
                onPressed: _continue,
              ),
              const SizedBox(height: TjSpace.xs),
              TjButton.secondary(
                label: l.businessOnboardingScanFile,
                onPressed: () => widget.onScan(),
              ),
              const SizedBox(height: TjSpace.md),
              Text(
                l.onboardingPrivacyNote,
                textAlign: TextAlign.center,
                style: TjText.footnote(context),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ConfirmView extends ConsumerWidget {
  const _ConfirmView({required this.url});

  final String url;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final appLocalizations = context.appLocalizations;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TjSection(
          first: true,
          gutter: 0,
          title: appLocalizations.onboardingConfirmTitle,
          footer: appLocalizations.onboardingConfirmNote,
          children: [
            Padding(
              padding: const EdgeInsets.all(TjSpace.md),
              child: SelectableText(
                url,
                textAlign: TextAlign.center,
                style: TjText.body(context).toJetBrainsMono,
              ),
            ),
          ],
        ),
        const SizedBox(height: TjSpace.xxl),
        Row(
          spacing: TjSpace.xs,
          children: [
            Expanded(
              child: TjButton.secondary(
                label: appLocalizations.cancel,
                onPressed: () =>
                    ref.read(onboardingProvider.notifier).welcome(),
              ),
            ),
            Expanded(
              child: TjButton.primary(
                label: appLocalizations.import,
                onPressed: () => _importUrl(ref, url),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

enum _ProgressTitle { importing, connecting, checking }

class _ProgressView extends StatelessWidget {
  const _ProgressView({required this.titleKey});

  final _ProgressTitle titleKey;

  @override
  Widget build(BuildContext context) {
    final appLocalizations = context.appLocalizations;
    final (title, description) = switch (titleKey) {
      _ProgressTitle.importing => (
        appLocalizations.onboardingImporting,
        appLocalizations.onboardingImportingDescription,
      ),
      _ProgressTitle.connecting => (
        appLocalizations.onboardingConnecting,
        appLocalizations.onboardingConnectingDescription,
      ),
      _ProgressTitle.checking => (
        appLocalizations.onboardingCheckingInternet,
        appLocalizations.onboardingConnectingDescription,
      ),
    };
    return TjSection(
      first: true,
      gutter: 0,
      children: [
        SizedBox(
          height: 220,
          child: Padding(
            padding: const EdgeInsets.all(TjSpace.xl),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const ActivityIndicator(size: 44),
                const SizedBox(height: TjSpace.xl),
                Text(
                  title,
                  textAlign: TextAlign.center,
                  style: TjText.title2(context),
                ),
                const SizedBox(height: TjSpace.xs),
                Text(
                  description,
                  textAlign: TextAlign.center,
                  style: TjText.footnote(context),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _ImportedView extends ConsumerWidget {
  const _ImportedView({required this.profileId, required this.proxyCount});

  final int profileId;
  final int proxyCount;

  Future<void> _connect(BuildContext context, WidgetRef ref) async {
    if (system.isAndroid) {
      final proceed = await _showVpnAuthorizationSheet(context);
      if (!proceed) return;
    }
    ref.read(onboardingProvider.notifier).connecting();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final appLocalizations = context.appLocalizations;
    final profile = ref.watch(
      profilesProvider.select((profiles) => profiles.getProfile(profileId)),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Center(
          child: TjChip(
            label: appLocalizations.onboardingImported(proxyCount),
            tone: TjChipTone.ok,
            dot: true,
          ),
        ),
        const SizedBox(height: TjSpace.xl),
        OnboardingPlanCard(info: profile?.subscriptionInfo),
        const SizedBox(height: TjSpace.xxl),
        TjButton.primary(
          label: appLocalizations.onboardingConnect,
          onPressed: () => _connect(context, ref),
        ),
        const SizedBox(height: TjSpace.xs),
        TjButton.plain(
          label: appLocalizations.onboardingNotNow,
          onPressed: () => _finishTo(ref, PageLabel.dashboard),
        ),
        const SizedBox(height: TjSpace.xs),
        Text(
          appLocalizations.onboardingPrivacyNote,
          textAlign: TextAlign.center,
          style: TjText.footnote(context),
        ),
      ],
    );
  }
}

Future<bool> _showVpnAuthorizationSheet(BuildContext context) async {
  final appLocalizations = context.appLocalizations;
  final proceed = await showTjSheet<bool>(
    context,
    title: appLocalizations.onboardingVpnTitle,
    child: Text(
      appLocalizations.onboardingVpnDescription,
      style: TjText.body(context),
    ),
    secondary: Builder(
      builder: (sheetContext) => TjButton.secondary(
        label: appLocalizations.onboardingNotNow,
        onPressed: () => Navigator.of(sheetContext).pop(false),
      ),
    ),
    primary: Builder(
      builder: (sheetContext) => TjButton.primary(
        label: appLocalizations.onboardingContinue,
        onPressed: () => Navigator.of(sheetContext).pop(true),
      ),
    ),
  );
  return proceed == true;
}

class _FailedView extends ConsumerWidget {
  const _FailedView({required this.failure, this.url});

  final ImportFailure failure;
  final String? url;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final appLocalizations = context.appLocalizations;
    final (title, description) = switch (failure) {
      ImportFailure.expired => (
        appLocalizations.onboardingFailureExpiredTitle,
        appLocalizations.onboardingFailureExpiredDescription,
      ),
      ImportFailure.unreachable => (
        appLocalizations.onboardingFailureUnreachableTitle,
        appLocalizations.onboardingFailureUnreachableDescription,
      ),
      ImportFailure.empty => (
        appLocalizations.onboardingFailureEmptyTitle,
        appLocalizations.onboardingFailureEmptyDescription,
      ),
      ImportFailure.notSubscription => (
        appLocalizations.onboardingFailureNotSubscriptionTitle,
        appLocalizations.onboardingFailureNotSubscriptionDescription,
      ),
      ImportFailure.unknown => (
        appLocalizations.onboardingFailureUnknownTitle,
        appLocalizations.onboardingFailureUnknownDescription,
      ),
    };
    void retry() {
      final url = this.url;
      if (url == null) {
        ref.read(onboardingProvider.notifier).welcome();
      } else {
        _importUrl(ref, url);
      }
    }

    void pasteAgain() => ref.read(onboardingProvider.notifier).welcome();

    final (primaryLabel, primaryAction) = switch (failure) {
      ImportFailure.expired ||
      ImportFailure.empty ||
      ImportFailure.notSubscription => (
        appLocalizations.onboardingOpenPanel,
        () => dialogs.openUrl(userPanelUrl),
      ),
      ImportFailure.unreachable => (
        appLocalizations.onboardingViewStatus,
        () => dialogs.openUrl(statusPageUrl),
      ),
      ImportFailure.unknown => (appLocalizations.retry, retry),
    };
    final (secondaryLabel, secondaryAction) = switch (failure) {
      ImportFailure.expired || ImportFailure.notSubscription => (
        appLocalizations.onboardingPasteAgain,
        pasteAgain,
      ),
      ImportFailure.unreachable ||
      ImportFailure.empty => (appLocalizations.retry, retry),
      ImportFailure.unknown => (
        appLocalizations.onboardingPasteAgain,
        pasteAgain,
      ),
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TjNotice(
          level: TjNoticeLevel.danger,
          title: title,
          message: description,
        ),
        const SizedBox(height: TjSpace.xxl),
        TjButton.primary(label: primaryLabel, onPressed: primaryAction),
        const SizedBox(height: TjSpace.xs),
        TjButton.secondary(label: secondaryLabel, onPressed: secondaryAction),
      ],
    );
  }
}

class _BusinessFailedMobileView extends ConsumerWidget {
  const _BusinessFailedMobileView({required this.failure, this.url});

  final ImportFailure failure;
  final String? url;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.appLocalizations;
    final step = _onboardingActiveStep(OnboardingFailed(failure, url: url));
    final profiles = ref.watch(profilesProvider);
    final profile = profiles
        .where((item) => url != null && item.url == url)
        .firstOrNull;
    final info = profile?.subscriptionInfo;
    final expiryDate = info?.expireDate;
    final title = failure == ImportFailure.expired
        ? l10n.businessOnboardingFailedExpiredTitle
        : switch (failure) {
            ImportFailure.expired => l10n.onboardingFailureExpiredTitle,
            ImportFailure.unreachable => l10n.onboardingFailureUnreachableTitle,
            ImportFailure.empty => l10n.onboardingFailureEmptyTitle,
            ImportFailure.notSubscription =>
              l10n.onboardingFailureNotSubscriptionTitle,
            ImportFailure.unknown => l10n.onboardingFailureUnknownTitle,
          };
    final description = failure == ImportFailure.expired && expiryDate != null
        ? l10n.businessOnboardingFailedExpiredDescription(expiryDate.show)
        : switch (failure) {
            ImportFailure.expired => l10n.onboardingFailureExpiredDescription,
            ImportFailure.unreachable =>
              l10n.onboardingFailureUnreachableDescription,
            ImportFailure.empty => l10n.onboardingFailureEmptyDescription,
            ImportFailure.notSubscription =>
              l10n.onboardingFailureNotSubscriptionDescription,
            ImportFailure.unknown => l10n.onboardingFailureUnknownDescription,
          };
    Future<void> retry() async {
      if (url == null) {
        ref.read(onboardingProvider.notifier).welcome();
      } else {
        await _importUrl(ref, url!);
      }
    }

    final expired = failure == ImportFailure.expired && userPanelUrl.isNotEmpty;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(
              TjSpace.lg,
              TjSpace.lg,
              TjSpace.lg,
              TjSpace.sm,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _OnboardingFailureProgress(step: step),
                const SizedBox(height: TjSpace.xxl),
                TjNotice(
                  level: TjNoticeLevel.danger,
                  title: title,
                  message: description,
                ),
                const SizedBox(height: TjSpace.xl),
                _BusinessFailureSubscriptionCard(
                  url: url,
                  profile: profile,
                  expiryDate: expiryDate,
                ),
                if (profiles.isNotEmpty) ...[
                  const SizedBox(height: TjSpace.sm),
                  TjNotice(
                    level: TjNoticeLevel.info,
                    title: l10n.businessOnboardingFailedRetainedConfig,
                  ),
                ],
              ],
            ),
          ),
        ),
        Padding(
          padding: EdgeInsets.fromLTRB(
            TjSpace.lg,
            TjSpace.xs,
            TjSpace.lg,
            TjSpace.sm + context.bottomInset,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (expired) ...[
                TjButton.primary(
                  label: l10n.businessOnboardingFailedRenew,
                  onPressed: () => dialogs.openUrl(userPanelUrl),
                ),
                const SizedBox(height: TjSpace.xs),
                TjButton.secondary(
                  label: l10n.businessOnboardingFailedRetry,
                  onPressed: retry,
                ),
              ] else
                TjButton.primary(
                  label: l10n.businessOnboardingFailedRetry,
                  onPressed: retry,
                ),
              const SizedBox(height: TjSpace.xxs),
              TjButton.plain(
                label: l10n.businessOnboardingFailedChangeLink,
                onPressed: () =>
                    ref.read(onboardingProvider.notifier).welcome(),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _OnboardingFailureProgress extends StatelessWidget {
  const _OnboardingFailureProgress({required this.step});

  final int step;

  @override
  Widget build(BuildContext context) {
    final l10n = context.appLocalizations;
    final scheme = context.colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            for (var index = 0; index < 3; index++) ...[
              if (index > 0) const SizedBox(width: TjSpace.xxs),
              Expanded(
                child: DecoratedBox(
                  decoration: ShapeDecoration(
                    color: index <= step
                        ? scheme.primary
                        : SurfaceLevel.block.colorOf(scheme),
                    shape: AppShape.all(TjSpace.xxs),
                  ),
                  child: const SizedBox(height: TjSpace.xxs),
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: TjSpace.xs),
        Text(
          l10n.businessOnboardingFailedStep(step + 1, 3),
          style: TjText.caption(context),
        ),
      ],
    );
  }
}

class _BusinessFailureSubscriptionCard extends StatelessWidget {
  const _BusinessFailureSubscriptionCard({
    required this.url,
    required this.profile,
    required this.expiryDate,
  });

  final String? url;
  final Profile? profile;
  final DateTime? expiryDate;

  @override
  Widget build(BuildContext context) {
    final l10n = context.appLocalizations;
    final info = profile?.subscriptionInfo;
    final expired = expiryDate != null && expiryDate!.isBefore(DateTime.now());
    final days = expired ? DateTime.now().difference(expiryDate!).inDays : null;
    return TjSection(
      first: true,
      gutter: 0,
      children: [
        Padding(
          padding: const EdgeInsets.all(TjSpace.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.businessOnboardingFailedPastedUrl,
                style: TjText.caption(context),
              ),
              const SizedBox(height: TjSpace.xxs),
              Text(
                url == null ? '' : maskTianjiSubscriptionUrl(url!),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TjText.footnote(context).toJetBrainsMono,
              ),
            ],
          ),
        ),
        if (info != null && profile!.label.isNotEmpty)
          TjRow.value(
            title: l10n.businessOnboardingFailedPackage,
            value: profile!.label,
          ),
        if (expired && days != null)
          TjRow.value(
            title: l10n.businessOnboardingFailedStatus,
            value: l10n.businessOnboardingFailedDays(days),
          ),
      ],
    );
  }
}

int _onboardingActiveStep(OnboardingState state) => switch (state) {
  OnboardingWelcome() || OnboardingDone() => 0,
  OnboardingConfirm() || OnboardingImporting() || OnboardingFailed() => 1,
  _ => 2,
};

class _ConnectView extends ConsumerStatefulWidget {
  const _ConnectView();

  @override
  ConsumerState<_ConnectView> createState() => _ConnectViewState();
}

class _ConnectViewState extends ConsumerState<_ConnectView>
    with ProbeStartHold<_ConnectView> {
  late final OutboundIpProbe _probe;
  var _started = false;

  @override
  void initState() {
    super.initState();
    _probe = ref.read(outboundIpProbeProvider.notifier)..watch(routedOutbound);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && ref.read(onboardingProvider) is OnboardingConnecting) {
        _start();
      }
    });
  }

  @override
  void dispose() {
    _probe.unwatch(routedOutbound);
    super.dispose();
  }

  Future<void> _start() async {
    if (_started) return;
    _started = true;
    final onboarding = ref.read(onboardingProvider.notifier);
    try {
      final applied = await ref
          .read(setupActionProvider.notifier)
          .setRunning(true);
      if (!mounted) return;
      if (applied) {
        onboarding.connected();
      } else {
        onboarding.connectFailed();
        dialogs.showBanner(
          context.appLocalizations.onboardingConnectFailed,
          level: BannerLevel.error,
        );
      }
    } catch (error) {
      if (!mounted) return;
      onboarding.connectFailed();
      dialogs.showBanner(
        userFacingErrorMessage(error, currentAppLocalizations),
        level: BannerLevel.error,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(onboardingProvider);
    final entry = ref.watch(
      outboundIpProbeProvider.select(
        (probes) => probes.entryOf(routedOutbound),
      ),
    );
    if (state is OnboardingConnecting) {
      return const _ProgressView(titleKey: _ProgressTitle.connecting);
    }
    final ipInfo = entry.value;
    final phase = shownPhase(entry);
    if (phase == ProbePhase.failed && ipInfo == null) {
      return const _ConnectFailedView();
    }
    if (phase == ProbePhase.fresh && ipInfo != null) {
      return _ConnectSuccessView(ipInfo: ipInfo);
    }
    return const _ProgressView(titleKey: _ProgressTitle.checking);
  }
}

class _ConnectSuccessView extends ConsumerWidget {
  const _ConnectSuccessView({required this.ipInfo});

  final IpInfo ipInfo;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final appLocalizations = context.appLocalizations;
    final countryCode = ipInfo.countryCode?.toUpperCase() ?? '';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Center(
          child: GlyphIcon(
            AppGlyphs.checkCircle,
            size: 60,
            color: context.colorScheme.primary,
          ),
        ),
        const SizedBox(height: TjSpace.sm),
        Text(
          appLocalizations.onboardingConnected,
          textAlign: TextAlign.center,
          style: TjText.title2(context),
        ),
        if (countryCode.isNotEmpty) ...[
          const SizedBox(height: TjSpace.xl),
          TjSection(
            first: true,
            gutter: 0,
            children: [
              TjRow.value(
                title: appLocalizations.onboardingExit,
                value: '${countryCode.countryFlagEmoji} $countryCode',
              ),
            ],
          ),
        ],
        const SizedBox(height: TjSpace.md),
        Center(
          child: TjChip(
            label: appLocalizations.onboardingInternetVerified,
            tone: TjChipTone.ok,
            dot: true,
          ),
        ),
        const SizedBox(height: TjSpace.xxl),
        TjButton.primary(
          label: appLocalizations.done,
          onPressed: () => _finishTo(ref, PageLabel.dashboard),
        ),
      ],
    );
  }
}

class _ConnectFailedView extends ConsumerWidget {
  const _ConnectFailedView();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final appLocalizations = context.appLocalizations;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TjNotice(
          level: TjNoticeLevel.danger,
          title: appLocalizations.onboardingConnectedNoInternet,
          message: appLocalizations.onboardingNodeUnavailable,
        ),
        const SizedBox(height: TjSpace.xxl),
        TjButton.primary(
          label: appLocalizations.onboardingSwitchNode,
          onPressed: () => _finishTo(ref, PageLabel.proxies),
        ),
      ],
    );
  }
}
