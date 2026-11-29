import 'package:decimal/decimal.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pay_rent/core/db/app_database.dart';
import 'package:pay_rent/core/ids/id_generator.dart';
import 'package:pay_rent/features/meters/data/drift_meter_repository.dart';
import 'package:pay_rent/features/meters/domain/meter.dart';
import 'package:pay_rent/features/meters/domain/meter_scheme.dart';
import 'package:pay_rent/features/meters/domain/meter_type.dart';
import 'package:pay_rent/features/properties/data/drift_property_repository.dart';
import 'package:pay_rent/features/properties/domain/property.dart';

import '../../../helpers/fakes.dart';
import '../../../helpers/interactions.dart';
import '../../../helpers/pump_app.dart';
import '../../../helpers/test_database.dart';

void main() {
  late AppDatabase db;
  late DriftMeterRepository meters;
  late Property property;

  setUp(() async {
    db = createTestDatabase();
    final IdGenerator ids = SequentialIdGenerator();
    final clock = FakeClock(testNow);
    property = await DriftPropertyRepository(
      db,
      ids,
      clock,
    ).create(const PropertyDraft(name: 'Flat', role: PropertyRole.tenant));
    meters = DriftMeterRepository(db, ids, clock);
  });

  tearDown(() => db.close());

  Future<Meter> addMeter(MeterType type, {String value = '142.371'}) =>
      meters.create(
        MeterDraft.defaultsFor(
          propertyId: property.id,
          type: type,
          installedAt: DateTime.utc(2026, 11),
          initialValue: Decimal.parse(value),
        ),
      );

  Future<void> openMeters(WidgetTester tester) async {
    await tester.pumpApp(database: db);
    await tester.tapAndSettle(find.text('Meters'));
  }

  Future<void> openEditor(WidgetTester tester, Meter meter) async {
    await tester.tapKey('meters.tile.${meter.id}');
    await tester.tapKey('meterDetail.menu');
    await tester.tapKey('meterDetail.edit');
  }

  testWidgets('without meters offers to add the first one', (tester) async {
    await openMeters(tester);

    expect(find.text('No meters yet'), findsOneWidget);
    await tester.tapKey('meters.addFirst');
    expect(find.text('New meter'), findsOneWidget);
  });

  testWidgets('adds a meter with defaults for its type', (tester) async {
    await openMeters(tester);
    await tester.tapKey('meters.addFirst');

    await tester.tapKey('meter.type');
    await tester.tapAndSettle(find.text('Gas').last);
    await tester.enterKey('meter.initial', '3418,112');
    await tester.enterKey('meter.serial', 'G-77');
    await tester.tapKey('meter.save');

    expect(find.text('Gas'), findsOneWidget);
    expect(find.text('No. G-77'), findsOneWidget);
    final row = await db.select(db.meters).getSingle();
    expect(
      (row.type, row.unit, row.digits, row.fractionDigits, row.initialValue),
      ('gas', 'm3', 5, 3, '3418.112'),
    );
  });

  testWidgets('rejects a reading that does not fit the meter', (tester) async {
    await openMeters(tester);
    await tester.tapKey('meters.addFirst');

    await tester.enterKey('meter.initial', '1.23456');
    await tester.tapKey('meter.save');

    expect(find.text('The meter has 3 red digits'), findsOneWidget);
    expect(await db.select(db.meters).get(), isEmpty);
  });

  testWidgets('a day/night meter asks for both starting readings', (
    tester,
  ) async {
    await openMeters(tester);
    await tester.tapKey('meters.addFirst');
    await tester.tapKey('meter.type');
    await tester.tapAndSettle(find.text('Electricity').last);

    expect(find.byKey(const Key('meter.initialNight')), findsNothing);
    await tester.tapKey('meter.scheme.dayNight');
    await tester.enterKey('meter.initial', '18427');
    await tester.enterKey('meter.initialNight', '5021');
    await tester.tapKey('meter.save');

    final row = await db.select(db.meters).getSingle();
    expect((row.initialValue, row.initialValueNight), ('18427', '5021'));
    expect(find.text('Starting reading, night'), findsOneWidget);
  });

  testWidgets('edits a meter from the list', (tester) async {
    final meter = await addMeter(MeterType.coldWater);
    await openMeters(tester);

    await openEditor(tester, meter);
    expect(find.text('Edit meter'), findsOneWidget);
    await tester.enterKey('meter.serial', 'CW-1');
    await tester.tapKey('meter.save');

    expect(find.text('No. CW-1'), findsOneWidget);
    expect((await meters.findById(meter.id))?.serial, 'CW-1');
  });

  testWidgets('switching an existing meter to day/night asks for a date', (
    tester,
  ) async {
    final meter = await addMeter(MeterType.electricity, value: '18427');
    await openMeters(tester);

    await openEditor(tester, meter);
    expect(find.byKey(const Key('meter.schemeSince')), findsNothing);
    await tester.tapKey('meter.scheme.dayNight');
    expect(find.byKey(const Key('meter.schemeSince')), findsOneWidget);
    await tester.tapKey('meter.save');

    final saved = await meters.findById(meter.id);
    expect(saved?.schemes.map((c) => (c.scheme, c.validFrom)), [
      (MeterScheme.single, DateTime.utc(2026, 11)),
      (MeterScheme.dayNight, DateTime.utc(2026, 11, 29)),
    ]);
    expect(find.text('Day/night'), findsOneWidget);
  });

  testWidgets('deletes a meter after confirmation', (tester) async {
    final meter = await addMeter(MeterType.hotWater);
    await openMeters(tester);

    await openEditor(tester, meter);
    await tester.tapKey('meter.delete');
    expect(find.text('Delete Hot water meter?'), findsOneWidget);
    await tester.tapKey('meter.delete.confirm');

    expect(find.text('No meters yet'), findsOneWidget);
    expect(await meters.findById(meter.id), isNull);
  });
}
