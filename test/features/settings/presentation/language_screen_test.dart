import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pay_rent/features/export/presentation/export_providers.dart';
import 'package:pay_rent/features/settings/data/shared_prefs_settings_repository.dart';
import 'package:pay_rent/features/settings/domain/app_settings.dart';
import 'package:pay_rent/features/settings/domain/language_policy.dart';
import 'package:pay_rent/features/settings/presentation/settings_controllers.dart';

import '../../../helpers/interactions.dart';
import '../../../helpers/pump_app.dart';

void main() {
  testWidgets('picks the app and bill languages at once', (tester) async {
    final container = await tester.pumpApp(night: true);
    await tester.tapAndSettle(find.text('More'));
    await tester.tapKey('settings.language');

    expect(find.text('App language'), findsOneWidget);
    expect(find.text('Translation is being proofread'), findsNWidgets(2));

    await tester.tapKey('language.receipt.uk');
    expect(container.read(exportLanguageControllerProvider), AppLanguage.uk);
    await tester.tapKey('language.receipt.app');
    expect(container.read(exportLanguageControllerProvider), isNull);

    await tester.tapKey('language.app.pl');
    expect(container.read(languageControllerProvider), AppLanguage.pl);
    expect(find.text('Język aplikacji'), findsOneWidget);
  });

  testWidgets('a hidden language is not offered and its user is told once', (
    tester,
  ) async {
    await tester.pumpApp(
      night: true,
      preferences: {SharedPrefsSettingsRepository.languageKey: 'ru'},
      overrides: [
        languagePolicyProvider.overrideWithValue(
          const LanguagePolicy(hidden: {AppLanguage.ru}),
        ),
      ],
    );
    // The device language of a test is English.
    expect(
      find.text(
        'Language changed to English. You can change it in More → Language.',
      ),
      findsOneWidget,
    );

    await tester.tapAndSettle(find.text('More'));
    await tester.tapKey('settings.language');
    expect(find.byKey(const Key('language.app.ru')), findsNothing);
    expect(find.byKey(const Key('language.app.uk')), findsOneWidget);
    expect(find.byKey(const Key('language.app.en')), findsOneWidget);
  });
}
