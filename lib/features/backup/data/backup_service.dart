import 'dart:convert';
import 'dart:io';

import 'package:archive/archive_io.dart';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:pay_rent/core/db/app_database.dart';
import 'package:pay_rent/core/time/clock.dart';
import 'package:pay_rent/features/backup/domain/backup_manifest.dart';
import 'package:pay_rent/features/readings/data/drift_photo_repository.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'backup_service.g.dart';

/// Full backups of the device's data (FR-29): a zip with a snapshot of the
/// database, the meter photos and a manifest.
///
/// ```text
/// manifest.json
/// pay_rent.sqlite
/// photos/<id>.jpg
/// ```
class BackupService {
  new(
    this._db,
    this._clock, {
    required this._photos,
    required this._work,
    this.openDatabase = _openFile,
  });

  static const manifestName = 'manifest.json';
  static const databaseName = 'pay_rent.sqlite';
  static const photosFolder = 'photos';

  final AppDatabase _db;
  final Clock _clock;
  final Future<Directory> Function() _photos;

  /// A scratch folder; its contents may be removed at any time.
  final Future<Directory> Function() _work;

  /// Opens a backed-up database file, migrating it to the current schema.
  final AppDatabase Function(File file) openDatabase;

  static AppDatabase _openFile(File file) => AppDatabase(NativeDatabase(file));

  /// Writes a backup into the scratch folder and returns its path.
  Future<String> create() async {
    final now = _clock.now();
    final dir = await _scratch('create');
    final snapshot = File(p.join(dir.path, databaseName));
    final escaped = snapshot.path.replaceAll("'", "''");
    // A consistent copy, even while the app keeps writing.
    await _db.customStatement("VACUUM INTO '$escaped'");

    final photos = await _photoFiles();
    final manifest = BackupManifest(
      schemaVersion: _db.schemaVersion,
      createdAt: now,
      properties: await _count(_db.properties),
      readings: await _count(_db.readings),
      photos: photos.length,
    );
    final day = now.toUtc().toIso8601String().substring(0, 10);
    final zipPath = p.join((await _work()).path, 'pay-rent-backup-$day.zip');
    final encoder = ZipFileEncoder()..create(zipPath);
    try {
      encoder.addArchiveFile(
        ArchiveFile.string(
          manifestName,
          const JsonEncoder.withIndent('  ').convert(manifest.toJson()),
        ),
      );
      await encoder.addFile(snapshot, databaseName);
      for (final photo in photos) {
        // Photos are JPEGs already: stored, not compressed again.
        await encoder.addFile(
          photo,
          '$photosFolder/${p.basename(photo.path)}',
          0,
        );
      }
    } finally {
      await encoder.close();
      await dir.delete(recursive: true);
    }
    return zipPath;
  }

  /// A path named [name] in the scratch folder, for files to share.
  /// Zips text [files] (name → content) into the scratch folder as
  /// [name] and returns its path.
  Future<String> zipTexts(String name, Map<String, String> files) async {
    final path = await scratchFile(name);
    final encoder = ZipFileEncoder()..create(path);
    try {
      for (final MapEntry(key: file, value: text) in files.entries) {
        encoder.addArchiveFile(ArchiveFile.string(file, text));
      }
    } finally {
      await encoder.close();
    }
    return path;
  }

  Future<String> scratchFile(String name) async {
    final dir = await (await _work()).create(recursive: true);
    return p.join(dir.path, name);
  }

  /// Reads the manifest of the backup at [zipPath], checking that it can
  /// be restored. Throws [BackupException] otherwise.
  Future<BackupManifest> inspect(String zipPath) async {
    final (manifest, _) = await _open(zipPath, extractTo: null);
    return manifest;
  }

  /// Replaces all data on the device with the backup at [zipPath].
  ///
  /// The backup is checked and migrated to the current schema in a scratch
  /// copy first; nothing changes on the device unless that succeeds.
  Future<BackupManifest> restore(String zipPath) async {
    final dir = await _scratch('restore');
    try {
      final (manifest, _) = await _open(zipPath, extractTo: dir);
      final file = File(p.join(dir.path, databaseName));
      final restored = openDatabase(file);
      try {
        // Opening runs the migrations; a broken file fails here.
        await restored.customSelect('SELECT count(*) FROM properties').get();
      } on Object {
        throw const BackupException(BackupError.damaged);
      } finally {
        await restored.close();
      }
      await _replaceDatabase(file);
      await _replacePhotos(Directory(p.join(dir.path, photosFolder)));
      return manifest;
    } finally {
      if (dir.existsSync()) await dir.delete(recursive: true);
    }
  }

  Future<(BackupManifest, Archive)> _open(
    String zipPath, {
    required Directory? extractTo,
  }) async {
    final input = InputFileStream(zipPath);
    try {
      final Archive archive;
      try {
        archive = ZipDecoder().decodeStream(input);
      } on Object {
        throw const BackupException(BackupError.notABackup);
      }
      final manifestFile = archive.findFile(manifestName);
      if (manifestFile == null) {
        throw const BackupException(BackupError.notABackup);
      }
      final Object? json;
      try {
        json = jsonDecode(utf8.decode(manifestFile.content));
      } on FormatException {
        throw const BackupException(BackupError.damaged);
      }
      if (json is! Map<String, Object?>) {
        throw const BackupException(BackupError.damaged);
      }
      final manifest = BackupManifest.fromJson(json);
      if (manifest.formatVersion > BackupManifest.currentFormat ||
          manifest.schemaVersion > _db.schemaVersion) {
        throw const BackupException(BackupError.tooNew);
      }
      final database = archive.findFile(databaseName);
      if (database == null) throw const BackupException(BackupError.damaged);
      if (extractTo != null) {
        _extract(database, File(p.join(extractTo.path, databaseName)));
        final photos = Directory(p.join(extractTo.path, photosFolder))
          ..createSync();
        for (final entry in archive.files) {
          if (!entry.isFile || p.dirname(entry.name) != photosFolder) continue;
          // Only plain names: nothing may land outside the photo folder.
          final name = p.basename(entry.name);
          if (name.isEmpty || name.startsWith('.')) continue;
          _extract(entry, File(p.join(photos.path, name)));
        }
      }
      return (manifest, archive);
    } finally {
      await input.close();
    }
  }

  static void _extract(ArchiveFile entry, File target) {
    final output = OutputFileStream(target.path);
    try {
      entry.writeContent(output);
    } finally {
      output.closeSync();
    }
  }

  /// Copies every table of [file] over the live database in one
  /// transaction, so open screens update in place.
  Future<void> _replaceDatabase(File file) async {
    final escaped = file.path.replaceAll("'", "''");
    await _db.customStatement("ATTACH DATABASE '$escaped' AS backup");
    try {
      await _db.transaction(() async {
        await _db.customStatement('PRAGMA defer_foreign_keys = ON');
        final tables = _db.allTables.toList();
        for (final table in tables.reversed) {
          await _db.customStatement('DELETE FROM "${table.actualTableName}"');
        }
        // The sync queue is not copied: the triggers queue every restored
        // row, since a restore is a bulk edit (BACKEND.md §7.8).
        for (final table in tables) {
          if (AppDatabase.localTables.contains(table.actualTableName)) continue;
          final columns = [for (final c in table.$columns) '"${c.name}"']
              .join(', ');
          await _db.customStatement(
            'INSERT INTO "${table.actualTableName}" ($columns) '
            'SELECT $columns FROM backup."${table.actualTableName}"',
          );
        }
      });
    } finally {
      await _db.customStatement('DETACH DATABASE backup');
    }
    _db.notifyUpdates({
      for (final table in _db.allTables) TableUpdate.onTable(table),
    });
  }

  Future<void> _replacePhotos(Directory restored) async {
    final target = await _photos();
    if (target.existsSync()) await target.delete(recursive: true);
    await target.create(recursive: true);
    await for (final entity in restored.list()) {
      if (entity is File) {
        await entity.copy(p.join(target.path, p.basename(entity.path)));
      }
    }
  }

  Future<List<File>> _photoFiles() async {
    final dir = await _photos();
    if (!dir.existsSync()) return const [];
    return [
      await for (final entity in dir.list())
        if (entity is File) entity,
    ]..sort((a, b) => a.path.compareTo(b.path));
  }

  Future<int> _count(TableInfo<Table, Object?> table) async {
    final rows = await _db
        .customSelect(
          'SELECT count(*) AS n FROM "${table.actualTableName}" '
          'WHERE deleted_at IS NULL',
        )
        .getSingle();
    return rows.read<int>('n');
  }

  Future<Directory> _scratch(String name) async {
    final dir = Directory(
      p.join(
        (await _work()).path,
        '$name-${_clock.now().microsecondsSinceEpoch}',
      ),
    );
    if (dir.existsSync()) await dir.delete(recursive: true);
    return await dir.create(recursive: true);
  }
}

@Riverpod(keepAlive: true)
BackupService backupService(Ref ref) => BackupService(
  ref.watch(appDatabaseProvider),
  ref.watch(clockProvider),
  photos: appPhotoDirectory,
  work: () async =>
      Directory(p.join((await getTemporaryDirectory()).path, 'backup')),
);
