// prism sets an alert's title in a DefaultTextStyle of its own and pinned
// submodule code no theme reaches; this draws the same alert with the text on
// the TjText scale.
import 'dart:math' as math;

import 'package:fl_clash/ui/icons/icons.dart';
import 'package:fl_clash/ui/tj/tokens.dart';
import 'package:flutter/foundation.dart' show listEquals;
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:prism_ui/prism_ui.dart' hide AlertDialog, InputDialog;

const double _pressGrowth = 4;
const double _pressPull = 3;
const double _pressedFillShare = 0.4;
const double _pressedDarkDefaultShare = 0.5;
// Past this a message wraps to a fourth line at the dialog's width.
const int _centredMessageMax = 60;
// prism sets a filled field's text 4 in past its content padding.
const double _fieldInset = 10;

/// One short paragraph centres under the title; anything longer, or in
/// parts, reads from the start.
TextAlign alertMessageAlignOf(String message) =>
    message.contains('\n') || message.characters.length > _centredMessageMax
    ? TextAlign.start
    : TextAlign.center;

/// The alert on [TjDialog]'s geometry, its text on the TjText scale: the title
/// 17/600 centred, the message 15/22 and every action 15/600.
class AlertDialog extends StatelessWidget {
  final String title;

  /// A round level mark or other lead above the title.
  final Widget? header;

  final Widget? trailing;
  final Widget? child;

  /// A quiet link below the actions, such as the way into the whole list.
  final Widget? footer;

  /// Text buttons: the last one is the default action and is filled, and the
  /// first one, the cancel action by convention, ends a stack.
  final List<Widget>? actions;

  /// Replaces the message's own inset from the card's edges.
  final EdgeInsets? padding;

  final bool hasFields;

  /// The last action destroys data: red on the plain fill, as in UIKit.
  final bool destructive;

  final TextAlign messageAlign;

  const AlertDialog({
    super.key,
    required this.title,
    this.header,
    this.trailing,
    this.actions,
    this.child,
    this.footer,
    this.padding,
    this.maxWidth = TjDialog.width,
    this.hasFields = false,
    this.destructive = false,
    this.messageAlign = TextAlign.start,
  });

  /// The widest the card may grow; a desktop notice uses its own 420.
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    final actions = this.actions ?? const <Widget>[];
    final glass = LiquidGlassScope.of(context);
    final colorScheme = context.colorScheme;
    final fill = glass ? glassFillOf(colorScheme) : null;
    final message = TjText.subheadline(context).copyWith(
      color: colorScheme.onSurfaceVariant.withValues(
        alpha: colorScheme.brightness == Brightness.dark ? 1 : 0.85,
      ),
    );
    const inset = TjDialog.padding;
    final body = Semantics(
      container: true,
      child: SingleChildScrollView(
        child: hasFields
            ? FilledInputTheme(
                fillColor: fill,
                borderRadius: AppRadius.all(TjRadius.button),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: _fieldInset,
                  vertical: 11,
                ),
                child: child ?? const SizedBox.shrink(),
              )
            : child,
      ),
    );
    final header = this.header;
    final footer = this.footer;
    final dialog = _AlertFrame(
      maxWidth: maxWidth,
      color: glass
          ? const Color(0x00000000)
          : SurfaceLevel.floatingOf(colorScheme).colorOf(colorScheme),
      shadows: glass ? null : TjDialog.shadows,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (header != null)
            Padding(
              padding: EdgeInsets.fromLTRB(
                inset.left,
                inset.top,
                inset.right,
                0,
              ),
              child: Center(child: header),
            ),
          Padding(
            padding: EdgeInsets.fromLTRB(
              inset.left,
              header == null ? inset.top : TjDialog.gap,
              inset.right,
              0,
            ),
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
                    inset.left,
                    TjDialog.gap,
                    inset.right,
                    actions.isEmpty && footer == null ? inset.bottom : 0,
                  ),
              child: DefaultTextStyle(
                style: message,
                textAlign: messageAlign,
                child: body,
              ),
            ),
          ),
          if (actions.isNotEmpty)
            Padding(
              padding: EdgeInsets.fromLTRB(
                inset.left,
                padding == null ? TjDialog.gap : 0,
                inset.right,
                footer == null ? inset.bottom : 0,
              ),
              child: _AlertActions(
                children: [
                  for (final (index, action) in actions.indexed)
                    _AlertAction(
                      isDefault: !destructive && index == actions.length - 1,
                      destructive: destructive && index == actions.length - 1,
                      fill: fill,
                      child: action,
                    ),
                ],
              ),
            ),
          if (footer != null)
            Padding(
              padding: EdgeInsets.fromLTRB(
                inset.left,
                actions.isEmpty ? 0 : TjDialog.gap,
                inset.right,
                inset.bottom,
              ),
              child: Center(child: footer),
            ),
        ],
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

/// prism's alert action at [TjDialog.actionHeight], on a button's corner.
class _AlertAction extends StatelessWidget {
  const _AlertAction({
    required this.isDefault,
    required this.destructive,
    required this.fill,
    required this.child,
  });

  final bool isDefault;
  final bool destructive;
  final Color? fill;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.colorScheme;
    final fill = this.fill ?? context.raisedSurfaceLevel.colorOf(colorScheme);
    final foreground = isDefault
        ? colorScheme.onPrimary
        : destructive
        ? colorScheme.destructive
        : colorScheme.onSurface;
    final background = isDefault ? colorScheme.primary : fill;
    final pressedShare = switch ((isDefault, colorScheme.brightness)) {
      (true, Brightness.dark) => _pressedDarkDefaultShare,
      (false, Brightness.dark) => 1.0,
      _ => _pressedFillShare,
    };
    return ButtonTheme(
      data: ButtonTheme.of(context).copyWith(
        text: ButtonStyle(
          foregroundColor: WidgetStateProperty<Color?>.fromMap({
            WidgetState.disabled: colorScheme.onSurface.withValues(alpha: 0.38),
            WidgetState.any: foreground,
          }),
          backgroundColor: WidgetStateProperty<Color?>.fromMap({
            WidgetState.disabled: fill,
            WidgetState.pressed: background.withValues(
              alpha: background.a * pressedShare,
            ),
            WidgetState.any: background,
          }),
          overlayColor: WidgetStateProperty<Color?>.fromMap({
            WidgetState.focused: foreground.withValues(alpha: 0.1),
            WidgetState.pressed: const Color(0x00000000),
            WidgetState.hovered: foreground.withValues(alpha: 0.08),
          }),
          textStyle: TjText.subheadlineStrong(context),
          shape: AppShape.all(TjRadius.button),
          minimumSize: const Size(0, TjDialog.actionHeight),
          padding: const EdgeInsets.symmetric(horizontal: TjSpace.sm),
          visualDensity: VisualDensity.standard,
          tapTargetSize: TapTargetSize.shrinkWrap,
          pressLook: PressLook.none,
          ringStandsOff: isDefault,
        ),
      ),
      child: isDefault && !destructive
          // The one filled action glows as BusinessDialogButton.primary does.
          ? DecoratedBox(
              decoration: ShapeDecoration(
                shape: AppShape.all(TjRadius.button),
                shadows: TjElevation.accent(colorScheme.primary),
              ),
              child: child,
            )
          : child,
    );
  }
}

/// Two actions side by side in equal halves when both labels fit; any other
/// count, or labels too long, stacked with the first one at the bottom.
class _AlertActions extends MultiChildRenderObjectWidget {
  const _AlertActions({required super.children});

  @override
  _RenderAlertActions createRenderObject(BuildContext context) {
    return _RenderAlertActions(textDirection: Directionality.of(context));
  }

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderAlertActions renderObject,
  ) {
    renderObject.textDirection = Directionality.of(context);
  }
}

class _AlertActionsParentData extends ContainerBoxParentData<RenderBox> {}

class _RenderAlertActions extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _AlertActionsParentData>,
        RenderBoxContainerDefaultsMixin<RenderBox, _AlertActionsParentData> {
  _RenderAlertActions({required TextDirection textDirection})
    : _textDirection = textDirection;

  static const _gap = TjDialog.actionGap;

  TextDirection _textDirection;
  set textDirection(TextDirection value) {
    if (value == _textDirection) {
      return;
    }
    _textDirection = value;
    markNeedsLayout();
  }

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _AlertActionsParentData) {
      child.parentData = _AlertActionsParentData();
    }
  }

  bool _sideBySide(List<RenderBox> children, double width) =>
      children.length == 2 &&
      children.every(
        (child) =>
            child.getMaxIntrinsicWidth(double.infinity) <= (width - _gap) / 2,
      );

  double _childWidth(bool sideBySide, double width) =>
      sideBySide ? (width - _gap) / 2 : width;

  double _widest(double Function(RenderBox child) widthOf) =>
      getChildrenAsList().map(widthOf).fold(0, math.max);

  double _heightFor(
    double width,
    double Function(RenderBox child, double width) heightOf,
  ) {
    final children = getChildrenAsList();
    if (children.isEmpty) {
      return 0;
    }
    final sideBySide = _sideBySide(children, width);
    final heights = children.map(
      (child) => heightOf(child, _childWidth(sideBySide, width)),
    );
    return sideBySide
        ? heights.reduce(math.max)
        : heights.reduce((a, b) => a + b) + _gap * (children.length - 1);
  }

  @override
  double computeMinIntrinsicWidth(double height) =>
      _widest((child) => child.getMinIntrinsicWidth(height));

  @override
  double computeMaxIntrinsicWidth(double height) =>
      _widest((child) => child.getMaxIntrinsicWidth(height));

  @override
  double computeMinIntrinsicHeight(double width) =>
      _heightFor(width, (child, width) => child.getMinIntrinsicHeight(width));

  @override
  double computeMaxIntrinsicHeight(double width) =>
      _heightFor(width, (child, width) => child.getMaxIntrinsicHeight(width));

  @override
  Size computeDryLayout(BoxConstraints constraints) =>
      _layout(constraints, ChildLayoutHelper.dryLayoutChild);

  @override
  void performLayout() {
    size = _layout(constraints, ChildLayoutHelper.layoutChild, place: true);
  }

  Size _layout(
    BoxConstraints constraints,
    ChildLayouter layoutChild, {
    bool place = false,
  }) {
    final children = getChildrenAsList();
    final width = constraints.hasBoundedWidth
        ? constraints.maxWidth
        : _widest((child) => child.getMaxIntrinsicWidth(double.infinity));
    final sideBySide = _sideBySide(children, width);
    final childConstraints = BoxConstraints.tightFor(
      width: _childWidth(sideBySide, width),
    );
    final sizes = [
      for (final child in children) layoutChild(child, childConstraints),
    ];
    final height = sizes.isEmpty
        ? 0.0
        : sideBySide
        ? math.max(sizes.first.height, sizes.last.height)
        : sizes.fold(0.0, (sum, size) => sum + size.height) +
              _gap * (sizes.length - 1);
    if (place) {
      final rtl = _textDirection == TextDirection.rtl;
      var y = 0.0;
      for (var step = 1; step <= children.length; step++) {
        final index = step % children.length;
        final size = sizes[index];
        final parentData =
            children[index].parentData! as _AlertActionsParentData;
        if (sideBySide) {
          final atLeft = (index == 0) != rtl;
          parentData.offset = Offset(
            atLeft ? 0 : width - size.width,
            (height - size.height) / 2,
          );
        } else {
          parentData.offset = Offset(0, y);
          y += size.height + _gap;
        }
      }
    }
    return constraints.constrain(Size(width, height));
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    defaultPaint(context, offset);
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) {
    return defaultHitTestChildren(result, position: position);
  }
}

/// Keeps an alert clear of the keyboard and the window's edge, centered.
class _AlertFrame extends StatelessWidget {
  const _AlertFrame({
    required this.maxWidth,
    required this.color,
    required this.shadows,
    required this.child,
  });

  final double maxWidth;
  final Color color;
  final List<BoxShadow>? shadows;
  final Widget child;

  static const _inset = EdgeInsets.symmetric(
    horizontal: TjDialog.screenInset,
    vertical: 24,
  );

  @override
  Widget build(BuildContext context) {
    final shape = AppShape.all(TjDialog.corner);
    Widget card = Surface(
      color: color,
      shape: shape,
      child: SizedBox(width: double.infinity, child: child),
    );
    final shadows = this.shadows;
    if (shadows != null) {
      card = DecoratedBox(
        decoration: ShapeDecoration(shape: shape, shadows: shadows),
        child: card,
      );
    }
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
            constraints: BoxConstraints(maxWidth: maxWidth),
            child: card,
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
        shape: LiquidGlassCorners.circular(TjDialog.corner),
        style: _style,
        shadows: _shadows,
        hold: rect.inflate(_pressGrowth + _pressPull),
        steadyFrost: true,
        rim: _rim,
      );
      _rim.paintLine(context.canvas, rect, TjDialog.corner);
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
              _SecretField(
                autofocus: widget.selectAll,
                inputFormatters: _limited(
                  widget.inputFormatters,
                  widget.maxLength,
                ),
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
                style: TjText.field(context),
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

/// prism's secret field with its text at [TjText.field], which prism's own
/// does not take.
class _SecretField extends StatefulWidget {
  const _SecretField({
    required this.controller,
    required this.decoration,
    required this.autofocus,
    required this.inputFormatters,
    required this.onFieldSubmitted,
    required this.validator,
  });

  final TextEditingController controller;
  final InputDecoration decoration;
  final bool autofocus;
  final List<TextInputFormatter>? inputFormatters;
  final ValueChanged<String> onFieldSubmitted;
  final FormFieldValidator<String>? validator;

  @override
  State<_SecretField> createState() => _SecretFieldState();
}

class _SecretFieldState extends State<_SecretField> {
  bool _obscure = true;

  @override
  Widget build(BuildContext context) {
    final localizations = UiLocalizations.of(context);
    return TextFormField(
      autofocus: widget.autofocus,
      controller: widget.controller,
      obscureText: _obscure,
      autocorrect: false,
      maxLines: _obscure ? 1 : null,
      minLines: 1,
      inputFormatters: widget.inputFormatters,
      onFieldSubmitted: widget.onFieldSubmitted,
      validator: widget.validator,
      style: TjText.field(context),
      decoration: widget.decoration.copyWith(
        suffixIcon: IconButton(
          tooltip: _obscure
              ? localizations.showPassword
              : localizations.hidePassword,
          icon: GlyphIcon(_obscure ? AppGlyphs.eye : AppGlyphs.eyeOff),
          onPressed: () => setState(() => _obscure = !_obscure),
        ),
      ),
    );
  }
}
