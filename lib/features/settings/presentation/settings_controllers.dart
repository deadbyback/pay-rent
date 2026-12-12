import 'package:flutter/widgets.dart' show WidgetsBinding;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pay_rent/features/settings/data/shared_prefs_settings_repository.dart';
import 'package:pay_rent/features/settings/domain/app_settings.dart';
import 'package:pay_rent/features/settings/domain/language_policy.dart';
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

/// Which languages are offered. Nothing is hidden until a build says so.
final languagePolicyProvider = Provider<LanguagePolicy>(
  (ref) => const LanguagePolicy(),
);

/// The language the app switched to for the user, until the notice is shown.
final languageNoticeProvider = NotifierProvider<LanguageNotice, AppLanguage?>(
  LanguageNotice.new,
);

class LanguageNotice extends Notifier<AppLanguage?> {
  @override
  AppLanguage? build() => null;

  // A method keeps the call site next to `clear`.
  // ignore: use_setters_to_change_properties
  void show(AppLanguage language) => state = language;

  void clear() => state = null;
}

String _deviceCode() =>
    WidgetsBinding.instance.platformDispatcher.locale.languageCode;

@Riverpod(keepAlive: true)
class LanguageController extends _$LanguageController {
  @override
  AppLanguage? build() => ref
      .watch(languagePolicyProvider)
      .decide(
        saved: ref.watch(settingsRepositoryProvider).language,
        deviceCode: _deviceCode(),
      )
      .language;

  /// Saves the language the policy chose for a user whose language is
  /// hidden, and queues the notice that says so. Does nothing otherwise.
  Future<void> applyPolicy() async {
    final saved = ref.read(settingsRepositoryProvider).language;
    final decision = ref
        .read(languagePolicyProvider)
        .decide(saved: saved, deviceCode: _deviceCode());
    if (!decision.announce) return;
    final language = decision.language!;
    state = language;
    await ref.read(settingsRepositoryProvider).setLanguage(language);
    ref.read(languageNoticeProvider.notifier).show(language);
  }

  /// `null` follows the device language.
  Future<void> select(AppLanguage? language) async {
    state = language;
    await ref.read(settingsRepositoryProvider).setLanguage(language);
  }
}
