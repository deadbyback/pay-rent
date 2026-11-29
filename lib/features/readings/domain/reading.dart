import 'package:decimal/decimal.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'reading.freezed.dart';

/// Where a reading's value came from (FR-13).
///
/// Stored by [dbName], so renaming an enum value never breaks old data.
enum ReadingSource {
  /// Typed by the user.
  manual(dbName: 'manual'),

  /// Recognized from a photo and accepted as is.
  ocr(dbName: 'ocr'),

  /// Recognized from a photo, then corrected by the user.
  ocrEdited(dbName: 'ocr_edited');

  new({required this.dbName});

  final String dbName;

  static ReadingSource fromDbName(String value) =>
      values.firstWhere((source) => source.dbName == value);
}

/// What a meter showed on a day.
@freezed
abstract class Reading with _$Reading {
  const factory({
    required String id,
    required String meterId,

    /// Calendar day (UTC midnight). A meter has at most one reading a day.
    required DateTime takenAt,

    /// The day zone for day/night meters.
    required Decimal value,
    required ReadingSource source,
    Decimal? valueNight,
    String? photoId,
    String? note,
  }) = _Reading;
}

/// Fields needed to create a [Reading]; the repository assigns the id.
@freezed
abstract class ReadingDraft with _$ReadingDraft {
  const factory({
    required String meterId,
    required DateTime takenAt,
    required Decimal value,
    @Default(ReadingSource.manual) ReadingSource source,
    Decimal? valueNight,
    String? photoId,
    String? note,
  }) = _ReadingDraft;
}
