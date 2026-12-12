// prism sets an alert's title in a DefaultTextStyle of its own and pinned
// submodule code no theme reaches; this draws the same alert with the text on
// the TjText scale.
import 'package:fl_clash/ui/tj/tokens.dart';
import 'package:flutter/foundation.dart' show listEquals;
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:prism_ui/prism_ui.dart' hide AlertDialog, InputDialog;

const double _actionInset = 16;
const double _actionHeight = 48;
const double _textInset = 30;
const double _alertWidth = 348;
const double _contentMaxWidth = 300;
// Material 3 sets a filled field's text 4 in past its content padding.
const double _fieldInputGap = 4;
const double _pressGrowth = 4;
const double _pressPull = 3;

/// prism's alert with the title 17/600 centred, the message 15/22 and every
/// action 15/600, as a primary button is.
class AlertDialog extends StatelessWidget {
  final String title;
  final Widget? trailing;
  final Widget? child;

  /// Text buttons, laid out as prism lays out an alert's own: the last one
  /// is the default action and is filled, and the first one, the cancel action
  /// by convention, ends a stack.
  final List<Widget>? actions;
  final EdgeInsets? padding;

  /// Sets the fields in [child] as an iOS alert does: as wide as its buttons.
  final bool hasFields;

  /// The last action destroys data: red on the plain fill, as in UIKit.
  final bool destructive;

  const AlertDialog({
    super.key,
    required this.title,
    this.trailing,
    this.actions,
    this.child,
    this.padding,
    this.hasFields = false,
    this.destructive = false,
  });

  @override
  Widget build(BuildContext context) {
    final actions = this.actions ?? const <Widget>[];
    final contentInset = hasFields ? _actionInset : _textInset;
    final glass = LiquidGlassScope.of(context);
    final colorScheme = context.colorScheme;
    final fill = glass ? glassFillOf(colorScheme) : null;
    final message = TjText.subheadline(context).copyWith(
      color: colorScheme.onSurfaceVariant.withValues(
        alpha: colorScheme.brightness == Brightness.dark ? 1 : 0.85,
      ),
    );
    final dialog = _AlertFrame(
      color: glass
          ? const Color(0x00000000)
          : SurfaceLevel.floatingOf(colorScheme).colorOf(colorScheme),
      child: IntrinsicWidth(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(_textInset, 21, _textInset, 0),
              child: DefaultTextStyle(
                style: TjText.title2(context),
                textAlign: TextAlign.center,
                child: Semantics(container: true, child: _buildTitle()),
              ),
            ),
            Flexible(
              child: Padding(
                padding:
                    padding ??
                    EdgeInsets.fromLTRB(
                      contentInset,
                      hasFields ? 16 : 6,
                      contentInset,
                      20,
                    ),
                child: DefaultTextStyle(
                  style: message,
                  child: Semantics(
                    container: true,
                    child: Container(
                      constraints: BoxConstraints(
                        maxWidth: padding == null
                            ? _alertWidth - contentInset * 2
                            : _contentMaxWidth,
                      ),
                      width: double.infinity,
                      child: SingleChildScrollView(
                        child: hasFields
                            ? FilledInputTheme(
                                fillColor: fill,
                                borderRadius: AppRadius.all(_actionHeight / 2),
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal:
                                      _textInset -
                                      _actionInset -
                                      _fieldInputGap,
                                  vertical: 12,
                                ),
                                child: child ?? const SizedBox.shrink(),
                              )
                            : child,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            if (actions.isNotEmpty)
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  _actionInset,
                  0,
                  _actionInset,
                  _actionInset,
                ),
                child: OverflowBar(
                  alignment: MainAxisAlignment.end,
                  children: [
                    AlertActions(
                      actions: [
                        for (final action in actions)
                          _AlertActionText(child: action),
                      ],
                      fill: fill,
                      destructive: destructive,
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
    return ElasticPress(
      pullPastEdges: true,
      maxGrowth: _pressGrowth,
      maxPull: _pressPull,
      panelOf: _surfaceRectIn,
      child: glass
          ? _AlertGlass(
              style: LiquidGlassStyle.alert(colorScheme),
              rim: LiquidGlassRim.alert(colorScheme),
              shadows: menuShadows(colorScheme),
              child: dialog,
            )
          : dialog,
    );
  }

  Widget _buildTitle() {
    final text = Text(title, textAlign: TextAlign.center);
    final trailing = this.trailing;
    if (trailing == null) {
      return SizedBox(width: double.infinity, child: text);
    }
    return Row(
      children: [
        Expanded(child: text),
        trailing,
      ],
    );
  }
}

class _AlertActionText extends StatelessWidget {
  const _AlertActionText({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => ButtonTheme.merge(
    data: ButtonThemeData(
      text: ButtonStyle(textStyle: TjText.subheadlineStrong(context)),
    ),
    child: child,
  );
}

/// Keeps an alert clear of the keyboard and the window's edge, centered.
class _AlertFrame extends StatelessWidget {
  const _AlertFrame({required this.color, required this.child});

  final Color color;
  final Widget child;

  static const _inset = EdgeInsets.symmetric(horizontal: 40, vertical: 24);
  static const _minWidth = 280.0;

  @override
  Widget build(BuildContext context) {
    return AnimatedPadding(
      padding: MediaQuery.viewInsetsOf(context) + _inset,
      duration: Duration.zero,
      child: MediaQuery.removeViewInsets(
        removeLeft: true,
        removeTop: true,
        removeRight: true,
        removeBottom: true,
        context: context,
        child: Align(
          child: ConstrainedBox(
            constraints: const BoxConstraints(minWidth: _minWidth),
            child: Surface(
              color: color,
              shape: AppShape.all(AppCorner.alert),
              child: child,
            ),
          ),
        ),
      ),
    );
  }
}

RenderPhysicalShape? _surfaceIn(RenderObject node) {
  if (node is RenderPhysicalShape) {
    return node;
  }
  RenderPhysicalShape? surface;
  node.visitChildren((child) => surface ??= _surfaceIn(child));
  return surface;
}

Rect _surfaceRectIn(RenderBox box) {
  final surface = _surfaceIn(box);
  if (surface == null) {
    return Offset.zero & box.size;
  }
  return MatrixUtils.transformRect(
    surface.getTransformTo(box),
    Offset.zero & surface.size,
  );
}

/// The pane goes where the alert's [Surface] lays out its [PhysicalShape].
class _AlertGlass extends SingleChildRenderObjectWidget {
  const _AlertGlass({
    required this.style,
    required this.rim,
    required this.shadows,
    super.child,
  });

  final LiquidGlassStyle style;
  final LiquidGlassRim rim;
  final List<BoxShadow> shadows;

  @override
  _RenderAlertGlass createRenderObject(BuildContext context) {
    return _RenderAlertGlass(style, rim, shadows);
  }

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderAlertGlass renderObject,
  ) {
    renderObject
      ..style = style
      ..rim = rim
      ..shadows = shadows;
  }
}

class _RenderAlertGlass extends RenderProxyBox {
  _RenderAlertGlass(this._style, this._rim, this._shadows);

  late final _pane = LiquidGlassPane(markNeedsPaint);

  LiquidGlassStyle _style;
  set style(LiquidGlassStyle value) {
    if (value == _style) {
      return;
    }
    _style = value;
    markNeedsPaint();
  }

  LiquidGlassRim _rim;
  set rim(LiquidGlassRim value) {
    if (value == _rim) {
      return;
    }
    _rim = value;
    markNeedsPaint();
  }

  List<BoxShadow> _shadows;
  set shadows(List<BoxShadow> value) {
    if (listEquals(value, _shadows)) {
      return;
    }
    _shadows = value;
    markNeedsPaint();
  }

  @override
  bool get alwaysNeedsCompositing => true;

  @override
  void dispose() {
    _pane.dispose();
    super.dispose();
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    if (_surfaceIn(this) == null) {
      _pane.clear();
    } else {
      final rect = _surfaceRectIn(this).shift(offset);
      // One capture serves the entry's scale and a press.
      _pane.paint(
        context,
        rect,
        shape: LiquidGlassCorners.circular(AppCorner.alert),
        style: _style,
        shadows: _shadows,
        hold: rect.inflate(_pressGrowth + _pressPull),
        steadyFrost: true,
        rim: _rim,
      );
      _rim.paintLine(context.canvas, rect, AppCorner.alert);
    }
    super.paint(context, offset);
  }
}

// A limit holds as iOS and macOS hold one, without a counter under the field.
List<TextInputFormatter>? _limited(
  List<TextInputFormatter>? formatters,
  int? maxLength,
) {
  if (maxLength == null) {
    return formatters;
  }
  return [...?formatters, LengthLimitingTextInputFormatter(maxLength)];
}

/// prism's input dialog on [AlertDialog]: one field, cancel or reset, and
/// submit.
class InputDialog extends StatefulWidget {
  final String title;
  final String value;
  final String? suffixText;
  final String? labelText;
  final String? resetValue;
  final String? hintText;
  final FormFieldValidator<String>? validator;
  final AutovalidateMode? autovalidateMode;
  final bool? obscureText;
  final int? maxLength;
  final List<TextInputFormatter>? inputFormatters;
  final TextInputType? keyboardType;
  final bool selectAll;

  const InputDialog({
    super.key,
    required this.title,
    required this.value,
    this.suffixText,
    this.resetValue,
    this.hintText,
    this.validator,
    this.obscureText,
    this.labelText,
    this.maxLength,
    this.inputFormatters,
    this.keyboardType,
    this.selectAll = false,
    this.autovalidateMode = AutovalidateMode.onUserInteraction,
  });

  @override
  State<InputDialog> createState() => _InputDialogState();
}

class _InputDialogState extends State<InputDialog> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _textController;

  @override
  void initState() {
    super.initState();
    final value = widget.value;
    _textController = TextEditingController(text: value);
    if (widget.selectAll) {
      _textController.selection = TextSelection(
        baseOffset: 0,
        extentOffset: value.length,
      );
    }
  }

  void _handleUpdate() {
    if (_formKey.currentState?.validate() == false) return;
    Navigator.of(context).pop<String>(_textController.value.text);
  }

  void _handleReset() {
    final resetValue = widget.resetValue;
    if (resetValue == null) {
      return;
    }
    Navigator.of(context).pop<String>(resetValue);
  }

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final localizations = UiLocalizations.of(context);
    final decoration = InputDecoration(
      suffixText: widget.suffixText,
      hintText: widget.hintText ?? widget.labelText,
    );
    return AlertDialog(
      title: widget.title,
      hasFields: true,
      actions: [
        ValueListenableBuilder(
          valueListenable: _textController,
          builder: (context, value, _) {
            if (widget.resetValue != null && value.text != widget.resetValue) {
              return TextButton(
                onPressed: _handleReset,
                child: Text(localizations.reset),
              );
            }
            return TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: Text(localizations.cancel),
            );
          },
        ),
        TextButton(onPressed: _handleUpdate, child: Text(localizations.submit)),
      ],
      child: Form(
        autovalidateMode: widget.autovalidateMode,
        key: _formKey,
        child: Wrap(
          runSpacing: 16,
          children: [
            if (widget.obscureText == true)
              SecretTextFormField(
                autofocus: widget.selectAll,
                maxLength: widget.maxLength,
                inputFormatters: widget.inputFormatters,
                maxLines: null,
                controller: _textController,
                onFieldSubmitted: (_) => _handleUpdate(),
                decoration: decoration,
                validator: widget.validator,
              )
            else
              TextFormField(
                autofocus: widget.selectAll,
                inputFormatters: _limited(
                  widget.inputFormatters,
                  widget.maxLength,
                ),
                keyboardType: widget.keyboardType ?? TextInputType.url,
                maxLines: null,
                minLines: 1,
                controller: _textController,
                onFieldSubmitted: (_) => _handleUpdate(),
                decoration: decoration,
                validator: widget.validator,
              ),
          ],
        ),
      ),
    );
  }
}
