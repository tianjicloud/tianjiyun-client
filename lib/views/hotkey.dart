import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/l10n/l10n.dart';
import 'package:fl_clash/models/models.dart';
import 'package:fl_clash/providers/providers.dart';
import 'package:fl_clash/ui/icons/icons.dart';
import 'package:fl_clash/ui/tj/tj.dart';
import 'package:fl_clash/widgets/widgets.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

List<(String, List<HotAction>)> _sections(AppLocalizations appLocalizations) {
  return [
    (
      appLocalizations.general,
      const [HotAction.view, HotAction.start, HotAction.exit],
    ),
    (
      appLocalizations.outboundMode,
      const [
        HotAction.mode,
        HotAction.ruleMode,
        HotAction.globalMode,
        HotAction.directMode,
      ],
    ),
    (
      appLocalizations.network,
      const [HotAction.proxy, HotAction.tun, HotAction.copyEnv],
    ),
    (
      appLocalizations.proxies,
      const [HotAction.delayTest, HotAction.updateProfiles],
    ),
  ];
}

bool _sameCombination(HotKeyAction a, HotKeyAction b) {
  return a.key != null &&
      a.key == b.key &&
      keyboardModifierListEquality.equals(a.modifiers, b.modifiers);
}

HotKeyAction? _conflictOf(List<HotKeyAction> actions, HotKeyAction binding) {
  for (final item in actions) {
    if (item.action != binding.action && _sameCombination(item, binding)) {
      return item;
    }
  }
  return null;
}

/// Stores [binding] for its action, or clears the action when it has no key.
/// Another action holding the same combination loses it.
List<HotKeyAction> _withBinding(
  List<HotKeyAction> actions,
  HotKeyAction binding,
) {
  final isBound = binding.key != null;
  var isPlaced = false;
  final result = <HotKeyAction>[];
  for (final item in actions) {
    if (item.action == binding.action) {
      isPlaced = true;
      if (isBound) {
        result.add(binding);
      }
    } else if (!(isBound && _sameCombination(item, binding))) {
      result.add(item);
    }
  }
  if (isBound && !isPlaced) {
    result.add(binding);
  }
  return result;
}

void _saveBinding(WidgetRef ref, HotKeyAction binding) {
  final notifier = ref.read(hotKeyActionsProvider.notifier);
  notifier.value = _withBinding(notifier.value, binding);
}

class HotKeyView extends ConsumerWidget {
  const HotKeyView({super.key, this.business = false});

  final bool business;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.appLocalizations;
    final labels = ShortcutLabels.host();
    return TjDetailPage(
      title: l10n.hotkeyManagement,
      footnote: l10n.hotkeyFootnote,
      desktopCrumb: l10n.settings,
      actions: [
        IconButtonData(
          glyph: AppGlyphs.reset,
          tooltip: l10n.reset,
          onPressed: () {
            ref.read(hotKeyActionsProvider.notifier).value =
                defaultHotKeyActions;
          },
        ),
      ],
      children: [
        for (final (title, actions) in _sections(l10n))
          TjDetailGroup(
            title: title,
            children: [
              for (final action in actions)
                _HotKeyItem(action: action, labels: labels),
            ],
          ),
      ],
    );
  }
}

Widget _tooltip(String? message, Widget child) =>
    message == null ? child : Tooltip(message: message, child: child);

class _HotKeyItem extends ConsumerWidget {
  const _HotKeyItem({required this.action, required this.labels});

  final HotAction action;
  final ShortcutLabels labels;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.appLocalizations;
    final scheme = context.colorScheme;
    final hotKeyAction = ref.watch(getHotKeyActionProvider(action));
    final failure = ref.watch(
      hotKeyFailuresProvider.select((state) => state[action]),
    );
    final key = hotKeyAction.key;
    final keyLabel = key == null
        ? l10n.hotkeyNotSet
        : labels.text(hotKeyAction.modifiers, key);
    return TjRow(
      title: action.label,
      subtitle: failure == null ? null : l10n.hotkeyUnavailable,
      trailing: _tooltip(
        failure,
        DecoratedBox(
          decoration: ShapeDecoration(
            color: SurfaceLevel.inset.colorOf(scheme),
            shape: AppShape.all(8),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            child: Text(
              keyLabel,
              style: key == null
                  ? TjText.captionRegular(
                      context,
                    ).copyWith(color: scheme.onSurface)
                  : TjText.caption(context)
                        .copyWith(
                          color: failure == null
                              ? scheme.onSurface
                              : scheme.error,
                        )
                        .toJetBrainsMono,
            ),
          ),
        ),
      ),
      onTap: () => dialogs.showCommonDialog(
        child: HotKeyRecorder(hotKeyAction: hotKeyAction, labels: labels),
      ),
    );
  }
}

class _KeyCaps extends StatelessWidget {
  const _KeyCaps({
    required this.parts,
    this.isLarge = false,
    this.isError = false,
  });

  final List<String> parts;
  final bool isLarge;
  final bool isError;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: isLarge ? 8 : 4,
      runSpacing: isLarge ? 8 : 4,
      alignment: WrapAlignment.center,
      children: [
        for (final part in parts)
          _KeyCap(label: part, isLarge: isLarge, isError: isError),
      ],
    );
  }
}

class _KeyCap extends StatelessWidget {
  const _KeyCap({
    required this.label,
    this.isLarge = false,
    this.isError = false,
    this.isPlaceholder = false,
  });

  final String label;
  final bool isLarge;
  final bool isError;
  final bool isPlaceholder;

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.colorScheme;
    final side = isLarge ? 44.0 : 26.0;
    final foregroundColor = isError
        ? colorScheme.onErrorContainer
        : colorScheme.onSurfaceVariant;
    final textStyle = isLarge
        ? AppTextStyle.headline.of(context)
        : AppTextStyle.caption1.of(context, emphasized: true);
    return Container(
      constraints: BoxConstraints(minWidth: side, minHeight: side),
      padding: EdgeInsets.symmetric(horizontal: isLarge ? 12 : 7),
      decoration: ShapeDecoration(
        color: isPlaceholder
            ? Colors.transparent
            : isError
            ? colorScheme.errorContainer
            : context.raisedSurfaceLevel.colorOf(colorScheme),
        shape: isLarge ? AppShape.md : AppShape.sm,
      ),
      child: Align(
        widthFactor: 1,
        heightFactor: 1,
        child: Text(label, style: textStyle.copyWith(color: foregroundColor)),
      ),
    );
  }
}

class HotKeyRecorder extends ConsumerStatefulWidget {
  const HotKeyRecorder({
    super.key,
    required this.hotKeyAction,
    required this.labels,
  });

  final HotKeyAction hotKeyAction;
  final ShortcutLabels labels;

  @override
  ConsumerState<HotKeyRecorder> createState() => _HotKeyRecorderState();
}

class _HotKeyRecorderState extends ConsumerState<HotKeyRecorder> {
  late final HotKeyRecording _recording;
  Set<KeyboardModifier> _modifiers = const {};
  int? _key;

  HotKeyAction get _draft =>
      widget.hotKeyAction.copyWith(modifiers: _modifiers, key: _key);

  @override
  void initState() {
    super.initState();
    _recording = ref.read(hotKeyRecordingProvider.notifier);
    HardwareKeyboard.instance.addHandler(_handleKeyEvent);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _recording.value = true;
      }
    });
  }

  @override
  void dispose() {
    HardwareKeyboard.instance.removeHandler(_handleKeyEvent);
    final recording = _recording;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      recording.value = false;
    });
    super.dispose();
  }

  Set<KeyboardModifier> _heldModifiers({PhysicalKeyboardKey? except}) {
    final pressed = HardwareKeyboard.instance.physicalKeysPressed;
    return {
      for (final modifier in KeyboardModifier.values)
        if (modifier.physicalKeys.any(pressed.contains) &&
            !modifier.physicalKeys.contains(except))
          modifier,
    };
  }

  bool _handleKeyEvent(KeyEvent event) {
    final physicalKey = event.physicalKey;
    if (isModifierKey(physicalKey)) {
      if (event is KeyDownEvent || (event is KeyUpEvent && _key == null)) {
        setState(() {
          _key = null;
          _modifiers = _heldModifiers();
        });
      }
      return false;
    }
    if (event is KeyUpEvent) {
      return false;
    }
    final modifiers = _heldModifiers(except: physicalKey);
    if (physicalKey == PhysicalKeyboardKey.escape && modifiers.isEmpty) {
      Navigator.of(context).pop();
      return false;
    }
    setState(() {
      _modifiers = modifiers;
      _key = physicalKey.usbHidUsage;
    });
    return false;
  }

  void _handleSave() {
    if (_conflictOf(ref.read(hotKeyActionsProvider), _draft) != null) {
      return;
    }
    Navigator.of(context).pop();
    _saveBinding(ref, _draft);
  }

  void _handleRemove() {
    Navigator.of(context).pop();
    _saveBinding(ref, HotKeyAction(action: widget.hotKeyAction.action));
  }

  Widget _buildCapture(BuildContext context, {required bool isError}) {
    final colorScheme = context.colorScheme;
    final key = _key;
    final Widget content;
    if (key != null) {
      content = _KeyCaps(
        parts: widget.labels.parts(_modifiers, key),
        isLarge: true,
        isError: isError,
      );
    } else if (_modifiers.isNotEmpty) {
      content = Wrap(
        spacing: 8,
        alignment: WrapAlignment.center,
        children: [
          for (final part in widget.labels.modifierParts(_modifiers))
            _KeyCap(label: part, isLarge: true),
          const _KeyCap(label: '…', isLarge: true, isPlaceholder: true),
        ],
      );
    } else {
      content = Text(
        context.appLocalizations.pressKeyboard,
        textAlign: TextAlign.center,
        style: AppTextStyle.body
            .of(context)
            .copyWith(color: colorScheme.onSurfaceVariant),
      );
    }
    final level = context.raisedSurfaceLevel;
    return Container(
      constraints: const BoxConstraints(minHeight: 96),
      padding: const EdgeInsets.all(16),
      alignment: Alignment.center,
      decoration: ShapeDecoration(
        color: level.colorOf(colorScheme),
        shape: AppShape.md.copyWith(
          side: BorderSide(
            color: isError ? colorScheme.error : colorScheme.primary,
            width: 2,
          ),
        ),
      ),
      child: SurfaceScope(level: level, child: content),
    );
  }

  Widget? _buildStatus(
    BuildContext context, {
    required bool isInvalid,
    required HotKeyAction? conflict,
  }) {
    final appLocalizations = context.appLocalizations;
    final colorScheme = context.colorScheme;
    final (text, color) = switch ((isInvalid, conflict)) {
      (true, _) => (
        appLocalizations.hotkeyNeedsModifier(
          widget.labels
              .modifierParts(primaryHotKeyModifiers)
              .join(widget.labels.isMacOS ? ' ' : ', '),
        ),
        colorScheme.error,
      ),
      (false, final HotKeyAction conflict) => (
        appLocalizations.hotkeyConflictWith(conflict.action.label),
        colorScheme.tertiary,
      ),
      _ => (null, null),
    };
    if (text == null) {
      return null;
    }
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Text(
        text,
        style: AppTextStyle.subheadline.of(context).copyWith(color: color),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final appLocalizations = context.appLocalizations;
    final draft = _draft;
    final isComplete = draft.key != null;
    final isValid = isValidHotKey(draft.modifiers, draft.key);
    final isInvalid = isComplete && !isValid;
    final conflict = isValid
        ? _conflictOf(ref.watch(hotKeyActionsProvider), draft)
        : null;
    final status = _buildStatus(
      context,
      isInvalid: isInvalid,
      conflict: conflict,
    );
    return Focus(
      onKeyEvent: (_, _) {
        return KeyEventResult.handled;
      },
      autofocus: true,
      child: AlertDialog(
        title: widget.hotKeyAction.action.label,
        hasFields: true,
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
            },
            child: Text(appLocalizations.cancel),
          ),
          if (widget.hotKeyAction.key != null)
            TextButton(
              onPressed: _handleRemove,
              style: ButtonStyle(
                foregroundColor: WidgetStatePropertyAll(
                  context.colorScheme.destructive,
                ),
              ),
              child: Text(appLocalizations.remove),
            ),
          TextButton(
            onPressed: isValid && conflict == null ? _handleSave : null,
            child: Text(appLocalizations.save),
          ),
        ],
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildCapture(context, isError: isInvalid),
            AnimatedSize(
              duration: commonDuration,
              alignment: Alignment.topCenter,
              child: status ?? const SizedBox(width: double.infinity),
            ),
          ],
        ),
      ),
    );
  }
}
