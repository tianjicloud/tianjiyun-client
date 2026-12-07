import 'dart:async';

import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/common/residential.dart';
import 'package:fl_clash/features/form/form.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/models/models.dart';
import 'package:fl_clash/pages/scan.dart';
import 'package:fl_clash/plugins/app.dart';
import 'package:fl_clash/providers/providers.dart';
import 'package:fl_clash/ui/icons/icons.dart';
import 'package:fl_clash/views/dashboard/business_theme.dart';
import 'package:fl_clash/ui/tj/tj.dart';
import 'package:fl_clash/views/profiles/custom/custom.dart';
import 'package:fl_clash/widgets/widgets.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The ways to add a profile, in a menu out of the control [builder] makes.
class AddProfileMenu extends ConsumerWidget {
  const AddProfileMenu({super.key, required this.builder});

  final Widget Function(PopupOpen open) builder;

  Future<void> _toScan(BuildContext context, WidgetRef ref) async {
    await addProfileFromQrCode(context, ref);
  }

  Future<void> _toAdd(BuildContext context, WidgetRef ref) async {
    final business =
        BusinessTheme.of(context) ||
        isTianjiSubscriptionProfile(ref.read(currentProfileProvider));
    if (business) {
      await showBusinessProfileAddDialog(context, ref);
      return;
    }
    final profilesAction = ref.read(profilesActionProvider.notifier);
    final request = await showFormSheet<_ProfileAddRequest>(
      context: context,
      builder: (_) => const _ProfileAddForm(),
    );
    if (request == null || !context.mounted) return;
    switch (request.source) {
      case ProfileAddSource.link:
        await profilesAction.addProfileFromLink(
          request.url,
          label: request.label,
          ageSecretKey: request.ageSecretKey,
        );
      case ProfileAddSource.file:
        await profilesAction.addProfileFormFile();
      case ProfileAddSource.custom:
        _toAddCustom(context, ref);
    }
  }

  Future<void> _toAddBatch(BuildContext context, WidgetRef ref) async {
    final appLocalizations = context.appLocalizations;
    final res = await showNamedUrlsForm(
      context,
      title: appLocalizations.batchImport,
      urlLabel: appLocalizations.link,
      batchTip: appLocalizations.batchLinkInputTip,
      urlValidator: (value) {
        if (value == null || value.isEmpty) {
          return appLocalizations.emptyTip(appLocalizations.link);
        }
        if (!value.isUrl && !value.isShareLink) {
          return appLocalizations.invalidLinkTip;
        }
        return null;
      },
      withAgeSecretKey: true,
    );
    if (res == null) {
      return;
    }
    final profilesAction = ref.read(profilesActionProvider.notifier);
    switch (res) {
      case [final single]:
        await profilesAction.addProfileFromLink(
          single.url,
          label: single.label,
          ageSecretKey: single.ageSecretKey,
        );
      default:
        await profilesAction.addProfilesFromLinks([
          for (final item in res) item.url,
        ]);
    }
  }

  Future<void> _toSendFromPhone(WidgetRef ref) async {
    final profilesAction = ref.read(profilesActionProvider.notifier);
    if (!(await app?.requestLocalNetworkPermission() ?? true)) {
      final appLocalizations = currentAppLocalizations;
      final res = await dialogs.showMessage(
        message: TextSpan(text: appLocalizations.sendFromPhonePermissionDenied),
        confirmText: appLocalizations.settings,
      );
      if (res == true) {
        await app?.openAppSettings();
      }
      return;
    }
    final link = await dialogs.showCommonDialog<String>(
      child: const _SendFromPhoneDialog(),
    );
    if (link == null) {
      return;
    }
    final appLocalizations = currentAppLocalizations;
    final confirmed = await dialogs.showMessage(
      title: appLocalizations.sendFromPhoneConfirmTitle,
      message: TextSpan(text: link),
      confirmText: appLocalizations.import,
    );
    if (confirmed == true) {
      await profilesAction.addProfileFromLink(link);
    }
  }

  void _toAddCustom(BuildContext context, WidgetRef ref) {
    final profileId = ref
        .read(profilesActionProvider.notifier)
        .addCustomProfile(context.appLocalizations.unnamed);
    unawaited(
      BaseNavigator.push(
        context,
        CustomProfileView(profileId: profileId, isNew: true),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final appLocalizations = context.appLocalizations;
    if (BusinessTheme.of(context) ||
        isTianjiSubscriptionProfile(ref.watch(currentProfileProvider))) {
      return builder(() => unawaited(_toAdd(context, ref)));
    }
    return PopupAnchor(
      targetBuilder: builder,
      popupBuilder: (_) => PopupMenu(
        items: [
          PopupMenuItem(
            glyph: AppGlyphs.qrCode,
            label: appLocalizations.qrcode,
            onPressed: () => _toScan(context, ref),
          ),
          PopupMenuItem(
            glyph: AppGlyphs.cloudDownload,
            label: appLocalizations.addProfile,
            onPressed: () => _toAdd(context, ref),
          ),
          PopupMenuItem(
            glyph: AppGlyphs.listAdd,
            label: appLocalizations.batchImport,
            onPressed: () => _toAddBatch(context, ref),
          ),
          if (system.isTV)
            PopupMenuItem(
              glyph: AppGlyphs.devices,
              label: appLocalizations.sendFromPhone,
              onPressed: () => _toSendFromPhone(ref),
            ),
        ],
      ),
    );
  }
}

Future<void> showBusinessProfileAddDialog(
  BuildContext context,
  WidgetRef ref, {
  ProfileAddSource source = ProfileAddSource.link,
  String? url,
}) async {
  final action = ref.read(profilesActionProvider.notifier);
  await dialogs.showCommonDialog<void>(
    context: context,
    child: _BusinessProfileAddForm(
      source: source,
      url: url,
      onSubmit: (request) async {
        switch (request.source) {
          case ProfileAddSource.link:
            final alreadyExists = ref
                .read(profilesProvider)
                .any(
                  (profile) =>
                      profile.type == ProfileType.url &&
                      profile.url.trim() == request.url.trim(),
                );
            var cancelled = false;
            final error = await action.addProfileFromLink(
              request.url,
              label: request.label,
              ageSecretKey: request.ageSecretKey,
              autoUpdateDuration: request.autoUpdateDuration,
              keepDialogOpen: true,
              onCancelled: () => cancelled = true,
            );
            return (
              error: error,
              updated: alreadyExists && error == null,
              cancelled: cancelled,
              showFeedback: true,
            );
          case ProfileAddSource.file:
            var cancelled = false;
            final error = await action.addProfileFormFile(
              keepDialogOpen: true,
              onCancelled: () => cancelled = true,
            );
            return (
              error: error,
              updated: false,
              cancelled: cancelled,
              showFeedback: true,
            );
          case ProfileAddSource.custom:
            final id = action.addCustomProfile(
              context.appLocalizations.unnamed,
            );
            unawaited(
              BaseNavigator.push(
                context,
                CustomProfileView(profileId: id, isNew: true),
              ),
            );
            return (
              error: null,
              updated: false,
              cancelled: false,
              showFeedback: false,
            );
        }
      },
    ),
  );
}

class _BusinessProfileAddForm extends StatefulWidget {
  const _BusinessProfileAddForm({
    required this.source,
    required this.onSubmit,
    this.url,
  });

  final ProfileAddSource source;
  final String? url;
  final Future<
    ({String? error, bool updated, bool cancelled, bool showFeedback})
  >
  Function(_ProfileAddRequest request)
  onSubmit;

  @override
  State<_BusinessProfileAddForm> createState() =>
      _BusinessProfileAddFormState();
}

class _BusinessProfileAddFormState extends State<_BusinessProfileAddForm> {
  late final _url = TextEditingController(text: widget.url ?? '');
  final _name = TextEditingController();
  final _key = TextEditingController();
  late var _source = widget.source;
  var _updateInterval = const Duration(hours: 6);
  var _attempted = false;
  var _showMoreOptions = false;
  var _submitting = false;
  String? _submitError;

  @override
  void dispose() {
    _url.dispose();
    _name.dispose();
    _key.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_submitting) return;
    final value = _url.text.trim();
    if (_source == ProfileAddSource.link &&
        (value.isEmpty || (!value.isUrl && !value.isShareLink))) {
      setState(() => _attempted = true);
      return;
    }
    setState(() {
      _submitting = true;
      _submitError = null;
    });
    final result = await widget.onSubmit(
      _ProfileAddRequest(
        source: _source,
        url: value,
        label: _name.text.trim(),
        ageSecretKey: _key.text.trim(),
        autoUpdateDuration: _updateInterval,
      ),
    );
    if (!mounted) return;
    if (result.error != null) {
      setState(() {
        _submitting = false;
        _submitError = result.error;
      });
      return;
    }
    if (result.cancelled) {
      setState(() => _submitting = false);
      return;
    }
    setState(() => _submitting = false);
    await WidgetsBinding.instance.endOfFrame;
    if (!mounted) return;
    Navigator.of(context).pop();
    if (!result.showFeedback) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      dialogs.showBanner(
        result.updated
            ? currentAppLocalizations.profileAlreadyExistsUpdated
            : currentAppLocalizations.profileImportSuccess,
      );
    });
  }

  void _choose(ProfileAddSource source) {
    setState(() => _source = source);
  }

  Widget _input(
    String label,
    TextEditingController controller, {
    String? hint,
    bool mono = false,
    bool secret = false,
  }) {
    final scheme = context.colorScheme;
    final border = AppInputBorder(
      borderRadius: AppRadius.all(TjRadius.field),
      borderSide: BorderSide.none,
    );
    final focusedBorder = border.copyWith(
      borderSide: BorderSide(color: scheme.primary, width: 1.5),
    );
    final inputStyle = mono
        ? TjText.footnote(context).toJetBrainsMono
        : TjText.body(context);
    final decoration = InputDecoration(
      filled: true,
      fillColor: SurfaceLevel.inset.colorOf(scheme),
      hintText: hint,
      hintStyle: inputStyle.copyWith(color: scheme.onSurfaceVariant),
      contentPadding: const EdgeInsets.symmetric(horizontal: TjSpace.sm),
      border: border,
      enabledBorder: border,
      focusedBorder: focusedBorder,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 6,
      children: [
        Text(label, style: TjText.footnoteStrong(context)),
        SizedBox(
          height: 44,
          child: secret
              ? SecretTextFormField(
                  controller: controller,
                  decoration: decoration,
                )
              : TextField(
                  controller: controller,
                  autocorrect: false,
                  style: mono ? inputStyle.toJetBrainsMono : inputStyle,
                  decoration: decoration,
                ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;
    final l10n = context.appLocalizations;
    final issue = _attempted && _source == ProfileAddSource.link
        ? (_url.text.trim().isEmpty
              ? l10n.emptyTip(l10n.link)
              : (!_url.text.trim().isUrl && !_url.text.trim().isShareLink
                    ? l10n.invalidLinkTip
                    : null))
        : null;
    final sources = <(ProfileAddSource, String, String)>[
      (
        ProfileAddSource.link,
        l10n.businessProfileAddLinkTitle,
        l10n.businessProfileAddLinkDescription,
      ),
      (
        ProfileAddSource.file,
        l10n.businessProfileAddFileTitle,
        l10n.businessProfileAddFileDescription,
      ),
      (
        ProfileAddSource.custom,
        l10n.businessProfileAddCustomTitle,
        l10n.businessProfileAddCustomDescription,
      ),
    ];
    final compact = MediaQuery.sizeOf(context).width < 480;
    return Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: 600,
          maxHeight: MediaQuery.sizeOf(context).height - 48,
        ),
        child: SingleChildScrollView(
          child: DecoratedBox(
            key: const ValueKey('business-profile-add-dialog'),
            decoration: ShapeDecoration(
              color: SurfaceLevel.floatingOf(scheme).colorOf(scheme),
              shape: TjRadius.cardShape,
              shadows: [
                BoxShadow(
                  color: scheme.shadow.withValues(alpha: 0.12),
                  blurRadius: 28,
                  offset: const Offset(0, 12),
                ),
              ],
            ),
            child: Padding(
              padding: EdgeInsets.all(compact ? TjSpace.md : TjSpace.xl),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: TjSpace.md,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          l10n.businessProfileAddTitle,
                          style: TjText.title2(context),
                        ),
                      ),
                      Semantics(
                        button: true,
                        label: l10n.close,
                        child: GestureDetector(
                          onTap: _submitting
                              ? null
                              : () => Navigator.of(context).pop(),
                          child: DecoratedBox(
                            decoration: ShapeDecoration(
                              color: SurfaceLevel.inset.colorOf(scheme),
                              shape: AppShape.full,
                            ),
                            child: const SizedBox.square(
                              dimension: 32,
                              child: Center(
                                child: GlyphIcon(AppGlyphs.close, size: 14),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  Row(
                    spacing: TjSpace.xs,
                    children: [
                      for (final (source, title, description) in sources)
                        Expanded(
                          child: Semantics(
                            button: true,
                            selected: _source == source,
                            child: GestureDetector(
                              onTap: () => _choose(source),
                              child: DecoratedBox(
                                decoration: ShapeDecoration(
                                  color: _source == source
                                      ? Color.alphaBlend(
                                          scheme.primary.withValues(
                                            alpha: 0.12,
                                          ),
                                          SurfaceLevel.block.colorOf(scheme),
                                        )
                                      : SurfaceLevel.block.colorOf(scheme),
                                  shape: TjRadius.fieldShape,
                                ),
                                child: SizedBox(
                                  height: compact ? 64 : 60,
                                  child: Padding(
                                    padding: EdgeInsets.symmetric(
                                      horizontal: compact
                                          ? TjSpace.xs
                                          : TjSpace.sm,
                                      vertical: TjSpace.xs,
                                    ),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Text(
                                          title,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: TjText.footnoteStrong(context),
                                        ),
                                        Expanded(
                                          child: Text(
                                            description,
                                            maxLines: 2,
                                            overflow: TextOverflow.ellipsis,
                                            style: TjText.caption(context),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                  AnimatedSize(
                    alignment: Alignment.topCenter,
                    duration: context.motionDuration(commonDuration),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      spacing: TjSpace.md,
                      children: [
                        if (_source == ProfileAddSource.link) ...[
                          _input(
                            l10n.businessProfileAddUrlLabel,
                            _url,
                            hint: l10n.businessProfileAddUrlHint,
                            mono: true,
                          ),
                          if (widget.url != null &&
                              isTianjiSubscriptionProfile(
                                Profile.normal(url: widget.url!),
                              ))
                            Text(
                              l10n.businessProfileAddClipboardRecognized,
                              style: TjText.caption(context),
                            ),
                          if (issue != null)
                            TjNotice(level: TjNoticeLevel.warn, title: issue),
                          _input(
                            l10n.businessProfileAddNameLabel,
                            _name,
                            hint: l10n.businessProfileAddNameHint,
                          ),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            spacing: 6,
                            children: [
                              Text(
                                l10n.businessProfileAddAutoUpdate,
                                style: TjText.footnoteStrong(context),
                              ),
                              PopupAnchor(
                                targetBuilder: (open) => Semantics(
                                  button: true,
                                  child: GestureDetector(
                                    onTap: open,
                                    child: DecoratedBox(
                                      decoration: ShapeDecoration(
                                        color: SurfaceLevel.inset.colorOf(
                                          scheme,
                                        ),
                                        shape: TjRadius.fieldShape,
                                      ),
                                      child: SizedBox(
                                        height: 44,
                                        child: Padding(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: TjSpace.sm,
                                          ),
                                          child: Row(
                                            children: [
                                              Expanded(
                                                child: Text(
                                                  l10n.zzAutoUpdateHours(
                                                    _updateInterval.inHours,
                                                  ),
                                                  style: TjText.body(context),
                                                ),
                                              ),
                                              const GlyphIcon(
                                                AppGlyphs.chevronDown,
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                                popupBuilder: (_) => PopupMenu(
                                  items: [
                                    for (final hours in [6, 12, 24, 48])
                                      PopupMenuItem(
                                        label: l10n.zzAutoUpdateHours(hours),
                                        onPressed: () => setState(
                                          () => _updateInterval = Duration(
                                            hours: hours,
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          Semantics(
                            button: true,
                            child: GestureDetector(
                              onTap: () => setState(
                                () => _showMoreOptions = !_showMoreOptions,
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                spacing: 6,
                                children: [
                                  Text(
                                    l10n.businessProfileAddMoreOptions,
                                    style: TjText.footnote(context),
                                  ),
                                  GlyphIcon(
                                    _showMoreOptions
                                        ? AppGlyphs.chevronUp
                                        : AppGlyphs.chevronDown,
                                    size: 14,
                                    color: scheme.onSurfaceVariant,
                                  ),
                                ],
                              ),
                            ),
                          ),
                          AnimatedSize(
                            key: const ValueKey(
                              'business-profile-add-more-options-size',
                            ),
                            alignment: Alignment.topCenter,
                            duration: context.motionDuration(commonDuration),
                            child: _showMoreOptions
                                ? _input(
                                    l10n.ageSecretKey,
                                    _key,
                                    hint: l10n.optional,
                                    secret: true,
                                  )
                                : const SizedBox.shrink(),
                          ),
                          AnimatedSize(
                            key: const ValueKey(
                              'business-profile-add-submit-error-size',
                            ),
                            alignment: Alignment.topCenter,
                            duration: context.motionDuration(commonDuration),
                            child: _submitError == null
                                ? const SizedBox.shrink()
                                : TjNotice(
                                    level: TjNoticeLevel.danger,
                                    title: _submitError!,
                                  ),
                          ),
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(TjSpace.sm),
                            decoration: ShapeDecoration(
                              color: SurfaceLevel.block.colorOf(scheme),
                              shape: TjRadius.fieldShape,
                            ),
                            child: Text(
                              l10n.businessProfileAddValidationNote,
                              style: TjText.caption(context),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  Row(
                    spacing: TjSpace.xs,
                    children: [
                      Expanded(
                        child: TjButton.secondary(
                          label: l10n.cancel,
                          onPressed: _submitting
                              ? null
                              : () => Navigator.of(context).pop(),
                        ),
                      ),
                      Expanded(
                        child: TjButton.primary(
                          label: l10n.businessProfileAddSubmit,
                          busy: _submitting,
                          onPressed: _submit,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

Future<void> addProfileFromQrCode(BuildContext context, WidgetRef ref) async {
  final profilesAction = ref.read(profilesActionProvider.notifier);
  if (system.isDesktop) {
    await profilesAction.addProfileFormQrCode();
    return;
  }
  final url = await BaseNavigator.push(context, const ScanPage());
  if (url == null) return;
  if (context.mounted) await whenRouteUncovered(context);
  await profilesAction.addProfileFromLink(url);
}

enum ProfileAddSource { link, file, custom }

class _ProfileAddRequest {
  const _ProfileAddRequest({
    required this.source,
    this.url = '',
    this.label = '',
    this.ageSecretKey = '',
    this.autoUpdateDuration,
  });

  final ProfileAddSource source;
  final String url;
  final String label;
  final String ageSecretKey;
  final Duration? autoUpdateDuration;
}

class _ProfileAddForm extends StatefulWidget {
  const _ProfileAddForm();

  @override
  State<_ProfileAddForm> createState() => _ProfileAddFormState();
}

class _ProfileAddFormState extends State<_ProfileAddForm> {
  final _urlController = TextEditingController();
  final _nameController = TextEditingController();
  final _ageSecretKeyController = TextEditingController();
  var _source = ProfileAddSource.link;
  var _attempted = false;

  String? get _urlIssue {
    final appLocalizations = context.appLocalizations;
    final value = _urlController.text.trim();
    if (value.isEmpty) {
      return appLocalizations.emptyTip(appLocalizations.link);
    }
    if (!value.isUrl && !value.isShareLink) {
      return appLocalizations.invalidLinkTip;
    }
    return null;
  }

  void _submit() {
    if (_source == ProfileAddSource.link && _urlIssue != null) {
      setState(() => _attempted = true);
      return;
    }
    Navigator.of(context).pop(
      _ProfileAddRequest(
        source: _source,
        url: _urlController.text.trim(),
        label: _nameController.text.trim(),
        ageSecretKey: _ageSecretKeyController.text.trim(),
      ),
    );
  }

  @override
  void dispose() {
    _urlController.dispose();
    _nameController.dispose();
    _ageSecretKeyController.dispose();
    super.dispose();
  }

  Widget _sourceCard(
    BuildContext context, {
    required ProfileAddSource source,
    required String title,
    required String description,
  }) {
    final selected = source == _source;
    return DecorationListItem(
      isSelected: selected,
      minVerticalPadding: 8,
      contentPadding: const EdgeInsets.symmetric(horizontal: 12),
      title: Text(title),
      subtitle: Text(description, maxLines: 2),
      onPressed: () => setState(() => _source = source),
    );
  }

  @override
  Widget build(BuildContext context) {
    final appLocalizations = context.appLocalizations;
    final urlIssue = _attempted ? _urlIssue : null;
    return FormPage(
      title: appLocalizations.addProfile,
      saveLabel: appLocalizations.import,
      onSave: _submit,
      children: [
        LayoutBuilder(
          builder: (context, constraints) {
            final cards = [
              _sourceCard(
                context,
                source: ProfileAddSource.link,
                title: appLocalizations.link,
                description: appLocalizations.profileAddLinkSourceDesc,
              ),
              _sourceCard(
                context,
                source: ProfileAddSource.file,
                title: appLocalizations.file,
                description: appLocalizations.profileAddFileSourceDesc,
              ),
              _sourceCard(
                context,
                source: ProfileAddSource.custom,
                title: appLocalizations.customProfile,
                description: appLocalizations.profileAddCustomSourceDesc,
              ),
            ];
            if (constraints.maxWidth < 500) {
              return Column(spacing: 8, children: cards);
            }
            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 8,
              children: [for (final card in cards) Expanded(child: card)],
            );
          },
        ),
        if (_source == ProfileAddSource.link) ...[
          generateSection(
            items: [
              FormRow(
                title: appLocalizations.link,
                invalid: urlIssue != null,
                trailing: FormRowTextField(
                  controller: _urlController,
                  hintText: appLocalizations.required,
                  keyboardType: TextInputType.url,
                  textInputAction: TextInputAction.next,
                  autocorrect: false,
                  onChanged: (_) {
                    if (_attempted) setState(() {});
                  },
                ),
              ),
              FormRow(
                title: appLocalizations.name,
                trailing: FormRowTextField(
                  controller: _nameController,
                  hintText: appLocalizations.optional,
                  textInputAction: TextInputAction.next,
                ),
              ),
              FormRow(
                title: appLocalizations.ageSecretKey,
                trailing: FormRowSecretTextField(
                  controller: _ageSecretKeyController,
                  hintText: appLocalizations.optional,
                ),
              ),
            ],
          ),
          generateSection(
            items: [
              ListItem(
                leading: const GlyphIcon(AppGlyphs.info),
                title: Text(appLocalizations.profileAddValidationNote),
              ),
            ],
          ),
        ],
        AnimatedSize(
          alignment: Alignment.topCenter,
          duration: context.motionDuration(commonDuration),
          child: urlIssue == null
              ? const SizedBox.shrink()
              : ErrorBanner(message: urlIssue),
        ),
      ],
    );
  }
}

class _SendFromPhoneDialog extends StatefulWidget {
  const _SendFromPhoneDialog();

  @override
  State<_SendFromPhoneDialog> createState() => _SendFromPhoneDialogState();
}

class _SendFromPhoneDialogState extends State<_SendFromPhoneDialog> {
  LinkReceiver? _receiver;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    unawaited(_start());
  }

  Future<void> _start() async {
    final appLocalizations = currentAppLocalizations;
    final receiver = await LinkReceiver.start((
      title: appLocalizations.sendFromPhonePageTitle,
      hint: appLocalizations.sendFromPhonePageHint,
      send: appLocalizations.send,
      sent: appLocalizations.sendFromPhonePageSent,
      invalid: appLocalizations.invalidLinkTip,
    )).catchError((Object _) => null);
    if (!mounted) {
      unawaited(receiver?.close());
      return;
    }
    setState(() {
      _receiver = receiver;
      _failed = receiver == null;
    });
    final link = await receiver?.link;
    if (link != null && mounted) {
      Navigator.of(context).pop(link);
    }
  }

  @override
  void dispose() {
    unawaited(_receiver?.close());
    super.dispose();
  }

  Widget _buildContent(BuildContext context) {
    final appLocalizations = context.appLocalizations;
    if (_failed) {
      return Text(
        appLocalizations.sendFromPhoneNoNetwork,
        textAlign: TextAlign.center,
      );
    }
    final address = _receiver?.address.toString();
    if (address == null) {
      return const SizedBox.square(
        dimension: 96,
        child: Center(child: ActivityIndicator()),
      );
    }
    return Column(
      mainAxisSize: MainAxisSize.min,
      spacing: 16,
      children: [
        QrCodeView(data: address, size: 200),
        SelectableText(address, textAlign: TextAlign.center),
        Text(appLocalizations.sendFromPhoneTip, textAlign: TextAlign.center),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: context.appLocalizations.sendFromPhone,
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(context.appLocalizations.cancel),
        ),
      ],
      child: _buildContent(context),
    );
  }
}
