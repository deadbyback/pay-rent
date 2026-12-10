import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:drift/drift.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:pay_rent/core/db/app_database.dart';
import 'package:pay_rent/core/ids/id_generator.dart';
import 'package:pay_rent/core/time/clock.dart';
import 'package:pay_rent/features/readings/data/reading_mapper.dart';
import 'package:pay_rent/features/readings/domain/photo.dart';
import 'package:pay_rent/features/readings/domain/photo_repository.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'drift_photo_repository.g.dart';

/// Keeps photo files in [_directory] and their records in the database.
class DriftPhotoRepository implements PhotoRepository {
  new(this._db, this._ids, this._clock, this._directory);

  final AppDatabase _db;
  final IdGenerator _ids;
  final Clock _clock;

  /// Resolves the photo directory; created on first use.
  final Future<Directory> Function() _directory;

  @override
  Future<Photo> import(String sourcePath, {required DateTime takenAt}) async {
    final source = File(sourcePath);
    final id = _ids.newId();
    final extension = p.extension(sourcePath).toLowerCase();
    final relative = '$id${extension.isEmpty ? '.jpg' : extension}';
    final directory = await _directory();
    await directory.create(recursive: true);
    final target = await source.copy(p.join(directory.path, relative));
    final digest = await sha256.bind(target.openRead()).first;

    final photo = Photo(
      id: id,
      path: relative,
      sha256: digest.toString(),
      takenAt: takenAt,
    );
    final now = _clock.now();
    try {
      await _db
          .into(_db.photos)
          .insert(
            PhotosCompanion.insert(
              id: photo.id,
              path: photo.path,
              sha256: photo.sha256,
              takenAt: photo.takenAt,
              createdAt: now,
              updatedAt: now,
            ),
          );
    } on Object {
      // No record, no file: never leave an orphan behind.
      await target.delete();
      rethrow;
    }
    return photo;
  }

  @override
  Future<Photo?> findById(String id) async {
    final row = await (_db.select(
      _db.photos,
    )..where((r) => r.id.equals(id) & r.deletedAt.isNull())).getSingleOrNull();
    // A photo row that came from the server has no file here: sync carries
    // the rows, not the pictures yet.
    if (row == null || row.path.isEmpty) return null;
    return row.toDomain();
  }

  @override
  Future<String> absolutePath(Photo photo) async =>
      p.join((await _directory()).path, photo.path);
}

/// Where meter photos are stored on the device.
Future<Directory> appPhotoDirectory() async =>
    Directory(p.join((await getApplicationSupportDirectory()).path, 'photos'));

@Riverpod(keepAlive: true)
PhotoRepository photoRepository(Ref ref) => DriftPhotoRepository(
  ref.watch(appDatabaseProvider),
  ref.watch(idGeneratorProvider),
  ref.watch(clockProvider),
  appPhotoDirectory,
);
