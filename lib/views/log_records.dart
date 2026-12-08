import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/core/health/log_records.dart';
import 'package:fl_clash/providers/providers.dart';
import 'package:fl_clash/ui/icons/icons.dart';
import 'package:fl_clash/ui/tj/tj.dart';
import 'package:fl_clash/ui/ui.dart';
import 'package:fl_clash/widgets/widgets.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class LogRecordsView extends ConsumerWidget {
  const LogRecordsView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.appLocalizations;
    final data = ref.watch(logRecordsProvider);
    return BaseScaffold(
      title: l10n.logUploadRecords,
      body: data.when(
        loading: () => const Center(child: ActivityIndicator()),
        error: (_, _) => _RetryMessage(
          message: l10n.logRecordsUnavailable,
          onRetry: () => ref.invalidate(logRecordsProvider),
        ),
        data: (value) {
          if (value.items.isEmpty) {
            if (value.remoteFailed) {
              return _RetryMessage(
                message: l10n.logRecordsUnavailable,
                onRetry: () => ref.invalidate(logRecordsProvider),
              );
            }
            return Center(child: Text(l10n.logRecordsEmpty));
          }
          return ListView(
            padding: EdgeInsets.only(
              top: context.sectionsTopPadding,
              bottom: context.bottomInset + TjSpace.xl,
            ),
            children: [
              if (value.remoteFailed)
                TjSection(
                  first: true,
                  children: [
                    TjRow.nav(
                      leading: const GlyphIcon(AppGlyphs.sync),
                      title: l10n.logRecordsUnavailable,
                      onTap: () => ref.invalidate(logRecordsProvider),
                    ),
                  ],
                ),
              TjSection(
                first: !value.remoteFailed,
                children: [
                  for (final record in value.items)
                    _LogRecordRow(record: record),
                ],
              ),
            ],
          );
        },
      ),
    );
  }
}

class _LogRecordRow extends StatelessWidget {
  const _LogRecordRow({required this.record});

  final LogRecord record;

  String get _subtitle {
    final parts = <String>[
      if (record.receivedAt case final time?) time.show,
      if (record.platform case final platform? when platform.isNotEmpty)
        platform,
      if (record.appVersion case final version? when version.isNotEmpty)
        'v$version',
      if (record.note case final note? when note.isNotEmpty) note,
    ];
    return parts.join(' · ');
  }

  @override
  Widget build(BuildContext context) {
    return TjRow.nav(
      leading: const GlyphIcon(AppGlyphs.logs),
      title: record.code,
      subtitle: _subtitle,
      onTap: () async {
        await Clipboard.setData(ClipboardData(text: record.code));
        if (context.mounted) {
          dialogs.showBanner(context.appLocalizations.logUploadCopied);
        }
      },
    );
  }
}

class _RetryMessage extends StatelessWidget {
  const _RetryMessage({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: TjSpace.sm,
        children: [
          Text(message),
          TjButton.secondary(
            label: context.appLocalizations.retry,
            onPressed: onRetry,
          ),
        ],
      ),
    );
  }
}
