import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:pay_rent/app/theme/night_tokens.dart';
import 'package:pay_rent/core/widgets/night/app_mark.dart';

/// Brand colors of the logo. Fixed in every theme, like the launcher icon.
abstract final class LogoColors {
  /// Icon background: `bg` of the Brand theme.
  static const tile = Color(0xFF121017);

  /// The light that spreads into the app when the launch ends: the start of
  /// the plate gradient.
  static const warm = Color(0xFFFFA17A);
}

/// The mark of the app: two round brackets around a calligraphic equals
/// sign, on its tile. The same drawing as the launcher icon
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
          border: Border.all(color: NightTokens.brand.line),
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
/// [roll] turns the two brackets through one full revolution around the
/// center (0 and 1 show the resting mark).
class AppLogoPainter extends CustomPainter {
  const new({required this.unit, this.roll = 0});

  /// Grid units visible in the [AppLogo] tile: the launcher artwork without
  /// the adaptive icon's outer margin.
  static const tileUnits = 88.0;

  /// Logical pixels per unit of the Android 12 splash icon: 108 units drawn
  /// over its 240 dp canvas.
  static const double splashUnit = 240 / 108;

  final double unit;
  final double roll;

  @override
  void paint(Canvas canvas, Size size) {
    canvas
      ..save()
      ..translate(size.width / 2 - 54 * unit, size.height / 2 - 54 * unit)
      ..scale(unit)
      // The mark is drawn at 1.12 on the grid so it fills the adaptive icon.
      ..translate(54, 54)
      ..scale(1.12)
      ..translate(-54, -54);
    AppMarkPainter(turns: roll).paint(canvas, const Size.square(108));
    canvas.restore();
  }

  @override
  bool shouldRepaint(AppLogoPainter old) =>
      old.unit != unit || old.roll != roll;
}

/// Radius that covers a [size] box from any point inside it.
double coverRadius(Size size) =>
    math.sqrt(size.width * size.width + size.height * size.height);
