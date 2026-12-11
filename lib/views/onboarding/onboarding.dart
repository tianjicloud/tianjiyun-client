import 'dart:async';
import 'dart:math' as math;

import 'package:fl_clash/ui/business_style.dart';
import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/common/residential.dart';
import 'package:fl_clash/core/device/device_binding.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/models/models.dart';
import 'package:fl_clash/providers/providers.dart';
import 'package:fl_clash/views/profiles/add.dart'
    show canScanBindQr, scanAndBindDevice, scanBindLabel, showBindCodeDialog;
import 'package:fl_clash/views/profiles/bind_code.dart'
    show BindCodeAction, BindCodeField, bindDeviceWithCode;
import 'package:fl_clash/ui/tj/tj.dart';
import 'package:fl_clash/views/dashboard/business_theme.dart';
import 'package:fl_clash/widgets/widgets.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';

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
            if (useDesktopSplit) {
              return _DesktopOnboardingLayout(
                state: state,
                content: state is OnboardingWelcome || state is OnboardingDone
                    ? const _WelcomeView(desktop: true)
                    : _onboardingContent(state),
                minHeight: constraints.maxHeight,
              );
            }
            if (state is OnboardingWelcome || state is OnboardingDone) {
              return const _WelcomeView();
            }
            return SingleChildScrollView(
              padding: EdgeInsets.symmetric(
                horizontal: TjSpace.pageGutter(context),
                vertical: TjSpace.xl,
              ),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: math.max(
                    0,
                    constraints.maxHeight - TjSpace.xl * 2,
                  ),
                ),
                child: Center(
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
    final welcome = state is OnboardingWelcome || state is OnboardingDone;
    return ConstrainedBox(
      constraints: BoxConstraints(minHeight: minHeight),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(width: 420, child: _OnboardingBrandPanel()),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(40),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: math.max(0, minHeight - 80),
                ),
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _OnboardingSteps(activeStep: activeStep),
                      SizedBox(height: welcome ? 42 : TjSpace.xxl),
                      ConstrainedBox(
                        constraints: BoxConstraints(
                          maxWidth: welcome ? 640 : 520,
                        ),
                        child: content,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

const _brandGradient = LinearGradient(
  begin: Alignment(-0.35, -0.94),
  end: Alignment(0.35, 0.94),
  colors: [Color(0xFF1F5BFF), Color(0xFF2BD4FF)],
);

const _brandMarkAsset = 'assets_source/images/icon/tianjiyun-mark-v2.svg';

class _OnboardingBrandPanel extends StatelessWidget {
  const _OnboardingBrandPanel();

  @override
  Widget build(BuildContext context) {
    final l10n = context.appLocalizations;
    final facts = [
      l10n.businessOnboardingFactImport,
      l10n.businessOnboardingFactStatus,
      l10n.businessOnboardingFactDashboard,
    ];
    return DecoratedBox(
      decoration: const BoxDecoration(gradient: _brandGradient),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 48),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 22,
          children: [
            DecoratedBox(
              decoration: ShapeDecoration(
                color: const Color(0xEBFFFFFF),
                shape: AppShape.all(18),
              ),
              child: const SizedBox.square(
                dimension: 64,
                child: Center(child: _OnboardingMark(width: 44, height: 32)),
              ),
            ),
            Text(
              l10n.businessOnboardingHeroTitle,
              style: TjText.title1(context).copyWith(color: Colors.white),
            ),
            for (final (index, fact) in facts.indexed)
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: TjSpace.sm,
                children: [
                  DecoratedBox(
                    decoration: const ShapeDecoration(
                      color: Color(0x38FFFFFF),
                      shape: AppShape.circle,
                    ),
                    child: SizedBox.square(
                      dimension: 26,
                      child: Center(
                        child: Text(
                          '${index + 1}',
                          style: AppTextStyle.custom(
                            context,
                            size: 13,
                            leading: 18,
                            weight: FontWeight.w700,
                          ).copyWith(color: Colors.white),
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    child: Text(
                      fact,
                      style: TjText.subheadline(
                        context,
                      ).copyWith(color: Colors.white, height: 26 / 15),
                    ),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}

class _OnboardingMark extends StatelessWidget {
  const _OnboardingMark({required this.width, required this.height});

  final double width;
  final double height;

  @override
  Widget build(BuildContext context) {
    return SvgPicture.asset(
      _brandMarkAsset,
      width: width,
      height: height,
      fit: BoxFit.contain,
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
      l10n.bindDevice,
      l10n.onboardingConfirmTitle,
      l10n.onboardingConnect,
    ];
    final lineColor = context.colorScheme.onSurface.withValues(alpha: 0.06);
    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: 10,
      children: [
        for (var i = 0; i < labels.length; i++) ...[
          if (i > 0)
            SizedBox(width: 40, height: 1, child: ColoredBox(color: lineColor)),
          _OnboardingStep(index: i, active: i == activeStep, label: labels[i]),
        ],
      ],
    );
  }
}

class _OnboardingStep extends StatelessWidget {
  const _OnboardingStep({
    required this.index,
    required this.active,
    required this.label,
  });

  final int index;
  final bool active;
  final String label;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;
    final foreground = active ? scheme.onSurface : scheme.onSurfaceVariant;
    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: TjSpace.xs,
      children: [
        DecoratedBox(
          decoration: ShapeDecoration(
            color: active ? scheme.primary : SurfaceLevel.inset.colorOf(scheme),
            shape: AppShape.circle,
          ),
          child: SizedBox.square(
            dimension: 22,
            child: Center(
              child: Text(
                '${index + 1}',
                style:
                    AppTextStyle.custom(
                      context,
                      size: 12,
                      leading: 16,
                      weight: active ? FontWeight.w700 : FontWeight.w400,
                    ).copyWith(
                      color: active
                          ? scheme.onPrimary
                          : scheme.onSurfaceVariant,
                    ),
              ),
            ),
          ),
        ),
        Text(
          label,
          style: AppTextStyle.footnote
              .of(context, emphasized: active)
              .copyWith(color: foreground),
        ),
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
  } on MessageException catch (error) {
    if (saved != null) {
      await profiles.deleteProfile(saved.id);
    }
    dialogs.showBanner(error.message, level: BannerLevel.error);
    onboarding.failed(ImportFailure.notSubscription, url: url);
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
  const _WelcomeView({this.desktop = false});

  final bool desktop;

  Future<void> _scan(BuildContext context, WidgetRef ref) async {
    final bound = await scanAndBindDevice(context, ref);
    if (bound && context.mounted) {
      _finishTo(ref, PageLabel.dashboard);
    }
  }

  Future<void> _enterCode(BuildContext context, WidgetRef ref) async {
    final bound = await showBindCodeDialog(context, ref);
    if (bound && context.mounted) {
      _finishTo(ref, PageLabel.dashboard);
    }
  }

  Future<void> _openPanel() => dialogs.openUrl(userDevicesUrl);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (desktop) return const _DesktopWelcomeView();
    final appLocalizations = context.appLocalizations;
    return LayoutBuilder(
      builder: (context, constraints) {
        return SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(12, 18, 12, 30),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: math.max(0, constraints.maxHeight - 48),
            ),
            child: IntrinsicHeight(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    child: Center(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: _WelcomeIntro(
                          title: appLocalizations.onboardingTitle,
                          description: appLocalizations.onboardingDescription,
                        ),
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      spacing: 10,
                      children: [
                        if (canScanBindQr) ...[
                          TjButton.primary(
                            label: scanBindLabel(appLocalizations),
                            onPressed: () => _scan(context, ref),
                          ),
                          TjButton.secondary(
                            label: appLocalizations.enterBindCode,
                            onPressed: () => _enterCode(context, ref),
                          ),
                        ] else
                          TjButton.primary(
                            label: appLocalizations.enterBindCode,
                            onPressed: () => _enterCode(context, ref),
                          ),
                        Padding(
                          padding: const EdgeInsets.only(top: 6),
                          child: Center(
                            child: _OnboardingTextLink(
                              label: appLocalizations.onboardingNoSubscription,
                              onPressed: _openPanel,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _WelcomeIntro extends StatelessWidget {
  const _WelcomeIntro({required this.title, required this.description});

  final String title;
  final String description;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      spacing: TjSpace.md,
      children: [
        const _OnboardingMark(width: 120, height: 87),
        Padding(
          padding: const EdgeInsets.only(top: 8),
          child: Text(
            title,
            textAlign: TextAlign.center,
            style: TjText.title1(context),
          ),
        ),
        Text(
          description,
          textAlign: TextAlign.center,
          style: TjText.subheadline(context),
        ),
      ],
    );
  }
}

class _DesktopWelcomeView extends ConsumerStatefulWidget {
  const _DesktopWelcomeView();

  @override
  ConsumerState<_DesktopWelcomeView> createState() =>
      _DesktopWelcomeViewState();
}

class _DesktopWelcomeViewState extends ConsumerState<_DesktopWelcomeView> {
  final _controller = TextEditingController();
  String? _error;
  bool _busy = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final l10n = context.appLocalizations;
    final value = _controller.text;
    if (value.trim().isEmpty) {
      setState(() => _error = l10n.emptyTip(l10n.enterBindCode));
      return;
    }
    if (parseBindingCodeInput(value) == null) {
      setState(() => _error = l10n.bindCodeInvalidError);
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    final error = await bindDeviceWithCode(ref, value);
    if (!mounted) return;
    if (error != null) {
      setState(() {
        _busy = false;
        _error = error;
      });
      return;
    }
    dialogs.showBanner(l10n.bindDeviceSuccess, level: BannerLevel.success);
    _finishTo(ref, PageLabel.dashboard);
  }

  Future<void> _scan() async {
    final bound = await scanAndBindDevice(context, ref);
    if (bound && mounted) {
      _finishTo(ref, PageLabel.dashboard);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.appLocalizations;
    final scheme = context.colorScheme;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 18,
      children: [
        Text(
          l10n.onboardingTitle,
          textAlign: TextAlign.center,
          style: TjText.title1(context),
        ),
        Text(
          l10n.onboardingDescription,
          textAlign: TextAlign.center,
          style: TjText.subheadline(context),
        ),
        Padding(
          padding: const EdgeInsets.only(top: 10),
          child: Center(
            child: SizedBox(
              width: 320,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 10,
                children: [
                  BindCodeField(
                    controller: _controller,
                    onSubmitted: _submit,
                    onChanged: (_) {
                      if (_error != null) {
                        setState(() => _error = null);
                      }
                    },
                  ),
                  if (_error case final error?)
                    Text(
                      error,
                      style: TjText.caption(
                        context,
                      ).copyWith(color: scheme.error),
                    ),
                  BindCodeAction(
                    label: l10n.bind,
                    primary: true,
                    busy: _busy,
                    onPressed: _submit,
                  ),
                  if (canScanBindQr)
                    BindCodeAction(
                      label: scanBindLabel(l10n),
                      onPressed: _scan,
                    ),
                ],
              ),
            ),
          ),
        ),
        Center(
          child: _OnboardingTextLink(
            label: l10n.onboardingNoSubscription,
            onPressed: () => dialogs.openUrl(userDevicesUrl),
          ),
        ),
      ],
    );
  }
}

class _OnboardingTextLink extends StatelessWidget {
  const _OnboardingTextLink({required this.label, required this.onPressed});

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final style = TjText.action(
      context,
    ).copyWith(color: accentInkOf(context.colorScheme));
    return PressSurface(
      fill: Colors.transparent,
      shape: TjRadius.buttonShape,
      foreground: style.color,
      textStyle: style,
      padding: const EdgeInsets.symmetric(horizontal: TjSpace.xs),
      onPressed: onPressed,
      look: PressLook.tint,
      child: Text(label, textAlign: TextAlign.center, style: style),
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

class _ConnectViewState extends ConsumerState<_ConnectView> {
  var _started = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && ref.read(onboardingProvider) is OnboardingConnecting) {
        _start();
      }
    });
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
        _finishTo(ref, PageLabel.dashboard);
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
    return const _ProgressView(titleKey: _ProgressTitle.connecting);
  }
}
