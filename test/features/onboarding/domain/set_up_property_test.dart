import 'package:decimal/decimal.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pay_rent/core/db/app_database.dart';
import 'package:pay_rent/features/meters/data/drift_meter_repository.dart';
import 'package:pay_rent/features/meters/domain/meter.dart';
import 'package:pay_rent/features/meters/domain/meter_scheme.dart';
import 'package:pay_rent/features/meters/domain/meter_type.dart';
import 'package:pay_rent/features/onboarding/domain/set_up_property.dart';
import 'package:pay_rent/features/properties/data/drift_property_repository.dart';
import 'package:pay_rent/features/properties/domain/property.dart';

import '../../../helpers/fakes.dart';
import '../../../helpers/test_database.dart';

void main() {
  late AppDatabase db;
  late DriftPropertyRepository properties;
  late DriftMeterRepository meters;
  late SetUpProperty setUpProperty;

  setUp(() {
    db = createTestDatabase();
    final ids = SequentialIdGenerator();
    final clock = FakeClock(testNow);
    properties = DriftPropertyRepository(db, ids, clock);
    meters = DriftMeterRepository(db, ids, clock);
    setUpProperty = SetUpProperty(
      properties,
      meters,
      DriftTransactionRunner(db),
    );
  });

  tearDown(() => db.close());

  MeterDraft draft(MeterType type, {MeterScheme? scheme}) =>
      MeterDraft.defaultsFor(
        propertyId: '',
        type: type,
        installedAt: DateTime.utc(2026, 11, 29),
        initialValue: Decimal.parse('100'),
      ).copyWith(scheme: scheme ?? MeterScheme.single);

  test('creates the property with its meters', () async {
    final property = await setUpProperty(
      const PropertyDraft(name: 'Flat', role: PropertyRole.tenant),
      [draft(MeterType.coldWater), draft(MeterType.electricity)],
    );

    final created = await meters.watchByProperty(property.id).first;
    expect(created.map((m) => m.type), [
      MeterType.coldWater,
      MeterType.electricity,
    ]);
    expect(await properties.watchAll().first, [property]);
  });

  test('saves nothing when a meter fails', () async {
    await expectLater(
      setUpProperty(const PropertyDraft(name: 'Flat', role: PropertyRole.own), [
        draft(MeterType.coldWater),
        draft(MeterType.gas, scheme: MeterScheme.dayNight),
      ]),
      throwsArgumentError,
    );

    expect(await properties.watchAll().first, isEmpty);
    expect(await db.select(db.meters).get(), isEmpty);
  });
}
