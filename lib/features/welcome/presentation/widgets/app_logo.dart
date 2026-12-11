import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:pay_rent/app/theme/app_text_styles.dart';
import 'package:pay_rent/app/theme/drum_colors.dart';

/// Brand colors of the logo. Fixed in both themes, like the launcher icon.
abstract final class LogoColors {
  /// Icon background, `primary` of the light scheme.
  static const tile = Color(0xFF1F6B5A);

  /// Roof and arms, `primaryContainer` of the light scheme.
  static const hug = Color(0xFFA8F2DB);

  /// Warm light in the window, the electricity accent of the dark scheme.
  static const warm = Color(0xFFFFBA4A);
}

/// The "roof hug" logo: a house outline whose walls curl inwards like arms
/// around a meter drum showing 017. The same drawing as the launcher icon
/// (android/.../ic_launcher_foreground.xml), on its 108-unit grid.
class AppLogo extends StatelessWidget {
  const new({this.size = 112, super.key});

  final double size;

  @override
  Widget build(BuildContext context) => Semantics(
    image: true,
    excludeSemantics: true,
    child: SizedBox.square(
      dimension: size,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: LogoColors.tile,
          borderRadius: BorderRadius.circular(size / 4),
        ),
        child: CustomPaint(
          painter: AppLogoPainter(unit: size / AppLogoPainter.tileUnits),
        ),
      ),
    ),
  );
}

/// Paints the logo artwork centered in its box, [unit] logical pixels per
/// grid unit.
///
/// [roll] turns every drum digit through a full revolution (0 and 1 show
/// 017), the last digits a little later. [glow] lights the window from
/// behind (0 is off).
class AppLogoPainter extends CustomPainter {
  const new({required this.unit, this.roll = 0, this.glow = 0});

  /// Grid units visible in the [AppLogo] tile: the launcher artwork without
  /// the adaptive icon's outer margin.
  static const tileUnits = 88.0;

  /// Logical pixels per unit of the Android 12 splash icon: 108 units drawn
  /// over its 240 dp canvas.
  static const double splashUnit = 240 / 108;

  final double unit;
  final double roll;
  final double glow;

  static const _digits = [0, 1, 7];

  @override
  void paint(Canvas canvas, Size size) {
    canvas
      ..save()
      ..translate(size.width / 2, size.height / 2)
      ..scale(unit)
      // Grid origin, so the coordinates below match the icon's XML.
      ..translate(-54, -54);

    if (glow > 0) {
      canvas.drawCircle(
        const Offset(54, 63.5),
        34,
        Paint()
          ..shader =
              RadialGradient(
                colors: [
                  LogoColors.warm.withValues(alpha: 0.75 * glow),
                  LogoColors.warm.withValues(alpha: 0),
                ],
              ).createShader(
                Rect.fromCircle(center: const Offset(54, 63.5), radius: 34),
              ),
      );
    }

    final hug = Path()
      ..moveTo(40, 82)
      ..quadraticBezierTo(27, 81, 27, 69)
      ..lineTo(27, 52)
      ..lineTo(54, 29)
      ..lineTo(81, 52)
      ..lineTo(81, 69)
      ..quadraticBezierTo(81, 81, 68, 82);
    canvas.drawPath(
      hug,
      Paint()
        ..color = LogoColors.hug
        ..style = PaintingStyle.stroke
        ..strokeWidth = 8.5
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );

    const drum = DrumColors.standard;
    canvas.drawRRect(
      RRect.fromLTRBR(37, 54.5, 71, 72.5, const Radius.circular(2.5)),
      Paint()..color = drum.body,
    );
    for (var i = 0; i < 3; i++) {
      final cell = Rect.fromLTWH(39.5 + i * 10.2, 57, 8.8, 13);
      canvas
        ..drawRRect(
          RRect.fromRectAndRadius(cell, const Radius.circular(1)),
          Paint()..color = i == 2 ? drum.fractionCell : drum.cell,
        )
        ..save()
        ..clipRect(cell);
      // Each digit starts a little after the one before, like a real drum.
      final local = ((roll - i * 0.1) / 0.8).clamp(0.0, 1.0);
      final position = _digits[i] + 10 * local;
      final whole = position.floor();
      final shift = position - whole;
      for (final (offset, value) in [(0, whole), (1, whole + 1)]) {
        _paintDigit(
          canvas,
          value % 10,
          Offset(
            cell.center.dx,
            cell.center.dy + (offset - shift) * cell.height,
          ),
        );
      }
      canvas.restore();
    }
    canvas.restore();
  }

  void _paintDigit(Canvas canvas, int value, Offset center) {
    final text = TextPainter(
      text: TextSpan(
        text: '$value',
        style: const TextStyle(
          fontFamily: AppFonts.ui,
          fontVariations: [FontVariation.weight(600)],
          fontSize: 10,
          height: 1,
          color: Color(0xFFFFFFFF),
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    text
      ..paint(canvas, center - Offset(text.width / 2, text.height / 2))
      ..dispose();
  }

  @override
  bool shouldRepaint(AppLogoPainter old) =>
      old.unit != unit || old.roll != roll || old.glow != glow;
}

/// Radius that covers a [size] box from any point inside it.
double coverRadius(Size size) =>
    math.sqrt(size.width * size.width + size.height * size.height);
