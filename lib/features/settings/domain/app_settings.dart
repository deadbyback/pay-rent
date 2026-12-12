/// Theme choice. `system` follows the device setting (the default).
enum AppThemeMode { system, light, dark }

/// Interface languages. English is the source language.
enum AppLanguage {
  en,
  uk,
  ru,
  pl;

  String get code => name;

  static AppLanguage? fromCode(String? code) {
    for (final language in values) {
      if (language.code == code) return language;
    }
    return null;
  }
}
