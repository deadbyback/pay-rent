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
import 'package:pay_rent/features/readings/data/drift_photo_repository.dart';
import 'package:pay_rent/features/readings/data/drift_reading_repository.dart';
import 'package:pay_rent/features/readings/data/photo_picker.dart';
import 'package:pay_rent/features/readings/domain/reading.dart';

import '../../../helpers/fake_photos.dart';
import '../../../helpers/fakes.dart';
import '../../../helpers/interactions.dart';
import '../../../helpers/pump_app.dart';
import '../../../helpers/test_database.dart';

void main() {
  late AppDatabase db;
  late SequentialIdGenerator ids;
  late DriftMeterRepository meters;
  late DriftReadingRepository readings;
  late Property property;
  late FakePhotoPicker picker;

  setUp(() async {
    db = createTestDatabase();
    ids = SequentialIdGenerator();
    final clock = FakeClock(testNow);
    property = await DriftPropertyRepository(
      db,
      ids,
      clock,
    ).create(const PropertyDraft(name: 'Flat', role: PropertyRole.tenant));
    meters = DriftMeterRepository(db, ids, clock);
    readings = DriftReadingRepository(db, ids, clock);
    picker = FakePhotoPicker();
  });

  tearDown(() => db.close());

  Future<Meter> addMeter({
    MeterType type = MeterType.coldWater,
    String value = '100',
    MeterScheme scheme = MeterScheme.single,
    String? night,
  }) => meters.create(
    MeterDraft.defaultsFor(
      propertyId: property.id,
      type: type,
      installedAt: DateTime.utc(2026, 8),
      initialValue: Decimal.parse(value),
    ).copyWith(
      scheme: scheme,
      initialValueNight: night == null ? null : Decimal.parse(night),
    ),
  );

  Future<void> addReading(Meter meter, DateTime at, String value) =>
      readings.create(
        ReadingDraft(
          meterId: meter.id,
          takenAt: at,
          value: Decimal.parse(value),
        ),
      );

  Future<void> openMeter(WidgetTester tester, Meter meter) async {
    await tester.pumpApp(
      database: db,
      overrides: [
        photoPickerProvider.overrideWithValue(picker),
        photoRepositoryProvider.overrideWithValue(FakePhotoRepository(db)),
      ],
    );
    await tester.tapAndSettle(find.text('Meters'));
    await tester.tapKey('meters.tile.${meter.id}');
  }

  testWidgets('adds a reading with a photo and shows its consumption', (
    tester,
  ) async {
    final meter = await addMeter();
    await openMeter(tester, meter);
    expect(find.text('Started on Aug 1, 2026'), findsOneWidget);

    await tester.tapKey('meterDetail.addReading');
    final previous = find.byKey(const Key('reading.previous'));
    expect(
      find.descendant(of: previous, matching: find.text('100')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: previous, matching: find.text('Aug 1')),
      findsOneWidget,
    );
    await tester.enterKey('reading.value', '104,2');
    await tester.pump();
    expect(
      find.descendant(
        of: find.byKey(const Key('reading.usage')),
        matching: find.text('+4.2 m³'),
      ),
      findsOneWidget,
    );

    await tester.tapKey('reading.photo.camera');
    expect(picker.lastSource, PhotoSource.camera);
    // The photo shows at the top of the form.
    await tester.drag(find.byType(ListView), const Offset(0, 2000));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('reading.photo.attached')), findsOneWidget);
    await tester.tapKey('reading.save');

    expect(find.text('Last read on Nov 29, 2026'), findsOneWidget);
    expect(find.textContaining('+4.2 m³ · Typed'), findsOneWidget);
    final saved = (await readings.listByMeter(meter.id)).single;
    expect(saved.value, Decimal.parse('104.2'));
    expect(saved.takenAt, DateTime.utc(2026, 11, 29));
    expect(saved.photoId, 'photo-1');
  });

  testWidgets('rejects a reading lower than the previous one', (tester) async {
    final meter = await addMeter();
    await addReading(meter, DateTime.utc(2026, 10), '120');
    await openMeter(tester, meter);

    await tester.tapKey('meterDetail.addReading');
    await tester.enterKey('reading.value', '119');
    await tester.tapKey('reading.save');

    expect(
      find.text(
        'This is lower than the previous reading 120. '
        'Check the digits or replace the meter.',
      ),
      findsOneWidget,
    );
    expect(await readings.listByMeter(meter.id), hasLength(1));
  });

  testWidgets('warns about unusual consumption but still saves', (
    tester,
  ) async {
    final meter = await addMeter();
    await addReading(meter, DateTime.utc(2026, 9), '103');
    await addReading(meter, DateTime.utc(2026, 10), '106');
    await addReading(meter, DateTime.utc(2026, 11), '109');
    await openMeter(tester, meter);

    await tester.tapKey('meterDetail.addReading');
    await tester.enterKey('reading.value', '150');
    await tester.pump();
    expect(find.byKey(const Key('reading.anomaly')), findsOneWidget);
    await tester.tapKey('reading.save');

    expect(await readings.listByMeter(meter.id), hasLength(4));
    expect(find.text('Consumption'), findsOneWidget);
  });

  testWidgets('offers to record a missed month on its last day', (
    tester,
  ) async {
    final meter = await addMeter();
    await addReading(meter, DateTime.utc(2026, 9, 20), '103');
    await openMeter(tester, meter);

    await tester.tapKey('meterDetail.addReading');
    await tester.enterKey('reading.value', '106');
    await tester.pump();
    expect(
      find.text('No reading for October: the usage covers that time too.'),
      findsOneWidget,
    );

    await tester.tapKey('reading.missed.move');
    expect(find.byKey(const Key('reading.missed')), findsNothing);
    await tester.tapKey('reading.save');

    final saved = await readings.listByMeter(meter.id);
    expect(saved.map((r) => r.takenAt), contains(DateTime.utc(2026, 10, 31)));
  });

  testWidgets('day/night meters take both values', (tester) async {
    final meter = await addMeter(
      type: MeterType.electricity,
      value: '1000',
      scheme: MeterScheme.dayNight,
      night: '500',
    );
    await openMeter(tester, meter);

    await tester.tapKey('meterDetail.addReading');
    await tester.enterKey('reading.value', '1100');
    await tester.tapKey('reading.save');
    expect(find.text('Enter a number, for example 142.371'), findsOneWidget);

    await tester.enterKey('reading.night', '540');
    await tester.tapKey('reading.save');

    expect(find.textContaining('+100 kWh / +40 kWh'), findsOneWidget);
  });

  testWidgets('edits and deletes a reading from the history', (tester) async {
    final meter = await addMeter();
    await addReading(meter, DateTime.utc(2026, 10), '120');
    final reading = (await readings.listByMeter(meter.id)).single;
    await openMeter(tester, meter);

    await tester.tapKey('meterDetail.reading.${reading.id}');
    await tester.enterKey('reading.value', '121');
    await tester.enterKey('reading.note', 'Checked twice');
    await tester.tapKey('reading.save');
    final edited = (await readings.listByMeter(meter.id)).single;
    expect(
      (edited.value, edited.note),
      (Decimal.parse('121'), 'Checked twice'),
    );

    await tester.tapKey('meterDetail.reading.${reading.id}');
    await tester.tapKey('reading.delete');
    await tester.tapKey('reading.delete.confirm');

    expect(await readings.listByMeter(meter.id), isEmpty);
    expect(find.text('Started on Aug 1, 2026'), findsOneWidget);
  });

  testWidgets('replaces a meter and keeps the old one reachable', (
    tester,
  ) async {
    final meter = await addMeter();
    await addReading(meter, DateTime.utc(2026, 10), '120');
    await openMeter(tester, meter);

    await tester.tapKey('meterDetail.menu');
    await tester.tapKey('meterDetail.replace');
    await tester.enterKey('replace.finalValue', '118');
    await tester.tapKey('replace.save');
    expect(
      find.textContaining('lower than the previous reading 120'),
      findsOneWidget,
    );

    await tester.enterKey('replace.finalValue', '125');
    await tester.enterKey('replace.initial', '0,5');
    await tester.enterKey('replace.serial', 'NEW-7');
    await tester.tapKey('replace.save');

    // The new meter's screen, linked to the old one.
    expect(find.text('No. NEW-7'), findsOneWidget);
    // Below the supplier card: scroll the lazy list to build it.
    await tester.scrollUntilVisible(
      find.byKey(const Key('meterDetail.previousMeter')),
      200,
    );
    await tester.tapKey('meterDetail.previousMeter');
    expect(find.byKey(const Key('meterDetail.replaced')), findsOneWidget);
    expect(find.byKey(const Key('meterDetail.addReading')), findsNothing);

    final old = (await meters.findById(meter.id))!;
    final replacement = (await meters.findById(old.replacedById!))!;
    expect(replacement.initialValue, Decimal.parse('0.5'));
    expect(
      (await readings.listByMeter(meter.id)).last.value,
      Decimal.parse('125'),
    );
  });

  testWidgets('the Meters list hides replaced meters', (tester) async {
    final old = await addMeter();
    final replacement = await addMeter(value: '0');
    await meters.update(old.copyWith(replacedById: replacement.id));
    await tester.pumpApp(database: db);
    await tester.tapAndSettle(find.text('Meters'));

    expect(find.byKey(Key('meters.tile.${replacement.id}')), findsOneWidget);
    expect(find.byKey(Key('meters.tile.${old.id}')), findsNothing);
  });
}
