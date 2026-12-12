import 'package:decimal/decimal.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pay_rent/app/theme/night_tokens.dart';
import 'package:pay_rent/core/money/money.dart';
import 'package:pay_rent/features/export/domain/bill_document.dart';
import 'package:pay_rent/features/export/presentation/bill_image.dart';
import 'package:pay_rent/features/export/presentation/bill_texts.dart';
import 'package:pay_rent/features/meters/domain/meter.dart';
import 'package:pay_rent/features/meters/domain/meter_type.dart';
import 'package:pay_rent/features/properties/domain/property.dart';
import 'package:pay_rent/features/statements/domain/billing_period.dart';
import 'package:pay_rent/features/statements/domain/statement.dart';
import 'package:pay_rent/features/tariffs/domain/charge.dart';
import 'package:pay_rent/l10n/l10n.dart';

BillDocument _document() {
  final meter = Meter(
    id: 'w',
    propertyId: 'p',
    type: MeterType.coldWater,
    unit: 'm3',
    digits: 5,
    fractionDigits: 3,
    installedAt: DateTime.utc(2026, 8),
    initialValue: Decimal.parse('100'),
    serial: '12345',
  );
  final document = BillDocument(
    property: const Property(
      id: 'p',
      name: 'Квартира',
      role: PropertyRole.tenant,
      address: 'вул. Хрещатик, 1',
    ),
    statement: Statement(
      propertyId: 'p',
      period: BillingPeriod.of(2026, 11),
      status: StatementStatus.closed,
      paid: const Money.minor(7053),
      lines: [
        StatementLine(
          chargeId: 'c',
          title: 'Холодна вода',
          kind: ChargeKind.perUnit,
          unit: 'm3',
          meterId: 'w',
          quantity: Decimal.parse('3.5'),
          unitPrice: Decimal.parse('30.384'),
          amount: const Money.minor(10634),
          prevValue: Decimal.parse('103.5'),
          currValue: Decimal.parse('107'),
          adjustment: const Money.minor(-500),
          comment: 'Перерахунок',
        ),
      ],
    ),
    readings: [
      MeterReadingRow(
        meter: meter,
        previousDate: DateTime.utc(2026, 10, 30),
        previous: Decimal.parse('103.5'),
        currentDate: DateTime.utc(2026, 11, 28),
        current: Decimal.parse('107'),
        usage: Decimal.parse('3.5'),
        photos: [
          EvidencePhoto(
            path: '/nonexistent/w.png',
            takenAt: DateTime.utc(2026, 11, 28, 9),
            readingId: 'r',
            sha256: 'ab' * 32,
          ),
        ],
      ),
    ],
  );
  return document;
}

void main() {
  setUpAll(initializeDateFormatting);

  testWidgets('the picture is in the Brand theme with the total plate', (
    tester,
  ) async {
    final texts = BillTexts(lookupAppLocalizations(const Locale('en')));
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: MediaQuery(
          data: const MediaQueryData(size: Size(600, 1200)),
          child: SingleChildScrollView(
            child: SizedBox(
              width: 600,
              child: BillImage(
                document: _document(),
                texts: texts,
                createdAt: DateTime.utc(2026, 11, 29),
              ),
            ),
          ),
        ),
      ),
    );
    const brand = NightTokens.brand;
    expect(
      find.byWidgetPredicate((w) => w is Container && w.color == brand.bg),
      findsOneWidget,
    );
    expect(
      find.byWidgetPredicate(
        (w) =>
            w is DecoratedBox &&
            w.decoration is BoxDecoration &&
            (w.decoration as BoxDecoration).gradient == brand.plateGradient,
      ),
      findsOneWidget,
    );
    expect(find.text('Photos attached: 1'), findsOneWidget);
    expect(find.text('Total'), findsWidgets);
  });

  testWidgets('without photos the picture does not mention them', (
    tester,
  ) async {
    final texts = BillTexts(lookupAppLocalizations(const Locale('en')));
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: MediaQuery(
          data: const MediaQueryData(size: Size(600, 1200)),
          child: SingleChildScrollView(
            child: SizedBox(
              width: 600,
              child: BillImage(
                document: _document(),
                texts: texts,
                createdAt: DateTime.utc(2026, 11, 29),
                photos: false,
              ),
            ),
          ),
        ),
      ),
    );
    expect(find.textContaining('Photos attached'), findsNothing);
  });
}
