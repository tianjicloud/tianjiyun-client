import 'package:fl_clash/ui/icons/icons.dart';
import 'package:fl_clash/ui/tj/tokens.dart';
import 'package:flutter/widgets.dart';
import 'package:prism_ui/prism_ui.dart';

/// The shared back button of every pushed page: a 36 square card-back with a
/// chevron, labelled by the localized "back" tooltip.
class TjSubpageBackButton extends StatelessWidget {
  const TjSubpageBackButton({super.key, this.onPressed});

  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;
    final fill = context.raisedSurfaceLevel.colorOf(scheme);
    return Tooltip(
      // A page another covers keeps its bar, but only the top page's back
      // button is one to find.
      message: ModalRoute.of(context)?.isCurrent == false
          ? ''
          : UiLocalizations.of(context).back,
      child: SizedBox.square(
        dimension: 36,
        child: PressSurface(
          fill: fill,
          shape: AppShape.all(12),
          look: PressLook.tint,
          onPressed: onPressed ?? () => Navigator.of(context).maybePop(),
          child: Center(
            child: IconTheme(
              data: IconThemeData(size: 20, color: scheme.onSurface),
              child: const GlyphIcon(AppGlyphs.chevronBack),
            ),
          ),
        ),
      ),
    );
  }
}

/// A pushed page's bar: a 36 square card-back plus a 17 title, two actions at
/// most.
class TjSubpageHeader extends StatelessWidget {
  const TjSubpageHeader({
    super.key,
    required this.title,
    this.onBack,
    this.actions = const [],
  });

  final String title;
  final VoidCallback? onBack;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(
        TjSpace.xxs,
        0,
        TjSpace.xxs,
        6,
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 40),
        child: Row(
          spacing: TjSpace.sm - 2,
          children: [
            TjSubpageBackButton(onPressed: onBack),
            Expanded(
              child: Text(
                title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TjText.title2(context),
              ),
            ),
            ...actions,
          ],
        ),
      ),
    );
  }
}
