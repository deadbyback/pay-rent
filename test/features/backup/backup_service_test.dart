import 'dart:convert';
import 'dart:io';

import 'package:archive/archive_io.dart';
import 'package:decimal/decimal.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:pay_rent/core/db/app_database.dart';
import 'package:pay_rent/features/backup/data/backup_service.dart';
import 'package:pay_rent/features/backup/domain/backup_manifest.dart';
import 'package:pay_rent/features/meters/data/drift_meter_repository.dart';
import 'package:pay_rent/features/meters/domain/meter.dart';
import 'package:pay_rent/features/meters/domain/meter_type.dart';
import 'package:pay_rent/features/properties/data/drift_property_repository.dart';
import 'package:pay_rent/features/properties/domain/property.dart';
import 'package:pay_rent/features/readings/data/drift_photo_repository.dart';
import 'package:pay_rent/features/readings/data/drift_reading_repository.dart';
import 'package:pay_rent/features/readings/domain/reading.dart';

import '../../core/db/migrations/app/generated/schema_v4.dart' as v4;
import '../../helpers/fakes.dart';
import '../../helpers/test_database.dart';

/// One device: a database, a photo folder and a scratch folder.
class _Device {
  new(this.root)
    : db = createTestDatabase(),
      photos = Directory(p.join(root.path, 'photos')),
      work = Directory(p.join(root.path, 'work'));

  final Directory root;
  final AppDatabase db;
  final Directory photos;
  final Directory work;
  final ids = SequentialIdGenerator();
  final clock = FakeClock(testNow);

  late final backups = BackupService(
    db,
    clock,
    photos: () async => photos,
    work: () async => work,
  );

  DriftPropertyRepository get properties =>
      DriftPropertyRepository(db, ids, clock);

  Future<List<String>> propertyNames() async => [
    for (final property in await properties.watchAll().first) property.name,
  ];

  List<String> photoNames() => photos.existsSync()
      ? [for (final f in photos.listSync()) p.basename(f.path)]
      : const [];
}

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late Directory root;
  late _Device phone;

  setUp(() async {
    root = Directory.systemTemp.createTempSync('backup_test');
    phone = _Device(Directory(p.join(root.path, 'phone'))..createSync());
  });

  tearDown(() async {
    await phone.db.close();
    root.deleteSync(recursive: true);
  });

  /// A property with a meter and a photographed reading.
  Future<void> seed(_Device device, String name) async {
    final property = await device.properties.create(
      PropertyDraft(name: name, role: PropertyRole.tenant),
    );
    final meter =
        await DriftMeterRepository(device.db, device.ids, device.clock).create(
          MeterDraft.defaultsFor(
            propertyId: property.id,
            type: MeterType.coldWater,
            installedAt: DateTime.utc(2026, 8),
            initialValue: Decimal.parse('100'),
          ),
        );
    final source = File(p.join(device.root.path, 'shot.jpg'))
      ..writeAsBytesSync([0xFF, 0xD8, 0xFF, 1, 2, 3]);
    final photo = await DriftPhotoRepository(
      device.db,
      device.ids,
      device.clock,
      () async => device.photos,
    ).import(source.path, takenAt: testNow);
    await DriftReadingRepository(device.db, device.ids, device.clock).create(
      ReadingDraft(
        meterId: meter.id,
        takenAt: DateTime.utc(2026, 11, 28),
        value: Decimal.parse('103.5'),
        photoId: photo.id,
      ),
    );
  }

  test('a backup holds the database, the photos and a manifest', () async {
    await seed(phone, 'Flat');
    final path = await phone.backups.create();
    expect(p.basename(path), 'pay-rent-backup-2026-11-29.zip');

    final archive = ZipDecoder().decodeBytes(File(path).readAsBytesSync());
    expect(
      archive.files.map((f) => f.name),
      containsAll([
        'manifest.json',
        'pay_rent.sqlite',
        'photos/${phone.photoNames().single}',
      ]),
    );
    final manifest = await phone.backups.inspect(path);
    expect(
      (
        manifest.schemaVersion,
        manifest.createdAt,
        manifest.properties,
        manifest.readings,
        manifest.photos,
      ),
      (phone.db.schemaVersion, testNow, 1, 1, 1),
    );
  });

  test('restoring replaces data and photos, and open screens update', () async {
    await seed(phone, 'Flat');
    final backup = await phone.backups.create();

    final other = _Device(Directory(p.join(root.path, 'other'))..createSync());
    addTearDown(other.db.close);
    // Different ids, so the photo files differ too.
    for (var i = 0; i < 10; i++) {
      other.ids.newId();
    }
    await seed(other, 'Old place');
    final oldPhoto = other.photoNames().single;
    final names = other.properties.watchAll().map(
      (list) => [for (final p in list) p.name],
    );
    final updates = expectLater(names, emitsThrough(['Flat']));

    final manifest = await other.backups.restore(backup);
    expect(manifest.properties, 1);
    await updates;
    expect(await other.propertyNames(), ['Flat']);
    expect(other.photoNames(), phone.photoNames());
    expect(other.photoNames(), isNot(contains(oldPhoto)));
    final readings = await other.db.select(other.db.readings).get();
    expect(readings.single.value, '103.5');
    // The scratch copy is gone.
    expect(other.work.listSync().whereType<Directory>(), isEmpty);
  });

  test('a backup from an older version is migrated', () async {
    final file = File(p.join(root.path, 'old.sqlite'));
    final old = v4.DatabaseAtV4(NativeDatabase(file));
    await old
        .into(old.properties)
        .insert(
          const v4.PropertiesData(
            id: 'p1',
            createdAt: '2026-09-01T00:00:00.000Z',
            updatedAt: '2026-09-01T00:00:00.000Z',
            name: 'From v4',
            residents: 1,
            role: 'tenant',
            currency: 'UAH',
          ),
        );
    await old.close();
    final zip = p.join(root.path, 'old.zip');
    final encoder = ZipFileEncoder()
      ..create(zip)
      ..addArchiveFile(
        ArchiveFile.string(
          'manifest.json',
          jsonEncode(
            BackupManifest(
              schemaVersion: 4,
              createdAt: DateTime.utc(2026, 9),
              properties: 1,
              readings: 0,
              photos: 0,
            ).toJson(),
          ),
        ),
      );
    await encoder.addFile(file, 'pay_rent.sqlite');
    await encoder.close();

    await phone.backups.restore(zip);
    expect(await phone.propertyNames(), ['From v4']);
  });

  group('refuses', () {
    Future<String> zipWith(Map<String, List<int>> files) async {
      final path = p.join(root.path, 'test.zip');
      final archive = Archive();
      for (final MapEntry(:key, :value) in files.entries) {
        archive.addFile(ArchiveFile.bytes(key, value));
      }
      File(path).writeAsBytesSync(ZipEncoder().encodeBytes(archive));
      return path;
    }

    List<int> manifest({int schema = 6}) => utf8.encode(
      jsonEncode(
        BackupManifest(
          schemaVersion: schema,
          createdAt: testNow,
          properties: 1,
          readings: 0,
          photos: 0,
        ).toJson(),
      ),
    );

    Matcher fails(BackupError error) =>
        throwsA(isA<BackupException>().having((e) => e.error, 'error', error));

    test('a file that is not a zip', () async {
      final path = p.join(root.path, 'notes.txt');
      File(path).writeAsStringSync('hello');
      expect(phone.backups.inspect(path), fails(BackupError.notABackup));
    });

    test('a zip without a manifest', () async {
      final path = await zipWith({'readme.txt': utf8.encode('hi')});
      expect(phone.backups.inspect(path), fails(BackupError.notABackup));
    });

    test('a backup from a newer version', () async {
      final path = await zipWith({
        'manifest.json': manifest(schema: 99),
        'pay_rent.sqlite': [1],
      });
      expect(phone.backups.inspect(path), fails(BackupError.tooNew));
    });

    test('a damaged database, leaving the data as it was', () async {
      await seed(phone, 'Flat');
      final photos = phone.photoNames();
      final path = await zipWith({
        'manifest.json': manifest(),
        'pay_rent.sqlite': utf8.encode('not a database'),
        'photos/x.jpg': [1, 2, 3],
      });
      await expectLater(
        phone.backups.restore(path),
        fails(BackupError.damaged),
      );
      expect(await phone.propertyNames(), ['Flat']);
      expect(phone.photoNames(), photos);
    });

    test('photo names that leave the photo folder', () async {
      await seed(phone, 'Flat');
      final backup = await phone.backups.create();
      final archive = ZipDecoder().decodeBytes(File(backup).readAsBytesSync())
        ..addFile(ArchiveFile.bytes('photos/../../evil.jpg', [1]));
      File(backup).writeAsBytesSync(ZipEncoder().encodeBytes(archive));

      await phone.backups.restore(backup);
      expect(File(p.join(root.path, 'evil.jpg')).existsSync(), isFalse);
      expect(File(p.join(phone.root.path, 'evil.jpg')).existsSync(), isFalse);
    });
  });
}
