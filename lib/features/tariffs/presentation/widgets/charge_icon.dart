import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pay_rent/features/meters/domain/meter.dart';
import 'package:pay_rent/features/meters/domain/meter_type.dart';
import 'package:pay_rent/features/meters/presentation/widgets/utility_icon.dart';
import 'package:pay_rent/features/tariffs/domain/charge.dart';
import 'package:pay_rent/features/tariffs/domain/charge_presets.dart';

/// A charge's icon: its meter's utility icon, or a neutral one for fees
/// that are not metered (docs/DESIGN.md).
class ChargeIcon extends StatelessWidget {
  const new({required this.kind, this.meter, this.icon, super.key});

  /// The icon of a [preset].
  factory preset(ChargePreset preset, {Key? key}) => ChargeIcon(
    kind: preset.kind,
    meter: preset.meter,
    icon: switch (preset.type) {
      ChargePresetType.meter => null,
      ChargePresetType.rent => Symbols.key_rounded,
      ChargePresetType.heating => Symbols.heat_rounded,
      ChargePresetType.maintenance => Symbols.apartment_rounded,
      ChargePresetType.gasDistribution => Symbols.local_fire_department_rounded,
      ChargePresetType.garbage => Symbols.recycling_rounded,
      ChargePresetType.internet => Symbols.wifi_rounded,
    },
    key: key,
  );

  final ChargeKind kind;
  final Meter? meter;

  /// Overrides the icon of [kind].
  final IconData? icon;

  static const double size = 40;

  @override
  Widget build(BuildContext context) {
    if (meter case final meter?) return UtilityIcon(meter.type);
    // Billed by capacity is gas distribution in practice.
    if (kind == ChargeKind.perCapacity && icon == null) {
      return const UtilityIcon(MeterType.gas);
    }
    final colors = Theme.of(context).colorScheme;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: colors.surfaceContainerHighest,
        shape: BoxShape.circle,
      ),
      alignment: Alignment.center,
      child: Icon(
        icon ??
            switch (kind) {
              ChargeKind.perUnit => Symbols.speed_rounded,
              ChargeKind.perArea => Symbols.square_foot_rounded,
              ChargeKind.fixed => Symbols.event_repeat_rounded,
              ChargeKind.perPerson => Symbols.group_rounded,
              ChargeKind.perCapacity => Symbols.local_fire_department_rounded,
            },
        size: size * 0.6,
        color: colors.onSurfaceVariant,
      ),
    );
  }
}
