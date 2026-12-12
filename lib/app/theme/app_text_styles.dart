import 'package:material_ui/material_ui.dart';

/// Font families bundled as assets, so the app works offline.
abstract final class AppFonts {
  static const ui = 'Rubik';

  /// The font is variable; the `wght` axis must follow [weight].
  static List<FontVariation> weight(FontWeight weight) => [
    FontVariation.weight(weight.value.toDouble()),
  ];
}

/// Text styles beyond the Material type scale.
@immutable
class AppTextStyles extends ThemeExtension<AppTextStyles> {
  const new({
    required this.amountDisplay,
    required this.amountRow,
    required this.drumDigit,
    required this.pageTitle,
  });

  /// Month total: 40/48 w600; big and thin, 48/52 w300, in the new design.
  final TextStyle amountDisplay;

  /// Amounts in rows: 16/24 w500.
  final TextStyle amountRow;

  /// Digits on a meter drum: 20/28 w600, tabular figures.
  final TextStyle drumDigit;

  /// The month name above the home plates: 40/44 w800, tight.
  final TextStyle pageTitle;

  static const _tabular = [FontFeature.tabularFigures()];

  /// The classic design.
  static final standard = AppTextStyles(
    amountDisplay: TextStyle(
      fontFamily: AppFonts.ui,
      fontSize: 40,
      height: 48 / 40,
      fontWeight: FontWeight.w600,
      fontVariations: AppFonts.weight(FontWeight.w600),
      fontFeatures: _tabular,
    ),
    amountRow: TextStyle(
      fontFamily: AppFonts.ui,
      fontSize: 16,
      height: 24 / 16,
      fontWeight: FontWeight.w500,
      fontVariations: AppFonts.weight(FontWeight.w500),
      fontFeatures: _tabular,
    ),
    drumDigit: TextStyle(
      fontFamily: AppFonts.ui,
      fontSize: 20,
      height: 28 / 20,
      fontWeight: FontWeight.w600,
      fontVariations: AppFonts.weight(FontWeight.w600),
      fontFeatures: _tabular,
    ),
    pageTitle: TextStyle(
      fontFamily: AppFonts.ui,
      fontSize: 40,
      height: 44 / 40,
      letterSpacing: -1.6,
      fontWeight: FontWeight.w800,
      fontVariations: AppFonts.weight(FontWeight.w800),
    ),
  );

  /// The new ("L") design: a big, thin month total.
  static final fresh = AppTextStyles(
    amountDisplay: TextStyle(
      fontFamily: AppFonts.ui,
      fontSize: 48,
      height: 52 / 48,
      letterSpacing: -1.5,
      fontWeight: FontWeight.w300,
      fontVariations: AppFonts.weight(FontWeight.w300),
      fontFeatures: _tabular,
    ),
    amountRow: TextStyle(
      fontFamily: AppFonts.ui,
      fontSize: 16,
      height: 24 / 16,
      fontWeight: FontWeight.w500,
      fontVariations: AppFonts.weight(FontWeight.w500),
      fontFeatures: _tabular,
    ),
    drumDigit: TextStyle(
      fontFamily: AppFonts.ui,
      fontSize: 20,
      height: 28 / 20,
      fontWeight: FontWeight.w600,
      fontVariations: AppFonts.weight(FontWeight.w600),
      fontFeatures: _tabular,
    ),
    pageTitle: TextStyle(
      fontFamily: AppFonts.ui,
      fontSize: 40,
      height: 44 / 40,
      letterSpacing: -1.6,
      fontWeight: FontWeight.w800,
      fontVariations: AppFonts.weight(FontWeight.w800),
    ),
  );

  /// The "Night" design, from the design system's type scale. Weights are
  /// Rubik's: it looks heavier than Roboto Flex at the same value.
  static final night = AppTextStyles(
    amountDisplay: TextStyle(
      fontFamily: AppFonts.ui,
      fontSize: 48,
      height: 50 / 48,
      letterSpacing: -1,
      fontWeight: FontWeight.w700,
      fontVariations: AppFonts.weight(FontWeight.w700),
      fontFeatures: _tabular,
    ),
    amountRow: TextStyle(
      fontFamily: AppFonts.ui,
      fontSize: 20,
      height: 24 / 20,
      fontWeight: FontWeight.w700,
      fontVariations: AppFonts.weight(FontWeight.w700),
      fontFeatures: _tabular,
    ),
    drumDigit: TextStyle(
      fontFamily: AppFonts.ui,
      fontSize: 20,
      height: 24 / 20,
      fontWeight: FontWeight.w500,
      fontVariations: AppFonts.weight(FontWeight.w500),
      fontFeatures: _tabular,
    ),
    pageTitle: TextStyle(
      fontFamily: AppFonts.ui,
      fontSize: 24,
      height: 28 / 24,
      fontWeight: FontWeight.w700,
      fontVariations: AppFonts.weight(FontWeight.w700),
    ),
  );

  @override
  AppTextStyles copyWith({
    TextStyle? amountDisplay,
    TextStyle? amountRow,
    TextStyle? drumDigit,
    TextStyle? pageTitle,
  }) => AppTextStyles(
    amountDisplay: amountDisplay ?? this.amountDisplay,
    amountRow: amountRow ?? this.amountRow,
    drumDigit: drumDigit ?? this.drumDigit,
    pageTitle: pageTitle ?? this.pageTitle,
  );

  @override
  AppTextStyles lerp(AppTextStyles? other, double t) {
    if (other == null) return this;
    return AppTextStyles(
      amountDisplay: TextStyle.lerp(amountDisplay, other.amountDisplay, t)!,
      amountRow: TextStyle.lerp(amountRow, other.amountRow, t)!,
      drumDigit: TextStyle.lerp(drumDigit, other.drumDigit, t)!,
      pageTitle: TextStyle.lerp(pageTitle, other.pageTitle, t)!,
    );
  }
}
