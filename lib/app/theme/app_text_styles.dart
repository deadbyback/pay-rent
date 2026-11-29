import 'package:material_ui/material_ui.dart';

/// Font families bundled as assets, so the app works offline.
abstract final class AppFonts {
  static const ui = 'RobotoFlex';
  static const mono = 'RobotoMono';

  /// Both fonts are variable; the `wght` axis must follow [weight].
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
  });

  /// Month total: 40/48 w600.
  final TextStyle amountDisplay;

  /// Amounts in rows: 16/24 w500.
  final TextStyle amountRow;

  /// Digits on a meter drum: 20/28 mono w600.
  final TextStyle drumDigit;

  static const _tabular = [FontFeature.tabularFigures()];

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
      fontFamily: AppFonts.mono,
      fontSize: 20,
      height: 28 / 20,
      fontWeight: FontWeight.w600,
      fontVariations: AppFonts.weight(FontWeight.w600),
      fontFeatures: _tabular,
    ),
  );

  @override
  AppTextStyles copyWith({
    TextStyle? amountDisplay,
    TextStyle? amountRow,
    TextStyle? drumDigit,
  }) => AppTextStyles(
    amountDisplay: amountDisplay ?? this.amountDisplay,
    amountRow: amountRow ?? this.amountRow,
    drumDigit: drumDigit ?? this.drumDigit,
  );

  @override
  AppTextStyles lerp(AppTextStyles? other, double t) {
    if (other == null) return this;
    return AppTextStyles(
      amountDisplay: TextStyle.lerp(amountDisplay, other.amountDisplay, t)!,
      amountRow: TextStyle.lerp(amountRow, other.amountRow, t)!,
      drumDigit: TextStyle.lerp(drumDigit, other.drumDigit, t)!,
    );
  }
}
