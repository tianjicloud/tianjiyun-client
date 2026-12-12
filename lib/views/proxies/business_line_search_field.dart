import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/ui/icons/icons.dart';
import 'package:fl_clash/ui/tj/tj.dart';
import 'package:flutter/widgets.dart';
import 'package:prism_ui/prism_ui.dart';

/// The search field the lines page and the exit picker share, with the lines
/// page's phone and desktop sizes.
class BusinessLineSearchField extends StatefulWidget {
  const BusinessLineSearchField({
    super.key,
    this.controller,
    this.focusNode,
    this.onChanged,
    this.desktop = false,
    this.autofocus = false,
    this.width,
  });

  final TextEditingController? controller;
  final FocusNode? focusNode;
  final ValueChanged<String>? onChanged;
  final bool desktop;
  final bool autofocus;
  final double? width;

  @override
  State<BusinessLineSearchField> createState() =>
      _BusinessLineSearchFieldState();
}

class _BusinessLineSearchFieldState extends State<BusinessLineSearchField> {
  TextEditingController? _ownedController;

  TextEditingController get _controller =>
      widget.controller ?? (_ownedController ??= TextEditingController());

  @override
  void dispose() {
    _ownedController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;
    final desktop = widget.desktop;
    final shape = AppShape.all(desktop ? 12 : 14);
    final field = desktop ? TjText.footnote(context) : TjText.rowTitle(context);
    return SizedBox(
      width: widget.width,
      height: desktop ? 36 : 44,
      child: DecoratedBox(
        decoration: ShapeDecoration(
          color: context.raisedSurfaceLevel.colorOf(scheme),
          shape: shape,
          shadows: TjElevation.card(context),
        ),
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: desktop ? 12 : 14),
          child: Row(
            children: [
              GlyphIcon(
                AppGlyphs.search,
                size: desktop ? 16 : 17,
                color: scheme.onSurfaceVariant,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: TextField(
                  controller: _controller,
                  focusNode: widget.focusNode,
                  autofocus: widget.autofocus,
                  maxLines: 1,
                  textAlignVertical: TextAlignVertical.center,
                  style: field.copyWith(color: scheme.onSurface),
                  onChanged: widget.onChanged,
                  decoration: InputDecoration.collapsed(
                    hintText: context.appLocalizations.businessSearchHint,
                    hintStyle: field.copyWith(color: scheme.onSurfaceVariant),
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
