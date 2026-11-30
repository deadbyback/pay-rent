import 'package:decimal/decimal.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pay_rent/app/theme/app_text_styles.dart';
import 'package:pay_rent/app/theme/drum_colors.dart';
import 'package:pay_rent/core/motion/motion.dart';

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
///
/// When [value] changes, the digits that differ roll to their new place
/// like real drum wheels: upwards when the reading grows.
class MeterDrum extends StatefulWidget {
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
  State<MeterDrum> createState() => _MeterDrumState();
}

class _MeterDrumState extends State<MeterDrum> {
  /// Direction of the last change: digits roll up when the value grows.
  var _up = true;

  @override
  void didUpdateWidget(MeterDrum oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.value != widget.value) {
      _up = widget.value > oldWidget.value;
    }
  }

  @override
  Widget build(BuildContext context) {
    final MeterDrum(:value, :digits, :fractionDigits, :size, :semanticLabel) =
        widget;
    final theme = Theme.of(context);
    final colors = theme.extension<DrumColors>()!;
    final style = theme.extension<AppTextStyles>()!.drumDigit.copyWith(
      fontSize: size.fontSize,
      height: 1,
    );
    final (whole, fraction) = MeterDrum.cellsFor(
      value,
      digits: digits,
      fractionDigits: fractionDigits,
    );

    final duration = Motion.of(context, Motion.long);
    final digitStyle = style.copyWith(color: colors.digit);
    Widget cell(String digit, {required bool red}) => Container(
      width: size.cellWidth,
      height: size.cellHeight,
      margin: const EdgeInsets.symmetric(horizontal: 1),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: red ? colors.fractionCell : colors.cell,
        borderRadius: BorderRadius.circular(4),
      ),
      child: RollingDigit(
        digit: digit,
        style: digitStyle,
        height: size.cellHeight,
        up: _up,
        duration: duration,
      ),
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

/// One drum wheel: the old digit slides out and the new one slides in.
class RollingDigit extends StatefulWidget {
  const new({
    required this.digit,
    required this.style,
    required this.height,
    required this.up,
    required this.duration,
    super.key,
  });

  final String digit;
  final TextStyle style;

  /// Height of the cell, the distance a digit travels.
  final double height;

  /// Whether the new digit comes from below (the reading grows).
  final bool up;
  final Duration duration;

  @override
  State<RollingDigit> createState() => _RollingDigitState();
}

class _RollingDigitState extends State<RollingDigit>
    with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(
    vsync: this,
    duration: widget.duration,
    value: 1,
  );
  late final _curve = CurvedAnimation(
    parent: _controller,
    curve: Motion.emphasizedDecelerate,
  );
  late String _from = widget.digit;

  @override
  void didUpdateWidget(RollingDigit oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.digit == widget.digit) return;
    _from = oldWidget.digit;
    if (widget.duration == Duration.zero) {
      _controller.value = 1;
    } else {
      _controller
        ..duration = widget.duration
        ..forward(from: 0);
    }
  }

  @override
  void dispose() {
    _curve.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ClipRect(
    child: AnimatedBuilder(
      animation: _curve,
      builder: (context, _) {
        final t = _curve.value;
        if (t == 1) return Text(widget.digit, style: widget.style);
        final shift = widget.height * (widget.up ? -1 : 1);
        return Stack(
          alignment: Alignment.center,
          children: [
            Transform.translate(
              offset: Offset(0, shift * t),
              child: Text(_from, style: widget.style),
            ),
            Transform.translate(
              offset: Offset(0, shift * (t - 1)),
              child: Text(widget.digit, style: widget.style),
            ),
          ],
        );
      },
    ),
  );
}

/// Flies a meter's drum or icon between the Meters list and the meter's
/// screen, so the card visibly opens into the details.
///
/// The drums differ in size between the two screens, so the flying copy is
/// scaled to fit rather than laid out at every in-between size.
class MeterHero extends StatelessWidget {
  const new({required this.tag, required this.child, super.key});

  /// For example [drumTag] or [iconTag]; null leaves [child] as is.
  final Object? tag;
  final Widget child;

  static Object drumTag(String meterId) => 'meter-drum:$meterId';

  static Object iconTag(String meterId) => 'meter-icon:$meterId';

  @override
  Widget build(BuildContext context) {
    final tag = this.tag;
    if (tag == null || Motion.reduced(context)) return child;
    return Hero(
      tag: tag,
      flightShuttleBuilder: (_, _, _, _, toContext) => Material(
        type: MaterialType.transparency,
        child: FittedBox(child: (toContext.widget as Hero).child),
      ),
      child: child,
    );
  }
}
