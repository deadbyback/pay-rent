import 'package:decimal/decimal.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:pay_rent/core/money/money.dart';
import 'package:pay_rent/features/statements/domain/billing_period.dart';
import 'package:pay_rent/features/tariffs/domain/charge.dart';

part 'statement.freezed.dart';

/// Where a statement is in its life (FR-19).
enum StatementStatus {
  /// Recalculated from readings and tariffs whenever they change.
  draft(dbName: 'draft'),

  /// Fixed: later changes to readings or tariffs do not alter it.
  closed(dbName: 'closed'),

  /// Closed, and the payments cover the total.
  paid(dbName: 'paid');

  new({required this.dbName});

  final String dbName;

  static StatementStatus fromDbName(String value) =>
      values.firstWhere((status) => status.dbName == value);
}

/// How much of a closed bill the payments cover.
enum PaymentState {
  /// Nothing paid yet.
  unpaid,

  /// Paid less than the total.
  underpaid,

  /// Paid exactly the total.
  paid,

  /// Paid more than the total.
  overpaid,
}

/// Why a line has no amount yet.
enum LineIssue {
  /// The meter has no reading in the month.
  missingReading,

  /// A per-m² charge, but the property's area is not set.
  missingArea,

  /// A per-capacity charge without its annual capacity.
  missingCapacity,
}

/// Units of quantities that are not meter units.
abstract final class QuantityUnits {
  static const squareMeters = 'm2';
  static const month = 'month';
  static const person = 'person';

  /// Annual capacity of a per-capacity charge, m³ a year.
  static const cubicMetersPerYear = 'm3_year';
}

/// One charge in a month's statement: quantity × price, plus a manual
/// adjustment.
@freezed
abstract class StatementLine with _$StatementLine {
  const factory({
    required String chargeId,
    required String title,
    required ChargeKind kind,

    /// A meter unit such as `kWh`, or one of [QuantityUnits].
    required String unit,
    String? meterId,
    Decimal? quantity,
    Decimal? unitPrice,

    /// quantity × price rounded to kopiykas; null while [issue] is set.
    Money? amount,

    /// The meter values the consumption was taken from, when it came from
    /// one meter and one zone.
    Decimal? prevValue,
    Decimal? currValue,
    String? prevReadingId,
    String? currReadingId,
    @Default(Money.zero) Money adjustment,
    String? comment,
    LineIssue? issue,
  }) = _StatementLine;

  const new _();

  /// Amount with the adjustment, or `null` while the amount is unknown.
  Money? get total => switch (amount) {
    final a? => a + adjustment,
    null => null,
  };

  bool get isAdjusted => !adjustment.isZero || (comment?.isNotEmpty ?? false);
}

/// A month's bill: computed while a draft, stored once closed.
@freezed
abstract class Statement with _$Statement {
  const factory({
    required String propertyId,
    required BillingPeriod period,
    required StatementStatus status,
    required List<StatementLine> lines,

    /// The stored row; `null` for a draft nobody has adjusted yet.
    String? id,
    DateTime? closedAt,

    /// The day of the latest payment.
    DateTime? paidAt,

    /// Sum of all payments.
    Money? paid,
  }) = _Statement;

  const new _();

  /// Sum of the lines whose amount is known.
  Money get total => Money.sum([for (final line in lines) ?line.total]);

  /// Every line has an amount, so the month can be closed.
  bool get isComplete => lines.every((line) => line.issue == null);

  bool get isDraft => status == StatementStatus.draft;

  /// Sum of the payments, zero when nothing was paid.
  Money get paidTotal => paid ?? Money.zero;

  /// What is left to pay; negative when overpaid.
  Money get balance => total - paidTotal;

  /// How much of the bill is paid; `null` while a draft.
  PaymentState? get paymentState {
    if (isDraft) return null;
    if (balance.isZero) return PaymentState.paid;
    if (balance.isNegative) {
      return paidTotal.isZero ? PaymentState.paid : PaymentState.overpaid;
    }
    return paidTotal.isZero ? PaymentState.unpaid : PaymentState.underpaid;
  }

  /// Share of the total covered by the payments, from 0 to 1.
  double get paidShare {
    if (total.minor <= 0) return 1;
    return (paidTotal.minor / total.minor).clamp(0, 1).toDouble();
  }

  /// A closed bill with something still to pay.
  bool get needsPayment => switch (paymentState) {
    PaymentState.unpaid || PaymentState.underpaid => true,
    _ => false,
  };
}
