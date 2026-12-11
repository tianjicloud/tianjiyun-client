import 'dart:async';

import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/models/models.dart';
import 'package:fl_clash/providers/action.dart';
import 'package:fl_clash/providers/app.dart';
import 'package:fl_clash/providers/config.dart';
import 'package:fl_clash/state.dart';
import 'package:fl_clash/ui/tj/tj.dart';
import 'package:fl_clash/views/config/general.dart';
import 'package:fl_clash/widgets/widgets.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class DeveloperView extends ConsumerWidget {
  const DeveloperView({super.key, this.business = false});

  final bool business;

  Widget _getDeveloperList(BuildContext context, WidgetRef ref) {
    final appLocalizations = context.appLocalizations;
    return TjDetailGroup(
      title: appLocalizations.options,
      children: [
        TjRow(
          title: appLocalizations.messageTest,
          onTap: () {
            for (final level in BannerLevel.values) {
              dialogs.showBanner(
                '${level.name}: ${appLocalizations.messageTestTip}',
                level: level,
              );
            }
          },
        ),
        TjRow(
          title: appLocalizations.logsTest,
          onTap: () {
            for (int i = 0; i < 1000; i++) {
              ref
                  .read(logsProvider.notifier)
                  .add(
                    Log.app(
                      '[$i]${generateRandomString(maxLength: 200, minLength: 20)}',
                    ),
                  );
            }
          },
        ),
        if (globalState.canCrashCore)
          TjRow(
            title: appLocalizations.crashTest,
            destructive: true,
            onTap: () async {
              final coreAction = ref.read(coreActionProvider.notifier);
              final res = await dialogs.showMessage(
                message: TextSpan(text: appLocalizations.confirmForceCrashCore),
                destructive: true,
              );
              if (res != true) {
                return;
              }
              unawaited(coreAction.crash());
            },
          ),
        if (selfUpdateSuffix != null)
          TjRow(
            title: appLocalizations.updateDownloadTest,
            onTap: () {
              if (ref.read(loadingProvider(LoadingTag.checkUpdate))) return;
              unawaited(
                ref.read(commonActionProvider.notifier).testUpdateDownload(),
              );
            },
          ),
        TjRow(
          title: appLocalizations.clearData,
          destructive: true,
          onTap: () async {
            final storeAction = ref.read(storeActionProvider.notifier);
            final res = await dialogs.showMessage(
              message: TextSpan(text: appLocalizations.confirmClearAllData),
              destructive: true,
              confirmText: appLocalizations.clearData,
            );
            if (res != true) {
              return;
            }
            await storeAction.handleClear();
          },
        ),
        TjRow(
          title: appLocalizations.pruneCache,
          onTap: () async {
            await ref.read(storeActionProvider.notifier).shakingStore();
          },
        ),
      ],
    );
  }

  Widget _buildBusiness(BuildContext context, WidgetRef ref) {
    final l10n = context.appLocalizations;
    final externalController = ref.watch(
      patchClashConfigProvider.select(
        (state) => state.externalController == ExternalControllerStatus.open,
      ),
    );
    return TjDetailPage(
      title: l10n.businessDeveloperOptionsTitle,
      footnote: l10n.businessDeveloperOptionsDescription,
      children: [
        TjDetailGroup(
          title: l10n.logLevel,
          children: [
            const LogLevelItem(),
            ConfigToggleItem(
              title: (l) => l.logcat,
              selector: appSettingProvider.select((state) => state.openLogs),
              onChanged: (ref, value) => ref
                  .read(appSettingProvider.notifier)
                  .update((state) => state.copyWith(openLogs: value)),
            ),
          ],
        ),
        TjDetailGroup(
          title: l10n.externalController,
          children: [
            ConfigToggleItem(
              title: (l) => l.externalController,
              selector: patchClashConfigProvider.select(
                (state) =>
                    state.externalController == ExternalControllerStatus.open,
              ),
              onChanged: (ref, value) => ref
                  .read(patchClashConfigProvider.notifier)
                  .update(
                    (state) => state
                        .copyWith(
                          externalController: value
                              ? ExternalControllerStatus.open
                              : ExternalControllerStatus.close,
                        )
                        .ensureControllerSecret(),
                  ),
            ),
            if (externalController) const ExternalControllerSecretItem(),
          ],
        ),
        TjDetailGroup(
          title: l10n.developerMode,
          children: [
            TjRow.toggle(
              title: l10n.developerMode,
              value: ref.watch(
                appSettingProvider.select((state) => state.developerMode),
              ),
              onChanged: (value) => ref
                  .read(appSettingProvider.notifier)
                  .update((state) => state.copyWith(developerMode: value)),
            ),
            TjRow(
              title: l10n.messageTest,
              onTap: () {
                for (final level in BannerLevel.values) {
                  dialogs.showBanner(
                    '${level.name}: ${l10n.messageTestTip}',
                    level: level,
                  );
                }
              },
            ),
            TjRow(
              title: l10n.logsTest,
              onTap: () {
                for (int i = 0; i < 1000; i++) {
                  ref
                      .read(logsProvider.notifier)
                      .add(
                        Log.app(
                          '[$i]${generateRandomString(maxLength: 200, minLength: 20)}',
                        ),
                      );
                }
              },
            ),
            if (selfUpdateSuffix != null)
              TjRow(
                title: l10n.updateDownloadTest,
                onTap: ref.read(loadingProvider(LoadingTag.checkUpdate))
                    ? null
                    : () => unawaited(
                        ref
                            .read(commonActionProvider.notifier)
                            .testUpdateDownload(),
                      ),
              ),
          ],
        ),
        TjDetailGroup(
          title: l10n.clearData,
          children: [
            if (globalState.canCrashCore)
              TjRow(
                title: l10n.crashTest,
                destructive: true,
                onTap: () async {
                  final result = await dialogs.showMessage(
                    message: TextSpan(text: l10n.confirmForceCrashCore),
                    destructive: true,
                  );
                  if (result == true) {
                    unawaited(ref.read(coreActionProvider.notifier).crash());
                  }
                },
              ),
            TjRow(
              title: l10n.clearData,
              destructive: true,
              onTap: () async {
                final result = await dialogs.showMessage(
                  message: TextSpan(text: l10n.confirmClearAllData),
                  destructive: true,
                  confirmText: l10n.clearData,
                );
                if (result == true) {
                  await ref.read(storeActionProvider.notifier).handleClear();
                }
              },
            ),
            TjRow(
              title: l10n.pruneCache,
              onTap: () =>
                  ref.read(storeActionProvider.notifier).shakingStore(),
            ),
          ],
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context, ref) {
    final appLocalizations = context.appLocalizations;
    final enable = ref.watch(
      appSettingProvider.select((state) => state.developerMode),
    );
    if (business) {
      return _buildBusiness(context, ref);
    }
    return TjDetailPage(
      title: appLocalizations.developerMode,
      footnote: appLocalizations.businessDeveloperOptionsDescription,
      children: [
        TjDetailGroup(
          children: [
            TjRow.toggle(
              title: appLocalizations.developerMode,
              value: enable,
              onChanged: (value) {
                ref
                    .read(appSettingProvider.notifier)
                    .update((state) => state.copyWith(developerMode: value));
              },
            ),
          ],
        ),
        _getDeveloperList(context, ref),
      ],
    );
  }
}
