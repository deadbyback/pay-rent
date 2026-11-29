import 'package:flutter_test/flutter_test.dart';
import 'package:pay_rent/features/settings/data/shared_prefs_settings_repository.dart';
import 'package:pay_rent/features/settings/domain/app_settings.dart';

import '../../../helpers/pump_app.dart';

void main() {
  test('defaults to system theme and device language', () async {
    final repository = SharedPrefsSettingsRepository(
      await createTestPreferences(),
    );

    expect(repository.themeMode, AppThemeMode.system);
    expect(repository.language, isNull);
  });

  test('persists theme and language', () async {
    final prefs = await createTestPreferences();
    final repository = SharedPrefsSettingsRepository(prefs);

    await repository.setThemeMode(AppThemeMode.dark);
    await repository.setLanguage(AppLanguage.uk);

    final reopened = SharedPrefsSettingsRepository(prefs);
    expect(reopened.themeMode, AppThemeMode.dark);
    expect(reopened.language, AppLanguage.uk);
  });

  test('clearing the language returns to the device language', () async {
    final repository = SharedPrefsSettingsRepository(
      await createTestPreferences({
        SharedPrefsSettingsRepository.languageKey: 'ru',
      }),
    );

    await repository.setLanguage(null);

    expect(repository.language, isNull);
  });

  test('ignores unknown stored values', () async {
    final repository = SharedPrefsSettingsRepository(
      await createTestPreferences({
        SharedPrefsSettingsRepository.themeModeKey: 'sepia',
        SharedPrefsSettingsRepository.languageKey: 'xx',
      }),
    );

    expect(repository.themeMode, AppThemeMode.system);
    expect(repository.language, isNull);
  });
}
