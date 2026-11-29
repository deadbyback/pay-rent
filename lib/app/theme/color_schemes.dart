import 'package:material_ui/material_ui.dart';

/// Explicit Material 3 color schemes from docs/DESIGN.md.
///
/// Not generated with `ColorScheme.fromSeed`, so colors match the mockups
/// exactly. Dynamic color (Material You) is intentionally not used.
abstract final class AppColorSchemes {
  static const light = ColorScheme(
    brightness: Brightness.light,
    primary: Color(0xFF1F6B5A),
    onPrimary: Color(0xFFFFFFFF),
    primaryContainer: Color(0xFFA8F2DB),
    onPrimaryContainer: Color(0xFF002019),
    secondary: Color(0xFF4B635B),
    onSecondary: Color(0xFFFFFFFF),
    secondaryContainer: Color(0xFFCDE8DE),
    onSecondaryContainer: Color(0xFF072019),
    tertiary: Color(0xFF3F6375),
    onTertiary: Color(0xFFFFFFFF),
    error: Color(0xFFBA1A1A),
    onError: Color(0xFFFFFFFF),
    errorContainer: Color(0xFFFFDAD6),
    onErrorContainer: Color(0xFF410002),
    surface: Color(0xFFF5FAF7),
    onSurface: Color(0xFF171D1A),
    onSurfaceVariant: Color(0xFF3F4945),
    outline: Color(0xFF6F7975),
    outlineVariant: Color(0xFFBFC9C3),
    surfaceContainerLowest: Color(0xFFFFFFFF),
    surfaceContainerLow: Color(0xFFEFF5F1),
    surfaceContainer: Color(0xFFE9EFEB),
    surfaceContainerHigh: Color(0xFFE3EAE6),
    surfaceContainerHighest: Color(0xFFDEE4E0),
  );

  static const dark = ColorScheme(
    brightness: Brightness.dark,
    primary: Color(0xFF8CD5BF),
    onPrimary: Color(0xFF00382E),
    primaryContainer: Color(0xFF005143),
    onPrimaryContainer: Color(0xFFA8F2DB),
    secondary: Color(0xFFB2CCC2),
    onSecondary: Color(0xFF1D352E),
    secondaryContainer: Color(0xFF334B44),
    onSecondaryContainer: Color(0xFFCDE8DE),
    tertiary: Color(0xFFA7CCE0),
    onTertiary: Color(0xFF0B3445),
    error: Color(0xFFFFB4AB),
    onError: Color(0xFF690005),
    errorContainer: Color(0xFF93000A),
    onErrorContainer: Color(0xFFFFDAD6),
    surface: Color(0xFF0F1513),
    onSurface: Color(0xFFDEE4E0),
    onSurfaceVariant: Color(0xFFBFC9C3),
    outline: Color(0xFF89938E),
    outlineVariant: Color(0xFF3F4945),
    surfaceContainerLowest: Color(0xFF0A0F0E),
    surfaceContainerLow: Color(0xFF171D1B),
    surfaceContainer: Color(0xFF1B211F),
    surfaceContainerHigh: Color(0xFF252B29),
    surfaceContainerHighest: Color(0xFF303634),
  );
}
