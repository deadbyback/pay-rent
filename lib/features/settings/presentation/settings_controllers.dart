import 'package:pay_rent/features/settings/data/shared_prefs_settings_repository.dart';
import 'package:pay_rent/features/settings/domain/app_settings.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'settings_controllers.g.dart';

@Riverpod(keepAlive: true)
class ThemeModeController extends _$ThemeModeController {
  @override
  AppThemeMode build() => ref.watch(settingsRepositoryProvider).themeMode;

  Future<void> select(AppThemeMode mode) async {
    state = mode;
    await ref.read(settingsRepositoryProvider).setThemeMode(mode);
  }
}

@Riverpod(keepAlive: true)
class LanguageController extends _$LanguageController {
  @override
  AppLanguage? build() => ref.watch(settingsRepositoryProvider).language;

  /// `null` follows the device language.
  Future<void> select(AppLanguage? language) async {
    state = language;
    await ref.read(settingsRepositoryProvider).setLanguage(language);
  }
}
