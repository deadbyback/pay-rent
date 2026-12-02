import 'dart:async';

import 'package:decimal/decimal.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pay_rent/app/theme/app_text_styles.dart';
import 'package:pay_rent/app/theme/drum_colors.dart';
import 'package:pay_rent/core/motion/motion.dart';
import 'package:pay_rent/core/numbers/decimal_input.dart';
import 'package:pay_rent/features/meters/presentation/widgets/meter_drum.dart';

/// A reading typed on the meter's own drum instead of a text field.
///
/// - Tap a cell to select it; digits from the keyboard go into the selected
///   cell and move to the next one, a point or comma jumps to the red cells.
/// - Swipe a cell up or down to roll its digit.
/// - While empty, the drum shows [ghost] (usually the previous reading)
///   dimmed: the first edit starts from it, so only the digits that moved
///   need changing.
///
/// [controller] holds the value as text (`142.371`), the same as a text
/// field would, so recognized values and validation work unchanged.
///
/// With TalkBack or another screen reader on, it is a plain text field.
class DrumField extends StatefulWidget {
  const new({
    required this.controller,
    required this.digits,
    required this.fractionDigits,
    required this.label,
    required this.unit,
    this.fieldKey,
    this.focusNode,
    this.ghost,
    this.errorText,
    this.validator,
    this.autofocus = false,
    this.trailing,
    this.onChanged,
    this.centered = false,
    super.key,
  });

  final TextEditingController controller;
  final int digits;
  final int fractionDigits;
  final String label;
  final String unit;

  /// Key of the underlying text field, for tests and integration flows.
  final Key? fieldKey;
  final FocusNode? focusNode;

  /// Shown dimmed while [controller] is empty.
  final Decimal? ghost;

  /// An error from outside, shown under the drum.
  final String? errorText;

  /// Checks the text when the enclosing [Form] validates.
  final FormFieldValidator<String>? validator;

  final bool autofocus;

  /// A button next to the label, such as scanning this zone.
  final Widget? trailing;
  final ValueChanged<String>? onChanged;

  /// Centers the label and the drum, as on the confirm screen, instead of
  /// lining them up at the start like a form field.
  final bool centered;

  @override
  State<DrumField> createState() => _DrumFieldState();
}

class _DrumFieldState extends State<DrumField> {
  FocusNode? _ownFocus;
  FocusNode get _focus => widget.focusNode ?? (_ownFocus ??= FocusNode());

  final _formField = GlobalKey<FormFieldState<String>>();

  /// The selected cell, counted from the left across whole and red cells.
  var _selected = 0;

  /// Which way the last change rolled the digits.
  var _up = true;

  /// The text this field wrote itself, to tell it from outside changes
  /// such as a recognized value.
  String? _ownText;

  /// The text last seen on [DrumField.controller].
  late String _lastText = widget.controller.text;

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_onControllerChanged);
    _focus.addListener(_onFocusChanged);
    _selected = _selectionFor(widget.controller.text);
  }

  @override
  void didUpdateWidget(DrumField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller.removeListener(_onControllerChanged);
      widget.controller.addListener(_onControllerChanged);
    }
    if (oldWidget.focusNode != widget.focusNode) {
      (oldWidget.focusNode ?? _ownFocus)?.removeListener(_onFocusChanged);
      _focus.addListener(_onFocusChanged);
    }
    _selected = _selected.clamp(0, _cellCount(widget.controller.text) - 1);
  }

  @override
  void dispose() {
    widget.controller.removeListener(_onControllerChanged);
    _focus.removeListener(_onFocusChanged);
    _ownFocus?.dispose();
    super.dispose();
  }

  void _onFocusChanged() => setState(() {});

  void _onControllerChanged() {
    final text = widget.controller.text;
    // Selection-only updates, such as on focus, change nothing here.
    if (text == _lastText) return;
    _lastText = text;
    if (text == _ownText) return;
    // Set from outside: a recognized value, or a whole part waiting for
    // its red digits, which then get the cursor.
    _ownText = null;
    setState(() => _selected = _selectionFor(text));
    _formField.currentState?.didChange(text);
  }

  int _selectionFor(String text) =>
      text.endsWith('.') || text.endsWith(',') ? _wholeCount(text) : 0;

  int _wholeCount(String text) {
    final whole = text.split(RegExp('[.,]')).first.length;
    return whole > widget.digits ? whole : widget.digits;
  }

  int _cellCount(String text) => _wholeCount(text) + widget.fractionDigits;

  /// Every cell's digit; null where nothing is set yet.
  List<int?> _cells(String text) {
    if (text.isEmpty) return List.filled(_cellCount(text), null);
    final parts = text.split(RegExp('[.,]'));
    final whole = parts.first.padLeft(_wholeCount(text), '0');
    final fraction = parts.length > 1 ? parts[1] : '';
    final pending = text.endsWith('.') || text.endsWith(',');
    return [
      for (final c in whole.split('')) int.tryParse(c) ?? 0,
      for (var i = 0; i < widget.fractionDigits; i++)
        if (i < fraction.length)
          int.tryParse(fraction[i]) ?? 0
        else if (pending)
          null
        else
          0,
    ];
  }

  /// [_cells] with the blanks filled: from the ghost while the field is
  /// empty, with zeros otherwise.
  List<int> _concrete(String text) {
    final cells = _cells(text);
    final ghost = text.isEmpty ? _ghostCells(cells.length) : null;
    return [for (var i = 0; i < cells.length; i++) cells[i] ?? ghost?[i] ?? 0];
  }

  List<int>? _ghostCells(int count) {
    final ghost = widget.ghost;
    if (ghost == null) return null;
    final (whole, fraction) = MeterDrum.cellsFor(
      ghost,
      digits: count - widget.fractionDigits,
      fractionDigits: widget.fractionDigits,
    );
    final all = '$whole$fraction';
    if (all.length != count) return null;
    return [for (final c in all.split('')) int.parse(c)];
  }

  String _textOf(List<int> cells) {
    final wholeCount = cells.length - widget.fractionDigits;
    final whole = cells
        .take(wholeCount)
        .join()
        .replaceFirst(RegExp('^0+(?=.)'), '');
    if (widget.fractionDigits == 0) return whole;
    return '$whole.${cells.skip(wholeCount).join()}';
  }

  /// The new text for [cells], remembered as this field's own.
  TextEditingValue _valueOf(List<int> cells, {required bool up}) {
    final text = _textOf(cells);
    _ownText = text;
    _up = up;
    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }

  /// Tells the form and the screen about text this field changed.
  void _changed(String text) {
    _formField.currentState?.didChange(text);
    widget.onChanged?.call(text);
    setState(() {});
  }

  TextEditingValue _type(String before, int digit) {
    final cells = _concrete(before);
    final i = _selected.clamp(0, cells.length - 1);
    final up = digit >= cells[i];
    cells[i] = digit;
    if (i < cells.length - 1) _selected = i + 1;
    return _valueOf(cells, up: up);
  }

  TextEditingValue _erase(String before) {
    final cells = _concrete(before);
    // Clears the cell before the cursor and steps back onto it.
    final i = _selected > 0 ? _selected - 1 : 0;
    cells[i] = 0;
    _selected = i;
    return _valueOf(cells, up: false);
  }

  void _roll(int index, int delta) {
    final cells = _concrete(widget.controller.text);
    cells[index] = (cells[index] + delta) % 10;
    _selected = index;
    final value = _valueOf(cells, up: delta > 0);
    widget.controller.value = value;
    _changed(value.text);
    unawaited(HapticFeedback.selectionClick());
  }

  void _select(int index) {
    setState(() => _selected = index);
    if (_focus.hasFocus) {
      // Brings the keyboard back if it was dismissed.
      unawaited(SystemChannels.textInput.invokeMethod<void>('TextInput.show'));
    } else {
      _focus.requestFocus();
    }
  }

  /// Turns what the keyboard did to the text into a drum edit: one more
  /// character is a digit for the selected cell, one fewer is backspace,
  /// anything else (paste) replaces the value.
  TextEditingValue _format(TextEditingValue old, TextEditingValue next) {
    final before = old.text;
    final after = next.text;
    if (after.length == before.length + 1 && after.startsWith(before)) {
      final char = after[after.length - 1];
      if (char == '.' || char == ',') {
        if (widget.fractionDigits > 0) {
          setState(() => _selected = _wholeCount(before));
        }
        return old;
      }
      final digit = int.tryParse(char);
      if (digit == null) return old;
      return _type(before, digit);
    }
    if (before.isNotEmpty && after == before.substring(0, before.length - 1)) {
      return _erase(before);
    }
    final pasted = after.replaceAll(RegExp(r'[^\d.,]'), '');
    _ownText = pasted;
    _selected = _selectionFor(pasted);
    return TextEditingValue(
      text: pasted,
      selection: TextSelection.collapsed(offset: pasted.length),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.accessibleNavigationOf(context)) return _plainField();
    return FormField<String>(
      key: _formField,
      initialValue: widget.controller.text,
      validator: widget.validator == null
          ? null
          : (_) => widget.validator!(widget.controller.text),
      builder: (field) => _drum(context, widget.errorText ?? field.errorText),
    );
  }

  /// The accessible fallback: the same value in an ordinary text field.
  Widget _plainField() => TextFormField(
    key: widget.fieldKey,
    controller: widget.controller,
    focusNode: _focus,
    autofocus: widget.autofocus,
    keyboardType: const TextInputType.numberWithOptions(decimal: true),
    inputFormatters: [decimalInputFormatter],
    validator: widget.validator,
    decoration: InputDecoration(
      labelText: widget.label,
      suffixText: widget.unit,
      suffixIcon: widget.trailing,
      errorText: widget.errorText,
      errorMaxLines: 2,
    ),
    onChanged: widget.onChanged,
  );

  Widget _drum(BuildContext context, String? error) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final colors = theme.extension<DrumColors>()!;
    final text = widget.controller.text;
    final cells = _cells(text);
    final ghost = text.isEmpty ? _ghostCells(cells.length) : null;
    final focused = _focus.hasFocus;
    final wholeCount = cells.length - widget.fractionDigits;
    const size = MeterDrumSize.lg;
    final style = theme.extension<AppTextStyles>()!.drumDigit.copyWith(
      fontSize: size.fontSize,
      height: 1,
      color: colors.digit,
    );
    final duration = Motion.of(context, Motion.long);
    final hasError = error != null;

    Widget cell(int index) {
      final value = cells[index];
      final shown = value ?? ghost?[index] ?? 0;
      final red = index >= wholeCount;
      final selected = focused && index == _selected;
      return _DrumCell(
        key: ValueKey('drum.cell.$index'),
        onTap: () => _select(index),
        onRoll: (delta) => _roll(index, delta),
        stepHeight: size.cellHeight / 2,
        child: AnimatedContainer(
          duration: Motion.of(context, Motion.short),
          curve: Motion.standard,
          width: size.cellWidth,
          height: size.cellHeight,
          margin: const EdgeInsets.symmetric(horizontal: 1),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: red ? colors.fractionCell : colors.cell,
            borderRadius: BorderRadius.circular(4),
            border: Border.all(
              color: selected ? scheme.primaryFixed : Colors.transparent,
              width: 2,
              strokeAlign: BorderSide.strokeAlignOutside,
            ),
          ),
          child: AnimatedOpacity(
            duration: Motion.of(context, Motion.short),
            // Not set yet: the ghost or a placeholder zero, dimmed.
            opacity: value == null ? 0.38 : 1,
            child: RollingDigit(
              digit: '$shown',
              style: style,
              height: size.cellHeight,
              up: _up,
              duration: duration,
            ),
          ),
        ),
      );
    }

    final semanticsValue = text.isEmpty ? '' : '$text ${widget.unit}';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                widget.label,
                textAlign: widget.centered ? TextAlign.center : null,
                style: theme.textTheme.labelLarge?.copyWith(
                  color: hasError
                      ? scheme.error
                      : focused
                      ? scheme.primary
                      : scheme.onSurfaceVariant,
                ),
              ),
            ),
            ?widget.trailing,
          ],
        ),
        const SizedBox(height: 8),
        Stack(
          children: [
            // The real input, invisible: it brings up the keyboard and
            // keeps the value as text.
            Positioned.fill(
              child: Opacity(
                opacity: 0,
                child: KeyedSubtree(
                  key: widget.fieldKey,
                  child: TextField(
                    controller: widget.controller,
                    focusNode: _focus,
                    autofocus: widget.autofocus,
                    showCursor: false,
                    enableInteractiveSelection: false,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    inputFormatters: [TextInputFormatter.withFunction(_format)],
                    decoration: const InputDecoration.collapsed(hintText: null),
                    onChanged: _changed,
                  ),
                ),
              ),
            ),
            Semantics(
              label: widget.label,
              value: semanticsValue,
              textField: true,
              excludeSemantics: true,
              child: _layoutDrum(
                theme: theme,
                drum: AnimatedContainer(
                  duration: Motion.of(context, Motion.short),
                  padding: const EdgeInsets.all(3),
                  decoration: BoxDecoration(
                    color: colors.body,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: hasError ? scheme.error : colors.body,
                      width: 2,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [for (var i = 0; i < cells.length; i++) cell(i)],
                  ),
                ),
              ),
            ),
          ],
        ),
        if (hasError) ...[
          const SizedBox(height: 6),
          Text(
            error,
            style: theme.textTheme.bodySmall?.copyWith(color: scheme.error),
            maxLines: 3,
          ),
        ],
      ],
    );
  }

  /// The drum with its unit: centered, or at the start with the unit at
  /// the end of the line.
  Widget _layoutDrum({required ThemeData theme, required Widget drum}) {
    final unit = Text(widget.unit, style: theme.textTheme.titleMedium);
    if (widget.centered) {
      return Center(
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [drum, const SizedBox(width: 12), unit],
          ),
        ),
      );
    }
    return Row(
      children: [
        Expanded(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: AlignmentDirectional.centerStart,
            child: drum,
          ),
        ),
        const SizedBox(width: 12),
        unit,
      ],
    );
  }
}

/// One drum cell: tap selects it, a vertical swipe rolls it a digit per
/// [stepHeight] dragged, upwards for larger digits.
class _DrumCell extends StatefulWidget {
  const new({
    required this.onTap,
    required this.onRoll,
    required this.stepHeight,
    required this.child,
    super.key,
  });

  final VoidCallback onTap;
  final ValueChanged<int> onRoll;
  final double stepHeight;
  final Widget child;

  @override
  State<_DrumCell> createState() => _DrumCellState();
}

class _DrumCellState extends State<_DrumCell> {
  var _dragged = 0.0;

  @override
  Widget build(BuildContext context) => GestureDetector(
    behavior: HitTestBehavior.opaque,
    onTap: widget.onTap,
    onVerticalDragStart: (_) => _dragged = 0,
    onVerticalDragUpdate: (details) {
      _dragged -= details.delta.dy;
      while (_dragged.abs() >= widget.stepHeight) {
        final step = _dragged.sign.toInt();
        _dragged -= step * widget.stepHeight;
        widget.onRoll(step);
      }
    },
    child: widget.child,
  );
}
