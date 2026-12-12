import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:decimal/decimal.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pay_rent/core/db/app_database.dart';
import 'package:pay_rent/features/meters/data/drift_meter_repository.dart';
import 'package:pay_rent/features/meters/domain/meter.dart';
import 'package:pay_rent/features/meters/domain/meter_type.dart';
import 'package:pay_rent/features/properties/data/drift_property_repository.dart';
import 'package:pay_rent/features/properties/domain/property.dart';
import 'package:pay_rent/features/readings/data/drift_photo_repository.dart';
import 'package:pay_rent/features/readings/data/drift_reading_repository.dart';
import 'package:pay_rent/features/readings/domain/reading.dart';
import 'package:pay_rent/features/readings/domain/replace_meter.dart';
import 'package:pay_rent/features/tariffs/data/drift_charge_repository.dart';
import 'package:pay_rent/features/tariffs/domain/charge.dart';

import '../../../helpers/fakes.dart';
import '../../../helpers/test_database.dart';

void main() {
  late AppDatabase db;
  late SequentialIdGenerator ids;
  late FakeClock clock;
  late DriftMeterRepository meters;
  late DriftReadingRepository readings;
  late Meter meter;

  setUp(() async {
    db = createTestDatabase();
    ids = SequentialIdGenerator();
    clock = FakeClock(testNow);
    final property = await DriftPropertyRepository(
      db,
      ids,
      clock,
    ).create(const PropertyDraft(name: 'Flat', role: PropertyRole.own));
    meters = DriftMeterRepository(db, ids, clock);
    readings = DriftReadingRepository(db, ids, clock);
    meter = await meters.create(
      MeterDraft.defaultsFor(
        propertyId: property.id,
        type: MeterType.electricity,
        installedAt: DateTime.utc(2026),
        initialValue: Decimal.parse('1000'),
      ),
    );
  });

  tearDown(() => db.close());

  ReadingDraft draft(DateTime at, String value) =>
      ReadingDraft(meterId: meter.id, takenAt: at, value: Decimal.parse(value));

  group('DriftReadingRepository', () {
    test('round-trips a reading', () async {
      final created = await readings.create(
        draft(DateTime.utc(2026, 2), '1100').copyWith(
          valueNight: Decimal.parse('42.5'),
          source: ReadingSource.ocrEdited,
          note: 'Photo blurry',
        ),
      );

      expect(await readings.findById(created.id), created);
      final row = await db.select(db.readings).getSingle();
      expect((row.value, row.source), ('1100', 'ocr_edited'));
    });

    test('lists live readings oldest first', () async {
      final march = await readings.create(draft(DateTime.utc(2026, 3), '1200'));
      final feb = await readings.create(draft(DateTime.utc(2026, 2), '1100'));
      final april = await readings.create(draft(DateTime.utc(2026, 4), '1300'));
      await readings.delete(april.id);

      expect(await readings.watchByMeter(meter.id).first, [feb, march]);
      expect(await readings.listByMeter(meter.id), [feb, march]);
    });

    test('update changes the value', () async {
      final created = await readings.create(
        draft(DateTime.utc(2026, 2), '1100'),
      );

      await readings.update(created.copyWith(value: Decimal.parse('1150')));

      expect(
        (await readings.findById(created.id))?.value,
        Decimal.parse('1150'),
      );
    });
  });

  group('DriftPhotoRepository', () {
    late Directory temp;
    late DriftPhotoRepository photos;

    setUp(() async {
      temp = await Directory.systemTemp.createTemp('pay_rent_photos');
      photos = DriftPhotoRepository(
        db,
        ids,
        clock,
        () async => Directory('${temp.path}/photos'),
      );
    });

    tearDown(() => temp.delete(recursive: true));

    test('copies the file, hashes it and records it', () async {
      final source = File('${temp.path}/IMG_1.JPG')
        ..writeAsBytesSync([1, 2, 3, 4]);

      final photo = await photos.import(source.path, takenAt: testNow);

      final stored = File(await photos.absolutePath(photo));
      expect(stored.readAsBytesSync(), [1, 2, 3, 4]);
      expect(photo.path, endsWith('.jpg'));
      expect(photo.sha256, sha256.convert([1, 2, 3, 4]).toString());
      expect(source.existsSync(), isTrue);
      expect(await photos.findById(photo.id), photo);
    });

    test(
      'a photo row without a file, as sync brings it, is not found',
      () async {
        await db.customStatement(
          'INSERT INTO photos (id, path, sha256, taken_at, created_at, '
          "updated_at) VALUES ('from-server', '', 'abc', "
          "'2026-11-29T00:00:00.000Z', '2026-11-29T00:00:00.000Z', "
          "'2026-11-29T00:00:00.000Z')",
        );

        expect(await photos.findById('from-server'), isNull);
      },
    );
  });

  group('ReplaceMeter', () {
    late DriftChargeRepository charges;
    late ReplaceMeter replace;

    setUp(() {
      charges = DriftChargeRepository(db, ids, clock);
      replace = ReplaceMeter(
        meters,
        readings,
        charges,
        DriftTransactionRunner(db),
      );
    });

    test("moves the meter's charges to the new meter", () async {
      final charge = await charges.create(
        ChargeDraft(
          propertyId: meter.propertyId,
          kind: ChargeKind.perUnit,
          title: 'Electricity',
          price: Decimal.parse('4.32'),
          validFrom: DateTime.utc(2026),
          meterId: meter.id,
        ),
      );

      final replacement = await replace(
        meter,
        replacedAt: DateTime.utc(2026, 3),
        initialValue: Decimal.zero,
      );

      expect((await charges.findById(charge.id))?.meterId, replacement.id);
    });

    test('closes the old meter and starts a new one', () async {
      await readings.create(draft(DateTime.utc(2026, 2), '1100'));

      final replacement = await replace(
        meter,
        replacedAt: DateTime.utc(2026, 3),
        finalValue: Decimal.parse('1180'),
        initialValue: Decimal.parse('3'),
        serial: 'NEW-1',
      );

      final old = await meters.findById(meter.id);
      expect(old?.replacedById, replacement.id);
      expect((await readings.listByMeter(meter.id)).map((r) => r.value), [
        Decimal.parse('1100'),
        Decimal.parse('1180'),
      ]);
      expect(replacement.type, MeterType.electricity);
      expect(replacement.installedAt, DateTime.utc(2026, 3));
      expect(replacement.initialValue, Decimal.parse('3'));
      expect(replacement.serial, 'NEW-1');
    });

    test('a replaced meter cannot be replaced again', () async {
      final replacement = await replace(
        meter,
        replacedAt: DateTime.utc(2026, 3),
        initialValue: Decimal.zero,
      );
      final old = (await meters.findById(meter.id))!;

      await expectLater(
        replace(
          old,
          replacedAt: DateTime.utc(2026, 4),
          initialValue: Decimal.zero,
        ),
        throwsStateError,
      );
      expect(
        (await meters.watchByProperty(replacement.propertyId).first).length,
        2,
      );
    });
  });
}
