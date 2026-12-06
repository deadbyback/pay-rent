import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pay_rent/app/shell/fresh_app_shell.dart';
import 'package:pay_rent/app/theme/app_design.dart';
import 'package:pay_rent/core/db/app_database.dart';
import 'package:pay_rent/features/experiments/data/experiment_store.dart';
import 'package:pay_rent/features/experiments/domain/design_experiment.dart';
import 'package:pay_rent/features/experiments/presentation/experiment_providers.dart';

import '../../helpers/pump_app.dart';
import '../../helpers/test_database.dart';

void main() {
  late AppDatabase db;
  setUp(() => db = createTestDatabase());
  tearDown(() => db.close());

  const fresh = {ExperimentStore.overrideKey: 'new'};

  testWidgets('the classic design is the default', (tester) async {
    await tester.pumpApp(database: db);
    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.byType(MenuCapsule), findsNothing);
    expect(tester.element(find.byType(NavigationBar)).isFreshDesign, isFalse);
  });

  testWidgets('switching in More swaps the shell and the theme at once', (
    tester,
  ) async {
    final container = await tester.pumpApp(database: db);
    await tester.tap(find.text('More'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.byKey(const Key('settings.design')),
      200,
    );
    await tester.tap(find.text('New'));
    await tester.pumpAndSettle();

    expect(container.read(designControllerProvider).design, UiDesign.fresh);
    expect(find.byType(MenuCapsule), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);
    expect(tester.element(find.byType(MenuCapsule)).isFreshDesign, isTrue);
    // The tab stays where it was.
    expect(find.byKey(const Key('settings.design')), findsOneWidget);
  });

  testWidgets('a build without the new design ignores a saved pick', (
    tester,
  ) async {
    await tester.pumpApp(
      database: db,
      preferences: fresh,
      overrides: [newDesignAvailableProvider.overrideWithValue(false)],
    );
    expect(find.byType(NavigationBar), findsOneWidget);
  });

  for (final tab in ['Month', 'Meters', 'Bills', 'More']) {
    testWidgets('the new design opens the $tab tab', (tester) async {
      await tester.pumpApp(database: db, preferences: fresh);
      await tester.tap(
        find.descendant(of: find.byType(MenuCapsule), matching: find.text(tab)),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  }
}
