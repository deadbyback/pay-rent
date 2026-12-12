import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pay_rent/app/shell/fresh_app_shell.dart';
import 'package:pay_rent/app/theme/app_design.dart';
import 'package:pay_rent/app/theme/night_tokens.dart';
import 'package:pay_rent/core/db/app_database.dart';
import 'package:pay_rent/core/widgets/night/night_nav_bar.dart';

import '../../helpers/pump_app.dart';
import '../../helpers/test_database.dart';

void main() {
  late AppDatabase db;
  setUp(() => db = createTestDatabase());
  tearDown(() => db.close());

  testWidgets('Night puts the dark tenant theme and its own shell', (
    tester,
  ) async {
    await tester.pumpApp(database: db, night: true);
    final context = tester.element(find.byType(NightNavBar));
    final theme = Theme.of(context);
    expect(theme.brightness, Brightness.dark);
    expect(theme.extension<NightTokens>(), isNotNull);
    expect(context.isFreshDesign, isTrue);
    expect(find.byType(NavigationBar), findsNothing);
    expect(find.byType(MenuCapsule), findsNothing);
  });

  testWidgets('Night stays dark when the device is light', (tester) async {
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.light;
    addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
    await tester.pumpApp(database: db, night: true);
    final context = tester.element(find.byType(NightNavBar));
    expect(Theme.of(context).brightness, Brightness.dark);
  });

  for (final tab in ['Month', 'Meters', 'Bills', 'More']) {
    testWidgets('the $tab tab opens from the Night bar', (tester) async {
      await tester.pumpApp(database: db, night: true);
      await tester.tap(
        find.descendant(of: find.byType(NightNavBar), matching: find.text(tab)),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('the scan button is on the first two tabs only', (tester) async {
    await tester.pumpApp(database: db, night: true);
    expect(find.byKey(const Key('nav.scan')), findsOneWidget);
    await tester.tap(find.text('Bills'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('nav.scan')), findsNothing);
  });

  testWidgets('More has no theme or design switch in Night', (tester) async {
    await tester.pumpApp(database: db, night: true);
    await tester.tap(find.text('More'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('settings.design')), findsNothing);
    expect(find.byKey(const Key('settings.language')), findsOneWidget);
    expect(find.byType(SegmentedButton<Object?>), findsNothing);
  });
}
