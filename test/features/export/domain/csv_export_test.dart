import 'package:decimal/decimal.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pay_rent/core/money/money.dart';
import 'package:pay_rent/features/export/domain/csv_export.dart';
import 'package:pay_rent/features/meters/domain/meter.dart';
import 'package:pay_rent/features/meters/domain/meter_type.dart';
import 'package:pay_rent/features/readings/domain/reading.dart';
import 'package:pay_rent/features/statements/domain/billing_period.dart';
import 'package:pay_rent/features/statements/domain/statement.dart';
import 'package:pay_rent/features/tariffs/domain/charge.dart';

void main() {
  test('writes readings with their usage, ISO dates and dot decimals', () {
    final meter = Meter(
      id: 'm1',
      propertyId: 'p1',
      type: MeterType.coldWater,
      unit: 'm3',
      digits: 5,
      fractionDigits: 3,
      installedAt: DateTime.utc(2026, 8),
      initialValue: Decimal.parse('100'),
    );
    final csv = CsvExport.readings(
      [meter],
      {
        'm1': [
          Reading(
            id: 'r1',
            meterId: 'm1',
            takenAt: DateTime.utc(2026, 9, 3),
            value: Decimal.parse('103.5'),
            source: ReadingSource.ocr,
            note: 'Kitchen, "left"',
          ),
        ],
      },
    );

    const header =
        'date,meter,serial,unit,value,value_night,usage,usage_night,'
        'source,note';
    expect(csv, startsWith(CsvExport.bom));
    expect(csv.substring(1).split('\r\n'), [
      header,
      '2026-09-03,cold_water,,m3,103.5,,3.5,,ocr,"Kitchen, ""left"""',
      '',
    ]);
  });

  test('writes month totals with payments', () {
    final statement = Statement(
      propertyId: 'p1',
      period: BillingPeriod.of(2026, 11),
      status: StatementStatus.closed,
      lines: const [
        StatementLine(
          chargeId: 'c1',
          title: 'Rent',
          kind: ChargeKind.fixed,
          unit: 'month',
          amount: Money.minor(1200000),
        ),
      ],
      paid: const Money.minor(50050),
      paidAt: DateTime.utc(2026, 12, 2),
    );

    expect(
      CsvExport.payments([statement]).split('\r\n')[1],
      '2026-11,closed,12000.00,500.50,2026-12-02,11499.50',
    );
    expect(
      CsvExport.billLines([statement]).split('\r\n')[1],
      '2026-11,Rent,fixed,,month,,12000.00,0.00,,12000.00',
    );
  });
}
