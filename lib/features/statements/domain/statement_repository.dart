import 'package:pay_rent/core/money/money.dart';
import 'package:pay_rent/features/statements/domain/billing_period.dart';
import 'package:pay_rent/features/statements/domain/statement.dart';

abstract interface class StatementRepository {
  /// Stored statements of a property, oldest month first. A draft holds
  /// only its adjusted lines; a closed statement holds all of them.
  Stream<List<Statement>> watchByProperty(String propertyId);

  /// Sets the manual correction of a draft line. A zero amount without a
  /// comment removes it.
  Future<void> setAdjustment({
    required String propertyId,
    required BillingPeriod period,
    required StatementLine line,
    required Money amount,
    String? comment,
  });

  /// Fixes [lines] as the month's statement (FR-20).
  Future<void> close({
    required String propertyId,
    required BillingPeriod period,
    required List<StatementLine> lines,
    required DateTime closedAt,
  });

  /// Turns a closed statement back into a draft, keeping its adjustments.
  Future<void> reopen(String statementId);

  /// Adds a payment to a closed statement. Payments add up; the statement
  /// counts as paid once they cover its total.
  Future<void> addPayment(
    String statementId, {
    required DateTime paidAt,
    required Money amount,
  });

  /// Forgets all payments of a statement.
  Future<void> clearPayments(String statementId);
}
