import 'package:decimal/decimal.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pay_rent/core/db/app_database.dart';
import 'package:pay_rent/core/widgets/night/night_button.dart';
import 'package:pay_rent/features/properties/data/drift_property_repository.dart';
import 'package:pay_rent/features/properties/domain/property.dart';
import 'package:pay_rent/features/tariffs/data/drift_charge_repository.dart';
import 'package:pay_rent/features/tariffs/domain/charge.dart';

import '../../../helpers/fakes.dart';
import '../../../helpers/interactions.dart';
import '../../../helpers/pump_app.dart';
import '../../../helpers/test_database.dart';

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
    await DriftChargeRepository(db, ids, clock).create(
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

  testWidgets('closes a month and takes a payment with Night buttons', (
    tester,
  ) async {
    await tester.pumpApp(database: db, night: true);
    await tester.tapAndSettle(find.text('Bills'));
    await tester.tapAndSettle(find.byKey(const Key('bills.2026-11')));

    // The receipt of a complete draft carries the hint once.
    expect(
      find.text(
        'Tap a line to adjust it, for example after a '
        'recalculation or for a discount.',
      ),
      findsOneWidget,
    );
    expect(find.byKey(const Key('bill.close')), findsOneWidget);
    expect(
      tester.widget(find.byKey(const Key('bill.close'))),
      isA<NightButton>(),
    );

    await tester.tapAndSettle(find.byKey(const Key('bill.close')));
    await tester.tapAndSettle(find.byKey(const Key('bill.close.confirm')));

    expect(
      tester.widget(find.byKey(const Key('bill.addPayment'))),
      isA<NightButton>(),
    );
    await tester.tapAndSettle(find.byKey(const Key('bill.addPayment')));
    await tester.tapAndSettle(find.byKey(const Key('bill.paid.save')));
    expect(find.text('Paid'), findsWidgets);
  });
}
