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

  setUp(() async {
    db = createTestDatabase();
    await DriftPropertyRepository(
      db,
      SequentialIdGenerator(),
      FakeClock(testNow),
    ).create(const PropertyDraft(name: 'Flat', role: PropertyRole.tenant));
  });

  tearDown(() => db.close());

  testWidgets('without tariffs Bills shows no empty draft but a way on', (
    tester,
  ) async {
    await tester.pumpApp(database: db);
    await tester.tapAndSettle(find.text('Bills'));

    expect(find.text('Nothing to bill yet'), findsOneWidget);
    expect(find.textContaining('₴'), findsNothing);

    await tester.tapKey('bills.setUpTariffs');
    expect(find.text('Tariffs'), findsWidgets);
    expect(find.text('No charges yet'), findsOneWidget);
  });
}
