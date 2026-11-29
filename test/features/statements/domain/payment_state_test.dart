import 'package:flutter_test/flutter_test.dart';
import 'package:pay_rent/core/money/money.dart';
import 'package:pay_rent/features/statements/domain/billing_period.dart';
import 'package:pay_rent/features/statements/domain/statement.dart';
import 'package:pay_rent/features/tariffs/domain/charge.dart';

void main() {
  Statement bill(
    int totalMinor, {
    int? paidMinor,
    StatementStatus status = StatementStatus.closed,
  }) => Statement(
    propertyId: 'p',
    period: BillingPeriod.of(2026, 11),
    status: status,
    lines: [
      StatementLine(
        chargeId: 'c',
        title: 'Rent',
        kind: ChargeKind.fixed,
        unit: QuantityUnits.month,
        amount: Money.minor(totalMinor),
      ),
    ],
    paid: paidMinor == null ? null : Money.minor(paidMinor),
  );

  test('a draft has no payment state', () {
    final draft = bill(1000, status: StatementStatus.draft);
    expect(draft.paymentState, isNull);
    expect(draft.needsPayment, isFalse);
  });

  test('compares the payments with the total', () {
    expect(bill(73053).paymentState, PaymentState.unpaid);
    expect(bill(73053, paidMinor: 7053).paymentState, PaymentState.underpaid);
    expect(bill(73053, paidMinor: 73053).paymentState, PaymentState.paid);
    expect(bill(73053, paidMinor: 80000).paymentState, PaymentState.overpaid);
  });

  test('a status of paid does not hide an underpayment', () {
    final s = bill(73053, paidMinor: 7053, status: StatementStatus.paid);
    expect(s.paymentState, PaymentState.underpaid);
    expect(s.needsPayment, isTrue);
    expect(s.balance, const Money.minor(66000));
    expect(s.paidShare, closeTo(7053 / 73053, 1e-9));
  });

  test('a bill with nothing to pay counts as paid', () {
    expect(bill(0).paymentState, PaymentState.paid);
    expect(bill(0).paidShare, 1);
  });

  test('the paid share stays within 0 and 1', () {
    expect(bill(1000).paidShare, 0);
    expect(bill(1000, paidMinor: 5000).paidShare, 1);
  });
}
