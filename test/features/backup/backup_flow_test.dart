import 'dart:io';

import 'package:archive/archive_io.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;
import 'package:pay_rent/core/db/app_database.dart';
import 'package:pay_rent/features/backup/data/backup_file_picker.dart';
import 'package:pay_rent/features/backup/data/backup_service.dart';
import 'package:pay_rent/features/export/data/share_service.dart';
import 'package:pay_rent/features/ocr/data/recognition_samples.dart';
import 'package:pay_rent/features/properties/data/drift_property_repository.dart';
import 'package:pay_rent/features/properties/domain/property.dart';

import '../../helpers/fakes.dart';
import '../../helpers/interactions.dart';
import '../../helpers/pump_app.dart';
import '../../helpers/test_database.dart';

class _FakePicker implements BackupFilePicker {
  String? path;

  @override
  Future<String?> pick() async => path;
}

void main() {
  late AppDatabase db;
  late Directory root;
  late BackupService backups;
  late FakeShareService share;
  late _FakePicker picker;
  late DriftPropertyRepository properties;
  late RecognitionSamples samples;

  setUp(() async {
    db = createTestDatabase();
    root = Directory.systemTemp.createTempSync('backup_flow');
    backups = BackupService(
      db,
      FakeClock(testNow),
      photos: () async => Directory(p.join(root.path, 'photos')),
      work: () async => Directory(p.join(root.path, 'work')),
    );
    share = FakeShareService();
    samples = RecognitionSamples(
      await createTestPreferences(),
      () async => Directory(p.join(root.path, 'recognition')),
      FakeClock(testNow),
    );
    picker = _FakePicker();
    properties = DriftPropertyRepository(
      db,
      SequentialIdGenerator(),
      FakeClock(testNow),
    );
    await properties.create(
      const PropertyDraft(name: 'Flat', role: PropertyRole.tenant),
    );
  });

  tearDown(() async {
    await db.close();
    root.deleteSync(recursive: true);
  });

  /// Lets real file work run between frames.
  Future<void> settleIo(WidgetTester tester, bool Function() done) async {
    for (var i = 0; i < 50 && !done(); i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 20)),
      );
      await tester.pump();
    }
    await tester.pumpAndSettle();
  }

  testWidgets('creates a backup, then restores it after a change', (
    tester,
  ) async {
    await tester.pumpApp(
      database: db,
      overrides: [
        backupServiceProvider.overrideWithValue(backups),
        recognitionSamplesProvider.overrideWithValue(samples),
        shareServiceProvider.overrideWithValue(share),
        backupFilePickerProvider.overrideWithValue(picker),
      ],
    );
    await tester.tap(find.text('More'));
    await tester.pumpAndSettle();
    await tester.tapKey('settings.backup');

    await tester.tap(find.byKey(const Key('backup.create')));
    await tester.pump();
    await settleIo(tester, () => share.shared.isNotEmpty);
    final backup = share.shared.single;
    expect(backup.mimeType, 'application/zip');
    expect(backup.path, endsWith('pay-rent-backup-2026-11-29.zip'));

    // The flat is renamed after the backup.
    final flat = (await tester.runAsync(() => properties.watchAll().first))!
        .single;
    await tester.runAsync(
      () => properties.update(flat.copyWith(name: 'Renamed')),
    );

    picker.path = backup.path;
    await tester.tap(find.byKey(const Key('backup.restore')));
    await tester.pump();
    await settleIo(
      tester,
      () => find.byKey(const Key('backup.confirm')).evaluate().isNotEmpty,
    );
    expect(find.text('Restore the backup of Nov 29, 2026 10:00?'), findsOne);
    expect(
      find.textContaining('1 property, 0 readings, 0 photos'),
      findsOneWidget,
    );
    await tester.tap(find.byKey(const Key('backup.confirm')));
    await tester.pump();
    await settleIo(
      tester,
      () => find.text('Data restored').evaluate().isNotEmpty,
    );
    expect(find.text('Data restored'), findsOneWidget);
    final names = await tester.runAsync(() => properties.watchAll().first);
    expect([for (final p in names!) p.name], ['Flat']);
  });

  testWidgets('explains why a file cannot be restored', (tester) async {
    final notes = File(p.join(root.path, 'notes.txt'))
      ..writeAsStringSync('hello');
    picker.path = notes.path;
    await tester.pumpApp(
      database: db,
      overrides: [
        backupServiceProvider.overrideWithValue(backups),
        recognitionSamplesProvider.overrideWithValue(samples),
        backupFilePickerProvider.overrideWithValue(picker),
      ],
    );
    await tester.tap(find.text('More'));
    await tester.pumpAndSettle();
    await tester.tapKey('settings.backup');
    await tester.tap(find.byKey(const Key('backup.restore')));
    await tester.pump();
    await settleIo(tester, () => find.byType(SnackBar).evaluate().isNotEmpty);
    expect(find.text('This file isn’t a Pay Rent backup.'), findsOneWidget);
  });

  testWidgets('recognition samples can be kept, shared and deleted', (
    tester,
  ) async {
    for (final id in ['1', '2']) {
      Directory(p.join(root.path, 'recognition', id))
          .createSync(recursive: true);
      File(p.join(root.path, 'recognition', id, 'sample.json'))
          .writeAsStringSync('{}');
    }
    await tester.pumpApp(
      database: db,
      overrides: [
        backupServiceProvider.overrideWithValue(backups),
        recognitionSamplesProvider.overrideWithValue(samples),
        shareServiceProvider.overrideWithValue(share),
      ],
    );
    await tester.tap(find.text('More'));
    await tester.pumpAndSettle();
    await tester.tapKey('settings.backup');
    await tester.scrollUntilVisible(
      find.byKey(const Key('samples.delete')),
      100,
    );
    await settleIo(tester, () => find.text('2 samples').evaluate().isNotEmpty);
    expect(find.text('2 samples'), findsOneWidget);

    await tester.tap(find.byKey(const Key('samples.keep')));
    await tester.pumpAndSettle();
    expect(samples.consent, SampleConsent.granted);

    await tester.tap(find.byKey(const Key('samples.share')));
    await tester.pump();
    await settleIo(tester, () => share.shared.isNotEmpty);
    final zip = share.shared.single.path;
    expect(zip, endsWith('pay-rent-samples.zip'));
    final names = await tester.runAsync(() async {
      final input = InputFileStream(zip);
      try {
        return [for (final f in ZipDecoder().decodeStream(input).files) f.name]
          ..sort();
      } finally {
        await input.close();
      }
    });
    expect(names, ['1/sample.json', '2/sample.json']);

    await tester.tap(find.byKey(const Key('samples.delete')));
    await tester.pump();
    await settleIo(
      tester,
      () => find.text('No samples yet').evaluate().isNotEmpty,
    );
    expect(find.text('Samples deleted'), findsOneWidget);
    expect(Directory(p.join(root.path, 'recognition')).existsSync(), isFalse);
  });

  testWidgets('exports readings, bills and payments as CSV tables', (
    tester,
  ) async {
    await tester.pumpApp(
      database: db,
      overrides: [
        backupServiceProvider.overrideWithValue(backups),
        recognitionSamplesProvider.overrideWithValue(samples),
        shareServiceProvider.overrideWithValue(share),
      ],
    );
    await tester.tap(find.text('More'));
    await tester.pumpAndSettle();
    await tester.tapKey('settings.backup');

    await tester.tapAndSettle(find.byKey(const Key('csv.export')));
    await settleIo(tester, () => share.shared.isNotEmpty);
    final zip = share.shared.single;
    expect(zip.path, endsWith('tables-2026-11-29.zip'));
    final archive = (await tester.runAsync(
      () async => ZipDecoder().decodeBytes(File(zip.path).readAsBytesSync()),
    ))!;
    expect(archive.files.map((f) => f.name), [
      'readings.csv',
      'bills.csv',
      'payments.csv',
    ]);
  });
}
