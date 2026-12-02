import 'package:flutter_test/flutter_test.dart';
import 'package:pay_rent/core/money/money.dart';
import 'package:pay_rent/features/report/domain/report.dart';
import 'package:pay_rent/features/statements/domain/billing_period.dart';
import 'package:pay_rent/features/statements/domain/statement.dart';
import 'package:pay_rent/features/tariffs/domain/charge.dart';

StatementLine line(String title, int? minor) => StatementLine(
  chargeId: title,
  title: title,
  kind: ChargeKind.fixed,
  unit: 'month',
  amount: minor == null ? null : Money.minor(minor),
  issue: minor == null ? LineIssue.missingReading : null,
);

Statement month(int m, List<StatementLine> lines) => Statement(
  propertyId: 'p1',
  period: BillingPeriod.of(2026, m),
  status: StatementStatus.draft,
  lines: lines,
);

void main() {
  test('sums the period, averages billed months and finds the maximum', () {
    final report = buildReport([
      month(8, []),
      month(9, [line('Rent', 10000), line('Water', 2000)]),
      month(10, [line('Rent', 10000), line('Water', 4000)]),
      month(11, [line('Rent', 10000), line('Water', null)]),
    ]);

    expect(report.months.map((m) => m.data), [
      MonthData.empty,
      MonthData.complete,
      MonthData.complete,
      MonthData.partial,
    ]);
    expect(report.total, const Money.minor(36000));
    expect(report.average, const Money.minor(12000));
    expect(report.maxMonth?.period, BillingPeriod.of(2026, 10));
    expect(report.services, ['Rent', 'Water']);
    expect(report.shares.first.share, closeTo(30000 / 36000, 1e-9));
  });

  test('is empty without bills', () {
    final report = buildReport([month(11, [])]);

    expect(report.total, Money.zero);
    expect(report.average, Money.zero);
    expect(report.maxMonth, isNull);
    expect(report.shares, isEmpty);
  });
}
