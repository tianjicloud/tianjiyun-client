import 'dart:math' as math;
import 'dart:ui' show lerpDouble;

import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/models/config.dart'
    show platformDefaultDashboardWidgets;
import 'package:fl_clash/providers/providers.dart';
import 'package:fl_clash/ui/icons/icons.dart';
import 'package:fl_clash/ui/tj/tj.dart';
import 'package:fl_clash/ui/business_style.dart';
import 'package:fl_clash/views/dashboard/business_theme.dart';
import 'package:fl_clash/views/dashboard/business_widget_registry.dart';
import 'package:fl_clash/views/dashboard/widgets/card.dart'
    show DashboardSwitch;
import 'package:fl_clash/widgets/widgets.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'layout.dart';
import 'style.dart';
import 'widget_registry.dart';

const _rowHeight = 64.0;
const _rowGap = 8.0;
const _addableTop = 14.0;
const _swayLoop = Duration(milliseconds: 3600);
const _swaysPerLoop = [6, 7, 5];
const _swayPhaseStep = 1.7;
const _swayTurn = 0.7 * math.pi / 180;
const _swayBob = 1.25;
const _roomDuration = Duration(milliseconds: 260);
const _appearDuration = Duration(milliseconds: 200);
const _appearScale = 0.92;
const _liftGrowth = 0.03;

const _homeBusinessCards = {
  BusinessDashboardCard.outboundMode,
  BusinessDashboardCard.subscription,
  BusinessDashboardCard.networkTakeover,
  BusinessDashboardCard.residentialLines,
  BusinessDashboardCard.realtimeTraffic,
  BusinessDashboardCard.exitIp,
  BusinessDashboardCard.aiAvailability,
  BusinessDashboardCard.connectionStats,
};

const _desktopOnlyBusinessCards = {
  BusinessDashboardCard.networkTakeover,
  BusinessDashboardCard.realtimeTraffic,
  BusinessDashboardCard.exitIp,
};

class BusinessDashboardEditor extends ConsumerWidget {
  const BusinessDashboardEditor({super.key, required this.cards, this.android});

  final List<BusinessDashboardCard> cards;

  /// Defaults to the host, and lets a test name the platform it means.
  final bool? android;

  bool get _isAndroid => android ?? system.isAndroid;

  List<BusinessDashboardCard> _withFixed(List<BusinessDashboardCard> shown) => [
    BusinessDashboardCard.outboundMode,
    ...shown,
  ];

  void _save(
    WidgetRef ref,
    List<BusinessDashboardCard> next, {
    bool preserveHidden = true,
  }) {
    final saved = ref.read(appSettingProvider).businessDashboardCards;
    ref
        .read(appSettingProvider.notifier)
        .update(
          (state) => state.copyWith(
            businessDashboardCards: _isAndroid && preserveHidden
                ? _restoreHiddenCards(saved, next)
                : next,
          ),
        );
  }

  /// Cards this platform cannot show keep their place in the saved list.
  List<BusinessDashboardCard> _restoreHiddenCards(
    List<BusinessDashboardCard> saved,
    List<BusinessDashboardCard> next,
  ) {
    if (!_isAndroid) return next;
    final result = [...next];
    var at = 0;
    for (final card in saved) {
      if (_desktopOnlyBusinessCards.contains(card)) {
        if (!result.contains(card)) result.insert(at, card);
        at = result.indexOf(card) + 1;
      } else {
        final index = result.indexOf(card);
        if (index != -1) at = index + 1;
      }
    }
    return result;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = context.appLocalizations;
    bool supported(BusinessDashboardCard card) =>
        _homeBusinessCards.contains(card) &&
        !(_isAndroid && _desktopOnlyBusinessCards.contains(card));
    final visible = cards
        .where(
          (card) =>
              supported(card) && card != BusinessDashboardCard.outboundMode,
        )
        .toList();
    final addable = BusinessDashboardCard.values
        .where(
          (card) =>
              supported(card) &&
              card != BusinessDashboardCard.outboundMode &&
              !visible.contains(card),
        )
        .toList();
    final fixedSection = _BusinessSection(
      label: strings.homeCardsFixedSection,
      child: _BusinessCardGroup(
        rows: [
          _BusinessFixedRow(
            title: strings.status,
            description: strings.currentOutboundDesc,
            glyph: AppGlyphs.status,
            iconKey: 'status',
          ),
          _BusinessFixedRow(
            title: strings.outboundMode,
            glyph: BusinessDashboardCard.outboundMode.glyph,
            iconKey: 'outboundMode',
          ),
        ],
      ),
    );
    final shownSection = _BusinessSection(
      label: strings.homeCardsShownSection,
      child: _BusinessCardGroup(
        child: CustomScrollView(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          slivers: [
            SliverReorderableList(
              itemCount: visible.length,
              itemExtent: 52,
              itemBuilder: (context, index) {
                final card = visible[index];
                return Container(
                  key: ValueKey(card),
                  decoration: index == 0
                      ? null
                      : BoxDecoration(
                          border: Border(
                            top: BorderSide(
                              color: context.colorScheme.outlineVariant
                                  .withValues(alpha: 0.5),
                              width: 0.5,
                            ),
                          ),
                        ),
                  child: _BusinessShownRow(
                    card: card,
                    index: index,
                    onRemove: () => _save(
                      ref,
                      _withFixed(
                        visible.where((item) => item != card).toList(),
                      ),
                    ),
                  ),
                );
              },
              onReorderItem: (from, to) =>
                  _save(ref, _withFixed(visible.copyAndReorder(from, to))),
            ),
          ],
        ),
      ),
    );
    final addableSection = _BusinessSection(
      label: strings.dashboardAddableSection,
      child: _BusinessCardGroup(
        rows: [
          for (final card in addable)
            _BusinessAddRow(
              card: card,
              onAdd: () => _save(ref, _withFixed([...visible, card])),
            ),
        ],
      ),
    );
    return LayoutBuilder(
      builder: (context, constraints) {
        final desktop = constraints.maxWidth >= 720;
        final left = Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 16,
          children: [fixedSection, shownSection],
        );
        if (desktop) {
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 20,
            children: [
              Expanded(child: left),
              SizedBox(width: 320, child: addableSection),
            ],
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 10,
          children: [fixedSection, shownSection, addableSection],
        );
      },
    );
  }
}

class _BusinessSection extends StatelessWidget {
  const _BusinessSection({required this.label, required this.child});

  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 6,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Text(
            label,
            style: TjText.captionRegular(
              context,
            ).copyWith(color: context.colorScheme.onSurfaceVariant),
          ),
        ),
        child,
      ],
    );
  }
}

class _BusinessCardGroup extends StatelessWidget {
  const _BusinessCardGroup({this.rows, this.child});

  final List<Widget>? rows;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final content =
        child ??
        Column(mainAxisSize: MainAxisSize.min, children: _spaced(rows!));
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: ShapeDecoration(
        color: SurfaceLevel.card.colorOf(context.colorScheme),
        shape: AppShape.all(20),
        shadows: TjElevation.card(context),
      ),
      child: content,
    );
  }

  List<Widget> _spaced(List<Widget> rows) => [
    for (var index = 0; index < rows.length; index++) ...[
      if (index > 0) const _BusinessGroupDivider(),
      rows[index],
    ],
  ];
}

class _BusinessGroupDivider extends StatelessWidget {
  const _BusinessGroupDivider();

  @override
  Widget build(BuildContext context) => Container(
    height: 0.5,
    color: context.colorScheme.outlineVariant.withValues(alpha: 0.5),
  );
}

class _BusinessRowLead extends StatelessWidget {
  const _BusinessRowLead({required this.glyph, required this.iconKey});

  final Glyph glyph;
  final String iconKey;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    key: ValueKey('business-dashboard-editor-icon-$iconKey'),
    dimension: 30,
    child: DecoratedBox(
      decoration: ShapeDecoration(
        color: SurfaceLevel.inset.colorOf(context.colorScheme),
        shape: AppShape.all(9),
      ),
      child: Center(
        child: GlyphIcon(
          glyph,
          size: 17,
          color: context.colorScheme.onSurfaceVariant,
        ),
      ),
    ),
  );
}

class _BusinessRowTitle extends StatelessWidget {
  const _BusinessRowTitle({required this.title, this.description});

  final String title;
  final String? description;

  @override
  Widget build(BuildContext context) {
    final description = this.description;
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 2,
        children: [
          Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TjText.rowTitle(
              context,
            ).copyWith(color: context.colorScheme.onSurface),
          ),
          if (description != null)
            Text(
              description,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TjText.captionRegular(
                context,
              ).copyWith(color: context.colorScheme.onSurfaceVariant),
            ),
        ],
      ),
    );
  }
}

class _BusinessRowShell extends StatelessWidget {
  const _BusinessRowShell({
    required this.lead,
    required this.title,
    this.description,
    this.trailing,
  });

  final Widget lead;
  final String title;
  final String? description;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 32),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          spacing: 12,
          children: [
            lead,
            _BusinessRowTitle(title: title, description: description),
            ?trailing,
          ],
        ),
      ),
    );
  }
}

class _BusinessFixedRow extends StatelessWidget {
  const _BusinessFixedRow({
    required this.title,
    required this.glyph,
    required this.iconKey,
    this.description,
  });

  final String title;
  final Glyph glyph;
  final String iconKey;
  final String? description;

  @override
  Widget build(BuildContext context) => _BusinessRowShell(
    lead: _BusinessRowLead(glyph: glyph, iconKey: iconKey),
    title: title,
    description: description,
    trailing: Text(
      context.appLocalizations.docked,
      style: TjText.captionRegular(
        context,
      ).copyWith(color: context.colorScheme.onSurfaceVariant),
    ),
  );
}

class _BusinessShownRow extends StatelessWidget {
  const _BusinessShownRow({
    required this.card,
    required this.index,
    required this.onRemove,
  });

  final BusinessDashboardCard card;
  final int index;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final handle = GlyphIcon(
      AppGlyphs.grip,
      size: 18,
      color: context.colorScheme.onSurfaceVariant,
    );
    final pointer = switch (defaultTargetPlatform) {
      TargetPlatform.windows ||
      TargetPlatform.macOS ||
      TargetPlatform.linux => true,
      _ => false,
    };
    return _BusinessRowShell(
      lead: _BusinessRowLead(glyph: card.glyph, iconKey: card.name),
      title: card.label(context),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 8,
        children: [
          pointer
              ? ReorderableDragStartListener(index: index, child: handle)
              : ReorderableDelayedDragStartListener(
                  index: index,
                  child: handle,
                ),
          _RoundButton(
            glyph: AppGlyphs.close,
            iconSize: 14,
            tooltip: context.appLocalizations.remove,
            background: DashboardColors.of(context).tone,
            foreground: context.colorScheme.onSurfaceVariant,
            onPressed: onRemove,
          ),
        ],
      ),
    );
  }
}

class _BusinessAddRow extends StatelessWidget {
  const _BusinessAddRow({required this.card, required this.onAdd});

  final BusinessDashboardCard card;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final soft = Color.alphaBlend(
      context.colorScheme.primary.withValues(
        alpha: context.colorScheme.brightness == Brightness.dark ? 0.16 : 0.08,
      ),
      SurfaceLevel.card.colorOf(context.colorScheme),
    );
    return _BusinessRowShell(
      lead: _BusinessRowLead(glyph: card.glyph, iconKey: card.name),
      title: card.label(context),
      trailing: _RoundButton(
        glyph: AppGlyphs.add,
        iconSize: 15,
        tooltip: context.appLocalizations.add,
        background: soft,
        foreground: accentInkOf(context.colorScheme),
        onPressed: onAdd,
      ),
    );
  }
}

/// Edits the shown cards where they stand: each sways, a removable one wears
/// a remove badge, and a held card drags to a new place.
class DashboardEditor extends ConsumerStatefulWidget {
  const DashboardEditor({
    super.key,
    required this.platform,
    required this.widgets,
    required this.cardKeyOf,
    required this.padding,
    required this.gap,
    required this.onDone,
  });

  final SupportPlatform platform;
  final List<DashboardWidget> widgets;

  /// Shared with the cards outside edit mode, so each keeps its state.
  final GlobalKey Function(DashboardWidget widget) cardKeyOf;
  final EdgeInsets padding;
  final double gap;
  final VoidCallback onDone;

  @override
  ConsumerState<DashboardEditor> createState() => _DashboardEditorState();
}

class _DashboardEditorState extends ConsumerState<DashboardEditor>
    with SingleTickerProviderStateMixin {
  late final _sway = AnimationController(vsync: this, duration: _swayLoop);

  /// The saved cards and any removed one still on its way out.
  late var _cards = widget.widgets;
  final _leaving = <DashboardWidget>{};
  final _entering = <DashboardWidget>{};

  List<DashboardWidget> get _shown => [
    for (final card in _cards)
      if (!_leaving.contains(card)) card,
  ];

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (context.disableAnimations) {
      _sway.stop();
    } else if (!_sway.isAnimating) {
      _sway.repeat();
    }
  }

  @override
  void didUpdateWidget(DashboardEditor oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!listEquals(widget.widgets, _shown)) {
      _cards = widget.widgets;
      _leaving.clear();
      _entering.clear();
    }
  }

  @override
  void dispose() {
    _sway.dispose();
    super.dispose();
  }

  void _restoreDefaults() {
    final defaults = platformDefaultDashboardWidgets
        .where((card) => card.platforms.contains(widget.platform))
        .toList();
    setState(() {
      _cards = _keepingOtherPlatforms(widget.widgets, defaults);
      _leaving.clear();
      _entering.clear();
    });
    ref
        .read(appSettingProvider.notifier)
        .update((state) => state.copyWith(dashboardWidgets: _cards));
  }

  void _save() {
    final shown = _shown;
    ref
        .read(appSettingProvider.notifier)
        .update(
          (state) => state.copyWith(
            dashboardWidgets: _keepingOtherPlatforms(
              state.dashboardWidgets,
              shown,
            ),
          ),
        );
  }

  /// Cards this platform cannot show stay where they were among the rest.
  List<DashboardWidget> _keepingOtherPlatforms(
    List<DashboardWidget> saved,
    List<DashboardWidget> shown,
  ) {
    final result = [...shown];
    var at = 0;
    for (final card in saved) {
      if (card.platforms.contains(widget.platform)) {
        final index = result.indexOf(card);
        if (index != -1) at = index + 1;
      } else {
        result.insert(at++, card);
      }
    }
    return result;
  }

  void _remove(DashboardWidget card) {
    setState(() => _leaving.add(card));
    _save();
  }

  void _add(DashboardWidget card) {
    setState(() {
      if (!_leaving.remove(card)) {
        _entering.add(card);
        _cards = [..._cards, card];
      }
    });
    _save();
  }

  void _reorder(int from, int to) {
    setState(() => _cards = _cards.copyAndReorder(from, to));
    _save();
  }

  void _settle(DashboardWidget card) {
    _entering.remove(card);
    if (mounted && _leaving.remove(card)) {
      setState(() => _cards = [..._cards]..remove(card));
    }
  }

  @override
  Widget build(BuildContext context) {
    final cards = _cards;
    final shown = _shown;
    final addable = [
      for (final card in DashboardWidget.values)
        if (card.platforms.contains(widget.platform) && !shown.contains(card))
          card,
    ];
    final scale = DashboardDensityScope.scaleOf(context);
    final sway = context.disableAnimations ? null : _sway;
    final appLocalizations = context.appLocalizations;
    final business = BusinessTheme.of(context) && system.isDesktop;

    final revealPadding = EdgeInsets.only(
      top: widget.padding.top,
      bottom: widget.padding.bottom,
    );

    Widget spaced(Widget child) => Padding(
      padding: EdgeInsets.only(bottom: widget.gap),
      child: child,
    );

    return BackLayerScope(
      onBack: widget.onDone,
      child: SliverPadding(
        padding: widget.padding,
        sliver: SliverMainAxisGroup(
          slivers: [
            SliverReorderableList(
              itemCount: cards.length,
              itemBuilder: (_, index) {
                final card = cards[index];
                return _Presence(
                  key: ValueKey(card),
                  entering: _entering.contains(card),
                  leaving: _leaving.contains(card),
                  revealPadding: revealPadding,
                  onSettled: () => _settle(card),
                  child: spaced(
                    business
                        ? _BusinessDashboardRow(
                            item: card,
                            enabled: true,
                            dragIndex: index,
                            onChanged: card.removable
                                ? (enabled) =>
                                      enabled ? _add(card) : _remove(card)
                                : null,
                          )
                        : _EditableCard(
                            item: card,
                            cardKey: widget.cardKeyOf(card),
                            index: index,
                            sway: sway,
                            onRemove: card.removable
                                ? () => _remove(card)
                                : null,
                          ),
                  ),
                );
              },
              // The held card rides in the overlay, outside the density scope,
              // and takes its key along while the list leaves its place empty.
              proxyDecorator: (_, index, animation) => DashboardDensityScope(
                density: DashboardDensity.mobile,
                scale: scale,
                child: spaced(
                  _LiftedCard(
                    animation: animation,
                    child: AbsorbPointer(
                      child: RepaintBoundary(
                        key: widget.cardKeyOf(cards[index]),
                        child: cards[index].card,
                      ),
                    ),
                  ),
                ),
              ),
              onReorderItem: _reorder,
            ),
            if (addable.isNotEmpty)
              SliverPadding(
                padding: const EdgeInsets.only(top: _addableTop),
                sliver: SliverList.list(
                  children: [
                    _SectionLabel(appLocalizations.dashboardAddableSection),
                    for (final card in addable)
                      Padding(
                        padding: const EdgeInsets.only(bottom: _rowGap),
                        child: business
                            ? _BusinessDashboardRow(
                                item: card,
                                enabled: false,
                                onChanged: (_) => _add(card),
                              )
                            : _AddRow(item: card, onAdd: () => _add(card)),
                      ),
                  ],
                ),
              ),
            if (business)
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.only(top: 20),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    spacing: 10,
                    children: [
                      TjButton.secondary(
                        label: appLocalizations.reset,
                        onPressed: _restoreDefaults,
                      ),
                      TjButton.primary(
                        label: appLocalizations.done,
                        onPressed: widget.onDone,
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

class _BusinessDashboardRow extends StatelessWidget {
  const _BusinessDashboardRow({
    required this.item,
    required this.enabled,
    required this.onChanged,
    this.dragIndex,
  });

  final DashboardWidget item;
  final bool enabled;
  final ValueChanged<bool>? onChanged;
  final int? dragIndex;

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.colorScheme;
    return DecoratedBox(
      decoration: ShapeDecoration(
        color: SurfaceLevel.card.colorOf(colorScheme),
        shape: TjRadius.cardShape,
      ),
      child: Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(16, 12, 14, 12),
        child: Row(
          spacing: 12,
          children: [
            GlyphIcon(item.glyph, size: 20),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(item.label(context), style: TjText.bodyStrong(context)),
                  if (item.description(context) case final description?)
                    Text(description, style: TjText.footnote(context)),
                ],
              ),
            ),
            DashboardSwitch(
              compact: true,
              value: enabled,
              semanticLabel: item.label(context),
              onChanged: onChanged,
            ),
            if (dragIndex case final index?)
              ReorderDragStartListener(
                index: index,
                child: GlyphIcon(
                  AppGlyphs.dragHandle,
                  size: 16,
                  color: colorScheme.onSurfaceVariant,
                ),
              )
            else
              GlyphIcon(
                AppGlyphs.dragHandle,
                size: 16,
                color: colorScheme.onSurfaceVariant,
              ),
          ],
        ),
      ),
    );
  }
}

/// Brings an added card in once its room has opened and scrolled into view,
/// and takes a removed one out before closing its room, so the cards around
/// it slide instead of jumping.
class _Presence extends StatefulWidget {
  const _Presence({
    super.key,
    required this.entering,
    required this.leaving,
    required this.revealPadding,
    required this.onSettled,
    required this.child,
  });

  final bool entering;
  final bool leaving;

  /// What floats over the viewport's edges, kept clear of an opening room.
  final EdgeInsets revealPadding;
  final VoidCallback onSettled;
  final Widget child;

  @override
  State<_Presence> createState() => _PresenceState();
}

class _PresenceState extends State<_Presence>
    with SingleTickerProviderStateMixin {
  final _content = GlobalKey();
  late final _controller = AnimationController(
    vsync: this,
    value: widget.entering ? 0 : 1,
  );
  late final _roomShare =
      _roomDuration.inMicroseconds /
      (_roomDuration + _appearDuration).inMicroseconds;
  late final _room = CurvedAnimation(
    parent: _controller,
    curve: Interval(0, _roomShare, curve: Curves.easeOutCubic),
    reverseCurve: Interval(0, _roomShare, curve: Curves.easeInCubic),
  );
  late final _appear = CurvedAnimation(
    parent: _controller,
    curve: Interval(_roomShare, 1, curve: Curves.easeOutCubic),
  );
  VoidCallback? _follow;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _controller.duration = context.motionDuration(
      _roomDuration + _appearDuration,
    );
    if (widget.entering && _controller.isDismissed) {
      _run();
      WidgetsBinding.instance.addPostFrameCallback((_) => _reveal());
    }
  }

  @override
  void didUpdateWidget(_Presence oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.leaving != oldWidget.leaving) {
      _run();
    }
  }

  @override
  void dispose() {
    _stopFollowing();
    _room.dispose();
    _appear.dispose();
    _controller.dispose();
    super.dispose();
  }

  void _run() {
    final run = widget.leaving ? _controller.reverse() : _controller.forward();
    run.then((_) {
      if (mounted) {
        widget.onSettled();
      }
    });
  }

  void _reveal() {
    final box = _content.currentContext?.findRenderObject();
    final position = Scrollable.maybeOf(context)?.position;
    if (!mounted || box is! RenderBox || !box.hasSize || position == null) {
      return;
    }
    final viewport = RenderAbstractViewport.maybeOf(box);
    if (viewport == null) {
      return;
    }
    final rect = widget.revealPadding.inflateRect(Offset.zero & box.size);
    final leading = viewport.getOffsetToReveal(box, 0, rect: rect).offset;
    final trailing = viewport.getOffsetToReveal(box, 1, rect: rect).offset;
    final from = position.pixels;
    final to = clampDouble(
      trailing > leading ? leading : clampDouble(from, trailing, leading),
      position.minScrollExtent,
      position.maxScrollExtent + box.size.height * (1 - _room.value),
    );
    if ((to - from).abs() < precisionErrorTolerance) {
      return;
    }
    // Moved once each frame has laid the grown room out: a jump past the old
    // scroll end would send the position bouncing back to it.
    void follow() {
      final room = _room.value;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && position.hasPixels) {
          position.jumpTo(lerpDouble(from, to, room)!);
        }
      });
      if (room == 1) {
        _stopFollowing();
      }
    }

    _follow = follow;
    _room.addListener(follow);
  }

  void _stopFollowing() {
    final follow = _follow;
    if (follow != null) {
      _room.removeListener(follow);
      _follow = null;
    }
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      ignoring: widget.leaving,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (_, child) => Align(
          alignment: AlignmentDirectional.topStart,
          heightFactor: _room.value,
          child: KeyedSubtree(
            key: _content,
            child: Opacity(
              opacity: _appear.value,
              child: Transform.scale(
                scale: lerpDouble(_appearScale, 1, _appear.value)!,
                child: child,
              ),
            ),
          ),
        ),
        child: widget.child,
      ),
    );
  }
}

class _EditableCard extends StatelessWidget {
  const _EditableCard({
    required this.item,
    required this.cardKey,
    required this.index,
    required this.sway,
    required this.onRemove,
  });

  final DashboardWidget item;
  final GlobalKey cardKey;
  final int index;
  final Animation<double>? sway;
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.colorScheme;
    final card = AbsorbPointer(
      child: RepaintBoundary(key: cardKey, child: item.card),
    );
    final onRemove = this.onRemove;
    final content = Stack(
      fit: StackFit.passthrough,
      children: [
        ReorderDragStartListener(index: index, child: card),
        if (onRemove != null)
          PositionedDirectional(
            top: 0,
            end: 0,
            child: _RoundButton(
              glyph: AppGlyphs.remove,
              tooltip:
                  '${context.appLocalizations.remove} ${item.label(context)}',
              background: colorScheme.errorContainer,
              foreground: colorScheme.onErrorContainer,
              onPressed: onRemove,
            ),
          ),
      ],
    );
    final sway = this.sway;
    // The sway repaints every frame; the boundary keeps that to this card.
    return RepaintBoundary(
      child: sway == null
          ? content
          : _Sway(sway: sway, seed: item.index, child: content),
    );
  }
}

class _Sway extends AnimatedWidget {
  const _Sway({
    required Animation<double> sway,
    required this.seed,
    required this.child,
  }) : super(listenable: sway);

  final int seed;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final swings = _swaysPerLoop[seed % _swaysPerLoop.length];
    final turn =
        (listenable as Animation<double>).value * 2 * math.pi * swings +
        seed * _swayPhaseStep;
    return Transform.translate(
      offset: Offset(0, math.cos(turn) * _swayBob),
      child: Transform.rotate(angle: math.sin(turn) * _swayTurn, child: child),
    );
  }
}

class _LiftedCard extends StatelessWidget {
  const _LiftedCard({required this.animation, required this.child});

  final Animation<double> animation;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final shadows = DashboardShadows.e2(context);
    final shape = AppShape.all(DashboardCorner.mobileCard);
    return AnimatedBuilder(
      animation: animation,
      builder: (context, child) {
        final t = Curves.easeOut.transform(animation.value);
        return Transform.scale(
          scale: 1 + _liftGrowth * t,
          child: DecoratedBox(
            decoration: ShapeDecoration(
              shape: shape,
              shadows: [
                for (final shadow in shadows)
                  shadow.copyWith(
                    color: shadow.color.withValues(alpha: shadow.color.a * t),
                  ),
              ],
            ),
            child: child,
          ),
        );
      },
      child: Surface.transparent(child: child),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 4, 8, 6),
      child: Text(
        text,
        style: TjSectionHeader.styleOf(context, TjSectionTitleKind.group),
      ),
    );
  }
}

class _AddRow extends StatelessWidget {
  const _AddRow({required this.item, required this.onAdd});

  final DashboardWidget item;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.colorScheme;
    final colors = DashboardColors.of(context);
    final label = item.label(context);
    final description = item.description(context);
    return Container(
      height: _rowHeight,
      padding: const EdgeInsetsDirectional.fromSTEB(12, 0, 8, 0),
      decoration: ShapeDecoration(
        color: colors.card.withValues(alpha: 0.55),
        shape: AppShape.all(DashboardCorner.mobileBlock),
      ),
      child: Row(
        spacing: 12,
        children: [
          _RoundButton(
            glyph: AppGlyphs.add,
            tooltip: '${context.appLocalizations.add} $label',
            background: colorScheme.primary,
            foreground: colorScheme.onPrimary,
            onPressed: onAdd,
          ),
          Container(
            width: 40,
            height: 40,
            decoration: ShapeDecoration(
              color: colors.card,
              shape: AppShape.all(DashboardCorner.badge),
            ),
            child: Center(
              child: GlyphIcon(
                item.glyph,
                size: 20,
                color: colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TjText.subheadlineStrong(context),
                ),
                if (description != null)
                  Text(
                    description,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: DashboardText.label(context),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _RoundButton extends StatelessWidget {
  const _RoundButton({
    required this.glyph,
    required this.tooltip,
    required this.background,
    required this.foreground,
    required this.onPressed,
    this.iconSize = 16,
  });

  final Glyph glyph;
  final String tooltip;
  final Color background;
  final Color foreground;
  final VoidCallback? onPressed;
  final double iconSize;

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: 28,
      child: IconButton(
        tooltip: tooltip,
        padding: EdgeInsets.zero,
        style: ButtonStyle.from(
          backgroundColor: background,
          foregroundColor: foreground,
          minimumSize: const Size.square(28),
          fixedSize: const Size.square(28),
          tapTargetSize: TapTargetSize.shrinkWrap,
        ),
        onPressed: onPressed,
        icon: GlyphIcon(glyph, size: iconSize, color: foreground),
      ),
    );
  }
}
