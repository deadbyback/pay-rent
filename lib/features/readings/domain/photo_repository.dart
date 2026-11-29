import 'package:pay_rent/features/readings/domain/photo.dart';

/// Stores meter photos: the file in app storage and its record.
abstract interface class PhotoRepository {
  /// Copies the picture at [sourcePath] into app storage, hashes it and
  /// records it. The source file is left untouched.
  Future<Photo> import(String sourcePath, {required DateTime takenAt});

  Future<Photo?> findById(String id);

  /// Absolute path of the stored file.
  Future<String> absolutePath(Photo photo);
}
