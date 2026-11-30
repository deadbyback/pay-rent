import 'package:material_ui/material_ui.dart';

/// Durations and curves from Material 3 motion, kept short so the app
/// stays responsive on mid-range phones (docs/DESIGN.md, Motion).
abstract final class Motion {
  /// Chips, colors, small state changes.
  static const short = Duration(milliseconds: 150);

  /// Content fading in, list items, switchers.
  static const medium = Duration(milliseconds: 250);

  /// Screen transitions and drum digits rolling.
  static const long = Duration(milliseconds: 350);

  /// Progress bars and counting amounts.
  static const extraLong = Duration(milliseconds: 600);

  /// Elements entering the screen.
  static const Curve emphasizedDecelerate = Cubic(0.05, 0.7, 0.1, 1);

  /// Elements leaving the screen.
  static const Curve emphasizedAccelerate = Cubic(0.3, 0, 0.8, 0.15);

  /// Elements that stay on screen and change.
  static const Curve standard = Cubic(0.2, 0, 0, 1);

  /// Whether the system asks to remove animations (Android: Settings ›
  /// Accessibility › Remove animations).
  static bool reduced(BuildContext context) =>
      MediaQuery.maybeDisableAnimationsOf(context) ?? false;

  /// [duration], or zero when animations are turned off in the system.
  static Duration of(BuildContext context, Duration duration) =>
      reduced(context) ? Duration.zero : duration;
}
