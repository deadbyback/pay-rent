import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pay_rent/app/theme/app_theme.dart';
import 'package:pay_rent/app/theme/night_tokens.dart';

/// A text or number input of the "Night" design: the label above, the box,
/// one line below for help or an error.
///
/// The label is always visible; a [hint] is only an example of the format.
/// An [errorText] names the problem and the way out, never just "invalid".
/// A disabled field keeps its reason in [helperText].
class NightField extends StatefulWidget {
  const new({
    required this.label,
    this.controller,
    this.focusNode,
    this.hint,
    this.unit,
    this.helperText,
    this.errorText,
    this.enabled = true,
    this.keyboardType,
    this.inputFormatters,
    this.textInputAction,
    this.onChanged,
    this.onSubmitted,
    super.key,
  });

  final String label;
  final TextEditingController? controller;
  final FocusNode? focusNode;
  final String? hint;

  /// Shown at the right end of the box, for example "м³".
  final String? unit;
  final String? helperText;
  final String? errorText;
  final bool enabled;
  final TextInputType? keyboardType;
  final List<TextInputFormatter>? inputFormatters;
  final TextInputAction? textInputAction;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;

  @override
  State<NightField> createState() => _NightFieldState();
}

class _NightFieldState extends State<NightField> {
  FocusNode? _ownNode;

  FocusNode get _node => widget.focusNode ?? (_ownNode ??= FocusNode());

  @override
  void initState() {
    super.initState();
    _node.addListener(_onFocus);
  }

  @override
  void didUpdateWidget(NightField old) {
    super.didUpdateWidget(old);
    if (old.focusNode != widget.focusNode) {
      (old.focusNode ?? _ownNode)?.removeListener(_onFocus);
      _node.addListener(_onFocus);
    }
  }

  @override
  void dispose() {
    _node.removeListener(_onFocus);
    _ownNode?.dispose();
    super.dispose();
  }

  void _onFocus() => setState(() {});

  @override
  Widget build(BuildContext context) {
    final night = context.night;
    final text = Theme.of(context).textTheme;
    final hasError = widget.errorText != null;
    final focused = _node.hasFocus && widget.enabled;

    final Color borderColor;
    final double borderWidth;
    if (!widget.enabled) {
      borderColor = night.line;
      borderWidth = 1;
    } else if (hasError) {
      borderColor = night.danger;
      borderWidth = 2;
    } else if (focused) {
      borderColor = night.plateFrom;
      borderWidth = 2;
    } else {
      borderColor = night.borderStrong;
      borderWidth = 1;
    }
    final valueColor = widget.enabled
        ? NightTokens.text
        : NightTokens.textMuted;
    final below = widget.errorText ?? widget.helperText;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 6),
          child: Text(
            widget.label,
            style: text.labelMedium!.copyWith(color: NightTokens.textMuted),
          ),
        ),
        ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 52),
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: night.surfaceHigh,
              border: Border.all(color: borderColor, width: borderWidth),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              child: Row(
                children: [
                  Expanded(
                    child: Semantics(
                      label: widget.label,
                      child: TextField(
                        controller: widget.controller,
                        focusNode: _node,
                        enabled: widget.enabled,
                        keyboardType: widget.keyboardType,
                        inputFormatters: widget.inputFormatters,
                        textInputAction: widget.textInputAction,
                        onChanged: widget.onChanged,
                        onSubmitted: widget.onSubmitted,
                        cursorColor: night.plateFrom,
                        style: text.titleMedium!.copyWith(color: valueColor),
                        decoration: InputDecoration(
                          isDense: true,
                          border: InputBorder.none,
                          enabledBorder: InputBorder.none,
                          focusedBorder: InputBorder.none,
                          errorBorder: InputBorder.none,
                          disabledBorder: InputBorder.none,
                          filled: false,
                          contentPadding: const EdgeInsets.symmetric(
                            vertical: 14,
                          ),
                          hintText: widget.hint,
                          hintStyle: text.titleMedium!.copyWith(
                            color: NightTokens.textMuted,
                            fontWeight: FontWeight.w400,
                          ),
                        ),
                      ),
                    ),
                  ),
                  if (widget.unit != null) ...[
                    const SizedBox(width: 8),
                    Text(
                      widget.unit!,
                      style: text.bodySmall!.copyWith(
                        color: NightTokens.textMuted,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
        if (below != null)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (hasError) ...[
                  Padding(
                    padding: const EdgeInsets.only(top: 1),
                    child: Icon(
                      Icons.error_rounded,
                      size: 16,
                      color: night.danger,
                    ),
                  ),
                  const SizedBox(width: 6),
                ],
                Expanded(
                  child: Text(
                    below,
                    style: text.bodySmall!.copyWith(
                      color: hasError ? night.danger : NightTokens.textMuted,
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
