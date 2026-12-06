import 'package:decimal/decimal.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pay_rent/core/db/app_database.dart';
import 'package:pay_rent/features/experiments/data/experiment_store.dart';
import 'package:pay_rent/features/meters/data/drift_meter_repository.dart';
import 'package:pay_rent/features/meters/domain/meter.dart';
import 'package:pay_rent/features/meters/domain/meter_type.dart';
import 'package:pay_rent/features/properties/data/drift_property_repository.dart';
import 'package:pay_rent/features/properties/domain/property.dart';
import 'package:pay_rent/features/readings/data/drift_reading_repository.dart';
import 'package:pay_rent/features/readings/domain/reading.dart';
import 'package:pay_rent/features/tariffs/data/drift_charge_repository.dart';
import 'package:pay_rent/features/tariffs/domain/charge.dart';

import '../../helpers/fakes.dart';
import '../../helpers/interactions.dart';
import '../../helpers/pump_app.dart';
import '../../helpers/test_database.dart';

/// The new design, picked by hand outside a test.
const Map<String, String> _fresh = {ExperimentStore.overrideKey: 'new'};

/// The bill flow of `bill_flow_test.dart` in the new ("L") design.
void main() {
  late AppDatabase db;
  late SequentialIdGenerator ids;
  late FakeClock clock;
  late Property property;
  late Meter water;
  late Charge rent;
  late Charge waterCharge;

  setUp(() async {
    db = createTestDatabase();
    ids = SequentialIdGenerator();
    clock = FakeClock(testNow);
    property = await DriftPropertyRepository(db, ids, clock).create(
      PropertyDraft(
        name: 'Flat',
        role: PropertyRole.tenant,
        areaM2: Decimal.parse('54.3'),
      ),
    );
    water = await DriftMeterRepository(db, ids, clock).create(
      MeterDraft.defaultsFor(
        propertyId: property.id,
        type: MeterType.coldWater,
        installedAt: DateTime.utc(2026, 8),
        initialValue: Decimal.parse('100'),
      ),
    );
    final charges = DriftChargeRepository(db, ids, clock);
    waterCharge = await charges.create(
      ChargeDraft(
        propertyId: property.id,
        kind: ChargeKind.perUnit,
        title: 'Cold water',
        price: Decimal.parse('30.384'),
        validFrom: DateTime.utc(2026, 8),
        meterId: water.id,
      ),
    );
    rent = await charges.create(
      ChargeDraft(
        propertyId: property.id,
        kind: ChargeKind.fixed,
        title: 'Rent',
        price: Decimal.parse('12000'),
        validFrom: DateTime.utc(2026, 8),
      ),
    );
  });

  tearDown(() => db.close());

  testWidgets('enters a missing reading, adjusts, closes and pays a month', (
    tester,
  ) async {
    await tester.pumpApp(database: db, preferences: _fresh);

    // The month shows an estimate until the water reading is in.
    expect(find.text('November 2026'), findsOneWidget);
    expect(find.text('Estimated total'), findsOneWidget);
    expect(find.text('₴12,000.00'), findsOneWidget);
    expect(find.text('Read 0 of 1'), findsOneWidget);

    await tester.tapAndSettle(
      find.descendant(
        of: find.byKey(Key('month.missing.${water.id}')),
        matching: find.text('Enter'),
      ),
    );
    await tester.enterKey('reading.value', '103,5');
    await tester.tapKey('reading.save');

    expect(find.text('Total'), findsOneWidget);
    expect(find.text('₴12,106.34'), findsOneWidget);
    expect(find.textContaining('Read 0'), findsNothing);
    expect(find.text('All readings are in'), findsOneWidget);
    expect(find.text('103.5 m³'), findsOneWidget);
    expect(find.text('Nov 29'), findsOneWidget);

    await tester.tapKey('month.openBill');
    expect(find.text('100 → 103.5 m³ · +3.5 m³ × ₴30.384'), findsOneWidget);
    // October had the rent only; its water reading was missing.
    expect(find.text('Against last month'), findsOneWidget);
    expect(find.text('No change'), findsOneWidget);
    expect(
      find.text('Lines still missing data in either month are left out.'),
      findsOneWidget,
    );
    expect(find.text('₴106.34'), findsOneWidget);

    // A discount on the rent.
    await tester.tapKey('bill.line.${rent.id}');
    await tester.enterKey('bill.adjust.amount', '-500');
    await tester.enterKey('bill.adjust.comment', 'Repairs');
    await tester.tapKey('bill.adjust.save');
    expect(find.text('Adjustment -₴500.00 · Repairs'), findsOneWidget);
    expect(find.text('₴11,606.34'), findsWidgets);

    await tester.tapKey('bill.close');
    await tester.tapKey('bill.close.confirm');
    expect(find.text('Unpaid'), findsOneWidget);
    expect(find.text('₴11,606.34 left to pay'), findsOneWidget);
    expect(find.byKey(const Key('bill.close')), findsNothing);

    // A new price does not change a closed month (FR-20).
    await DriftChargeRepository(db, ids, clock).setRate(
      rent.id,
      Decimal.parse('13000'),
      validFrom: DateTime.utc(2026, 11),
    );
    await tester.pumpAndSettle();
    expect(find.text('₴11,606.34'), findsWidgets);

    // A part payment leaves the rest to pay.
    await tester.tapKey('bill.addPayment');
    await tester.enterKey('bill.paid.amount', '6000');
    await tester.tapKey('bill.paid.save');
    expect(find.text('Underpaid'), findsOneWidget);
    expect(find.text('Paid ₴6,000.00 of ₴11,606.34'), findsOneWidget);
    expect(find.text('₴5,606.34 left to pay'), findsOneWidget);
    expect(find.text('Last payment on Nov 29, 2026'), findsOneWidget);
    expect(
      tester
          .widget<LinearProgressIndicator>(
            find.descendant(
              of: find.byKey(const Key('statement.paymentBar')),
              matching: find.byType(LinearProgressIndicator),
            ),
          )
          .value,
      closeTo(6000 / 11606.34, 0.0001),
    );

    // The dialog suggests the rest; paying more is an overpayment.
    await tester.tapKey('bill.addPayment');
    expect(find.text('5606.34'), findsOneWidget);
    await tester.enterKey('bill.paid.amount', '5700');
    await tester.tapKey('bill.paid.save');
    expect(find.text('Overpaid'), findsOneWidget);
    expect(find.text('Overpaid by ₴93.66'), findsOneWidget);

    await tester.tapKey('bill.markUnpaid');
    await tester.tapKey('bill.reopen');
    expect(find.text('Draft'), findsOneWidget);
    // Reopened, the month follows the new price and keeps the discount.
    expect(find.text('₴12,606.34'), findsWidgets);
    expect(find.text('Adjustment -₴500.00 · Repairs'), findsOneWidget);
  });

  testWidgets('"Mark as paid" in a reminder opens the payment dialog', (
    tester,
  ) async {
    final notifications = FakeNotificationService();
    await DriftReadingRepository(db, ids, clock).create(
      ReadingDraft(
        meterId: water.id,
        takenAt: DateTime.utc(2026, 11, 20),
        value: Decimal.parse('103.5'),
      ),
    );
    await tester.pumpApp(
      database: db,
      notifications: notifications,
      preferences: _fresh,
    );

    // A draft has to be closed first: no dialog.
    notifications.onTap!('/bills/2026-11?pay=1');
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('bill.paid.amount')), findsNothing);
    await tester.tapKey('bill.close');
    await tester.tapKey('bill.close.confirm');

    notifications.onTap!('/month');
    await tester.pumpAndSettle();
    notifications.onTap!('/bills/2026-11?pay=1');
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('bill.paid.amount')), findsOneWidget);
    await tester.tapKey('bill.paid.save');
    expect(find.text('Paid'), findsOneWidget);
  });

  testWidgets('a month with a missing reading cannot be closed', (
    tester,
  ) async {
    await tester.pumpApp(database: db, preferences: _fresh);
    await tester.tapAndSettle(find.text('Bills'));
    expect(find.text('November 2026'), findsOneWidget);
    expect(find.text('August 2026'), findsOneWidget);
    expect(find.text('July 2026'), findsNothing);

    await tester.tapKey('bills.2026-11');
    expect(find.text('No reading this month'), findsOneWidget);
    expect(find.byKey(Key('bill.line.${waterCharge.id}.fix')), findsOneWidget);
    expect(
      find.text('Fill in the missing lines to close the month.'),
      findsOneWidget,
    );
    final close = tester.widget<ButtonStyleButton>(
      find.byKey(const Key('bill.close')),
    );
    expect(close.onPressed, isNull);
  });

  testWidgets('the month switcher stops at the first and current month', (
    tester,
  ) async {
    await tester.pumpApp(database: db, preferences: _fresh);
    expect(
      tester.widget<IconButton>(find.byKey(const Key('month.next'))).onPressed,
      isNull,
    );
    for (var i = 0; i < 3; i++) {
      await tester.tapKey('month.previous');
    }
    expect(find.text('August 2026'), findsOneWidget);
    expect(
      tester
          .widget<IconButton>(find.byKey(const Key('month.previous')))
          .onPressed,
      isNull,
    );
  });
}
