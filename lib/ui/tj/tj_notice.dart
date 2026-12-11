import 'package:fl_clash/ui/business_style.dart';
import 'package:fl_clash/ui/icons/icons.dart';
import 'package:flutter/widgets.dart';
import 'package:prism_ui/prism_ui.dart';

import 'tj_button.dart';
import 'tokens.dart';

enum TjNoticeLevel { info, warn, danger }

class TjNotice extends StatelessWidget {
  const TjNotice({
    super.key,
    required this.level,
    required this.title,
    this.message,
    this.actionLabel,
    this.onAction,
    this.actionBusy = false,
    this.onClose,
    this.compact = false,
    this.dense = false,
    this.singleLine = false,
  });

  final TjNoticeLevel level;
  final String title;
  final String? message;
  final String? actionLabel;
  final VoidCallback? onAction;
  final bool actionBusy;
  final VoidCallback? onClose;

  /// One line with no message, for a fixed-height slot that stays put.
  final bool compact;

  final bool dense;

  /// Keeps the title and message each on one line, ellipsised at the edge.
  final bool singleLine;

  Glyph get _glyph => switch (level) {
    TjNoticeLevel.info => AppGlyphs.info,
    TjNoticeLevel.warn => AppGlyphs.warning,
    TjNoticeLevel.danger => AppGlyphs.error,
  };

  Color _accentOf(ColorScheme scheme) => switch (level) {
    TjNoticeLevel.info => accentInkOf(scheme),
    TjNoticeLevel.warn => BusinessPalette.warningForegroundFor(
      scheme.brightness,
    ),
    TjNoticeLevel.danger => BusinessPalette.errorForegroundFor(
      scheme.brightness,
    ),
  };

  Color _containerOf(ColorScheme scheme) => switch (level) {
    TjNoticeLevel.info => Color.alphaBlend(
      scheme.primaryContainer.withValues(alpha: 0.5),
      SurfaceLevel.card.colorOf(scheme),
    ),
    TjNoticeLevel.warn => BusinessPalette.warningContainerFor(
      scheme.brightness,
    ),
    TjNoticeLevel.danger => BusinessPalette.errorBackgroundFor(
      scheme.brightness,
    ),
  };

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;
    final accent = _accentOf(scheme);
    if (dense) {
      return DecoratedBox(
        decoration: ShapeDecoration(
          color: _containerOf(scheme),
          shape: AppShape.all(14),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          child: Row(
            children: [
              IconTheme(
                data: IconThemeData(size: 17, color: accent),
                child: GlyphIcon(_glyph),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  title,
                  style: TjText.footnote(context).copyWith(height: 18 / 13),
                ),
              ),
            ],
          ),
        ),
      );
    }
    final decoration = ShapeDecoration(
      color: _containerOf(scheme),
      shape: TjRadius.cardShape,
    );
    if (compact) {
      final action = actionLabel != null && onAction != null
          ? TjButton.plain(
              label: actionLabel!,
              onPressed: onAction,
              busy: actionBusy,
              size: TjButtonSize.small,
            )
          : null;
      final row = _compactLayout(context, accent: accent, action: action);
      return DecoratedBox(
        decoration: decoration,
        child: action == null
            ? SizedBox(
                height: 40,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: TjSpace.sm),
                  child: row,
                ),
              )
            : Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: TjSpace.sm,
                  vertical: TjSpace.xs,
                ),
                child: row,
              ),
      );
    }
    return LayoutBuilder(
      builder: (context, constraints) => DecoratedBox(
        decoration: decoration,
        child: Padding(
          padding: const EdgeInsets.all(TjSpace.md),
          child: _layout(
            context,
            actionBelow: constraints.maxWidth < 360,
            accent: accent,
          ),
        ),
      ),
    );
  }

  Widget _compactLayout(
    BuildContext context, {
    required Color accent,
    required Widget? action,
  }) {
    final close = onClose == null
        ? null
        : IconButton(
            tooltip: UiLocalizations.of(context).close,
            onPressed: onClose,
            icon: const GlyphIcon(AppGlyphs.close),
            iconSize: 16,
            padding: const EdgeInsets.all(TjSpace.xxs),
            style: ButtonStyle.from(
              minimumSize: const Size(28, 28),
              tapTargetSize: TapTargetSize.shrinkWrap,
            ),
          );
    return Row(
      children: [
        IconTheme(
          data: IconThemeData(size: 16, color: accent),
          child: GlyphIcon(_glyph),
        ),
        const SizedBox(width: TjSpace.sm),
        Expanded(
          child: Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: action == null
                ? TjText.footnote(context)
                : TjText.bodyStrong(context),
          ),
        ),
        if (action != null) ...[const SizedBox(width: TjSpace.sm), action],
        if (close != null) ...[const SizedBox(width: TjSpace.xxs), close],
      ],
    );
  }

  Widget _layout(
    BuildContext context, {
    required bool actionBelow,
    required Color accent,
  }) {
    final message = this.message;
    final action = actionLabel != null && onAction != null
        ? TjButton.secondary(
            label: actionLabel!,
            onPressed: onAction,
            busy: actionBusy,
            size: TjButtonSize.small,
          )
        : null;
    final close = onClose == null
        ? null
        : IconButton(
            tooltip: UiLocalizations.of(context).close,
            onPressed: onClose,
            icon: const GlyphIcon(AppGlyphs.close),
            iconSize: 18,
            padding: const EdgeInsets.all(TjSpace.xxs),
          );
    final text = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TjText.bodyStrong(context),
          maxLines: singleLine ? 1 : null,
          overflow: singleLine ? TextOverflow.ellipsis : null,
        ),
        if (message != null)
          Padding(
            padding: const EdgeInsets.only(top: TjSpace.xxs),
            child: Text(
              message,
              style: TjText.footnote(context),
              maxLines: singleLine ? 1 : null,
              overflow: singleLine ? TextOverflow.ellipsis : null,
            ),
          ),
      ],
    );
    final icon = IconTheme(
      data: IconThemeData(size: 20, color: accent),
      child: GlyphIcon(_glyph),
    );
    if (actionBelow) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              icon,
              const SizedBox(width: TjSpace.sm),
              Expanded(child: text),
              if (close != null) ...[const SizedBox(width: TjSpace.xxs), close],
            ],
          ),
          if (action != null)
            Padding(
              padding: const EdgeInsets.only(top: TjSpace.sm),
              child: Align(alignment: Alignment.centerRight, child: action),
            ),
        ],
      );
    }
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        icon,
        const SizedBox(width: TjSpace.sm),
        Expanded(child: text),
        if (action != null) ...[const SizedBox(width: TjSpace.sm), action],
        if (close != null) ...[const SizedBox(width: TjSpace.xxs), close],
      ],
    );
  }
}

class TjNoticeSlot extends StatelessWidget {
  const TjNoticeSlot({
    super.key,
    this.child,
    this.height = 0,
    this.alignment = Alignment.centerLeft,
  });

  final Widget? child;
  final double height;
  final AlignmentGeometry alignment;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      child: Align(
        alignment: alignment,
        child: AnimatedSwitcher(
          duration: TjMotion.stateOf(context),
          switchInCurve: TjMotion.curve,
          switchOutCurve: TjMotion.curve,
          child: child ?? const SizedBox.shrink(),
        ),
      ),
    );
  }
}
