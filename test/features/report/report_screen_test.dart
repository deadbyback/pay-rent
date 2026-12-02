import 'package:decimal/decimal.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pay_rent/core/db/app_database.dart';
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

void main() {
  late AppDatabase db;

  setUp(() async {
    db = createTestDatabase();
    final ids = SequentialIdGenerator();
    final clock = FakeClock(testNow);
    final property = await DriftPropertyRepository(
      db,
      ids,
      clock,
    ).create(const PropertyDraft(name: 'Flat', role: PropertyRole.tenant));
    final water = await DriftMeterRepository(db, ids, clock).create(
      MeterDraft.defaultsFor(
        propertyId: property.id,
        type: MeterType.coldWater,
        installedAt: DateTime.utc(2026, 8),
        initialValue: Decimal.parse('100'),
      ),
    );
    final readings = DriftReadingRepository(db, ids, clock);
    for (final (month, value) in [(9, '103'), (10, '107'), (11, '110')]) {
      await readings.create(
        ReadingDraft(
          meterId: water.id,
          takenAt: DateTime.utc(2026, month, 25),
          value: Decimal.parse(value),
        ),
      );
    }
    final charges = DriftChargeRepository(db, ids, clock);
    await charges.create(
      ChargeDraft(
        propertyId: property.id,
        kind: ChargeKind.perUnit,
        title: 'Cold water',
        price: Decimal.parse('30'),
        validFrom: DateTime.utc(2026, 8),
        meterId: water.id,
      ),
    );
    await charges.create(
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

  testWidgets('shows totals, shares and data completeness', (tester) async {
    await tester.pumpApp(database: db);
    await tester.tap(find.text('Bills'));
    await tester.pumpAndSettle();
    await tester.tapKey('bills.report');

    expect(find.text('Report'), findsOneWidget);
    // Aug: water only, no reading; Sep–Nov: rent + 3, 4, 3 m³ × ₴30.
    final total = find.byKey(const Key('report.total'));
    expect(
      find.descendant(of: total, matching: find.text('₴30,300.00')),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.byKey(const Key('report.max')),
        matching: find.text('₴10,120.00'),
      ),
      findsOneWidget,
    );
    expect(find.text('Rent'), findsOneWidget);

    // Six months still hold everything since August.
    await tester.tapAndSettle(find.text('6 mo'));
    expect(
      find.descendant(of: total, matching: find.text('₴30,300.00')),
      findsOneWidget,
    );
    await tester.scrollUntilVisible(
      find.byKey(const Key('report.data')),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    expect(find.byKey(const Key('report.data')), findsOneWidget);
  });
}
