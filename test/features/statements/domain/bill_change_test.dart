import 'package:decimal/decimal.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pay_rent/core/money/money.dart';
import 'package:pay_rent/features/statements/domain/bill_change.dart';
import 'package:pay_rent/features/statements/domain/billing_period.dart';
import 'package:pay_rent/features/statements/domain/statement.dart';
import 'package:pay_rent/features/tariffs/domain/charge.dart';

Decimal d(String v) => Decimal.parse(v);

StatementLine metered(String quantity, String price, {int adjust = 0}) {
  final q = d(quantity);
  final p = d(price);
  return StatementLine(
    chargeId: 'water',
    title: 'Water',
    kind: ChargeKind.perUnit,
    unit: 'm3',
    quantity: q,
    unitPrice: p,
    amount: Money.minor(
      (q * p * Decimal.fromInt(100)).round().toBigInt().toInt(),
    ),
    adjustment: Money.minor(adjust),
  );
}

StatementLine fixed(String id, int minor) => StatementLine(
  chargeId: id,
  title: id,
  kind: ChargeKind.fixed,
  unit: QuantityUnits.month,
  quantity: Decimal.one,
  unitPrice: Decimal.parse((minor / 100).toString()),
  amount: Money.minor(minor),
);

Statement bill(int month, List<StatementLine> lines) => Statement(
  propertyId: 'p1',
  period: BillingPeriod.of(2026, month),
  status: StatementStatus.draft,
  lines: lines,
);

void main() {
  test('splits a metered line into usage and tariff', () {
    // 10 m³ × ₴30 = ₴300 → 12 m³ × ₴40 = ₴480.
    final change = compareBills(
      bill(11, [metered('12', '40')]),
      bill(10, [metered('10', '30')]),
    )!;

    expect(change.difference, const Money.minor(18000));
    expect(change.causes.keys, [ChangeCause.tariff, ChangeCause.usage]);
    expect(change.causes[ChangeCause.usage]!.amount, const Money.minor(6000));
    expect(change.causes[ChangeCause.tariff]!.amount, const Money.minor(12000));
    expect(change.causes[ChangeCause.usage]!.mainLine, 'Water');
    expect(change.incomplete, isFalse);
  });

  test('counts fixed, added, removed charges and adjustments', () {
    final change = compareBills(
      bill(11, [
        metered('10', '30', adjust: -5000),
        fixed('Rent', 1300000),
        fixed('Internet', 25000),
      ]),
      bill(10, [
        metered('10', '30'),
        fixed('Rent', 1200000),
        fixed('Gym', 90000),
      ]),
    )!;

    expect(change.causes[ChangeCause.fixed]!.amount, const Money.minor(100000));
    expect(change.causes[ChangeCause.added]!.mainLine, 'Internet');
    expect(
      change.causes[ChangeCause.removed]!.amount,
      const Money.minor(-90000),
    );
    expect(
      change.causes[ChangeCause.adjustments]!.amount,
      const Money.minor(-5000),
    );
    expect(change.causes.containsKey(ChangeCause.usage), isFalse);
    expect(change.difference, const Money.minor(100000 + 25000 - 90000 - 5000));
  });

  test('leaves out lines without an amount and says so', () {
    const missing = StatementLine(
      chargeId: 'water',
      title: 'Water',
      kind: ChargeKind.perUnit,
      unit: 'm3',
      issue: LineIssue.missingReading,
    );
    final change = compareBills(
      bill(11, [missing, fixed('Rent', 1200000)]),
      bill(10, [metered('10', '30'), fixed('Rent', 1200000)]),
    )!;

    expect(change.incomplete, isTrue);
    expect(change.causes, isEmpty);
    expect(change.difference, Money.zero);
  });

  test('has nothing to compare with an empty month', () {
    expect(compareBills(bill(11, [fixed('Rent', 1)]), bill(10, [])), isNull);
  });
}
