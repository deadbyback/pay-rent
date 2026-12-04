import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pay_rent/app/shell/app_shell.dart';
import 'package:pay_rent/features/updates/domain/app_update.dart';
import 'package:pay_rent/features/updates/domain/app_version.dart';
import 'package:pay_rent/features/updates/presentation/update_providers.dart';

import '../../helpers/pump_app.dart';

void main() {
  Future<void> openMore(WidgetTester tester) async {
    await tester.tap(find.text('More'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.byKey(const Key('settings.version')),
      200,
    );
  }

  testWidgets('shows the installed version without update checks', (
    tester,
  ) async {
    await tester.pumpApp();
    await openMore(tester);

    expect(find.text('0.1.0'), findsOneWidget);
    expect(find.text('Check for updates'), findsNothing);
    expect(find.text('Update available'), findsNothing);
  });

  testWidgets('offers a found update and marks the More tab', (tester) async {
    await tester.pumpApp(
      overrides: [
        updateChecksSupportedProvider.overrideWithValue(true),
        availableUpdateProvider.overrideWith(
          (ref) async => AppUpdate(
            version: const AppVersion(0, 2, 0),
            downloadUrl: Uri.parse('https://example.com/pay-rent.apk'),
          ),
        ),
      ],
    );

    final badges = tester.widgetList<Badge>(
      find.descendant(
        of: find.byType(MenuCapsule),
        matching: find.byType(Badge),
      ),
    );
    expect(badges.where((badge) => badge.isLabelVisible), isNotEmpty);

    await openMore(tester);
    expect(find.text('Update available'), findsOneWidget);
    expect(find.text('Version 0.2.0 is ready to install'), findsOneWidget);
    expect(find.text('Check for updates'), findsOneWidget);
  });
}
