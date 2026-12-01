import 'dart:io';

import 'package:decimal/decimal.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pay_rent/core/db/app_database.dart';
import 'package:pay_rent/features/meters/data/drift_meter_repository.dart';
import 'package:pay_rent/features/meters/domain/meter.dart';
import 'package:pay_rent/features/meters/domain/meter_scheme.dart';
import 'package:pay_rent/features/meters/domain/meter_type.dart';
import 'package:pay_rent/features/properties/data/drift_property_repository.dart';
import 'package:pay_rent/features/properties/domain/property.dart';
import 'package:pay_rent/features/properties/domain/ua_region.dart';
import 'package:pay_rent/features/suppliers/domain/meter_supplier.dart';
import 'package:pay_rent/features/suppliers/domain/submission_window.dart';
import 'package:pay_rent/features/tariffs/data/drift_charge_repository.dart';
import 'package:pay_rent/features/tariffs/data/tariff_catalog.dart';
import 'package:pay_rent/features/tariffs/domain/charge.dart';

import '../../../helpers/fakes.dart';
import '../../../helpers/interactions.dart';
import '../../../helpers/pump_app.dart';
import '../../../helpers/test_database.dart';

void main() {
  late AppDatabase db;
  late SequentialIdGenerator ids;
  late FakeClock clock;
  late Property property;

  setUp(() async {
    db = createTestDatabase();
    ids = SequentialIdGenerator();
    clock = FakeClock(testNow);
    property = await DriftPropertyRepository(db, ids, clock).create(
      PropertyDraft(
        name: 'Flat',
        role: PropertyRole.tenant,
        areaM2: Decimal.parse('54.3'),
      ),
    );
  });

  tearDown(() => db.close());

  DriftChargeRepository charges() => DriftChargeRepository(db, ids, clock);

  Future<Meter> addMeter(MeterType type, {MeterScheme? scheme}) =>
      DriftMeterRepository(db, ids, clock).create(
        MeterDraft.defaultsFor(
          propertyId: property.id,
          type: type,
          installedAt: DateTime.utc(2026, 8),
        ).copyWith(scheme: scheme ?? MeterScheme.single),
      );

  Future<List<Charge>> saved() async {
    final rows = await db.select(db.charges).get();
    return [
      for (final row in rows)
        if (row.deletedAt == null) (await charges().findById(row.id))!,
    ];
  }

  final bundled = TariffCatalog.parse(
    File(TariffCatalog.assetPath).readAsStringSync(),
  );

  Future<void> openTariffs(
    WidgetTester tester, {
    TariffCatalog tariffs = TariffCatalog.empty,
  }) async {
    await tester.pumpApp(database: db, tariffs: tariffs);
    await tester.tapAndSettle(find.text('More'));
    await tester.tapKey('settings.tariffs');
  }

  testWidgets('adds a charge from a meter suggestion', (tester) async {
    final meter = await addMeter(MeterType.electricity);
    await openTariffs(tester);
    expect(find.text('No charges yet'), findsOneWidget);

    await tester.tapKey('tariffs.preset.meter:${meter.id}:any');
    expect(find.text('New charge'), findsOneWidget);
    expect(find.text('Electricity'), findsWidgets);
    expect(find.text('₴/kWh'), findsOneWidget);

    await tester.tapKey('charge.save');
    expect(
      find.text('Enter a price with up to 4 decimal places'),
      findsOneWidget,
    );

    await tester.enterKey('charge.price', '4,32');
    await tester.tapKey('charge.save');

    final charge = (await saved()).single;
    expect(charge.kind, ChargeKind.perUnit);
    expect(charge.meterId, meter.id);
    expect(charge.title, 'Electricity');
    expect(charge.rates.single.price, Decimal.parse('4.32'));
    // Tariffs change from the first day of a month.
    expect(charge.rates.single.validFrom, DateTime.utc(2026, 11));

    expect(find.text('By meter'), findsOneWidget);
    expect(find.text('₴4.32/kWh · since Nov 1, 2026'), findsOneWidget);
    expect(
      find.byKey(Key('tariffs.preset.meter:${meter.id}:any')),
      findsNothing,
    );
  });

  testWidgets('the price comes from the directory', (tester) async {
    final meter = await addMeter(
      MeterType.electricity,
      scheme: MeterScheme.dayNight,
    );
    await openTariffs(tester, tariffs: bundled);

    await tester.tapKey('tariffs.preset.meter:${meter.id}:night');
    expect(find.text('2.16'), findsOneWidget);
    expect(
      find.text(
        'From the directory: Household tariff, night, since Jun 1, 2024. '
        'Change it if your price differs.',
      ),
      findsOneWidget,
    );
    // Another zone has its own price.
    await tester.tapAndSettle(find.text('Day').last);
    expect(find.text('4.32'), findsOneWidget);
    await tester.tapKey('charge.save');

    final charge = (await saved()).single;
    expect(charge.zone, TariffZone.day);
    expect(charge.rates.single.price, Decimal.parse('4.32'));
    expect(charge.rates.single.validFrom, DateTime.utc(2024, 6));
  });

  testWidgets('a typed price is kept', (tester) async {
    final meter = await addMeter(MeterType.electricity);
    await openTariffs(tester, tariffs: bundled);

    await tester.tapKey('tariffs.preset.meter:${meter.id}:any');
    await tester.enterKey('charge.price', '2.64');
    await tester.tapKey('charge.save');

    final charge = (await saved()).single;
    expect(charge.rates.single.price, Decimal.parse('2.64'));
    expect(charge.rates.single.validFrom, DateTime.utc(2024, 6));
  });

  testWidgets('offers a newer directory price', (tester) async {
    final repository = DriftMeterRepository(db, ids, clock);
    final water = await addMeter(MeterType.coldWater);
    await repository.update(
      water.copyWith(
        supplier: const MeterSupplier(
          window: SubmissionWindow(fromDay: 1, toDay: 28),
          supplierId: 'water.kyiv',
        ),
      ),
    );
    final charge = await charges().create(
      ChargeDraft(
        propertyId: property.id,
        kind: ChargeKind.perUnit,
        title: 'Cold water',
        price: Decimal.parse('30.384'),
        validFrom: DateTime.utc(2026),
        meterId: water.id,
      ),
    );
    await openTariffs(tester, tariffs: bundled);

    expect(find.text('New prices in the directory'), findsOneWidget);
    expect(
      find.text('Cold water: ₴63.79/m³ since Sep 21, 2026'),
      findsOneWidget,
    );
    await tester.tapKey('tariffs.catalogUpdates.apply');

    expect(find.text('New prices in the directory'), findsNothing);
    expect((await charges().findById(charge.id))!.rates.map((r) => r.price), [
      Decimal.parse('30.384'),
      Decimal.parse('63.79'),
    ]);
  });

  testWidgets('a dismissed directory price is not offered again', (
    tester,
  ) async {
    final repository = DriftMeterRepository(db, ids, clock);
    final water = await addMeter(MeterType.coldWater);
    await repository.update(
      water.copyWith(
        supplier: const MeterSupplier(
          window: SubmissionWindow(fromDay: 1, toDay: 28),
          supplierId: 'water.kyiv',
        ),
      ),
    );
    final charge = await charges().create(
      ChargeDraft(
        propertyId: property.id,
        kind: ChargeKind.perUnit,
        title: 'Cold water',
        price: Decimal.parse('30.384'),
        validFrom: DateTime.utc(2026),
        meterId: water.id,
      ),
    );
    await openTariffs(tester, tariffs: bundled);
    await tester.tapKey('tariffs.charge.${charge.id}');
    expect(find.byKey(const Key('charge.catalogUpdate')), findsOneWidget);
    await tester.tapKey('charge.catalogUpdate.dismiss');
    expect(find.byKey(const Key('charge.catalogUpdate')), findsNothing);
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('New prices in the directory'), findsNothing);
    expect((await charges().findById(charge.id))!.rates, hasLength(1));
  });

  testWidgets('a day/night meter is billed by zone', (tester) async {
    final meter = await addMeter(
      MeterType.electricity,
      scheme: MeterScheme.dayNight,
    );
    await openTariffs(tester);

    await tester.tapKey('tariffs.preset.meter:${meter.id}:night');
    expect(find.text('Electricity, night'), findsOneWidget);
    await tester.enterKey('charge.price', '2.16');
    await tester.tapKey('charge.save');

    final charge = (await saved()).single;
    expect(
      (charge.zone, charge.title),
      (TariffZone.night, 'Electricity, night'),
    );
    expect(
      find.byKey(Key('tariffs.preset.meter:${meter.id}:day')),
      findsOneWidget,
    );
  });

  testWidgets('heating is billed per m² in the heating season', (tester) async {
    await openTariffs(tester);

    await tester.tapKey('tariffs.preset.heating');
    expect(find.text('Heating'), findsWidgets);
    expect(find.text('₴/m²'), findsOneWidget);
    expect(find.byKey(const Key('charge.month.10')), findsOneWidget);

    await tester.tapKey('charge.month.4');
    await tester.enterKey('charge.price', '47.58');
    await tester.tapKey('charge.save');

    final charge = (await saved()).single;
    expect(charge.kind, ChargeKind.perArea);
    expect(charge.activeMonths.months, [1, 2, 3, 10, 11, 12]);
    expect(find.textContaining('Oct – Mar'), findsOneWidget);
  });

  testWidgets('gas distribution is billed by annual capacity', (tester) async {
    await DriftPropertyRepository(
      db,
      ids,
      clock,
    ).update(property.copyWith(region: UaRegion.lviv));
    await openTariffs(tester, tariffs: bundled);

    await tester.tapKey('tariffs.preset.gasDistribution');
    expect(find.text('Gas distribution'), findsWidgets);
    expect(find.text('2.028'), findsOneWidget);
    expect(find.textContaining('Lviv branch'), findsOneWidget);

    await tester.enterKey('charge.capacity', 'abc12,5,');
    await tester.tapKey('charge.save');
    expect(find.text('Enter m³ a year, for example 1200'), findsOneWidget);

    await tester.enterKey('charge.capacity', '1200');
    await tester.tapKey('charge.save');

    final charge = (await saved()).single;
    expect(charge.kind, ChargeKind.perCapacity);
    expect(charge.annualCapacity, Decimal.parse('1200'));
    expect(charge.rates.single.price, Decimal.parse('2.028'));
    expect(find.textContaining('1200 m³/yr'), findsOneWidget);
  });

  testWidgets('a custom fixed charge needs a name and a month', (tester) async {
    await openTariffs(tester);
    await tester.tapKey('tariffs.add');

    await tester.tapKey('charge.kind');
    await tester.tapAndSettle(find.text('Fixed monthly amount').last);
    await tester.enterKey('charge.price', '12000');
    await tester.tapKey('charge.allYear');
    for (final month in [10, 11, 12, 1, 2, 3, 4]) {
      await tester.tapKey('charge.month.$month');
    }
    await tester.tapKey('charge.save');
    expect(find.text('Enter a name'), findsOneWidget);
    expect(find.text('Pick at least one month'), findsOneWidget);

    await tester.enterKey('charge.title', 'Rent');
    await tester.tapKey('charge.allYear');
    await tester.tapKey('charge.save');

    final charge = (await saved()).single;
    expect((charge.kind, charge.title), (ChargeKind.fixed, 'Rent'));
    expect(charge.activeMonths.isAllYear, isTrue);
    expect(find.text('₴12,000.00/month · since Nov 1, 2026'), findsOneWidget);
  });

  testWidgets('edits the price history and deletes a charge', (tester) async {
    final charge = await charges().create(
      ChargeDraft(
        propertyId: property.id,
        kind: ChargeKind.fixed,
        title: 'Internet',
        price: Decimal.parse('250'),
        validFrom: DateTime.utc(2026),
      ),
    );
    await openTariffs(tester);
    await tester.tapKey('tariffs.charge.${charge.id}');
    expect(find.text('Edit charge'), findsOneWidget);
    expect(find.byKey(const Key('charge.price')), findsNothing);
    // The only price cannot be deleted.
    final first = DateTime.utc(2026).toIso8601String();
    expect(find.byKey(Key('charge.rate.delete.$first')), findsNothing);

    await tester.tapKey('charge.rate.add');
    await tester.enterKey('charge.rate.price', '300');
    await tester.tapKey('charge.rate.save');
    expect(find.text('₴300.00/month'), findsOneWidget);
    expect(find.textContaining('since Dec 1, 2026 · upcoming'), findsOneWidget);
    expect(find.textContaining('since Jan 1, 2026 · current'), findsOneWidget);
    expect((await charges().findById(charge.id))!.rates.map((r) => r.price), [
      Decimal.parse('250'),
      Decimal.parse('300'),
    ]);

    final upcoming = DateTime.utc(2026, 12).toIso8601String();
    await tester.tapKey('charge.rate.delete.$upcoming');
    await tester.tapKey('charge.rate.delete.confirm');
    expect((await charges().findById(charge.id))!.rates, hasLength(1));

    await tester.enterKey('charge.title', 'Home internet');
    await tester.tapKey('charge.save');
    expect(find.text('Home internet'), findsOneWidget);

    await tester.tapKey('tariffs.charge.${charge.id}');
    await tester.tapKey('charge.delete');
    await tester.tapKey('charge.delete.confirm');
    expect(await saved(), isEmpty);
    expect(find.text('No charges yet'), findsOneWidget);
  });

  testWidgets('a meter charge without meters explains what to do', (
    tester,
  ) async {
    await openTariffs(tester);
    await tester.tapKey('tariffs.add');
    expect(find.byKey(const Key('charge.noMeters')), findsOneWidget);

    await tester.enterKey('charge.title', 'Water');
    await tester.enterKey('charge.price', '30.384');
    await tester.tapKey('charge.save');
    expect(await saved(), isEmpty);
  });
}
