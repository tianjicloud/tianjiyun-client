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
    this.onClose,
  });

  final TjNoticeLevel level;
  final String title;
  final String? message;
  final String? actionLabel;
  final VoidCallback? onAction;
  final VoidCallback? onClose;

  Glyph get _glyph => switch (level) {
    TjNoticeLevel.info => AppGlyphs.info,
    TjNoticeLevel.warn => AppGlyphs.warning,
    TjNoticeLevel.danger => AppGlyphs.error,
  };

  Color _accentOf(ColorScheme scheme) => switch (level) {
    TjNoticeLevel.info => scheme.primary,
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
    return LayoutBuilder(
      builder: (context, constraints) => DecoratedBox(
        decoration: ShapeDecoration(
          color: _containerOf(scheme),
          shape: TjRadius.cardShape,
        ),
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
        Text(title, style: TjText.bodyStrong(context)),
        if (message != null)
          Padding(
            padding: const EdgeInsets.only(top: TjSpace.xxs),
            child: Text(message, style: TjText.footnote(context)),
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
  const TjNoticeSlot({super.key, this.child, this.height = 0});

  final Widget? child;
  final double height;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      child: Align(
        alignment: Alignment.centerLeft,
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
