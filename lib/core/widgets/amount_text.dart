import 'package:material_ui/material_ui.dart';

/// An amount with its kopecks (and a trailing currency sign) muted, as in
/// the "L" design: `18 466` bright, `,41 ₴` at 45 %.
class AmountText extends StatelessWidget {
  const new(this.text, {this.style, this.mutedOpacity = 0.45, super.key});

  /// The formatted amount, for example `18 466,41 ₴` or `₴18,466.41`.
  final String text;
  final TextStyle? style;
  final double mutedOpacity;

  /// Splits [text] before its decimal separator: the last `,` or `.`
  /// followed by two digits.
  static (String, String) split(String text) {
    final match = RegExp(r'[.,]\d{2}(?!\d)').allMatches(text).lastOrNull;
    if (match == null) return (text, '');
    return (text.substring(0, match.start), text.substring(match.start));
  }

  @override
  Widget build(BuildContext context) {
    final base = DefaultTextStyle.of(context).style.merge(style);
    final (whole, rest) = split(text);
    final color = base.color ?? Theme.of(context).colorScheme.onSurface;
    return Text.rich(
      TextSpan(
        text: whole,
        children: [
          if (rest.isNotEmpty)
            TextSpan(
              text: rest,
              style: TextStyle(color: color.withValues(alpha: mutedOpacity)),
            ),
        ],
      ),
      style: base,
      maxLines: 1,
      softWrap: false,
      overflow: TextOverflow.fade,
    );
  }
}
