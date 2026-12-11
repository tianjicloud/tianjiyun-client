import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/core/device/device_binding.dart';
import 'package:fl_clash/providers/device_binding.dart';
import 'package:fl_clash/ui/feedback/feedback.dart';
import 'package:fl_clash/ui/tj/tj.dart';
import 'package:fl_clash/ui/ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

Future<bool> showBindCodeDialog(BuildContext context, WidgetRef ref) async {
  final bound = await dialogs.showCommonDialog<bool>(
    child: const _BindCodeDialog(),
  );
  return bound == true;
}

/// Returns the message to show in place, or null once the device is bound.
Future<String?> bindDeviceWithCode(WidgetRef ref, String rawCode) async {
  try {
    await ref.read(deviceBindingControllerProvider).bindWithCode(rawCode);
    return null;
  } catch (error) {
    return userFacingErrorMessage(error, currentAppLocalizations);
  }
}

Future<bool> submitBindCode(WidgetRef ref, String rawCode) async {
  final error = await bindDeviceWithCode(ref, rawCode);
  if (error != null) {
    dialogs.showBanner(error, level: BannerLevel.error);
    return false;
  }
  dialogs.showBanner(
    currentAppLocalizations.bindDeviceSuccess,
    level: BannerLevel.success,
  );
  return true;
}

/// A 44 dp action, the height the onboarding boards give their bind buttons.
class BindCodeAction extends StatelessWidget {
  const BindCodeAction({
    super.key,
    required this.label,
    required this.onPressed,
    this.primary = false,
    this.busy = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool primary;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;
    final foreground = primary ? scheme.onPrimary : scheme.onSurface;
    final style = AppTextStyle.custom(
      context,
      size: 15,
      leading: 22,
      weight: FontWeight.w600,
    ).copyWith(color: foreground);
    return SizedBox(
      height: 44,
      child: DecoratedBox(
        decoration: ShapeDecoration(
          shape: TjRadius.buttonShape,
          shadows: primary ? TjElevation.accent(scheme.primary) : null,
        ),
        child: PressSurface(
          fill: primary ? scheme.primary : SurfaceLevel.inset.colorOf(scheme),
          shape: TjRadius.buttonShape,
          foreground: foreground,
          textStyle: style,
          padding: const EdgeInsets.symmetric(horizontal: TjSpace.md),
          onPressed: busy ? null : onPressed,
          look: PressLook.tint,
          childFills: true,
          child: Center(
            child: Stack(
              alignment: Alignment.center,
              children: [
                Visibility(
                  visible: !busy,
                  maintainSize: true,
                  maintainAnimation: true,
                  maintainState: true,
                  child: Text(
                    label,
                    maxLines: 1,
                    softWrap: false,
                    overflow: TextOverflow.ellipsis,
                    style: style,
                  ),
                ),
                if (busy)
                  BusyIcon(phase: BusyPhase.busy, size: 16, color: foreground),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _BindCodeDialog extends ConsumerStatefulWidget {
  const _BindCodeDialog();

  @override
  ConsumerState<_BindCodeDialog> createState() => _BindCodeDialogState();
}

class _BindCodeDialogState extends ConsumerState<_BindCodeDialog> {
  final _controller = TextEditingController();
  String? _error;
  bool _busy = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final l10n = context.appLocalizations;
    final value = _controller.text;
    if (value.trim().isEmpty) {
      setState(() => _error = l10n.emptyTip(l10n.enterBindCode));
      return;
    }
    if (parseBindingCodeInput(value) == null) {
      setState(() => _error = l10n.bindCodeInvalidError);
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    final error = await bindDeviceWithCode(ref, value);
    if (!mounted) return;
    if (error != null) {
      setState(() {
        _busy = false;
        _error = error;
      });
      return;
    }
    dialogs.showBanner(l10n.bindDeviceSuccess, level: BannerLevel.success);
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.appLocalizations;
    final scheme = context.colorScheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: TjSpace.xl),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 330),
          child: Surface(
            color: SurfaceLevel.floatingOf(scheme).colorOf(scheme),
            shape: AppShape.all(AppCorner.alert),
            elevation: 24,
            shadowColor: const Color(0x40000000),
            child: SizedBox(
              width: double.infinity,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 22, 20, 18),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  spacing: 14,
                  children: [
                    Text(
                      l10n.enterBindCode,
                      textAlign: TextAlign.center,
                      style: TjText.title2(context),
                    ),
                    Text(
                      l10n.bindCodeHint,
                      textAlign: TextAlign.center,
                      style: TjText.footnote(context),
                    ),
                    BindCodeField(
                      controller: _controller,
                      autofocus: true,
                      onSubmitted: _submit,
                      onChanged: (_) {
                        if (_error != null) {
                          setState(() => _error = null);
                        }
                      },
                    ),
                    if (_error case final error?)
                      Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: Text(
                          error,
                          style: TjText.caption(
                            context,
                          ).copyWith(color: scheme.error),
                        ),
                      ),
                    Row(
                      spacing: 10,
                      children: [
                        Expanded(
                          child: BindCodeAction(
                            label: l10n.cancel,
                            onPressed: () => Navigator.of(context).pop(false),
                          ),
                        ),
                        Expanded(
                          child: BindCodeAction(
                            label: l10n.bind,
                            primary: true,
                            busy: _busy,
                            onPressed: _submit,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class BindCodeField extends StatelessWidget {
  const BindCodeField({
    super.key,
    required this.controller,
    this.autofocus = false,
    this.onChanged,
    this.onSubmitted,
  });

  final TextEditingController controller;
  final bool autofocus;
  final ValueChanged<String>? onChanged;
  final VoidCallback? onSubmitted;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;
    return SizedBox(
      height: 48,
      child: DecoratedBox(
        decoration: ShapeDecoration(
          color: SurfaceLevel.inset.colorOf(scheme),
          shape: AppShape.all(TjRadius.highlight),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14),
          child: Center(
            child: TextField(
              controller: controller,
              autofocus: autofocus,
              autocorrect: false,
              textInputAction: TextInputAction.done,
              onChanged: onChanged,
              onSubmitted: (_) => onSubmitted?.call(),
              style: TjText.body(context).copyWith(letterSpacing: 2),
              cursorColor: scheme.primary,
              decoration: InputDecoration.collapsed(
                hintText: context.appLocalizations.bindCodeHint,
                hintStyle: TjText.body(
                  context,
                ).copyWith(color: scheme.onSurfaceVariant),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
