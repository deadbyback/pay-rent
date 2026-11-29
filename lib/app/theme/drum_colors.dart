import 'package:material_ui/material_ui.dart';

/// Colors of the meter drum (`MeterDrum`). Identical in light and dark
/// themes, like a real meter face.
@immutable
class DrumColors extends ThemeExtension<DrumColors> {
  const new({
    required this.body,
    required this.cell,
    required this.digit,
    required this.fraction,
    required this.fractionCell,
  });

  final Color body;
  final Color cell;
  final Color digit;
  final Color fraction;
  final Color fractionCell;

  static const standard = DrumColors(
    body: Color(0xFF16191F),
    cell: Color(0xFF2A2F38),
    digit: Color(0xFFFFFFFF),
    fraction: Color(0xFFB3261E),
    fractionCell: Color(0xFFD0453C),
  );

  @override
  DrumColors copyWith({
    Color? body,
    Color? cell,
    Color? digit,
    Color? fraction,
    Color? fractionCell,
  }) => DrumColors(
    body: body ?? this.body,
    cell: cell ?? this.cell,
    digit: digit ?? this.digit,
    fraction: fraction ?? this.fraction,
    fractionCell: fractionCell ?? this.fractionCell,
  );

  @override
  DrumColors lerp(DrumColors? other, double t) {
    if (other == null) return this;
    return DrumColors(
      body: Color.lerp(body, other.body, t)!,
      cell: Color.lerp(cell, other.cell, t)!,
      digit: Color.lerp(digit, other.digit, t)!,
      fraction: Color.lerp(fraction, other.fraction, t)!,
      fractionCell: Color.lerp(fractionCell, other.fractionCell, t)!,
    );
  }
}
