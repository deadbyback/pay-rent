import 'package:decimal/decimal.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:pay_rent/features/meters/domain/meter_scheme.dart';
import 'package:pay_rent/features/meters/domain/meter_type.dart';
import 'package:pay_rent/features/suppliers/domain/meter_supplier.dart';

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
    Decimal? initialValueNight,

    /// A photo showing [initialValue] on the meter, as proof.
    String? initialPhotoId,
    String? serial,
    String? replacedById,

    /// Who takes this meter's readings, if the user set it up.
    MeterSupplier? supplier,

    /// Zone scheme history, oldest first. Empty for meters without zones.
    @Default(<MeterSchemeChange>[]) List<MeterSchemeChange> schemes,
  }) = _Meter;

  const new _();

  /// A replaced meter is kept for history but takes no new readings.
  bool get isReplaced => replacedById != null;

  /// The scheme in effect at [moment]. The first change also covers the
  /// time before it; meters without zones are always [MeterScheme.single].
  MeterScheme schemeAt(DateTime moment) {
    if (schemes.isEmpty) return MeterScheme.single;
    var current = schemes.first.scheme;
    for (final change in schemes.skip(1)) {
      if (change.validFrom.isAfter(moment)) break;
      current = change.scheme;
    }
    return current;
  }

  /// The scheme of the latest change, including one that starts later.
  MeterScheme get latestScheme =>
      schemes.isEmpty ? MeterScheme.single : schemes.last.scheme;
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
    Decimal? initialValueNight,
    String? initialPhotoId,
    String? serial,
    @Default(MeterScheme.single) MeterScheme scheme,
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
