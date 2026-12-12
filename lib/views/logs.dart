import 'dart:async';

import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/models/models.dart';
import 'package:fl_clash/l10n/l10n.dart';
import 'package:fl_clash/providers/providers.dart';
import 'package:fl_clash/state.dart';
import 'package:fl_clash/ui/business_style.dart';
import 'package:fl_clash/ui/icons/icons.dart';
import 'package:fl_clash/ui/tj/tj.dart';
import 'package:fl_clash/views/diagnostics.dart';
import 'package:fl_clash/views/dashboard/widgets/segmented.dart';
import 'package:fl_clash/views/dns_queries.dart';
import 'package:fl_clash/widgets/widgets.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class LogListController extends ValueNotifier<LogsState> {
  LogListController() : super(const LogsState());

  void search(String query) {
    value = value.copyWith(query: query);
  }

  void setLogs(List<Log> logs) {
    if (identical(logs, value.logs)) {
      return;
    }
    value = value.copyWith(
      logs: value.autoScrollToEnd
          ? logs
          : retainTrimmedHead(value.logs, logs, pausedMaxLogsLength),
    );
  }

  void setAutoScrollToEnd(bool autoScrollToEnd) {
    value = value.copyWith(autoScrollToEnd: autoScrollToEnd);
  }

  void resumeAutoScrollToEnd(List<Log> logs) {
    value = value.copyWith(autoScrollToEnd: true, logs: logs);
  }
}

/// A 36 square card button in a subpage bar, drawn like its back button.
class _HeaderAction extends StatelessWidget {
  const _HeaderAction({
    required this.glyph,
    required this.tooltip,
    required this.onPressed,
  });

  final Glyph glyph;
  final String tooltip;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;
    return Tooltip(
      message: tooltip,
      child: SizedBox.square(
        dimension: 36,
        child: PressSurface(
          fill: context.raisedSurfaceLevel.colorOf(scheme),
          shape: AppShape.all(12),
          look: PressLook.tint,
          onPressed: onPressed,
          child: Center(
            child: IconTheme(
              data: IconThemeData(size: 18, color: scheme.onSurfaceVariant),
              child: GlyphIcon(glyph),
            ),
          ),
        ),
      ),
    );
  }
}

class LogsView extends ConsumerStatefulWidget {
  const LogsView({
    super.key,
    this.embedded = false,
    this.externalSearch,
    this.exportSignal,
  });

  final bool embedded;

  /// The activity page's own search field, when it hosts this view.
  final ValueNotifier<String>? externalSearch;

  /// Bumped by the activity page's export button.
  final ValueNotifier<int>? exportSignal;

  @override
  ConsumerState<LogsView> createState() => _LogsViewState();
}

class _LogsViewState extends ConsumerState<LogsView>
    with RouteMotionHoldMixin<LogsView> {
  var _showDns = false;
  var _searching = false;
  final _listController = LogListController();
  final _filters = RecordFilterController<Log>(facets: logFacets);
  late final ScrollController _scrollController;
  late final _physics = FollowEndScrollPhysics(
    isFollowing: () => _listController.value.autoScrollToEnd,
  );

  LogLevel? get _selectedLevel {
    for (final filter in _filters.filters) {
      if (filter.kind != RecordFacetKind.level) continue;
      for (final level in LogLevel.values) {
        if (filter.value == level.name) return level;
      }
    }
    return null;
  }

  @override
  void initState() {
    super.initState();
    _scrollController = sheetScrollController(
      context,
      initialScrollOffset: double.maxFinite,
    );
    widget.externalSearch?.addListener(_applyExternalSearch);
    widget.exportSignal?.addListener(_handleExport);
    _setLogs(ref.read(logsProvider).list);
    ref.listenManual(logsProvider.select((state) => state.revision), (_, _) {
      updateLogsThrottler();
    });
  }

  void _applyExternalSearch() =>
      _listController.search(widget.externalSearch?.value ?? '');

  @override
  void dispose() {
    widget.externalSearch?.removeListener(_applyExternalSearch);
    widget.exportSignal?.removeListener(_handleExport);
    _listController.dispose();
    _filters.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _handleExport() async {
    final appLocalizations = context.appLocalizations;
    final res = await globalState.safeRun<bool>(() async {
      return ref.read(logsProvider.notifier).exportLogs();
    }, title: appLocalizations.exportLogs);
    if (res != true) return;
    unawaited(
      dialogs.showAlert(
        title: appLocalizations.tip,
        message: TextSpan(text: appLocalizations.exportSuccess),
      ),
    );
  }

  void _setLogs(List<Log> logs) {
    _listController.setLogs(logs);
    _filters.offer(_listController.value.logs);
  }

  void updateLogsThrottler() {
    throttler.call(FunctionTag.logs, () {
      if (!mounted) {
        return;
      }
      updateWhenRouteSettled(() => _setLogs(ref.read(logsProvider).list));
    }, duration: renderThrottleDuration);
  }

  @override
  Widget build(BuildContext context) {
    final body = RecordFilterScope(
      onFilter: _filters.add,
      child: _buildBody(context),
    );
    return ListenableBuilder(
      listenable: Listenable.merge([_filters, _filters.options]),
      child: body,
      builder: (context, body) {
        if (widget.embedded) {
          return TopInsetScope(inset: 0, child: body!);
        }
        final pinned = !ViewScope.isMobileOf(context);
        final mobile = !system.isDesktop;
        if (mobile) return _buildMobilePage(context, body!);
        return Scaffold(
          businessTitleInset: true,
          keywords: mobile || pinned
              ? null
              : _filters.keywordsOf(pinned: false),
          searchInBar: mobile,
          menuItems: mobile
              ? const []
              : _filters.menuItems(context, pinned: pinned),
          iconActions: mobile
              ? [
                  IconButtonData(
                    glyph: AppGlyphs.export,
                    tooltip: context.appLocalizations.exportShort,
                    onPressed: _handleExport,
                  ),
                ]
              : const [],
          searchState: AppBarSearchState(onSearch: _listController.search),
          title: context.appLocalizations.businessToolsRuntimeLogs,
          body: body!,
        );
      },
    );
  }

  Widget _buildMobilePage(BuildContext context, Widget body) {
    final l10n = context.appLocalizations;
    return ColoredBox(
      color: SurfaceLevel.page.colorOf(context.colorScheme),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(
            TjSpace.pageInset,
            18,
            TjSpace.pageInset,
            0,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TjSubpageHeader(
                title: l10n.businessToolsRuntimeLogs,
                actions: [
                  _HeaderAction(
                    glyph: AppGlyphs.search,
                    tooltip: l10n.search,
                    onPressed: () {
                      if (_searching) _listController.search('');
                      setState(() => _searching = !_searching);
                    },
                  ),
                  _HeaderAction(
                    glyph: AppGlyphs.export,
                    tooltip: l10n.exportShort,
                    onPressed: _handleExport,
                  ),
                ],
              ),
              const SizedBox(height: 10),
              if (_searching) ...[
                SearchField(
                  autofocus: true,
                  hintText: l10n.search,
                  onChanged: _listController.search,
                ),
                const SizedBox(height: TjSpace.xs),
              ],
              Expanded(child: TopInsetScope(inset: 0, child: body)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBody(BuildContext context) {
    final appLocalizations = context.appLocalizations;
    return ListenableBuilder(
      listenable: Listenable.merge([_listController, _filters]),
      builder: (context, _) {
        final state = _listController.value;
        final logs = _filters.apply(state.list);
        if (!system.isDesktop ||
            (widget.embedded && ViewScope.isMobileOf(context))) {
          return _buildBusinessMobile(context, logs);
        }
        final feed = NullStatusSwitcher(
          isEmpty: logs.isEmpty,
          isSearching: state.isSearching || _filters.isFiltering,
          nullStatus: TjNullStatus(
            illustration: NullStatusIllustration.logs,
            label: appLocalizations.nullTip(appLocalizations.logs),
          ),
          child: _buildList(context, state, logs),
        );
        if (widget.embedded) {
          // The activity page: the log card with its settings under it.
          return Padding(
            padding: EdgeInsets.fromLTRB(
              MacOSMetrics.pageMargin(context, fallback: 28),
              8,
              MacOSMetrics.pageMargin(context, fallback: 28),
              context.bottomInset + 12,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(child: _logCard(context, feed, logs.length)),
                const SizedBox(height: TjDetailPage.groupGap),
                const _LogSettingsGroup(),
              ],
            ),
          );
        }
        return LayoutBuilder(
          builder: (context, constraints) {
            if (!system.isDesktop || constraints.maxWidth < 1000) {
              if (widget.embedded) {
                return Padding(
                  padding: EdgeInsets.fromLTRB(
                    MacOSMetrics.pageMargin(context, fallback: 28),
                    8,
                    MacOSMetrics.pageMargin(context, fallback: 28),
                    context.bottomInset + 12,
                  ),
                  child: _logCard(context, feed, logs.length),
                );
              }
              if (MacOSStyle.of(context)) {
                return Column(
                  children: [
                    Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: MacOSMetrics.pageContentInset(
                          context,
                          fallback: 16,
                        ),
                        vertical: 8,
                      ),
                      child: Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: Text(
                          appLocalizations.itemsCount(logs.length),
                          style: BusinessText.metaLabel(context),
                        ),
                      ),
                    ),
                    Expanded(child: feed),
                  ],
                );
              }
              return feed;
            }
            return Padding(
              padding: EdgeInsets.fromLTRB(
                MacOSMetrics.pageMargin(context, fallback: 28),
                context.contentTopPadding,
                MacOSMetrics.pageMargin(context, fallback: 28),
                MacOSMetrics.pageMargin(context, fallback: 24) +
                    context.bottomInset,
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 14,
                children: [
                  SizedBox(
                    width: 430,
                    child: DiagnosticsPanel(
                      onRun: () => refreshDiagnostics(ref),
                    ),
                  ),
                  Expanded(child: _logCard(context, feed, logs.length)),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildBusinessMobile(BuildContext context, List<Log> logs) {
    final appLocalizations = context.appLocalizations;
    final selected = _selectedLevel;
    final levels = [
      (null, appLocalizations.all),
      (LogLevel.info, appLocalizations.logFilterInfo),
      (LogLevel.warning, appLocalizations.logFilterWarning),
      (LogLevel.error, appLocalizations.logFilterError),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          spacing: TjSpace.xs,
          children: [
            for (final (level, label) in levels)
              TjChoiceChip(
                label: label,
                selected: selected == level,
                onTap: () => _selectLevel(level),
              ),
          ],
        ),
        const SizedBox(height: TjDetailPage.groupGap),
        Flexible(child: _businessLogCard(context, logs)),
        const SizedBox(height: TjDetailPage.groupGap),
        const _LogSettingsGroup(),
        SizedBox(height: context.bottomInset + TjSpace.pageInset),
      ],
    );
  }

  void _selectLevel(LogLevel? level) {
    for (final item in LogLevel.values) {
      _filters.remove(RecordFilter(RecordFacetKind.level, item.name));
    }
    if (level != null) {
      _filters.add(RecordFilter(RecordFacetKind.level, level.name));
    }
  }

  Widget _businessLogCard(BuildContext context, List<Log> logs) {
    final shape = AppShape.all(AppCorner.lg);
    final color = SurfaceLevel.card.colorOf(context.colorScheme);
    return DecoratedBox(
      decoration: ShapeDecoration(color: color, shape: shape),
      child: ClipPath(
        clipper: ShapeBorderClipper(shape: shape),
        child: logs.isEmpty
            ? TjEmpty(
                glyph: AppGlyphs.logs,
                message: context.appLocalizations.nullTip(
                  context.appLocalizations.logs,
                ),
              )
            : ListView.builder(
                shrinkWrap: true,
                padding: EdgeInsets.zero,
                itemCount: logs.length,
                itemBuilder: (_, index) => Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _BusinessLogItem(log: logs[logs.length - 1 - index]),
                    if (index < logs.length - 1) const TjSectionDivider(),
                  ],
                ),
              ),
      ),
    );
  }

  Widget _logCard(BuildContext context, Widget feed, int count) {
    final appLocalizations = context.appLocalizations;
    return Card(
      radius: MacOSMetrics.cardRadius(context, fallback: AppCorner.xl),
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(16, 10, 12, 10),
            child: Row(
              children: [
                if (MacOSStyle.of(context))
                  SizedBox(
                    width: _logCountWidth(context, appLocalizations),
                    child: Text(
                      appLocalizations.itemsCount(count),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: BusinessText.metaLabel(context).toTabular,
                    ),
                  ),
                if (MacOSStyle.of(context)) const SizedBox(width: 8),
                if (!widget.embedded)
                  Expanded(
                    child: BusinessSegmented<bool>(
                      key: const ValueKey('logsDnsSegment'),
                      height: MacOSMetrics.segmentedHeight(
                        context,
                        fallback: 30,
                      ),
                      expand: true,
                      items: [
                        BusinessSegment(
                          value: false,
                          label: appLocalizations.logsRunning,
                        ),
                        BusinessSegment(
                          value: true,
                          label: appLocalizations.dnsQueries,
                        ),
                      ],
                      selected: _showDns,
                      onSelected: (value) {
                        if (value) {
                          BaseNavigator.push(context, const DnsQueriesView());
                        }
                        setState(() => _showDns = value);
                      },
                    ),
                  ),
                Expanded(
                  child: BusinessSegmented<LogLevel?>(
                    height: MacOSMetrics.segmentedHeight(context, fallback: 30),
                    expand: true,
                    items: [
                      BusinessSegment(value: null, label: appLocalizations.all),
                      BusinessSegment(
                        value: LogLevel.info,
                        label: appLocalizations.logFilterInfo,
                      ),
                      BusinessSegment(
                        value: LogLevel.warning,
                        label: appLocalizations.logFilterWarning,
                      ),
                      BusinessSegment(
                        value: LogLevel.error,
                        label: appLocalizations.logFilterError,
                      ),
                    ],
                    selected: _selectedLevel,
                    onSelected: (level) {
                      for (final item in LogLevel.values) {
                        _filters.remove(
                          RecordFilter(RecordFacetKind.level, item.name),
                        );
                      }
                      if (level != null) {
                        _filters.add(
                          RecordFilter(RecordFacetKind.level, level.name),
                        );
                      }
                    },
                  ),
                ),
                const SizedBox(width: 4),
                TjButton.secondary(
                  label: appLocalizations.exportShort,
                  size: TjButtonSize.small,
                  onPressed: _handleExport,
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(16, 8, 16, 0),
            child: Text(
              appLocalizations.logRedactionNotice,
              style: TjText.micro(
                context,
              ).copyWith(color: context.colorScheme.onSurfaceVariant),
            ),
          ),
          Expanded(child: feed),
        ],
      ),
    );
  }

  Widget _buildList(BuildContext context, LogsState state, List<Log> logs) {
    final padding = EdgeInsets.only(
      top: system.isDesktop && MediaQuery.sizeOf(context).width >= 1000
          ? 8
          : context.contentTopPadding,
      bottom: 16 + context.bottomInset,
    );
    return Align(
      alignment: Alignment.topCenter,
      child: TjFloatingScrollbar(
        controller: _scrollController,
        hintBuilder: (fraction) {
          final index = (fraction * (logs.length - 1)).round();
          return logs[index].dateTime;
        },
        child: ScrollToEndBox(
          onCancelToEnd: () {
            _listController.setAutoScrollToEnd(false);
          },
          onResumeToEnd: () {
            _listController.resumeAutoScrollToEnd(ref.read(logsProvider).list);
            _filters.offer(_listController.value.logs);
          },
          controller: _scrollController,
          enable: state.autoScrollToEnd,
          child: RecordFeedList<Log>(
            physics: _physics,
            reverse: true,
            shrinkWrap: true,
            controller: _scrollController,
            padding: padding,
            items: logs,
            keyOf: ObjectKey.new,
            gap: system.isDesktop && MediaQuery.sizeOf(context).width >= 1000
                ? 1
                : recordListGap,
            estimatedItemExtent: recordListEstimatedExtent,
            itemBuilder: (log, _, _) => MemoBuilder(
              inputs: [log],
              builder: (_) => LogItem(log: log),
            ),
          ),
        ),
      ),
    );
  }
}

double _logCountWidth(BuildContext context, AppLocalizations strings) {
  final style = BusinessText.metaLabel(context).toTabular;
  final painter = TextPainter(
    text: TextSpan(text: strings.itemsCount(999999), style: style),
    textDirection: Directionality.of(context),
    textScaler: MediaQuery.textScalerOf(context),
  )..layout();
  final width = painter.width;
  painter.dispose();
  return width;
}

class LogItem extends StatelessWidget {
  final Log log;

  const LogItem({super.key, required this.log});

  @override
  Widget build(BuildContext context) {
    final warning = log.logLevel == LogLevel.warning;
    final error = log.logLevel == LogLevel.error;
    final brightness = context.colorScheme.brightness;
    final background = warning
        ? brightness == Brightness.dark
              ? Color.alphaBlend(
                  BusinessPalette.warning.withValues(alpha: 0.12),
                  context.colorScheme.surfaceContainer,
                )
              : BusinessPalette.warningContainerFor(brightness)
        : error
        ? brightness == Brightness.dark
              ? Color.alphaBlend(
                  context.colorScheme.error.withValues(alpha: 0.12),
                  context.colorScheme.surfaceContainer,
                )
              : context.colorScheme.errorContainer.withValues(alpha: 0.28)
        : null;
    final levelColor = warning
        ? BusinessPalette.warningForegroundFor(brightness)
        : error
        ? context.colorScheme.error
        : context.colorScheme.primary;
    final level = switch (log.logLevel) {
      LogLevel.warning => 'WARN',
      _ => log.logLevel.name.toUpperCase(),
    };
    return DecoratedBox(
      decoration: ShapeDecoration(color: background, shape: AppShape.sm),
      child: Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(8, 8, 10, 8),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 8,
          children: [
            SizedBox(
              width: 64,
              child: Text(
                log.dateTime,
                style: BusinessText.logTimestamp(context),
                maxLines: 1,
              ),
            ),
            SizedBox(
              width: 44,
              child: GestureDetector(
                onTap: () => RecordFilterScope.add(
                  context,
                  RecordFilter(RecordFacetKind.level, log.logLevel.name),
                ),
                child: Text(
                  level,
                  style: BusinessText.logLevel(
                    context,
                  ).copyWith(color: levelColor),
                ),
              ),
            ),
            Expanded(
              child: Text(
                log.payload,
                style: BusinessText.logBody(context),
                softWrap: true,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Where the log is recorded and kept; the settings that used to sit in the
/// developer options.
class _LogSettingsGroup extends StatelessWidget {
  const _LogSettingsGroup();

  static String _levelLabel(AppLocalizations l, LogLevel level) =>
      switch (level) {
        LogLevel.debug => l.logLevelDebug,
        LogLevel.info => l.logFilterInfo,
        LogLevel.warning => l.logFilterWarning,
        LogLevel.error => l.logFilterError,
        LogLevel.silent => l.logLevelSilent,
      };

  @override
  Widget build(BuildContext context) {
    final l10n = context.appLocalizations;
    return BusinessPageStyle(
      enabled: true,
      child: TjDetailGroup(
        title: l10n.logSettings,
        children: [
          ConfigOptionsItem<LogLevel>(
            title: (l) => l.logRecordLevel,
            options: LogLevel.values,
            textBuilder: (level) => _levelLabel(l10n, level),
            selector: patchClashConfigProvider.select(
              (state) => state.logLevel,
            ),
            onChanged: (ref, value) => ref
                .read(patchClashConfigProvider.notifier)
                .update((state) => state.copyWith(logLevel: value)),
          ),
          ConfigToggleItem(
            title: (l) => l.logSaveLocal,
            selector: appSettingProvider.select((state) => state.openLogs),
            onChanged: (ref, value) => ref
                .read(appSettingProvider.notifier)
                .update((state) => state.copyWith(openLogs: value)),
          ),
        ],
      ),
    );
  }
}

class _BusinessLogItem extends StatelessWidget {
  const _BusinessLogItem({required this.log});

  final Log log;

  @override
  Widget build(BuildContext context) {
    final appLocalizations = context.appLocalizations;
    final (label, color) = switch (log.logLevel) {
      LogLevel.warning => (
        appLocalizations.logFilterWarning,
        BusinessPalette.warningForegroundFor(context.colorScheme.brightness),
      ),
      LogLevel.error => (
        appLocalizations.logFilterError,
        BusinessPalette.errorForegroundFor(context.colorScheme.brightness),
      ),
      _ => (appLocalizations.logFilterInfo, accentInkOf(context.colorScheme)),
    };
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: TjSpace.md, vertical: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: TjSpace.xxs,
        children: [
          Row(
            spacing: TjSpace.xs,
            children: [
              Text(log.dateTime, style: BusinessText.logTimestamp(context)),
              Text(
                label,
                style: TjText.captionStrong(context).copyWith(color: color),
              ),
            ],
          ),
          Text(
            log.payload,
            style: TjText.footnote(context)
                .copyWith(color: context.colorScheme.onSurface)
                .toJetBrainsMono
                .copyWith(fontFamilyFallback: const ['Noto Sans CJK SC']),
          ),
        ],
      ),
    );
  }
}
