import 'package:decimal/decimal.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pay_rent/app/theme/app_text_styles.dart';
import 'package:pay_rent/app/theme/drum_colors.dart';

/// Drum sizes from docs/DESIGN.md.
enum MeterDrumSize {
  sm(cellWidth: 14, cellHeight: 20, fontSize: 13),
  md(cellWidth: 20, cellHeight: 28, fontSize: 20),
  lg(cellWidth: 26, cellHeight: 38, fontSize: 28);

  new({
    required this.cellWidth,
    required this.cellHeight,
    required this.fontSize,
  });

  final double cellWidth;
  final double cellHeight;
  final double fontSize;
}

/// A reading drawn like the face of a physical meter: whole digits white on
/// dark cells, fractional digits on red cells.
class MeterDrum extends StatelessWidget {
  const new({
    required this.value,
    required this.digits,
    required this.fractionDigits,
    this.size = MeterDrumSize.md,
    this.semanticLabel,
    super.key,
  });

  final Decimal value;

  /// Number of whole-number cells. A value with more digits still shows
  /// all of them.
  final int digits;

  /// Number of red cells.
  final int fractionDigits;

  final MeterDrumSize size;

  /// Read by screen readers instead of the separate digits.
  final String? semanticLabel;

  /// Whole and fractional digits padded to the drum layout, for example
  /// `142.371` on a 5+3 drum gives `('00142', '371')`.
  static (String, String) cellsFor(
    Decimal value, {
    required int digits,
    required int fractionDigits,
  }) {
    final fixed = value.abs().toStringAsFixed(fractionDigits);
    final parts = fixed.split('.');
    return (parts[0].padLeft(digits, '0'), parts.length > 1 ? parts[1] : '');
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.extension<DrumColors>()!;
    final style = theme.extension<AppTextStyles>()!.drumDigit.copyWith(
      fontSize: size.fontSize,
      height: 1,
    );
    final (whole, fraction) = cellsFor(
      value,
      digits: digits,
      fractionDigits: fractionDigits,
    );

    Widget cell(String digit, {required bool red}) => Container(
      width: size.cellWidth,
      height: size.cellHeight,
      margin: const EdgeInsets.symmetric(horizontal: 1),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: red ? colors.fractionCell : colors.cell,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(digit, style: style.copyWith(color: colors.digit)),
    );

    return Semantics(
      label: semanticLabel ?? value.toString(),
      excludeSemantics: true,
      child: Container(
        padding: const EdgeInsets.all(3),
        decoration: BoxDecoration(
          color: colors.body,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final digit in whole.split('')) cell(digit, red: false),
            for (final digit in fraction.split('')) cell(digit, red: true),
          ],
        ),
      ),
    );
  }
}
