import 'package:drift/drift.dart';
import 'package:pay_rent/core/db/tables/charges.dart';
import 'package:pay_rent/core/db/tables/statements.dart';
import 'package:pay_rent/core/db/tables/sync_columns.dart';

/// A line of a statement. In a draft only the adjustment is stored; a
/// closed statement keeps a copy of the title, price and quantity, so
/// later tariff changes never alter it (FR-20).
@DataClassName('StatementLineRow')
@TableIndex(name: 'statement_lines_statement_id', columns: {#statementId})
class StatementLines extends Table with SyncColumns {
  TextColumn get statementId => text().references(Statements, #id)();

  TextColumn get chargeId => text().references(Charges, #id)();

  /// Order of the line in the statement.
  IntColumn get position => integer().withDefault(const Constant(0))();

  TextColumn get title => text()();

  /// `per_unit`, `per_area`, `fixed` or `per_person`.
  TextColumn get kind => text()();

  /// What the quantity counts: a meter unit such as `kWh`, or `m2`,
  /// `month` or `person`.
  TextColumn get unit => text()();

  TextColumn get meterId => text().nullable()();

  /// Decimal strings; null in a draft.
  TextColumn get quantity => text().nullable()();

  TextColumn get unitPrice => text().nullable()();

  IntColumn get amountMinor => integer().nullable()();

  /// Meter values the consumption was taken from, as decimal strings.
  TextColumn get prevValue => text().nullable()();

  TextColumn get currValue => text().nullable()();

  TextColumn get prevReadingId => text().nullable()();

  TextColumn get currReadingId => text().nullable()();

  /// Manual correction in kopiykas, positive or negative (FR-21).
  IntColumn get adjustmentMinor => integer().withDefault(const Constant(0))();

  TextColumn get comment => text().nullable()();
}
