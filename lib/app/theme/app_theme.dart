import 'package:material_ui/material_ui.dart';
import 'package:pay_rent/app/theme/app_design.dart';
import 'package:pay_rent/app/theme/app_text_styles.dart';
import 'package:pay_rent/app/theme/color_schemes.dart';
import 'package:pay_rent/app/theme/drum_colors.dart';
import 'package:pay_rent/app/theme/night_tokens.dart';
import 'package:pay_rent/app/theme/utility_colors.dart';
import 'package:pay_rent/core/motion/page_transitions.dart';

/// Light and dark themes from docs/DESIGN.md: the classic design, and the
/// new ("L") design that the design test compares it with.
abstract final class AppTheme {
  static ThemeData get light =>
      _build(AppColorSchemes.light, UtilityColors.light);

  static ThemeData get dark => _build(AppColorSchemes.dark, UtilityColors.dark);

  static ThemeData get freshLight =>
      _buildFresh(AppColorSchemes.freshLight, UtilityColors.light);

  static ThemeData get freshDark =>
      _buildFresh(AppColorSchemes.freshDark, UtilityColors.dark);

  /// The "Night" design: dark only, one palette per role. Component themes
  /// are added with the components that use them.
  static ThemeData night(NightTokens tokens) {
    final scheme = tokens.colorScheme;
    final base = ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      fontFamily: AppFonts.ui,
    );
    return base.copyWith(
      textTheme: _nightTextTheme(base.textTheme),
      scaffoldBackgroundColor: tokens.bg,
      canvasColor: tokens.bg,
      dividerColor: tokens.line,
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {TargetPlatform.android: AppPageTransitionsBuilder()},
      ),
      // Fields of the shared forms look like NightField: a box on
      // surfaceHigh with a strong 1 px border, 2 px plate color on focus
      // and 2 px danger on an error.
      inputDecorationTheme: _nightInputs(tokens),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: tokens.surfaceHigh,
        foregroundColor: NightTokens.text,
        elevation: 0,
        focusElevation: 0,
        hoverElevation: 0,
        highlightElevation: 0,
        shape: StadiumBorder(side: BorderSide(color: tokens.borderStrong)),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: tokens.surfaceHigh,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: tokens.surfaceHigh,
        surfaceTintColor: Colors.transparent,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
      ),
      extensions: [
        tokens,
        tokens.utilityColors,
        NightTokens.drum,
        AppTextStyles.night,
        AppDesign.freshDesign,
      ],
    );
  }

  static InputDecorationTheme _nightInputs(NightTokens tokens) {
    OutlineInputBorder border(Color color, double width) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(16),
      borderSide: BorderSide(color: color, width: width),
    );
    return InputDecorationTheme(
      filled: true,
      fillColor: tokens.surfaceHigh,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      border: border(tokens.borderStrong, 1),
      enabledBorder: border(tokens.borderStrong, 1),
      focusedBorder: border(tokens.plateFrom, 2),
      errorBorder: border(tokens.danger, 2),
      focusedErrorBorder: border(tokens.danger, 2),
      disabledBorder: border(tokens.line, 1),
      labelStyle: const TextStyle(color: NightTokens.textMuted),
      floatingLabelStyle: TextStyle(color: tokens.plateFrom),
      helperStyle: const TextStyle(color: NightTokens.textMuted),
      errorStyle: TextStyle(color: tokens.danger),
    );
  }

  /// The design system's type scale on the Material slots (size / line /
  /// weight): headlineSmall = title-screen 24/28/700, titleLarge =
  /// title-bar 18/24/600, titleMedium = title 15/20/600, titleSmall =
  /// row-title 14/20/600, bodyLarge and bodyMedium = body 14/20/400,
  /// bodySmall = caption 12/16/400, labelLarge = button 15/20/700,
  /// labelMedium and labelSmall = caption-strong 12/16/600. Nothing below 12.
  static TextTheme _nightTextTheme(TextTheme theme) {
    TextStyle? style(
      TextStyle? base,
      double size,
      double line,
      FontWeight weight,
    ) => base?.copyWith(
      fontSize: size,
      height: line / size,
      letterSpacing: 0,
      fontWeight: weight,
      fontVariations: AppFonts.weight(weight),
    );

    return theme.copyWith(
      headlineSmall: style(theme.headlineSmall, 24, 28, FontWeight.w700),
      titleLarge: style(theme.titleLarge, 18, 24, FontWeight.w600),
      titleMedium: style(theme.titleMedium, 15, 20, FontWeight.w600),
      titleSmall: style(theme.titleSmall, 14, 20, FontWeight.w600),
      bodyLarge: style(theme.bodyLarge, 14, 20, FontWeight.w400),
      bodyMedium: style(theme.bodyMedium, 14, 20, FontWeight.w400),
      bodySmall: style(theme.bodySmall, 12, 16, FontWeight.w400),
      labelLarge: style(theme.labelLarge, 15, 20, FontWeight.w700),
      labelMedium: style(theme.labelMedium, 12, 16, FontWeight.w600),
      labelSmall: style(theme.labelSmall, 12, 16, FontWeight.w600),
    );
  }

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
      extensions: [
        utilities,
        DrumColors.standard,
        AppTextStyles.standard,
        AppDesign.classic,
      ],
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

  static ThemeData _buildFresh(ColorScheme scheme, UtilityColors utilities) {
    final base = ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      fontFamily: AppFonts.ui,
    );
    final dark = scheme.brightness == Brightness.dark;
    final textTheme = _withVariableWeights(base.textTheme);
    const pill = StadiumBorder();
    const plate = RoundedRectangleBorder(
      borderRadius: BorderRadius.all(Radius.circular(24)),
    );
    const buttonSize = Size(64, 52);
    // Complete styles (inherit: false), as Theme.of hands out once it adds
    // the typography's geometry: the theme can then switch from or to the
    // classic design while a button animates its text style.
    final geometry = Typography.material2021().englishLike;
    TextStyle solid(TextStyle? size, TextStyle? style) => size!.merge(style);
    final buttonText = solid(geometry.labelLarge, textTheme.labelLarge)
        .copyWith(
          fontSize: 15,
          fontWeight: FontWeight.w700,
          fontVariations: AppFonts.weight(FontWeight.w700),
        );
    return base.copyWith(
      textTheme: textTheme,
      scaffoldBackgroundColor: scheme.surface,
      canvasColor: scheme.surface,
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {TargetPlatform.android: AppPageTransitionsBuilder()},
      ),
      extensions: [
        utilities,
        DrumColors.standard,
        AppTextStyles.fresh,
        AppDesign.freshDesign,
      ],
      // Big, heavy titles on the bare background, no tint when scrolled.
      appBarTheme: AppBarTheme(
        backgroundColor: scheme.surface,
        foregroundColor: scheme.onSurface,
        surfaceTintColor: Colors.transparent,
        scrolledUnderElevation: 0,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: solid(geometry.titleLarge, textTheme.titleLarge)
            .copyWith(
              color: scheme.onSurface,
              fontSize: 24,
              letterSpacing: -0.5,
              fontWeight: FontWeight.w800,
              fontVariations: AppFonts.weight(FontWeight.w800),
            ),
      ),
      // Plates: white on the warm base (light), graphite on black (dark),
      // no outlines.
      cardTheme: CardThemeData(
        elevation: 0,
        margin: EdgeInsets.zero,
        color: scheme.surfaceContainerLow,
        surfaceTintColor: Colors.transparent,
        shape: plate,
      ),
      listTileTheme: const ListTileThemeData(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(20)),
        ),
      ),
      dividerTheme: DividerThemeData(color: scheme.outlineVariant, space: 1),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          shape: pill,
          minimumSize: buttonSize,
          padding: const EdgeInsets.symmetric(horizontal: 24),
          textStyle: buttonText,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          shape: pill,
          minimumSize: buttonSize,
          padding: const EdgeInsets.symmetric(horizontal: 24),
          side: BorderSide(color: scheme.outlineVariant, width: 1.5),
          textStyle: buttonText,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          shape: pill,
          minimumSize: buttonSize,
          elevation: 0,
          textStyle: buttonText,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          shape: pill,
          textStyle: buttonText.copyWith(fontSize: 14),
        ),
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: SegmentedButton.styleFrom(
          selectedBackgroundColor: scheme.primary,
          selectedForegroundColor: scheme.onPrimary,
          side: BorderSide(color: scheme.outlineVariant),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: scheme.surfaceContainerLow,
        border: const OutlineInputBorder(
          borderRadius: BorderRadius.all(Radius.circular(18)),
          borderSide: BorderSide.none,
        ),
        enabledBorder: const OutlineInputBorder(
          borderRadius: BorderRadius.all(Radius.circular(18)),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: const BorderRadius.all(Radius.circular(18)),
          borderSide: BorderSide(color: scheme.onSurface, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: const BorderRadius.all(Radius.circular(18)),
          borderSide: BorderSide(color: scheme.error, width: 1.5),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: const BorderRadius.all(Radius.circular(18)),
          borderSide: BorderSide(color: scheme.error, width: 2),
        ),
      ),
      chipTheme: ChipThemeData(
        shape: pill,
        side: BorderSide.none,
        backgroundColor: scheme.surfaceContainerHigh,
        selectedColor: scheme.primary,
        checkmarkColor: scheme.onPrimary,
        secondaryLabelStyle: solid(
          geometry.labelLarge,
          textTheme.labelLarge,
        ).copyWith(color: scheme.onPrimary),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        shape: pill,
        elevation: 0,
        focusElevation: 0,
        hoverElevation: 0,
        highlightElevation: 0,
        backgroundColor: scheme.primary,
        foregroundColor: scheme.onPrimary,
        extendedTextStyle: buttonText,
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: scheme.surface,
        surfaceTintColor: Colors.transparent,
        showDragHandle: true,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: dark ? scheme.surfaceContainerLow : scheme.surface,
        surfaceTintColor: Colors.transparent,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(32)),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: scheme.inverseSurface,
        contentTextStyle: solid(
          geometry.bodyMedium,
          textTheme.bodyMedium,
        ).copyWith(color: scheme.onInverseSurface),
        actionTextColor: AppColorSchemes.accent,
        shape: pill,
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: scheme.onSurface,
        linearTrackColor: scheme.surfaceContainerHigh,
        circularTrackColor: Colors.transparent,
      ),
      switchTheme: SwitchThemeData(
        trackColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? AppColorSchemes.accent
              : scheme.surfaceContainerHigh,
        ),
        thumbColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? const Color(0xFF111111)
              : scheme.outline,
        ),
        trackOutlineColor: const WidgetStatePropertyAll(Colors.transparent),
      ),
      popupMenuTheme: PopupMenuThemeData(
        color: scheme.surfaceContainerLow,
        surfaceTintColor: Colors.transparent,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(20)),
        ),
      ),
      datePickerTheme: DatePickerThemeData(
        backgroundColor: dark ? scheme.surfaceContainerLow : scheme.surface,
        surfaceTintColor: Colors.transparent,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(32)),
        ),
      ),
    );
  }

  /// Rubik is a variable font: set the `wght` axis to match each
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

  /// Tokens of the "Night" design; only in a theme from [AppTheme.night].
  NightTokens get night => Theme.of(this).extension<NightTokens>()!;

  /// Whether the theme is "Night", for shared screens that dress it with
  /// its own components.
  bool get isNight => Theme.of(this).extension<NightTokens>() != null;
}
