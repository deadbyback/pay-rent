import 'package:pay_rent/core/preferences/shared_preferences_provider.dart';
import 'package:pay_rent/features/settings/domain/app_settings.dart';
import 'package:pay_rent/features/settings/domain/settings_repository.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:shared_preferences/shared_preferences.dart';

part 'shared_prefs_settings_repository.g.dart';

class SharedPrefsSettingsRepository implements SettingsRepository {
  new(this._prefs);

  static const themeModeKey = 'settings.theme_mode';
  static const languageKey = 'settings.language';
  static const exportLanguageKey = 'settings.export_language';

  /// Keys this repository owns; pass them to the preferences cache.
  static const Set<String> keys = {
    themeModeKey,
    languageKey,
    exportLanguageKey,
  };

  final SharedPreferencesWithCache _prefs;

  @override
  AppThemeMode get themeMode {
    final stored = _prefs.getString(themeModeKey);
    return AppThemeMode.values.asNameMap()[stored] ?? AppThemeMode.system;
  }

  @override
  Future<void> setThemeMode(AppThemeMode mode) =>
      _prefs.setString(themeModeKey, mode.name);

  @override
  AppLanguage? get language =>
      AppLanguage.fromCode(_prefs.getString(languageKey));

  @override
  Future<void> setLanguage(AppLanguage? language) => language == null
      ? _prefs.remove(languageKey)
      : _prefs.setString(languageKey, language.code);

  @override
  AppLanguage? get exportLanguage =>
      AppLanguage.fromCode(_prefs.getString(exportLanguageKey));

  @override
  Future<void> setExportLanguage(AppLanguage? language) => language == null
      ? _prefs.remove(exportLanguageKey)
      : _prefs.setString(exportLanguageKey, language.code);
}

@Riverpod(keepAlive: true)
SettingsRepository settingsRepository(Ref ref) =>
    SharedPrefsSettingsRepository(ref.watch(sharedPreferencesProvider));
