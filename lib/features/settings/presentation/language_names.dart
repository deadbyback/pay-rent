import 'package:pay_rent/features/settings/domain/app_settings.dart';

extension AppLanguageNames on AppLanguage {
  /// Each language is shown in its own name, as is conventional.
  String get nativeName => switch (this) {
    AppLanguage.en => 'English',
    AppLanguage.uk => 'Українська',
    AppLanguage.ru => 'Русский',
    AppLanguage.pl => 'Polski',
  };

  /// Whether a native speaker has proofread the translation. A language
  /// that has not says so under its name.
  bool get isProofread => this != AppLanguage.pl;
}
