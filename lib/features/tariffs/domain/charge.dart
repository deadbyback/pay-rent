import 'package:decimal/decimal.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:pay_rent/features/tariffs/domain/active_months.dart';

part 'charge.freezed.dart';

/// How a charge's monthly amount is computed (FR-14).
///
/// Stored by [dbName], so renaming an enum value never breaks old data.
enum ChargeKind {
  /// Price × consumption of a meter.
  perUnit(dbName: 'per_unit'),

  /// Price × the property's area.
  perArea(dbName: 'per_area'),

  /// The same amount every month.
  fixed(dbName: 'fixed'),

  /// Price × the number of residents.
  perPerson(dbName: 'per_person'),

  /// Price × a twelfth of the annual contracted capacity, whatever the
  /// meter shows, like gas distribution in Ukraine: the operator bills
  /// last gas year's consumption ÷ 12 × the tariff every month.
  perCapacity(dbName: 'per_capacity');

  new({required this.dbName});

  final String dbName;

  static ChargeKind fromDbName(String value) =>
      values.firstWhere((kind) => kind.dbName == value);
}

/// Which zone of a day/night meter a per-unit charge bills.
enum TariffZone {
  /// The whole consumption, for single-tariff meters.
  any(dbName: 'any'),
  day(dbName: 'day'),
  night(dbName: 'night');

  new({required this.dbName});

  final String dbName;

  static TariffZone fromDbName(String value) =>
      values.firstWhere((zone) => zone.dbName == value);
}

/// A price from [validFrom] until the next rate.
@freezed
abstract class TariffRate with _$TariffRate {
  const factory({required Decimal price, required DateTime validFrom}) =
      _TariffRate;
}

/// Something billed every month, with its price history.
@freezed
abstract class Charge with _$Charge {
  const factory({
    required String id,
    required String propertyId,
    required ChargeKind kind,
    required String title,
    String? meterId,
    @Default(TariffZone.any) TariffZone zone,
    @Default(ActiveMonths.all) ActiveMonths activeMonths,

    /// m³ a year a [ChargeKind.perCapacity] charge is billed by; `null`
    /// until the user enters it.
    Decimal? annualCapacity,

    /// Oldest first; never empty for a saved charge.
    @Default(<TariffRate>[]) List<TariffRate> rates,
  }) = _Charge;

  const new _();

  /// The price in effect on [day], or `null` before the first rate.
  /// Closed bills keep their own copy of prices, so a new rate never
  /// changes them (FR-20).
  Decimal? priceAt(DateTime day) => rateAt(day)?.price;

  /// The rate in effect on [day], or `null` before the first rate.
  TariffRate? rateAt(DateTime day) {
    TariffRate? result;
    for (final rate in rates) {
      if (rate.validFrom.isAfter(day)) break;
      result = rate;
    }
    return result;
  }

  /// The rate to show on [day]: the one in effect, or the first one while
  /// none has started yet.
  TariffRate? displayRate(DateTime day) => rateAt(day) ?? rates.firstOrNull;

  /// The latest rate, including one that starts later.
  TariffRate? get latestRate => rates.lastOrNull;

  bool isActiveIn(int month) => activeMonths.contains(month);
}

/// Fields needed to create a [Charge] with its first price.
@freezed
abstract class ChargeDraft with _$ChargeDraft {
  const factory({
    required String propertyId,
    required ChargeKind kind,
    required String title,
    required Decimal price,
    required DateTime validFrom,
    String? meterId,
    @Default(TariffZone.any) TariffZone zone,
    @Default(ActiveMonths.all) ActiveMonths activeMonths,
    Decimal? annualCapacity,
  }) = _ChargeDraft;
}
