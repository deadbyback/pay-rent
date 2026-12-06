import 'package:pay_rent/core/db/app_database.dart';
import 'package:pay_rent/features/readings/data/photo_date.dart';
import 'package:pay_rent/features/readings/data/photo_picker.dart';
import 'package:pay_rent/features/readings/domain/photo.dart';
import 'package:pay_rent/features/readings/domain/photo_repository.dart';

class FakePhotoPicker implements PhotoPicker {
  PhotoSource? lastSource;

  /// What the next pick returns.
  String? path = '/tmp/meter.jpg';

  @override
  Future<String?> pick(PhotoSource source) async {
    lastSource = source;
    return path;
  }
}

/// Records photos without touching files, which widget tests cannot wait
/// for.
class FakePhotoRepository implements PhotoRepository {
  new(this._db);

  final AppDatabase _db;
  var _next = 1;

  @override
  Future<Photo> import(String sourcePath, {required DateTime takenAt}) async {
    final photo = Photo(
      id: 'photo-${_next++}',
      path: sourcePath,
      sha256: 'abc',
      takenAt: takenAt,
    );
    await _db
        .into(_db.photos)
        .insert(
          PhotosCompanion.insert(
            id: photo.id,
            path: photo.path,
            sha256: photo.sha256,
            takenAt: takenAt,
            createdAt: takenAt,
            updatedAt: takenAt,
          ),
        );
    return photo;
  }

  @override
  Future<Photo?> findById(String id) async => null;

  @override
  Future<String> absolutePath(Photo photo) async => photo.path;
}

/// Answers with a fixed camera date for every picture.
class FakePhotoDateReader implements PhotoDateReader {
  /// What the camera wrote into the next pictures.
  DateTime? date;
  final paths = <String>[];

  @override
  Future<DateTime?> takenAt(String path) async {
    paths.add(path);
    return date;
  }
}
