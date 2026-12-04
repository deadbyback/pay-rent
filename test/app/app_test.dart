import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pay_rent/app/shell/app_shell.dart';
import 'package:pay_rent/features/properties/data/drift_property_repository.dart';
import 'package:pay_rent/features/properties/domain/property.dart';
import 'package:pay_rent/features/settings/data/shared_prefs_settings_repository.dart';
import 'package:pay_rent/features/settings/domain/app_settings.dart';
import 'package:pay_rent/features/settings/presentation/settings_controllers.dart';

import '../helpers/fakes.dart';
import '../helpers/interactions.dart';
import '../helpers/pump_app.dart';
import '../helpers/test_database.dart';

void main() {
  group('first launch shows the empty place screen', () {
    const cases = {
      'en': ('No place yet', 'Month'),
      'uk': ('Ще немає житла', 'Місяць'),
      'ru': ('Пока нет жилья', 'Месяц'),
    };

    for (final MapEntry(key: code, value: (title, tab)) in cases.entries) {
      testWidgets('in $code', (tester) async {
        await tester.pumpApp(
          preferences: {SharedPrefsSettingsRepository.languageKey: code},
        );

        expect(find.text(title), findsOneWidget);
        expect(find.widgetWithText(MenuCapsule, tab), findsOneWidget);
      });
    }
  });

  testWidgets('shows the property name once a property exists', (tester) async {
    final db = createTestDatabase();
    addTearDown(db.close);
    await DriftPropertyRepository(
      db,
      SequentialIdGenerator(),
      FakeClock(testNow),
    ).create(const PropertyDraft(name: 'Kyiv flat', role: PropertyRole.tenant));
    await tester.pumpApp(database: db);

    expect(find.text('Kyiv flat'), findsOneWidget);
    expect(find.text('No place yet'), findsNothing);
  });

  testWidgets('bottom navigation switches between the four tabs', (
    tester,
  ) async {
    await tester.pumpApp();

    await tester.tap(find.text('Meters'));
    await tester.pumpAndSettle();
    expect(find.text('Add your place first, then its meters.'), findsOneWidget);

    await tester.tap(find.text('Bills'));
    await tester.pumpAndSettle();
    expect(find.text('No bills yet'), findsOneWidget);

    await tester.tap(find.text('More'));
    await tester.pumpAndSettle();
    expect(find.text('Language'), findsOneWidget);
  });

  testWidgets('changing the language in More updates the interface', (
    tester,
  ) async {
    final container = await tester.pumpApp();
    await tester.tap(find.text('More'));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('settings.language')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Українська'));
    await tester.pumpAndSettle();

    expect(container.read(languageControllerProvider), AppLanguage.uk);
    expect(find.text('Мова'), findsOneWidget);
    expect(find.widgetWithText(MenuCapsule, 'Місяць'), findsOneWidget);
  });

  testWidgets('choosing Dark applies the dark theme', (tester) async {
    await tester.pumpApp();
    await tester.tap(find.text('More'));
    await tester.pumpAndSettle();

    await tester.tapAndSettle(find.text('Dark'));

    final context = tester.element(find.text('Language'));
    expect(Theme.of(context).brightness, Brightness.dark);
  });
}
