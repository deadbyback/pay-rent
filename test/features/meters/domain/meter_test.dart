import 'package:decimal/decimal.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pay_rent/features/meters/domain/meter.dart';
import 'package:pay_rent/features/meters/domain/meter_scheme.dart';
import 'package:pay_rent/features/meters/domain/meter_type.dart';

void main() {
  Meter meterWith(List<MeterSchemeChange> schemes) => Meter(
    id: 'm1',
    propertyId: 'p1',
    type: MeterType.electricity,
    unit: 'kWh',
    digits: 5,
    fractionDigits: 0,
    installedAt: DateTime.utc(2025),
    initialValue: Decimal.zero,
    schemes: schemes,
  );

  test('a meter without scheme history is single', () {
    final meter = meterWith(const []);

    expect(meter.schemeAt(DateTime.utc(2026)), MeterScheme.single);
    expect(meter.latestScheme, MeterScheme.single);
  });

  test('schemeAt follows the history, inclusive of the change day', () {
    final meter = meterWith([
      MeterSchemeChange(
        scheme: MeterScheme.single,
        validFrom: DateTime.utc(2025),
      ),
      MeterSchemeChange(
        scheme: MeterScheme.dayNight,
        validFrom: DateTime.utc(2026, 6),
      ),
    ]);

    expect(meter.schemeAt(DateTime.utc(2026, 5, 31)), MeterScheme.single);
    expect(meter.schemeAt(DateTime.utc(2026, 6)), MeterScheme.dayNight);
    expect(meter.latestScheme, MeterScheme.dayNight);
  });

  test('the first scheme also covers the time before it', () {
    final meter = meterWith([
      MeterSchemeChange(
        scheme: MeterScheme.dayNight,
        validFrom: DateTime.utc(2025, 3),
      ),
    ]);

    expect(meter.schemeAt(DateTime.utc(2025)), MeterScheme.dayNight);
  });

  test('only electricity supports zones', () {
    expect(
      [
        for (final type in MeterType.values)
          if (type.supportsZones) type,
      ],
      [MeterType.electricity],
    );
  });
}
