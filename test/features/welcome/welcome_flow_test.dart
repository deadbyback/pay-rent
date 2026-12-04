import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pay_rent/app/shell/app_shell.dart';
import 'package:pay_rent/core/db/app_database.dart';
import 'package:pay_rent/features/properties/data/drift_property_repository.dart';
import 'package:pay_rent/features/properties/domain/property.dart';
import 'package:pay_rent/features/settings/domain/app_settings.dart';
import 'package:pay_rent/features/settings/presentation/settings_controllers.dart';
import 'package:pay_rent/features/welcome/data/welcome_store.dart';

import '../../helpers/fakes.dart';
import '../../helpers/interactions.dart';
import '../../helpers/pump_app.dart';
import '../../helpers/test_database.dart';

void main() {
  late AppDatabase db;

  setUp(() => db = createTestDatabase());
  tearDown(() => db.close());

  testWidgets('a fresh install opens on the welcome screen', (tester) async {
    final container = await tester.pumpApp(database: db, welcomed: false);

    expect(find.byKey(const Key('welcome.start')), findsOneWidget);
    expect(find.byType(MenuCapsule), findsNothing);

    await tester.tapAndSettle(find.byKey(const Key('welcome.language.uk')));
    expect(container.read(languageControllerProvider), AppLanguage.uk);
    expect(find.text('Додати житло'), findsOneWidget);

    await tester.tapAndSettle(find.byKey(const Key('welcome.start')));
    await tester.enterText(find.byKey(const Key('property.name')), 'Flat');
    await tester.tapAndSettle(find.byKey(const Key('onboarding.next')));
    await tester.tapAndSettle(find.byKey(const Key('onboarding.next')));

    expect(find.byType(MenuCapsule), findsOneWidget);
    expect(container.read(welcomeStoreProvider).isDone, isTrue);
  });

  testWidgets('cancelling the wizard comes back to the welcome screen', (
    tester,
  ) async {
    await tester.pumpApp(database: db, welcomed: false);

    await tester.tapAndSettle(find.byKey(const Key('welcome.start')));
    await tester.tapAndSettle(find.byKey(const Key('onboarding.back')));

    expect(find.byKey(const Key('welcome.start')), findsOneWidget);
  });

  testWidgets('an install that already has a place skips the welcome', (
    tester,
  ) async {
    await DriftPropertyRepository(
      db,
      SequentialIdGenerator(),
      FakeClock(testNow),
    ).create(const PropertyDraft(name: 'Kyiv flat', role: PropertyRole.tenant));
    final container = await tester.pumpApp(database: db, welcomed: false);

    expect(find.text('Kyiv flat'), findsOneWidget);
    expect(container.read(welcomeStoreProvider).isDone, isTrue);
  });
}
