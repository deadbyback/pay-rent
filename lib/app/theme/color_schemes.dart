import 'package:material_ui/material_ui.dart';

/// Explicit Material 3 color schemes of the "L" design (docs/DESIGN.md):
/// a neutral base, ink for actions and one mint accent for the plate that
/// matters most (the month total, what is left to pay).
///
/// Not generated with `ColorScheme.fromSeed`, so colors match the mockups
/// exactly. Dynamic color (Material You) is intentionally not used.
abstract final class AppColorSchemes {
  /// The accent plate, the same in both themes.
  static const accent = Color(0xFF9BE3C4);

  /// Warm light of a lit window: a meter read this month.
  static const windowLight = Color(0xFFFFBA4A);

  static const light = ColorScheme(
    brightness: Brightness.light,
    primary: Color(0xFF111111),
    onPrimary: Color(0xFFF1EFEA),
    primaryContainer: accent,
    onPrimaryContainer: Color(0xFF111111),
    secondary: Color(0xFF4A4945),
    onSecondary: Color(0xFFFFFFFF),
    secondaryContainer: Color(0xFFE4E1DA),
    onSecondaryContainer: Color(0xFF111111),
    tertiary: Color(0xFF8A5A00),
    onTertiary: Color(0xFFFFFFFF),
    tertiaryContainer: Color(0xFFFFE2B3),
    onTertiaryContainer: Color(0xFF2B1700),
    error: Color(0xFFB3261E),
    onError: Color(0xFFFFFFFF),
    errorContainer: Color(0xFFFFDAD6),
    onErrorContainer: Color(0xFF410002),
    surface: Color(0xFFF1EFEA),
    onSurface: Color(0xFF111111),
    onSurfaceVariant: Color(0xFF6A6964),
    outline: Color(0xFF9A9892),
    outlineVariant: Color(0xFFD9D6CF),
    surfaceContainerLowest: Color(0xFFFFFFFF),
    surfaceContainerLow: Color(0xFFFFFFFF),
    surfaceContainer: Color(0xFFF8F7F3),
    surfaceContainerHigh: Color(0xFFE9E6E0),
    surfaceContainerHighest: Color(0xFFE4E1DA),
    inverseSurface: Color(0xFF16191F),
    onInverseSurface: Color(0xFFF2F2EF),
    inversePrimary: accent,
    surfaceTint: Colors.transparent,
  );

  static const dark = ColorScheme(
    brightness: Brightness.dark,
    primary: Color(0xFFF2F2EF),
    onPrimary: Color(0xFF111111),
    primaryContainer: accent,
    onPrimaryContainer: Color(0xFF111111),
    secondary: Color(0xFFC4C4C0),
    onSecondary: Color(0xFF111111),
    secondaryContainer: Color(0xFF2A2B2F),
    onSecondaryContainer: Color(0xFFF2F2EF),
    tertiary: Color(0xFFFFBA4A),
    onTertiary: Color(0xFF2B1700),
    tertiaryContainer: Color(0xFF4A3410),
    onTertiaryContainer: Color(0xFFFFDDB0),
    error: Color(0xFFFFB4AB),
    onError: Color(0xFF690005),
    errorContainer: Color(0xFF93000A),
    onErrorContainer: Color(0xFFFFDAD6),
    surface: Color(0xFF0F1012),
    onSurface: Color(0xFFF2F2EF),
    onSurfaceVariant: Color(0xFF8D8E92),
    outline: Color(0xFF5E5F64),
    outlineVariant: Color(0xFF2E2F33),
    surfaceContainerLowest: Color(0xFF0A0A0B),
    surfaceContainerLow: Color(0xFF1B1C1F),
    surfaceContainer: Color(0xFF202125),
    surfaceContainerHigh: Color(0xFF2A2B2F),
    surfaceContainerHighest: Color(0xFF34353A),
    inverseSurface: Color(0xFFF6F5F1),
    onInverseSurface: Color(0xFF111111),
    inversePrimary: accent,
    surfaceTint: Colors.transparent,
  );
}
