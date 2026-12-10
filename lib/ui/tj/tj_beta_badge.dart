import 'package:flutter/widgets.dart';
import 'package:prism_ui/prism_ui.dart';

/// The red preview mark every brand logo carries while the app is in beta.
class TjBetaBadge extends StatelessWidget {
  const TjBetaBadge({super.key});

  static const _label = 'Beta';

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;
    return DecoratedBox(
      decoration: ShapeDecoration(color: scheme.error, shape: AppShape.full),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
        child: Text(
          _label,
          maxLines: 1,
          style: AppTextStyle.caption2
              .of(context, emphasized: true)
              .copyWith(color: scheme.onError),
        ),
      ),
    );
  }
}

/// A brand logo with [TjBetaBadge] on its lower-right corner.
class TjBetaLogo extends StatelessWidget {
  const TjBetaLogo({super.key, required this.logo, required this.stage});

  final Widget logo;

  /// The app's release stage; the badge shows while this is not empty.
  final String stage;

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        logo,
        if (stage.isNotEmpty)
          const PositionedDirectional(
            end: -4,
            bottom: -4,
            child: TjBetaBadge(),
          ),
      ],
    );
  }
}
