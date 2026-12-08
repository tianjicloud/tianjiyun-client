import 'dart:async';

import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/common/residential.dart';
import 'package:fl_clash/core/backup/cloud_backup.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/providers/device_binding.dart';
import 'package:fl_clash/providers/providers.dart';
import 'package:fl_clash/state.dart';
import 'package:fl_clash/ui/icons/icons.dart';
import 'package:fl_clash/ui/tj/tj.dart';
import 'package:fl_clash/ui/ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class BackupAndRestore extends ConsumerStatefulWidget {
  const BackupAndRestore({super.key, this.business = false});

  final bool business;

  @override
  ConsumerState<BackupAndRestore> createState() => _BackupAndRestoreState();
}

class _BackupAndRestoreState extends ConsumerState<BackupAndRestore> {
  DateTime? _lastBackupAt;

  @override
  void initState() {
    super.initState();
    unawaited(_loadLastBackupAt());
  }

  Future<void> _loadLastBackupAt() async {
    final ms = await preferences.getLastBackupAt();
    if (!mounted) return;
    setState(() {
      _lastBackupAt = ms == null
          ? null
          : DateTime.fromMillisecondsSinceEpoch(ms);
    });
  }

  String _formatTimestamp(DateTime dt) {
    final local = dt.toLocal();
    String two(int v) => v.toString().padLeft(2, '0');
    return '${local.year}-${two(local.month)}-${two(local.day)} '
        '${two(local.hour)}:${two(local.minute)}';
  }

  Future<void> _handleBackupNow({int? baseRevisionOverride}) async {
    final l10n = context.appLocalizations;
    try {
      final result = await globalState.loadingRun<CloudBackupPutResult>(
        () => ref
            .read(backupActionProvider.notifier)
            .backupNow(baseRevisionOverride: baseRevisionOverride),
        tag: LoadingTag.backup_restore,
        title: l10n.cloudBackupNow,
      );
      if (result == null || !mounted) return;
      await _loadLastBackupAt();
      dialogs.showBanner(l10n.backupSuccess, level: BannerLevel.success);
    } on CloudBackupConflictException catch (conflict) {
      if (!mounted) return;
      await _handleConflict(conflict.currentRevision);
    } on CloudBackupTooLargeException {
      if (!mounted) return;
      dialogs.showBanner(l10n.cloudBackupTooLarge, level: BannerLevel.error);
    }
  }

  Future<void> _handleConflict(int currentRevision) async {
    final l10n = context.appLocalizations;
    final overwrite = await dialogs.showMessage(
      title: l10n.cloudBackupConflictTitle,
      message: TextSpan(text: l10n.cloudBackupConflictDesc),
      confirmText: l10n.cloudBackupOverwrite,
      cancelText: l10n.cloudBackupRestoreFirst,
    );
    if (!mounted) return;
    if (overwrite == true) {
      await _handleBackupNow(baseRevisionOverride: currentRevision);
    } else if (overwrite == false) {
      await _handleRestoreFromCloud();
    }
  }

  Future<void> _handleRestoreFromCloud() async {
    final l10n = context.appLocalizations;
    final snapshot = await globalState.loadingRun<CloudBackupSnapshot?>(
      () => ref.read(backupActionProvider.notifier).fetchCloudPreview(),
      tag: LoadingTag.backup_restore,
      title: l10n.cloudRestoreNow,
    );
    if (!mounted) return;
    if (snapshot == null) {
      dialogs.showBanner(l10n.cloudBackupNotFound, level: BannerLevel.warning);
      return;
    }
    final confirmed = await dialogs.showMessage(
      title: l10n.cloudRestoreNow,
      message: TextSpan(
        text: l10n.cloudBackupRestorePreview(
          _formatTimestamp(snapshot.updatedAt),
          snapshot.platform,
          snapshot.appVersion,
        ),
      ),
      confirmText: l10n.restore,
    );
    if (confirmed != true || !mounted) return;
    await globalState.loadingRun<void>(
      () =>
          ref.read(backupActionProvider.notifier).restoreFromSnapshot(snapshot),
      tag: LoadingTag.backup_restore,
      title: l10n.cloudRestoreNow,
    );
    if (!mounted) return;
    await _loadLastBackupAt();
    dialogs.showBanner(l10n.restoreSuccess, level: BannerLevel.success);
  }

  Future<void> _handleUnbindDevice() async {
    final l10n = context.appLocalizations;
    final confirmed = await dialogs.showMessage(
      title: l10n.unbindDevice,
      message: TextSpan(text: l10n.unbindDeviceConfirm),
      confirmText: l10n.unbindDevice,
    );
    if (confirmed != true || !mounted) return;
    final ok = await globalState.loadingRun<bool>(
      () async {
        await ref.read(deviceBindingControllerProvider).unbindCurrentDevice();
        return true;
      },
      tag: LoadingTag.backup_restore,
      title: l10n.unbindDevice,
    );
    if (ok == true && mounted) {
      dialogs.showBanner(l10n.unbindDeviceSuccess, level: BannerLevel.success);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.appLocalizations;
    final isLoading = ref.watch(loadingProvider(LoadingTag.backup_restore));
    final hasTianji = isTianjiSubscriptionProfile(
      ref.watch(currentProfileProvider),
    );
    final boundDeviceId = ref.watch(boundDeviceIdProvider).value;
    final subtitle = !hasTianji
        ? l10n.tianjiSubscriptionOnly
        : (_lastBackupAt == null
              ? l10n.cloudBackupAutoDesc
              : '${l10n.cloudBackupAutoDesc}\n${_formatTimestamp(_lastBackupAt!)}');
    final items = <Widget>[
      ListItem(
        leading: const GlyphIcon(AppGlyphs.sync),
        title: Text(l10n.cloudBackupNow),
        subtitle: Text(subtitle),
        onTap: isLoading || !hasTianji ? null : () => _handleBackupNow(),
      ),
      ListItem(
        leading: const GlyphIcon(AppGlyphs.cloudDownload),
        title: Text(l10n.cloudRestoreNow),
        subtitle: Text(
          hasTianji ? l10n.cloudBackupTitle : l10n.tianjiSubscriptionOnly,
        ),
        onTap: isLoading || !hasTianji ? null : _handleRestoreFromCloud,
      ),
      if (boundDeviceId != null && boundDeviceId.isNotEmpty)
        ListItem(
          leading: const GlyphIcon(AppGlyphs.delete),
          title: Text(l10n.unbindDevice),
          subtitle: Text(l10n.unbindDeviceDesc),
          onTap: isLoading ? null : _handleUnbindDevice,
        ),
    ];
    return ListView(
      padding:
          EdgeInsets.symmetric(
            horizontal: widget.business ? TjSpace.pageGutter(context) : 16,
          ).copyWith(
            top: context.sectionsTopPadding,
            bottom: context.bottomInset + 24,
          ),
      children: [generateSection(title: l10n.cloudBackupTitle, items: items)],
    );
  }
}
