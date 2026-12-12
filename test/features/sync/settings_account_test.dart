import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pay_rent/features/sync/data/session_store.dart';
import 'package:pay_rent/features/sync/presentation/sync_providers.dart';

import '../../helpers/interactions.dart';
import '../../helpers/pump_app.dart';
import '../../helpers/test_database.dart';

void main() {
  testWidgets('without a server the More tab has no account item', (
    tester,
  ) async {
    final db = createTestDatabase();
    addTearDown(db.close);
    await tester.pumpApp(database: db);

    await tester.tap(find.text('More'));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('settings.account')), findsNothing);
  });

  testWidgets('with a server the account item opens the sign-in', (
    tester,
  ) async {
    final db = createTestDatabase();
    addTearDown(db.close);
    await tester.pumpApp(
      database: db,
      overrides: [
        syncAvailableProvider.overrideWithValue(true),
        sessionStoreProvider.overrideWithValue(MemorySessionStore()),
        connectivityChangesProvider.overrideWith((ref) => const Stream.empty()),
      ],
    );

    await tester.tap(find.text('More'));
    await tester.pumpAndSettle();
    await tester.tapKey('settings.account');

    expect(find.text('Account and sync'), findsOneWidget);
    expect(find.byKey(const Key('account.email')), findsOneWidget);
  });
}
