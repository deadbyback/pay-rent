import 'package:decimal/decimal.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pay_rent/core/db/app_database.dart';
import 'package:pay_rent/core/money/money.dart';
import 'package:pay_rent/core/widgets/night/night_plate.dart';
import 'package:pay_rent/core/widgets/night/night_status_chip.dart';
import 'package:pay_rent/features/properties/data/drift_property_repository.dart';
import 'package:pay_rent/features/properties/domain/property.dart';
import 'package:pay_rent/features/statements/data/drift_statement_repository.dart';
import 'package:pay_rent/features/statements/domain/billing_period.dart';
import 'package:pay_rent/features/statements/domain/statement.dart';
import 'package:pay_rent/features/tariffs/data/drift_charge_repository.dart';
import 'package:pay_rent/features/tariffs/domain/charge.dart';

import '../../../helpers/fakes.dart';
import '../../../helpers/pump_app.dart';
import '../../../helpers/test_database.dart';

void main() {
  late AppDatabase db;
  late SequentialIdGenerator ids;
  late FakeClock clock;
  late Property property;
  late Charge rent;

  setUp(() async {
    db = createTestDatabase();
    ids = SequentialIdGenerator();
    clock = FakeClock(testNow);
    property = await DriftPropertyRepository(
      db,
      ids,
      clock,
    ).create(const PropertyDraft(name: 'Flat', role: PropertyRole.tenant));
    rent = await DriftChargeRepository(db, ids, clock).create(
      ChargeDraft(
        propertyId: property.id,
        kind: ChargeKind.fixed,
        title: 'Rent',
        price: Decimal.parse('10000'),
        validFrom: DateTime.utc(2026, 9),
      ),
    );
  });

  tearDown(() => db.close());

  Future<void> closeAndPay(int month, int paidUah) async {
    final repo = DriftStatementRepository(db, ids, clock);
    await repo.close(
      propertyId: property.id,
      period: BillingPeriod.of(2026, month),
      lines: [
        StatementLine(
          chargeId: rent.id,
          title: 'Rent',
          kind: ChargeKind.fixed,
          unit: QuantityUnits.month,
          amount: const Money.minor(1000000),
        ),
      ],
      closedAt: DateTime.utc(2026, month, 28),
    );
    if (paidUah > 0) {
      final saved =
          await (db.select(db.statements)..where(
                (t) => t.period.equals(BillingPeriod.of(2026, month).key),
              ))
              .getSingle();
      await repo.addPayment(
        saved.id,
        paidAt: DateTime.utc(2026, month, 29),
        amount: Money.minor(paidUah * 100),
      );
    }
  }

  testWidgets('closed months show the plate, their status and what is left', (
    tester,
  ) async {
    await closeAndPay(9, 10000);
    await closeAndPay(10, 4000);
    await tester.pumpApp(database: db, night: true);
    await tester.tap(find.text('Bills'));
    await tester.pumpAndSettle();

    expect(find.byType(NightPlate), findsOneWidget);
    // 20 000 billed, 14 000 paid.
    expect(find.text('₴6,000.00'), findsWidgets);
    expect(
      find.textContaining('Paid ₴14,000.00 of ₴20,000.00'),
      findsOneWidget,
    );
    expect(find.textContaining('1 bill needs payment'), findsOneWidget);

    expect(find.text('Paid'), findsOneWidget);
    expect(find.text('Underpaid'), findsOneWidget);
    expect(find.text('Draft'), findsOneWidget);
    expect(find.byType(NightStatusChip), findsNWidgets(3));
    expect(find.text('₴6,000.00 left to pay'), findsOneWidget);
  });

  testWidgets('without a closed month there is no plate', (tester) async {
    await tester.pumpApp(database: db, night: true);
    await tester.tap(find.text('Bills'));
    await tester.pumpAndSettle();
    expect(find.byType(NightPlate), findsNothing);
    expect(find.byType(NightStatusChip), findsWidgets);
  });
}
