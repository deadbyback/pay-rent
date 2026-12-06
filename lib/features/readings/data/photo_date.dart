import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:image/image.dart' as img;
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'photo_date.g.dart';

/// Tells when a picture was taken, from the camera's own record in it.
/// An interface so tests need no picture files.
abstract interface class PhotoDateReader {
  /// The moment the camera wrote into the picture at [path], in the
  /// phone's local time; `null` when the picture says nothing.
  Future<DateTime?> takenAt(String path);
}

/// Reads the EXIF date of a JPEG. The gallery picker keeps it when it
/// shrinks the picture.
class ExifPhotoDateReader implements PhotoDateReader {
  const new();

  @override
  Future<DateTime?> takenAt(String path) async {
    try {
      final bytes = await File(path).readAsBytes();
      return await compute(_readExifDate, bytes);
    } on Object {
      return null;
    }
  }
}

DateTime? _readExifDate(Uint8List bytes) {
  final exif = img.decodeJpgExif(bytes);
  if (exif == null) return null;
  // The shutter moment and the digitizing one live in the EXIF sub-IFD,
  // which ExifData.getTag doesn't search; the last edit is in IFD0.
  final candidates = [
    exif.exifIfd[0x9003],
    exif.exifIfd[0x9004],
    exif.imageIfd[0x0132],
  ];
  for (final value in candidates) {
    final date = parseExifDate(value?.toString());
    if (date != null) return date;
  }
  return null;
}

final _exifDate = RegExp(
  r'^\s*(\d{4}):(\d{2}):(\d{2})[ T](\d{2}):(\d{2})(?::(\d{2}))?',
);

/// Parses an EXIF date like `2026:11:30 18:42:07`, which carries no time
/// zone: it is the phone's wall clock, kept as local time. Blank or
/// zeroed dates, as some cameras write, give `null`.
DateTime? parseExifDate(String? text) {
  final match = _exifDate.firstMatch(text ?? '');
  if (match == null) return null;
  final parts = [for (var i = 1; i <= 6; i++) int.parse(match.group(i) ?? '0')];
  final [year, month, day, hour, minute, second] = parts;
  if (year < 1990 ||
      month < 1 ||
      month > 12 ||
      day < 1 ||
      day > 31 ||
      hour > 23 ||
      minute > 59 ||
      second > 59) {
    return null;
  }
  final date = DateTime(year, month, day, hour, minute, second);
  // Rejects dates like February 31, which DateTime would roll over.
  if (date.month != month || date.day != day) return null;
  return date;
}

@Riverpod(keepAlive: true)
PhotoDateReader photoDateReader(Ref ref) => const ExifPhotoDateReader();
