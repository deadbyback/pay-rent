import 'package:decimal/decimal.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pay_rent/features/meters/domain/meter.dart';
import 'package:pay_rent/features/meters/domain/meter_scheme.dart';
import 'package:pay_rent/features/meters/domain/meter_type.dart';
import 'package:pay_rent/features/tariffs/domain/active_months.dart';
import 'package:pay_rent/features/tariffs/domain/charge.dart';
import 'package:pay_rent/features/tariffs/domain/charge_presets.dart';

void main() {
  final today = DateTime.utc(2026, 11, 29);

  Meter meter(
    String id,
    MeterType type, {
    MeterScheme scheme = MeterScheme.single,
    String? replacedBy,
  }) => Meter(
    id: id,
    propertyId: 'p1',
    type: type,
    unit: type.unit,
    digits: type.digits,
    fractionDigits: type.fractionDigits,
    installedAt: DateTime.utc(2026),
    initialValue: Decimal.zero,
    replacedById: replacedBy,
    schemes: [MeterSchemeChange(scheme: scheme, validFrom: DateTime.utc(2026))],
  );

  Charge charge(ChargeKind kind, {String? meterId, TariffZone? zone}) => Charge(
    id: 'c-${kind.name}-$meterId-$zone',
    propertyId: 'p1',
    kind: kind,
    title: 'x',
    meterId: meterId,
    zone: zone ?? TariffZone.any,
  );

  final water = meter('w', MeterType.coldWater);
  final power = meter('e', MeterType.electricity, scheme: MeterScheme.dayNight);
  final old = meter('old', MeterType.gas, replacedBy: 'w');

  test('offers each meter in service, by zone, and the usual fees', () {
    final presets = chargePresets(
      meters: [water, power, old],
      existing: const [],
      today: today,
    );
    expect(presets.map((p) => p.id), [
      'meter:w:any',
      'meter:e:day',
      'meter:e:night',
      'rent',
      'gasDistribution',
      'internet',
      'heating',
      'maintenance',
      'garbage',
    ]);
    final heating = presets.firstWhere(
      (p) => p.type == ChargePresetType.heating,
    );
    expect(heating.kind, ChargeKind.perArea);
    expect(heating.activeMonths, ActiveMonths.heatingSeason);
  });

  test('leaves out what existing charges already cover', () {
    final presets = chargePresets(
      meters: [water, power],
      existing: [
        charge(ChargeKind.perUnit, meterId: 'w'),
        charge(ChargeKind.perUnit, meterId: 'e', zone: TariffZone.night),
        charge(ChargeKind.fixed),
        charge(ChargeKind.perPerson),
      ],
      today: today,
    );
    expect(presets.map((p) => p.id), ['meter:e:day', 'heating', 'maintenance']);
  });

  test('a both-zones charge covers a day/night meter', () {
    final presets = chargePresets(
      meters: [power],
      existing: [charge(ChargeKind.perUnit, meterId: 'e')],
      today: today,
    );
    expect(presets.where((p) => p.type == ChargePresetType.meter), isEmpty);
  });
}
