import 'package:pay_rent/features/settings/domain/app_settings.dart';

/// Device-local app preferences. Reads are synchronous.
abstract interface class SettingsRepository {
  AppThemeMode get themeMode;

  Future<void> setThemeMode(AppThemeMode mode);

  /// `null` means follow the device language.
  AppLanguage? get language;

  Future<void> setLanguage(AppLanguage? language);

  /// Language of exported bills (FR-25); `null` means the app language.
  AppLanguage? get exportLanguage;

  /// `null` follows the app language.
  Future<void> setExportLanguage(AppLanguage? language);
}
