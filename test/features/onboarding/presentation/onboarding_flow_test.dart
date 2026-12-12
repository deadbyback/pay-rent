import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pay_rent/core/db/app_database.dart';
import 'package:pay_rent/core/money/money_format.dart';
import 'package:pay_rent/features/meters/domain/meter_scheme.dart';
import 'package:pay_rent/features/meters/domain/meter_type.dart';
import 'package:pay_rent/features/properties/domain/property.dart';

import '../../../helpers/interactions.dart';
import '../../../helpers/pump_app.dart';
import '../../../helpers/test_database.dart';

void main() {
  late AppDatabase db;

  setUp(() => db = createTestDatabase());
  tearDown(() => db.close());

  testWidgets('first-run wizard creates the place and its meters', (
    tester,
  ) async {
    await tester.pumpApp(database: db);

    await tester.tapAndSettle(find.text('Add your place'));
    expect(find.text('Step 1 of 2'), findsOneWidget);

    // The name is required.
    await tester.tapAndSettle(find.byKey(const Key('onboarding.next')));
    expect(find.text('Enter a name'), findsOneWidget);

    await tester.enterText(find.byKey(const Key('property.name')), 'Flat');
    await tester.enterText(find.byKey(const Key('property.area')), '54,3');
    await tester.enterText(find.byKey(const Key('property.residents')), '2');
    await tester.tapAndSettle(find.byKey(const Key('property.role.tenant')));
    await tester.tapAndSettle(find.byKey(const Key('onboarding.next')));
    expect(find.text('Step 2 of 2'), findsOneWidget);

    await tester.tapAndSettle(find.byKey(const Key('onboarding.coldWater')));
    await tester.enterText(
      find.byKey(const Key('onboarding.coldWater.day')),
      '142,371',
    );
    await tester.tapAndSettle(find.byKey(const Key('onboarding.electricity')));
    await tester.tapAndSettle(
      find.byKey(const Key('onboarding.electricity.dayNight')),
    );
    await tester.enterText(
      find.byKey(const Key('onboarding.electricity.day')),
      '18427',
    );
    await tester.enterText(
      find.byKey(const Key('onboarding.electricity.night')),
      '123456',
    );

    // The night reading has more digits than the meter.
    await tester.tapAndSettle(find.byKey(const Key('onboarding.next')));
    expect(find.text('The meter has 5 whole digits'), findsOneWidget);

    await tester.enterText(
      find.byKey(const Key('onboarding.electricity.night')),
      '5021',
    );
    await tester.tapAndSettle(find.byKey(const Key('onboarding.next')));

    // Lands on the Meters tab with both meters.
    expect(find.text('Cold water'), findsOneWidget);
    expect(find.text('Electricity'), findsOneWidget);
    expect(find.text('Day/night'), findsOneWidget);

    final property = await db.select(db.properties).getSingle();
    expect(property.name, 'Flat');
    expect(property.areaM2, '54.3');
    expect(property.residents, 2);
    expect(property.role, PropertyRole.tenant.name);

    final meters = await db.select(db.meters).get();
    expect(
      {for (final m in meters) m.type: (m.initialValue, m.initialValueNight)},
      {
        MeterType.coldWater.dbName: ('142.371', null),
        MeterType.electricity.dbName: ('18427', '5021'),
      },
    );
    final scheme = await db.select(db.meterSchemes).getSingle();
    expect(scheme.scheme, MeterScheme.dayNight.dbName);
  });

  testWidgets('a place can be created in zloty, without Ukrainian regions', (
    tester,
  ) async {
    await tester.pumpApp(database: db);
    await tester.tapAndSettle(find.text('Add your place'));
    expect(find.byKey(const Key('property.region')), findsOneWidget);

    await tester.enterText(
      find.byKey(const Key('property.name')),
      'Mieszkanie',
    );
    await tester.tapAndSettle(find.text('UAH · ₴'));
    await tester.tapAndSettle(find.text('PLN · zł').last);
    expect(find.byKey(const Key('property.region')), findsNothing);

    await tester.tapAndSettle(find.byKey(const Key('onboarding.next')));
    await tester.tapAndSettle(find.byKey(const Key('onboarding.next')));

    final property = await db.select(db.properties).getSingle();
    expect(property.currency, 'PLN');
    expect(MoneyFormat.activeCurrency, 'PLN');
  });

  testWidgets('a place can be created without meters', (tester) async {
    await tester.pumpApp(database: db);

    await tester.tapAndSettle(find.text('Add your place'));
    await tester.enterText(find.byKey(const Key('property.name')), 'Home');
    await tester.tapAndSettle(find.byKey(const Key('onboarding.next')));
    await tester.tapAndSettle(find.byKey(const Key('onboarding.next')));

    expect(find.text('No meters yet'), findsOneWidget);
    expect((await db.select(db.properties).getSingle()).role, 'own');
  });

  testWidgets('Back on step 2 returns to the place step', (tester) async {
    await tester.pumpApp(database: db);

    await tester.tapAndSettle(find.text('Add your place'));
    await tester.enterText(find.byKey(const Key('property.name')), 'Home');
    await tester.tapAndSettle(find.byKey(const Key('onboarding.next')));
    await tester.tapAndSettle(find.byKey(const Key('onboarding.back')));

    expect(find.text('Step 1 of 2'), findsOneWidget);
    expect(find.text('Home'), findsOneWidget);
  });
}
