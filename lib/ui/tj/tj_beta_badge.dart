import 'package:flutter/widgets.dart';
import 'package:prism_ui/prism_ui.dart';

/// The red preview mark every brand logo carries while the app is in beta.
class TjBetaBadge extends StatelessWidget {
  const TjBetaBadge({super.key});

  static const _label = 'Beta';

  // A corner mark has to stay well under the logo it sits on, which the
  // smallest type step alone does not.
  static const _scale = 0.72;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;
    return DecoratedBox(
      decoration: ShapeDecoration(color: scheme.error, shape: AppShape.full),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 3),
        child: Text(
          _label,
          maxLines: 1,
          textScaler: const TextScaler.linear(_scale),
          style: AppTextStyle.caption2
              .of(context, emphasized: true)
              .copyWith(color: scheme.onError, height: 1.2),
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
            end: -6,
            bottom: -3,
            child: TjBetaBadge(),
          ),
      ],
    );
  }
}
