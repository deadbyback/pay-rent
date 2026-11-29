import 'package:material_ui/material_ui.dart';

/// Colors of one utility (cold water, gas, ...).
///
/// [accent] is for icons, chart lines and thin indicators only. Text on
/// [container] uses [onContainer].
@immutable
class UtilityPalette {
  const new({
    required this.accent,
    required this.container,
    required this.onContainer,
  });

  factory lerp(UtilityPalette a, UtilityPalette b, double t) => UtilityPalette(
    accent: Color.lerp(a.accent, b.accent, t)!,
    container: Color.lerp(a.container, b.container, t)!,
    onContainer: Color.lerp(a.onContainer, b.onContainer, t)!,
  );

  final Color accent;
  final Color container;
  final Color onContainer;
}

/// Per-utility colors, used everywhere a utility appears: lists, charts,
/// PDF.
@immutable
class UtilityColors extends ThemeExtension<UtilityColors> {
  const new({
    required this.coldWater,
    required this.hotWater,
    required this.electricity,
    required this.gas,
    required this.heating,
  });

  final UtilityPalette coldWater;
  final UtilityPalette hotWater;
  final UtilityPalette electricity;
  final UtilityPalette gas;
  final UtilityPalette heating;

  static const light = UtilityColors(
    coldWater: UtilityPalette(
      accent: Color(0xFF1F6FD1),
      container: Color(0xFFD7E6FF),
      onContainer: Color(0xFF001B3E),
    ),
    hotWater: UtilityPalette(
      accent: Color(0xFFC4314B),
      container: Color(0xFFFFD9DC),
      onContainer: Color(0xFF40000F),
    ),
    electricity: UtilityPalette(
      accent: Color(0xFF8A5A00),
      container: Color(0xFFFFDDB0),
      onContainer: Color(0xFF2B1700),
    ),
    gas: UtilityPalette(
      accent: Color(0xFF6750A4),
      container: Color(0xFFE9DDFF),
      onContainer: Color(0xFF22005D),
    ),
    heating: UtilityPalette(
      accent: Color(0xFFA23F16),
      container: Color(0xFFFFDBCD),
      onContainer: Color(0xFF380D00),
    ),
  );

  static const dark = UtilityColors(
    coldWater: UtilityPalette(
      accent: Color(0xFFA8C8FF),
      container: Color(0xFF00458F),
      onContainer: Color(0xFFD7E6FF),
    ),
    hotWater: UtilityPalette(
      accent: Color(0xFFFFB2B9),
      container: Color(0xFF8E1530),
      onContainer: Color(0xFFFFD9DC),
    ),
    electricity: UtilityPalette(
      accent: Color(0xFFFFBA4A),
      container: Color(0xFF643F00),
      onContainer: Color(0xFFFFDDB0),
    ),
    gas: UtilityPalette(
      accent: Color(0xFFCFBCFF),
      container: Color(0xFF4F378A),
      onContainer: Color(0xFFE9DDFF),
    ),
    heating: UtilityPalette(
      accent: Color(0xFFFFB596),
      container: Color(0xFF7F2B00),
      onContainer: Color(0xFFFFDBCD),
    ),
  );

  @override
  UtilityColors copyWith({
    UtilityPalette? coldWater,
    UtilityPalette? hotWater,
    UtilityPalette? electricity,
    UtilityPalette? gas,
    UtilityPalette? heating,
  }) => UtilityColors(
    coldWater: coldWater ?? this.coldWater,
    hotWater: hotWater ?? this.hotWater,
    electricity: electricity ?? this.electricity,
    gas: gas ?? this.gas,
    heating: heating ?? this.heating,
  );

  @override
  UtilityColors lerp(UtilityColors? other, double t) {
    if (other == null) return this;
    return UtilityColors(
      coldWater: UtilityPalette.lerp(coldWater, other.coldWater, t),
      hotWater: UtilityPalette.lerp(hotWater, other.hotWater, t),
      electricity: UtilityPalette.lerp(electricity, other.electricity, t),
      gas: UtilityPalette.lerp(gas, other.gas, t),
      heating: UtilityPalette.lerp(heating, other.heating, t),
    );
  }
}
