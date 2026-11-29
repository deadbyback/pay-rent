import 'package:decimal/decimal.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:pay_rent/features/meters/domain/meter_type.dart';

part 'meter.freezed.dart';

/// A physical meter in a property.
@freezed
abstract class Meter with _$Meter {
  const factory({
    required String id,
    required String propertyId,
    required MeterType type,
    required String unit,
    required int digits,
    required int fractionDigits,
    required DateTime installedAt,
    required Decimal initialValue,
    String? serial,
    String? replacedById,
  }) = _Meter;

  const new _();

  /// A replaced meter is kept for history but takes no new readings.
  bool get isReplaced => replacedById != null;
}

/// Fields needed to create a [Meter]; the repository assigns the id.
@freezed
abstract class MeterDraft with _$MeterDraft {
  const factory({
    required String propertyId,
    required MeterType type,
    required String unit,
    required int digits,
    required int fractionDigits,
    required DateTime installedAt,
    required Decimal initialValue,
    String? serial,
  }) = _MeterDraft;

  /// A draft with the usual unit and drum layout for [type].
  factory defaultsFor({
    required String propertyId,
    required MeterType type,
    required DateTime installedAt,
    Decimal? initialValue,
  }) => MeterDraft(
    propertyId: propertyId,
    type: type,
    unit: type.unit,
    digits: type.digits,
    fractionDigits: type.fractionDigits,
    installedAt: installedAt,
    initialValue: initialValue ?? Decimal.zero,
  );
}
