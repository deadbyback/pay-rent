import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pay_rent/app/theme/utility_colors.dart';
import 'package:pay_rent/features/meters/domain/meter_type.dart';

/// Icon and colors of each meter type, from docs/DESIGN.md.
extension MeterTypeStyle on MeterType {
  IconData get icon => switch (this) {
    MeterType.coldWater => Symbols.water_drop_rounded,
    MeterType.hotWater => Symbols.water_drop_rounded,
    MeterType.electricity => Symbols.bolt_rounded,
    MeterType.gas => Symbols.local_fire_department_rounded,
    MeterType.heat => Symbols.heat_rounded,
  };

  /// Hot water uses the filled icon so it differs from cold water not only
  /// by color.
  bool get iconFilled => this == MeterType.hotWater;

  UtilityPalette palette(UtilityColors colors) => switch (this) {
    MeterType.coldWater => colors.coldWater,
    MeterType.hotWater => colors.hotWater,
    MeterType.electricity => colors.electricity,
    MeterType.gas => colors.gas,
    MeterType.heat => colors.heating,
  };
}
