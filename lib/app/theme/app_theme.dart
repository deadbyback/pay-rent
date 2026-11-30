import 'package:material_ui/material_ui.dart';
import 'package:pay_rent/app/theme/app_text_styles.dart';
import 'package:pay_rent/app/theme/color_schemes.dart';
import 'package:pay_rent/app/theme/drum_colors.dart';
import 'package:pay_rent/app/theme/utility_colors.dart';
import 'package:pay_rent/core/motion/page_transitions.dart';

/// Light and dark themes from docs/DESIGN.md.
abstract final class AppTheme {
  static ThemeData get light =>
      _build(AppColorSchemes.light, UtilityColors.light);

  static ThemeData get dark => _build(AppColorSchemes.dark, UtilityColors.dark);

  static ThemeData _build(ColorScheme scheme, UtilityColors utilities) {
    final base = ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      fontFamily: AppFonts.ui,
    );
    return base.copyWith(
      textTheme: _withVariableWeights(base.textTheme),
      scaffoldBackgroundColor: scheme.surface,
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {TargetPlatform.android: AppPageTransitionsBuilder()},
      ),
      extensions: [utilities, DrumColors.standard, AppTextStyles.standard],
      cardTheme: const CardThemeData(
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(16)),
        ),
      ),
      inputDecorationTheme: const InputDecorationTheme(
        border: OutlineInputBorder(
          borderRadius: BorderRadius.all(Radius.circular(12)),
        ),
      ),
      chipTheme: const ChipThemeData(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(8)),
        ),
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(16)),
        ),
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
      ),
    );
  }

  /// Roboto Flex is a variable font: set the `wght` axis to match each
  /// style's weight, otherwise every style renders at the default weight.
  static TextTheme _withVariableWeights(TextTheme theme) {
    TextStyle? apply(TextStyle? style) {
      final weight = style?.fontWeight;
      if (style == null || weight == null) return style;
      return style.copyWith(fontVariations: AppFonts.weight(weight));
    }

    return theme.copyWith(
      displayLarge: apply(theme.displayLarge),
      displayMedium: apply(theme.displayMedium),
      displaySmall: apply(theme.displaySmall),
      headlineLarge: apply(theme.headlineLarge),
      headlineMedium: apply(theme.headlineMedium),
      headlineSmall: apply(theme.headlineSmall),
      titleLarge: apply(theme.titleLarge),
      titleMedium: apply(theme.titleMedium),
      titleSmall: apply(theme.titleSmall),
      bodyLarge: apply(theme.bodyLarge),
      bodyMedium: apply(theme.bodyMedium),
      bodySmall: apply(theme.bodySmall),
      labelLarge: apply(theme.labelLarge),
      labelMedium: apply(theme.labelMedium),
      labelSmall: apply(theme.labelSmall),
    );
  }
}

/// Shortcuts to the app's theme extensions.
extension AppThemeContext on BuildContext {
  UtilityColors get utilityColors => Theme.of(this).extension<UtilityColors>()!;

  DrumColors get drumColors => Theme.of(this).extension<DrumColors>()!;

  AppTextStyles get appTextStyles => Theme.of(this).extension<AppTextStyles>()!;
}
