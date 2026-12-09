import 'package:drift/drift.dart';
import 'package:pay_rent/core/db/tables/statements.dart';
import 'package:pay_rent/core/db/tables/sync_columns.dart';

/// One payment of a closed statement. Rows are only added and soft
/// deleted, never edited, so payments made on two devices both survive
/// sync (BACKEND.md §6.4).
@DataClassName('PaymentRow')
@TableIndex(name: 'payments_statement_id', columns: {#statementId})
class Payments extends Table with SyncColumns {
  TextColumn get statementId => text().references(Statements, #id)();

  /// Calendar day of the payment (UTC midnight).
  DateTimeColumn get paidAt => dateTime()();

  /// Positive amount in kopiykas.
  IntColumn get amountMinor =>
      // Drift's way to refer to the column in its own CHECK.
      // ignore: recursive_getters
      integer().check(amountMinor.isBiggerThanValue(0))();

  TextColumn get note => text().nullable()();
}
