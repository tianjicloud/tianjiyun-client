import 'package:flutter/widgets.dart';
import 'package:prism_ui/prism_ui.dart';

/// A [Switch] whose knob stays light in both positions. The shared switch
/// paints an off knob in the outline color and an on knob in the label color,
/// which read as dark dots.
class TjSwitch extends StatelessWidget {
  const TjSwitch({
    super.key,
    required this.value,
    required this.onChanged,
    this.semanticLabel,
  });

  final bool value;
  final ValueChanged<bool>? onChanged;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final dark = scheme.brightness == Brightness.dark;
    return Theme(
      data: theme.copyWith(
        colorScheme: scheme.copyWith(
          onPrimary: Colors.white,
          outline: dark
              ? Color.lerp(scheme.onSurfaceVariant, Colors.white, 0.4)
              : Colors.white,
          surfaceContainerHighest: Color.alphaBlend(
            scheme.onSurface.withValues(alpha: dark ? 0.14 : 0.1),
            scheme.surfaceContainerHighest,
          ),
        ),
      ),
      child: Switch(
        value: value,
        onChanged: onChanged,
        semanticLabel: semanticLabel,
      ),
    );
  }
}
