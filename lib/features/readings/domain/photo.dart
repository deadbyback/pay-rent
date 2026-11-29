import 'package:freezed_annotation/freezed_annotation.dart';

part 'photo.freezed.dart';

/// A stored photo of a meter, kept as evidence for a reading.
@freezed
abstract class Photo with _$Photo {
  const factory({
    required String id,

    /// Relative to the app's photo directory.
    required String path,

    /// SHA-256 of the file, hex encoded.
    required String sha256,
    required DateTime takenAt,
  }) = _Photo;
}
