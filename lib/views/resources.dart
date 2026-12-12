import 'dart:async';
import 'dart:io';
import 'dart:isolate';

import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/models/models.dart';
import 'package:fl_clash/providers/action.dart';
import 'package:fl_clash/providers/app.dart';
import 'package:fl_clash/providers/config.dart';
import 'package:fl_clash/providers/database.dart';
import 'package:fl_clash/state.dart';
import 'package:fl_clash/ui/feedback/feedback.dart';
import 'package:fl_clash/ui/icons/icons.dart';
import 'package:fl_clash/ui/tj/tj.dart';
import 'package:fl_clash/widgets/widgets.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' hide context;

final desktopResourceFileInfoProvider = Provider<Map<String, FileInfo?>>(
  (ref) => const {},
);

class ResourcesView extends ConsumerStatefulWidget {
  const ResourcesView({super.key, this.embedded = false});

  final bool embedded;

  @override
  ConsumerState<ResourcesView> createState() => _ResourcesViewState();
}

class DesktopResourceItems extends ConsumerWidget {
  const DesktopResourceItems({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final providers = ref.watch(clashProvidersProvider).value ?? const [];
    final remoteProviders = providers.where((provider) => provider.isRemote);
    final fileInfos = ref.watch(desktopResourceFileInfoProvider);
    return ListView(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      children: [
        for (final resource in const [
          GeoResource.GEOIP,
          GeoResource.GEOSITE,
          GeoResource.ASN,
        ])
          _GeoResourceItem(
            resource,
            preloaded: fileInfos,
            showUpdateAction: true,
          ),
        for (final provider in remoteProviders)
          _RuleProviderItem(
            provider,
            preloaded: fileInfos,
            showUpdateAction: true,
            showLatestStatus: true,
            key: ValueKey(provider.id),
          ),
      ],
    );
  }
}

class _ResourcesViewState extends ConsumerState<ResourcesView> {
  Map<String, FileInfo?>? _fileInfos;

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  Future<void> _load() async {
    final fileInfos = await _loadFileInfos().catchError(
      (Object _) => const <String, FileInfo?>{},
    );
    if (!mounted) {
      return;
    }
    setState(() => _fileInfos = fileInfos);
  }

  Future<bool> _updateAll() async {
    final failures = await ref
        .read(resourcesActionProvider.notifier)
        .updateAll();
    dialogs.showFailures(failures);
    return failures.isEmpty;
  }

  Future<void> _updateInterval() async {
    final appLocalizations = context.appLocalizations;
    final updateInterval = ref.read(patchClashConfigProvider).geoUpdateInterval;
    final value = await dialogs.showCommonDialog<String>(
      child: InputDialog(
        title: appLocalizations.resourceUpdateInterval,
        value: updateInterval.toString(),
        suffixText: appLocalizations.hours,
        keyboardType: TextInputType.number,
        inputFormatters: TextInputLimits.digitsOnly(
          TextInputLimits.geoUpdateInterval,
        ),
        validator: (value) {
          if (value == null || value.isEmpty) {
            return appLocalizations.emptyTip(
              appLocalizations.resourceUpdateInterval,
            );
          }
          final interval = int.tryParse(value);
          if (interval == null) {
            return appLocalizations.numberTip(
              appLocalizations.resourceUpdateInterval,
            );
          }
          if (interval <= 0) {
            return appLocalizations.resourceUpdateIntervalTip;
          }
          return null;
        },
      ),
    );
    final interval = int.tryParse(value ?? '');
    if (interval == null || interval <= 0 || !mounted) {
      return;
    }
    ref
        .read(patchClashConfigProvider.notifier)
        .update((state) => state.copyWith(geoUpdateInterval: interval));
  }

  void _updateAutoUpdate(bool value) {
    ref
        .read(patchClashConfigProvider.notifier)
        .update((state) => state.copyWith(geoAutoUpdate: value));
  }

  @override
  Widget build(BuildContext context) {
    final appLocalizations = context.appLocalizations;
    final autoUpdate = ref.watch(
      patchClashConfigProvider.select((state) => state.geoAutoUpdate),
    );
    final updateInterval = ref.watch(
      patchClashConfigProvider.select((state) => state.geoUpdateInterval),
    );
    final fileInfos = _fileInfos;
    final isUpdating = ref.watch(
      updatingKeysProvider.select(
        (keys) => GeoResource.values.any(
          (geoResource) => keys.contains(geoResource.updatingKey),
        ),
      ),
    );
    final body = NullStatusSwitcher(
      isLoading: fileInfos == null,
      loadingStatus: const TjNullStatus(
        illustration: NullStatusIllustration.data,
      ),
      child: ListView(
        padding: widget.embedded
            ? const EdgeInsets.symmetric(horizontal: 16).copyWith(
                top: context.sectionsTopPadding,
                bottom: 16 + context.bottomInset,
              )
            : ViewScope.isMobileOf(context)
            ? EdgeInsets.only(bottom: 16 + context.bottomInset)
            : EdgeInsets.fromLTRB(
                TjSpace.pageGutter(context),
                0,
                TjSpace.pageGutter(context),
                16 + context.bottomInset,
              ),
        children: [
          TjDesktopContent(
            child: TjDetailGroup(
              children: [
                TjRow.toggle(
                  title: appLocalizations.autoUpdate,
                  value: autoUpdate,
                  onChanged: _updateAutoUpdate,
                ),
                if (autoUpdate)
                  TjRow.nav(
                    title: appLocalizations.resourceUpdateInterval,
                    value: '$updateInterval ${appLocalizations.hours}',
                    onTap: _updateInterval,
                  ),
              ],
            ),
          ),
          const SizedBox(height: TjDetailPage.groupGap),
          TjDesktopContent(
            child: TjDetailGroup(
              title: appLocalizations.geoResources,
              children: [
                for (final geoResource in GeoResource.values)
                  _GeoResourceItem(
                    geoResource,
                    preloaded: fileInfos ?? const {},
                  ),
              ],
            ),
          ),
        ],
      ),
    );
    if (widget.embedded) {
      return body;
    }
    return TjDetailPage.custom(
      title: appLocalizations.geoDataTitle,
      actions: [
        IconButtonData(
          glyph: AppGlyphs.sync,
          tooltip: appLocalizations.update,
          onPressed: isUpdating ? null : () => unawaited(_updateAll()),
        ),
      ],
      body: body,
    );
  }
}

class _ResourceItem extends StatelessWidget {
  final String title;
  final String? url;
  final String? chip;
  final DateTime? lastUpdateTime;
  final bool pending;
  final bool isUpdating;
  final bool showUpdateAction;
  final bool showLatestStatus;
  final String? desktopDescription;
  final Future<void> Function() onSync;
  final VoidCallback? onEdit;

  const _ResourceItem({
    required this.title,
    required this.url,
    required this.chip,
    required this.lastUpdateTime,
    this.pending = false,
    required this.isUpdating,
    required this.onSync,
    this.onEdit,
    this.showUpdateAction = false,
    this.showLatestStatus = false,
    this.desktopDescription,
  });

  Future<void> _copyLink(BuildContext context, String url) async {
    await Clipboard.setData(ClipboardData(text: url));
    if (context.mounted) {
      dialogs.showBanner(
        context.appLocalizations.copySuccess,
        level: BannerLevel.success,
      );
    }
  }

  List<PopupMenuItem> _menuItems(BuildContext context) {
    final appLocalizations = context.appLocalizations;
    final url = this.url;
    return [
      if (!isUpdating)
        PopupMenuItem(
          glyph: AppGlyphs.sync,
          label: appLocalizations.sync,
          onPressed: () {
            globalState.safeRun<void>(onSync, title: title, silence: false);
          },
        ),
      if (onEdit != null)
        PopupMenuItem(
          glyph: AppGlyphs.edit,
          label: appLocalizations.edit,
          onPressed: onEdit,
        ),
      if (url != null)
        PopupMenuItem(
          glyph: AppGlyphs.copy,
          label: appLocalizations.copyLink,
          onPressed: () {
            _copyLink(context, url);
          },
        ),
    ];
  }

  Widget _buildTrailing(BuildContext context) {
    final chip = this.chip;
    final colorScheme = context.colorScheme;
    return AnimatedSwitcher(
      duration: context.motionDuration(commonDuration),
      layoutBuilder: (currentChild, previousChildren) => Stack(
        alignment: AlignmentDirectional.centerEnd,
        children: [...previousChildren, ?currentChild],
      ),
      child: isUpdating
          ? const ActivityIndicator(key: ValueKey('updating'), size: 24)
          : showUpdateAction && showLatestStatus
          ? TonalChip(
              label: context.appLocalizations.desktopResourceLatest,
              color: colorScheme.successContainer,
              foregroundColor: colorScheme.onSuccessContainer,
            )
          : showUpdateAction
          ? Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.end,
              spacing: 2,
              children: [
                if (lastUpdateTime case final date?)
                  LastUpdateTimeText(
                    lastUpdateDate: date,
                    style: TjText.rowSubtitle(context),
                  ),
                BusyAction(
                  action: () async {
                    final result = await globalState.safeRun<bool>(
                      () async {
                        await onSync();
                        return true;
                      },
                      title: title,
                      silence: false,
                    );
                    return result == true;
                  },
                  builder: (context, phase, onPressed) => OutlinedButton(
                    onPressed: onPressed,
                    style: const ButtonStyle(
                      minimumSize: Size(64, 24),
                      fixedSize: Size(64, 24),
                      padding: EdgeInsets.zero,
                      shape: AppShape.sm,
                    ),
                    child: phase == BusyPhase.idle
                        ? Text(context.appLocalizations.update)
                        : BusyIcon(
                            phase: phase,
                            glyph: AppGlyphs.sync,
                            size: 16,
                          ),
                  ),
                ),
              ],
            )
          : chip == null
          ? const SizedBox.shrink()
          : TonalChip(
              key: const ValueKey('chip'),
              label: chip,
              color: context.raisedSurfaceLevel.colorOf(colorScheme),
              foregroundColor: colorScheme.onSurfaceVariant,
            ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (!showUpdateAction) {
      return ContextMenuRegion(
        menuItems: _menuItems(context),
        child: TjRowContent(
          onTap: onEdit,
          title: Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TjText.body(context),
          ),
          subtitle: lastUpdateTime != null || pending
              ? LastUpdateTimeText(
                  lastUpdateDate: lastUpdateTime,
                  style: TjText.footnote(context),
                )
              : Text(
                  context.appLocalizations.unknown,
                  style: TjText.footnote(context),
                ),
          trailing: _buildTrailing(context),
        ),
      );
    }
    return ContextMenuRegion(
      menuItems: _menuItems(context),
      child: DecorationListItem(
        onPressed: onEdit,
        title: Text(
          title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TjText.subheadlineStrong(context),
        ),
        subtitle: Text(
          [
            ?desktopDescription,
            if (chip case final size?) _resourceSizeLabel(size),
          ].join(' · '),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TjText.captionRegular(
            context,
          ).copyWith(color: context.colorScheme.onSurfaceVariant),
        ),
        trailing: _buildTrailing(context),
      ),
    );
  }
}

/// An update can rewrite the file without changing [source], so the file is
/// read again once [updatingKey] settles.
class _FileInfoBuilder extends ConsumerStatefulWidget {
  final Object source;
  final String updatingKey;
  final Map<String, FileInfo?> preloaded;
  final Future<FileInfo?> Function() load;
  final Widget Function(BuildContext context, FileInfo? fileInfo, bool pending)
  builder;

  const _FileInfoBuilder({
    required this.source,
    required this.updatingKey,
    required this.preloaded,
    required this.load,
    required this.builder,
  });

  @override
  ConsumerState<_FileInfoBuilder> createState() => _FileInfoBuilderState();
}

class _FileInfoBuilderState extends ConsumerState<_FileInfoBuilder> {
  Future<FileInfo?>? _fileInfoFuture;

  @override
  void initState() {
    super.initState();
    if (!widget.preloaded.containsKey(widget.updatingKey)) {
      _fileInfoFuture = widget.load();
    }
  }

  @override
  void didUpdateWidget(covariant _FileInfoBuilder oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.source != widget.source) {
      _fileInfoFuture = widget.load();
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(isUpdatingProvider(widget.updatingKey), (previous, next) {
      if (previous == true && !next) {
        setState(() {
          _fileInfoFuture = widget.load();
        });
      }
    });
    return FutureBuilder<FileInfo?>(
      future: _fileInfoFuture,
      initialData: widget.preloaded[widget.updatingKey],
      builder: (context, snapshot) => widget.builder(
        context,
        snapshot.data,
        _fileInfoFuture != null &&
            snapshot.connectionState != ConnectionState.done &&
            !snapshot.hasData,
      ),
    );
  }
}

String _geoFileName(GeoResource type) => switch (type) {
  GeoResource.MMDB => MMDB,
  GeoResource.ASN => ASN,
  GeoResource.GEOIP => GEOIP,
  GeoResource.GEOSITE => GEOSITE,
};

String _desktopGeoName(GeoResource type) => switch (type) {
  GeoResource.GEOIP => 'GeoIP',
  GeoResource.GEOSITE => 'GeoSite',
  GeoResource.ASN => 'ASN',
  GeoResource.MMDB => 'MMDB',
};

String _resourceSizeLabel(String value) =>
    value.replaceAllMapped(RegExp(r'(?<=\d)(?=[A-Za-z])'), (_) => ' ');

String _desktopGeoDescription(BuildContext context, GeoResource type) =>
    switch (type) {
      GeoResource.GEOIP => context.appLocalizations.desktopGeoIpDescription,
      GeoResource.GEOSITE => context.appLocalizations.desktopGeoSiteDescription,
      GeoResource.ASN ||
      GeoResource.MMDB => context.appLocalizations.desktopAsnDescription,
    };

Future<FileInfo?> _geoFileInfo(GeoResource type) async {
  final homePath = await appPath.homeDirPath;
  return File(join(homePath, _geoFileName(type))).getFileInfo();
}

/// One stat per geo file, off the UI isolate.
Future<Map<String, FileInfo?>> _loadFileInfos() async {
  final homeDir = await appPath.homeDirPath;
  final fileInfos = await Isolate.run(() => _readFileInfos(homeDir));
  return Map.fromIterables([
    for (final type in GeoResource.values) type.updatingKey,
  ], fileInfos);
}

List<FileInfo?> _readFileInfos(String homeDir) {
  FileInfo? read(String path) {
    try {
      return File(path).getFileInfoSync();
    } on FileSystemException {
      return null;
    }
  }

  return [
    for (final type in GeoResource.values)
      read(join(homeDir, _geoFileName(type))),
  ];
}

class _GeoResourceItem extends ConsumerWidget {
  final GeoResource type;
  final Map<String, FileInfo?> preloaded;
  final bool showUpdateAction;

  const _GeoResourceItem(
    this.type, {
    required this.preloaded,
    this.showUpdateAction = false,
  });

  Future<void> _updateUrl(
    BuildContext context,
    WidgetRef ref,
    String url,
  ) async {
    final newUrl = await dialogs.showCommonDialog<String>(
      child: UpdateGeoUrlFormDialog(
        title: showUpdateAction ? _desktopGeoName(type) : type.name,
        url: url,
        defaultValue: defaultGeoXUrl[type],
      ),
    );
    if (newUrl != null && newUrl != url && context.mounted) {
      try {
        ref
            .read(geoResourceActionProvider.notifier)
            .updateGeoResourceUrl(type, newUrl);
      } catch (e) {
        unawaited(
          dialogs.showAlert(
            title: type.name,
            message: TextSpan(text: e.toString()),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isUpdating = ref.watch(isUpdatingProvider(type.updatingKey));
    final url = ref.watch(
      patchClashConfigProvider.select((state) => state.geoXUrl[type]),
    );
    return _FileInfoBuilder(
      source: type,
      updatingKey: type.updatingKey,
      preloaded: preloaded,
      load: () => _geoFileInfo(type),
      builder: (context, fileInfo, pending) => _ResourceItem(
        title: showUpdateAction ? _desktopGeoName(type) : type.name,
        url: url,
        chip: fileInfo?.size.traffic.show,
        lastUpdateTime: fileInfo?.lastModified,
        pending: pending,
        isUpdating: isUpdating,
        onSync: () => ref
            .read(geoResourceActionProvider.notifier)
            .updateGeoResource(type),
        onEdit: url == null ? null : () => _updateUrl(context, ref, url),
        showUpdateAction: showUpdateAction,
        desktopDescription: showUpdateAction
            ? _desktopGeoDescription(context, type)
            : null,
      ),
    );
  }
}

class _RuleProviderItem extends ConsumerWidget {
  final ClashProvider provider;
  final Map<String, FileInfo?> preloaded;
  final bool showUpdateAction;
  final bool showLatestStatus;

  const _RuleProviderItem(
    this.provider, {
    required this.preloaded,
    this.showUpdateAction = false,
    this.showLatestStatus = false,
    super.key,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isUpdating = ref.watch(isUpdatingProvider(provider.updatingKey));
    return _FileInfoBuilder(
      source: provider,
      updatingKey: provider.updatingKey,
      preloaded: preloaded,
      load: () => provider.fileInfo,
      builder: (context, fileInfo, pending) => _ResourceItem(
        title: provider.label,
        url: provider.url,
        chip: fileInfo?.size.traffic.show,
        lastUpdateTime: fileInfo?.lastModified,
        pending: pending,
        isUpdating: isUpdating,
        onSync: () => ref
            .read(resourcesActionProvider.notifier)
            .updateRuleProvider(provider),
        showUpdateAction: showUpdateAction,
        showLatestStatus: showLatestStatus && fileInfo?.lastModified != null,
        desktopDescription: showUpdateAction
            ? context.appLocalizations.desktopRuleSetDescription
            : null,
      ),
    );
  }
}

class UpdateGeoUrlFormDialog extends StatelessWidget {
  final String title;
  final String url;
  final String? defaultValue;

  const UpdateGeoUrlFormDialog({
    super.key,
    required this.title,
    required this.url,
    this.defaultValue,
  });

  @override
  Widget build(BuildContext context) {
    final appLocalizations = context.appLocalizations;
    return InputDialog(
      autovalidateMode: AutovalidateMode.onUserInteraction,
      title: title,
      value: url,
      resetValue: defaultValue,
      inputFormatters: TextInputLimits.limit(TextInputLimits.url),
      validator: (value) {
        if (value == null || value.isEmpty) {
          return appLocalizations.emptyTip('').trim();
        }
        if (!value.isUrl) {
          return appLocalizations.urlTip('').trim();
        }
        return null;
      },
    );
  }
}
