import 'package:material_ui/material_ui.dart';
import 'package:pay_rent/app/theme/drum_colors.dart';
import 'package:pay_rent/app/theme/utility_colors.dart';

/// Colors of the "Night" design: one dark theme per role, from the design
/// system's `tokens.json`. Three palettes share the neutral text colors:
/// [zakat] for the tenant, [ice] for the landlord, [brand] for the app
/// icon, the shared receipt and the store.
///
/// Status colors mean one thing each ([plus] done, [due] needs attention,
/// [danger] overdue or wrong) and always come with a word or an icon. The
/// plate gradient and [plateFrom] are never a status.
@immutable
class NightTokens extends ThemeExtension<NightTokens> {
  const new({
    required this.bg,
    required this.surface,
    required this.surfaceHigh,
    required this.line,
    required this.borderStrong,
    required this.plateFrom,
    required this.plateTo,
    required this.onPlate,
    required this.plus,
    required this.due,
    required this.danger,
    required this.cold,
    required this.hot,
    required this.electricity,
    required this.gas,
    required this.heating,
  });

  /// App background.
  final Color bg;

  /// Cards, grouped rows, the bottom bar.
  final Color surface;

  /// Icon boxes, secondary buttons, input wells.
  final Color surfaceHigh;

  /// Decorative 1 px border of cards and rows. Never on a control.
  final Color line;

  /// 1 px border of every control (3:1 or more on [surface] and [bg]).
  final Color borderStrong;

  /// Start (top left) of the total plate gradient, also the accent of a
  /// selected state, progress and the focus ring.
  final Color plateFrom;

  /// End (bottom right) of the total plate gradient.
  final Color plateTo;

  /// Text and icons on the plate and on gradient buttons.
  final Color onPlate;

  /// Done and confirmed.
  final Color plus;

  /// Needs attention soon: due date, anomaly, estimate.
  final Color due;

  /// Overdue, field error, "lower than previous".
  final Color danger;

  final Color cold;
  final Color hot;
  final Color electricity;
  final Color gas;
  final Color heating;

  /// Primary text on [bg] and [surface].
  static const text = Color(0xFFF3F3F7);

  /// Captions, units, secondary lines.
  static const textMuted = Color(0xFF9A9CAB);

  /// The total plate: `linear-gradient(135deg, plateFrom, plateTo)`.
  LinearGradient get plateGradient => LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [plateFrom, plateTo],
  );

  /// Utility colors for [UtilityColors]: the accent is the token, the icon
  /// box is [surfaceHigh] and text on it is [text].
  UtilityColors get utilityColors {
    UtilityPalette palette(Color accent) => UtilityPalette(
      accent: accent,
      container: surfaceHigh,
      onContainer: text,
    );
    return UtilityColors(
      coldWater: palette(cold),
      hotWater: palette(hot),
      electricity: palette(electricity),
      gas: palette(gas),
      heating: palette(heating),
    );
  }

  /// The meter drum imitates hardware and is the same in every palette.
  static const drum = DrumColors(
    body: Color(0xFF0F1115),
    cell: Color(0xFF2A2F38),
    digit: Color(0xFFFFFFFF),
    fraction: Color(0xFF8E2F2A),
    fractionCell: Color(0xFFB5342D),
  );

  /// Закат (tenant).
  static const zakat = NightTokens(
    bg: Color(0xFF130F14),
    surface: Color(0xFF1F1A22),
    surfaceHigh: Color(0xFF2A242E),
    line: Color(0xFF373039),
    borderStrong: Color(0xFF6E6678),
    plateFrom: Color(0xFFFFA17A),
    plateTo: Color(0xFFF0507E),
    onPlate: Color(0xFF330A18),
    plus: Color(0xFF7BE3B5),
    due: Color(0xFFFFB26B),
    danger: Color(0xFFFF5D73),
    cold: Color(0xFF7FB4FF),
    hot: Color(0xFFFF8A6B),
    electricity: Color(0xFFFFD166),
    gas: Color(0xFFC4A6FF),
    heating: Color(0xFFE8BFA3),
  );

  /// Лёд (landlord).
  static const ice = NightTokens(
    bg: Color(0xFF0B1016),
    surface: Color(0xFF151C25),
    surfaceHigh: Color(0xFF1F2833),
    line: Color(0xFF2A3441),
    borderStrong: Color(0xFF5A6B86),
    plateFrom: Color(0xFF6FE3F0),
    plateTo: Color(0xFF5B8CFF),
    onPlate: Color(0xFF06214A),
    plus: Color(0xFF61E2A8),
    due: Color(0xFFFFC857),
    danger: Color(0xFFFF5D73),
    cold: Color(0xFFA4C8FF),
    hot: Color(0xFFFF7A8A),
    electricity: Color(0xFFFFD166),
    gas: Color(0xFFD0A8FF),
    heating: Color(0xFFFF9E6B),
  );

  /// Brand (icon, receipt, store).
  static const brand = NightTokens(
    bg: Color(0xFF121017),
    surface: Color(0xFF1C1A24),
    surfaceHigh: Color(0xFF27242F),
    line: Color(0xFF342F3C),
    borderStrong: Color(0xFF6E6678),
    plateFrom: Color(0xFFFFA17A),
    plateTo: Color(0xFFA58CFF),
    onPlate: Color(0xFF1E0F2E),
    plus: Color(0xFF7BE3B5),
    due: Color(0xFFFFC06B),
    danger: Color(0xFFFF5D73),
    cold: Color(0xFF7FB4FF),
    hot: Color(0xFFFF8A6B),
    electricity: Color(0xFFFFD166),
    gas: Color(0xFFC4A6FF),
    heating: Color(0xFFE8BFA3),
  );

  /// A Material color scheme for stock widgets, mapped from the tokens.
  ColorScheme get colorScheme => ColorScheme(
    brightness: Brightness.dark,
    primary: plateFrom,
    onPrimary: onPlate,
    primaryContainer: surfaceHigh,
    onPrimaryContainer: text,
    secondary: textMuted,
    onSecondary: bg,
    secondaryContainer: surfaceHigh,
    onSecondaryContainer: text,
    tertiary: due,
    onTertiary: onPlate,
    error: danger,
    onError: bg,
    surface: bg,
    onSurface: text,
    onSurfaceVariant: textMuted,
    outline: borderStrong,
    outlineVariant: line,
    surfaceContainerLowest: bg,
    surfaceContainerLow: surface,
    surfaceContainer: surface,
    surfaceContainerHigh: surfaceHigh,
    surfaceContainerHighest: surfaceHigh,
    inverseSurface: text,
    onInverseSurface: bg,
    inversePrimary: plateTo,
    surfaceTint: Colors.transparent,
  );

  @override
  NightTokens copyWith({
    Color? bg,
    Color? surface,
    Color? surfaceHigh,
    Color? line,
    Color? borderStrong,
    Color? plateFrom,
    Color? plateTo,
    Color? onPlate,
    Color? plus,
    Color? due,
    Color? danger,
    Color? cold,
    Color? hot,
    Color? electricity,
    Color? gas,
    Color? heating,
  }) => NightTokens(
    bg: bg ?? this.bg,
    surface: surface ?? this.surface,
    surfaceHigh: surfaceHigh ?? this.surfaceHigh,
    line: line ?? this.line,
    borderStrong: borderStrong ?? this.borderStrong,
    plateFrom: plateFrom ?? this.plateFrom,
    plateTo: plateTo ?? this.plateTo,
    onPlate: onPlate ?? this.onPlate,
    plus: plus ?? this.plus,
    due: due ?? this.due,
    danger: danger ?? this.danger,
    cold: cold ?? this.cold,
    hot: hot ?? this.hot,
    electricity: electricity ?? this.electricity,
    gas: gas ?? this.gas,
    heating: heating ?? this.heating,
  );

  @override
  NightTokens lerp(NightTokens? other, double t) {
    if (other == null) return this;
    Color mix(Color a, Color b) => Color.lerp(a, b, t)!;
    return NightTokens(
      bg: mix(bg, other.bg),
      surface: mix(surface, other.surface),
      surfaceHigh: mix(surfaceHigh, other.surfaceHigh),
      line: mix(line, other.line),
      borderStrong: mix(borderStrong, other.borderStrong),
      plateFrom: mix(plateFrom, other.plateFrom),
      plateTo: mix(plateTo, other.plateTo),
      onPlate: mix(onPlate, other.onPlate),
      plus: mix(plus, other.plus),
      due: mix(due, other.due),
      danger: mix(danger, other.danger),
      cold: mix(cold, other.cold),
      hot: mix(hot, other.hot),
      electricity: mix(electricity, other.electricity),
      gas: mix(gas, other.gas),
      heating: mix(heating, other.heating),
    );
  }
}
