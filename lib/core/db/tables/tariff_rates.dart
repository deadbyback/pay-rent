import 'package:drift/drift.dart';
import 'package:pay_rent/core/db/tables/charges.dart';
import 'package:pay_rent/core/db/tables/sync_columns.dart';

/// A charge's price from [validFrom] until the next rate (FR-15).
@DataClassName('TariffRateRow')
@TableIndex(name: 'tariff_rates_charge_id', columns: {#chargeId})
class TariffRates extends Table with SyncColumns {
  TextColumn get chargeId => text().references(Charges, #id)();

  /// Decimal string in hryvnias, up to 4 decimal places, since tariffs
  /// such as 30.384 ₴/m³ are finer than a kopiyka: per unit, per m², per
  /// month or per person.
  TextColumn get price => text()();

  /// Calendar day the price starts (UTC midnight).
  DateTimeColumn get validFrom => dateTime()();
}
