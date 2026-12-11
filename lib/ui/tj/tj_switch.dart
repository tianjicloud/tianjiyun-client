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
    // The design draws a 46 x 28 track with a 22 knob; the shared switch is
    // 52 x 32, so it is scaled down rather than redrawn.
    return SizedBox(
      width: 46,
      height: 28,
      child: FittedBox(
        fit: BoxFit.fill,
        child: Theme(
          data: theme.copyWith(
            colorScheme: scheme.copyWith(
              onPrimary: Colors.white,
              outline: Colors.white,
              surfaceContainerHighest: SurfaceLevel.inset.colorOf(scheme),
            ),
          ),
          child: SizedBox(
            width: Switch.trackWidth,
            height: Switch.trackHeight,
            child: OverflowBox(
              minWidth: 0,
              minHeight: 0,
              maxWidth: Switch.trackWidth + 8,
              maxHeight: kMinInteractiveDimension,
              child: Switch(
                value: value,
                onChanged: onChanged,
                semanticLabel: semanticLabel,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
