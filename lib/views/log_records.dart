import 'dart:async';

import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/core/health/log_records.dart';
import 'package:fl_clash/providers/providers.dart';
import 'package:fl_clash/ui/business_style.dart';
import 'package:fl_clash/ui/feedback/feedback.dart';
import 'package:fl_clash/ui/icons/icons.dart';
import 'package:fl_clash/ui/tj/tj.dart';
import 'package:fl_clash/widgets/widgets.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:prism_ui/prism_ui.dart';

class LogRecordsView extends ConsumerWidget {
  const LogRecordsView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.appLocalizations;
    final data = ref.watch(logRecordsProvider);
    final scheme = context.colorScheme;
    final level = context.raisedSurfaceLevel;
    return ColoredBox(
      color: SurfaceLevel.page.colorOf(scheme),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(
            TjSpace.sm,
            18,
            TjSpace.sm,
            0,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TjSubpageHeader(title: l10n.logUploadRecords),
              const SizedBox(height: 10),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: TjSpace.xxs),
                child: Text(
                  l10n.logRecordsDescription,
                  style: TjText.footnote(context),
                ),
              ),
              const SizedBox(height: 10),
              Expanded(
                child: Align(
                  alignment: Alignment.topCenter,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 560),
                    child: data.when(
                      loading: () =>
                          const Center(child: ActivityIndicator.page()),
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
                          return TjEmpty(message: l10n.logRecordsEmpty);
                        }
                        return SingleChildScrollView(
                          padding: EdgeInsets.only(
                            bottom:
                                MediaQuery.paddingOf(context).bottom +
                                TjSpace.xl,
                          ),
                          child: SurfaceScope(
                            level: level,
                            child: DecoratedBox(
                              decoration: ShapeDecoration(
                                color: level.colorOf(scheme),
                                shape: TjRadius.cardShape,
                                shadows: TjElevation.card(context),
                              ),
                              child: Column(
                                children: [
                                  for (
                                    var index = 0;
                                    index < value.items.length;
                                    index++
                                  ) ...[
                                    if (index > 0) const _FullWidthDivider(),
                                    _LogRecordRow(
                                      key: ValueKey(
                                        'log-record:${value.items[index].code}',
                                      ),
                                      record: value.items[index],
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// `12-09 11:02` within this year, the full date when older.
String _shortTime(DateTime time) {
  final local = time.toLocal();
  String two(int value) => value.toString().padLeft(2, '0');
  final clock = '${two(local.hour)}:${two(local.minute)}';
  final day = '${two(local.month)}-${two(local.day)}';
  return local.year == DateTime.now().year
      ? '$day $clock'
      : '${local.year}-$day $clock';
}

class _LogRecordRow extends StatefulWidget {
  const _LogRecordRow({super.key, required this.record});

  final LogRecord record;

  @override
  State<_LogRecordRow> createState() => _LogRecordRowState();
}

class _LogRecordRowState extends State<_LogRecordRow> {
  static const _copiedDuration = Duration(milliseconds: 1100);

  Timer? _reset;
  var _copied = false;

  @override
  void dispose() {
    _reset?.cancel();
    super.dispose();
  }

  Future<void> _copy() async {
    await Clipboard.setData(ClipboardData(text: widget.record.code));
    if (!mounted) return;
    _reset?.cancel();
    setState(() => _copied = true);
    _reset = Timer(_copiedDuration, () {
      if (mounted) {
        setState(() => _copied = false);
      }
    });
  }

  String get _subtitle {
    final record = widget.record;
    final parts = <String>[
      if (record.receivedAt case final time?) _shortTime(time),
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
    final scheme = context.colorScheme;
    final accent = accentInkOf(scheme);
    return PressSurface(
      fill: const Color(0x00000000),
      shape: AppShape.none,
      look: PressLook.tint,
      onPressed: _copy,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 52),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: TjSpace.md,
            vertical: 10,
          ),
          child: Row(
            spacing: TjSpace.sm,
            children: [
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 2,
                  children: [
                    Text(
                      widget.record.code,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TjText.subheadline(
                        context,
                      ).copyWith(color: scheme.onSurface),
                    ),
                    Text(
                      _subtitle,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TjText.caption(context).copyWith(height: 16 / 12),
                    ),
                  ],
                ),
              ),
              if (_copied)
                DrawnCheck(size: 16, color: accent)
              else
                Text(
                  context.appLocalizations.logUploadCopyCode,
                  style: TjText.footnoteStrong(context).copyWith(color: accent),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RetryMessage extends StatelessWidget {
  const _RetryMessage({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => TjEmpty(
    message: message,
    glyph: AppGlyphs.warning,
    actionLabel: context.appLocalizations.retry,
    onAction: onRetry,
  );
}

/// A hairline across the whole card, edge to edge.
class _FullWidthDivider extends StatelessWidget {
  const _FullWidthDivider();

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 0.5 / MediaQuery.devicePixelRatioOf(context),
    width: double.infinity,
    child: ColoredBox(color: Divider.colorOf(context)),
  );
}
