import 'package:decimal/decimal.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pay_rent/core/db/app_database.dart';
import 'package:pay_rent/features/properties/data/drift_property_repository.dart';
import 'package:pay_rent/features/properties/domain/property.dart';

import '../../../helpers/fakes.dart';
import '../../../helpers/interactions.dart';
import '../../../helpers/pump_app.dart';
import '../../../helpers/test_database.dart';

void main() {
  late AppDatabase db;
  late DriftPropertyRepository properties;

  setUp(() {
    db = createTestDatabase();
    properties = DriftPropertyRepository(
      db,
      SequentialIdGenerator(),
      FakeClock(testNow),
    );
  });

  tearDown(() => db.close());

  testWidgets('More opens the wizard while there is no place', (tester) async {
    await tester.pumpApp(database: db);
    await tester.tapAndSettle(find.text('More'));

    expect(find.text('Not set up yet'), findsOneWidget);
    await tester.tapKey('settings.property');
    expect(find.text('Step 1 of 2'), findsOneWidget);
  });

  testWidgets('edits the place from More', (tester) async {
    final property = await properties.create(
      PropertyDraft(
        name: 'Flat',
        role: PropertyRole.own,
        areaM2: Decimal.parse('54.3'),
      ),
    );
    await tester.pumpApp(database: db);
    await tester.tapAndSettle(find.text('More'));

    await tester.tapKey('settings.property');
    expect(find.text('54.3'), findsOneWidget);
    await tester.enterKey('property.name', 'Kyiv flat');
    await tester.enterKey('property.area', '0');
    await tester.tapKey('property.save');
    expect(find.text('Area must be more than 0'), findsOneWidget);

    await tester.enterKey('property.area', '61.5');
    await tester.enterKey('property.address', 'Khreshchatyk 1');
    await tester.tapKey('property.save');

    expect(find.text('Kyiv flat'), findsOneWidget);
    final saved = await properties.findById(property.id);
    expect(saved?.name, 'Kyiv flat');
    expect(saved?.areaM2, Decimal.parse('61.5'));
    expect(saved?.address, 'Khreshchatyk 1');
  });
}
