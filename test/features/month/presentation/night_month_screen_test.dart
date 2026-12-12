import 'package:decimal/decimal.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pay_rent/core/db/app_database.dart';
import 'package:pay_rent/core/widgets/night/night_meter_row.dart';
import 'package:pay_rent/core/widgets/night/night_plate.dart';
import 'package:pay_rent/features/meters/data/drift_meter_repository.dart';
import 'package:pay_rent/features/meters/domain/meter.dart';
import 'package:pay_rent/features/meters/domain/meter_type.dart';
import 'package:pay_rent/features/properties/data/drift_property_repository.dart';
import 'package:pay_rent/features/properties/domain/property.dart';
import 'package:pay_rent/features/readings/data/drift_reading_repository.dart';
import 'package:pay_rent/features/readings/domain/reading.dart';
import 'package:pay_rent/features/tariffs/data/drift_charge_repository.dart';
import 'package:pay_rent/features/tariffs/domain/charge.dart';

import '../../../helpers/fakes.dart';
import '../../../helpers/interactions.dart';
import '../../../helpers/pump_app.dart';
import '../../../helpers/test_database.dart';

void main() {
  late AppDatabase db;
  late SequentialIdGenerator ids;
  late FakeClock clock;
  late Meter water;

  setUp(() async {
    db = createTestDatabase();
    ids = SequentialIdGenerator();
    clock = FakeClock(testNow);
    final property = await DriftPropertyRepository(
      db,
      ids,
      clock,
    ).create(const PropertyDraft(name: 'Flat', role: PropertyRole.tenant));
    water = await DriftMeterRepository(db, ids, clock).create(
      MeterDraft.defaultsFor(
        propertyId: property.id,
        type: MeterType.coldWater,
        installedAt: DateTime.utc(2026, 8),
        initialValue: Decimal.parse('100'),
      ),
    );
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
        price: Decimal.parse('12000'),
        validFrom: DateTime.utc(2026, 8),
      ),
    );
  });

  tearDown(() => db.close());

  testWidgets('the plate shows the month, the amount and the progress', (
    tester,
  ) async {
    await tester.pumpApp(database: db, night: true);
    expect(find.byType(NightPlate), findsOneWidget);
    expect(find.text('November 2026 · Draft'), findsOneWidget);
    expect(find.text('₴12,000.00'), findsWidgets);
    expect(find.text('Read 0 of 1'), findsOneWidget);
    // The unread meter shows no cost, not a zero.
    expect(find.text('₴0.00'), findsNothing);
  });

  testWidgets('a row opens its actions on tap and one row at a time', (
    tester,
  ) async {
    await tester.pumpApp(database: db, night: true);
    expect(find.byType(NightMeterRow), findsOneWidget);
    // The drum and the buttons stay hidden until the row is tapped.
    expect(find.byKey(Key('month.scan.${water.id}')), findsNothing);

    await tester.tapAndSettle(find.byKey(Key('month.meter.${water.id}')));
    expect(find.byKey(Key('month.scan.${water.id}')), findsOneWidget);
    expect(find.byKey(Key('month.missing.${water.id}')), findsOneWidget);
    expect(find.text('Previous reading'), findsOneWidget);

    // The open card is tall: tap its header, not its middle.
    await tester.tapAndSettle(find.text('Cold water'));
    expect(find.byKey(Key('month.scan.${water.id}')), findsNothing);
  });

  testWidgets('a read meter shows its reading, cost and change', (
    tester,
  ) async {
    await DriftReadingRepository(db, ids, clock).create(
      ReadingDraft(
        meterId: water.id,
        takenAt: DateTime.utc(2026, 11, 20),
        value: Decimal.parse('110'),
      ),
    );
    await tester.pumpApp(database: db, night: true);
    expect(find.text('Read 1 of 1'), findsNothing);
    expect(find.text('All readings are in'), findsOneWidget);
    expect(find.textContaining('110'), findsWidgets);
    // Ten units at 30 on top of the rent.
    expect(find.text('₴300.00'), findsOneWidget);
    expect(find.text('+10 m³'), findsOneWidget);

    await tester.tapAndSettle(find.byKey(Key('month.meter.${water.id}')));
    expect(find.byKey(Key('month.edit.${water.id}')), findsOneWidget);
    expect(find.byKey(Key('month.scan.${water.id}')), findsNothing);
  });

  Future<void> readThreeMonths() async {
    final readings = DriftReadingRepository(db, ids, clock);
    for (final (date, value) in [
      (DateTime.utc(2026, 8, 31), '110'),
      (DateTime.utc(2026, 9, 30), '120'),
      (DateTime.utc(2026, 10, 31), '130'),
    ]) {
      await readings.create(
        ReadingDraft(
          meterId: water.id,
          takenAt: date,
          value: Decimal.parse(value),
        ),
      );
    }
  }

  testWidgets('a jump in usage is flagged in the row and explained', (
    tester,
  ) async {
    await readThreeMonths();
    await DriftReadingRepository(db, ids, clock).create(
      ReadingDraft(
        meterId: water.id,
        takenAt: DateTime.utc(2026, 11, 20),
        value: Decimal.parse('230'),
      ),
    );
    await tester.pumpApp(database: db, night: true);
    final row = tester.widget<NightMeterRow>(find.byType(NightMeterRow));
    expect(row.anomaly, isTrue);
    expect(row.anomalyLabel, 'Much more than usual');

    await tester.tapAndSettle(find.byKey(Key('month.meter.${water.id}')));
    expect(find.byKey(Key('month.anomaly.${water.id}')), findsOneWidget);
  });

  testWidgets('a usual month is not flagged', (tester) async {
    await readThreeMonths();
    await DriftReadingRepository(db, ids, clock).create(
      ReadingDraft(
        meterId: water.id,
        takenAt: DateTime.utc(2026, 11, 20),
        value: Decimal.parse('137'),
      ),
    );
    await tester.pumpApp(database: db, night: true);
    expect(
      tester.widget<NightMeterRow>(find.byType(NightMeterRow)).anomaly,
      isFalse,
    );
    await tester.tapAndSettle(find.byKey(Key('month.meter.${water.id}')));
    expect(find.byKey(Key('month.anomaly.${water.id}')), findsNothing);
  });
}
