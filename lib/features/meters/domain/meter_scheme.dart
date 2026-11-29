import 'package:freezed_annotation/freezed_annotation.dart';

part 'meter_scheme.freezed.dart';

/// How a meter splits consumption into tariff zones.
///
/// Stored by [dbName], so renaming an enum value never breaks old data.
enum MeterScheme {
  /// One reading, one price.
  single(dbName: 'single'),

  /// Separate day and night readings with their own prices.
  dayNight(dbName: 'day_night');

  new({required this.dbName});

  final String dbName;

  static MeterScheme fromDbName(String value) =>
      values.firstWhere((scheme) => scheme.dbName == value);
}

/// A [scheme] in effect from [validFrom] until the next change.
@freezed
abstract class MeterSchemeChange with _$MeterSchemeChange {
  const factory({required MeterScheme scheme, required DateTime validFrom}) =
      _MeterSchemeChange;
}
