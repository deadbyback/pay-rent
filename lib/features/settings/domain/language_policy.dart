import 'package:pay_rent/features/settings/domain/app_settings.dart';

/// Which interface languages the app offers (docs/DESIGN.md of the design
/// system: "Hiding a language").
///
/// A language is hidden without deleting its translation, for example
/// Russian in Ukraine if users complain. Nothing is hidden by default.
class LanguagePolicy {
  const new({this.hidden = const {}});

  final Set<AppLanguage> hidden;

  /// The languages the pickers list.
  List<AppLanguage> get visible => [
    for (final language in AppLanguage.values)
      if (!hidden.contains(language)) language,
  ];

  /// The language to use instead of a hidden one when nothing else fits.
  AppLanguage get fallback => hidden.contains(AppLanguage.uk)
      ? visible.firstOrNull ?? AppLanguage.en
      : AppLanguage.uk;

  /// What the app should use, given the saved choice (`null` follows the
  /// device) and the device language code.
  ///
  /// A saved language that is hidden gives way to the device language, or
  /// to `fallback` when the device language is hidden too. A user who
  /// follows a device language that is hidden gets `fallback`. A device
  /// language the app doesn't have is left to the platform. `announce` is
  /// true when the user's language was replaced.
  ({AppLanguage? language, bool announce}) decide({
    required AppLanguage? saved,
    required String deviceCode,
  }) {
    if (hidden.isEmpty) return (language: saved, announce: false);
    final device = AppLanguage.fromCode(deviceCode);
    if (saved != null) {
      if (!hidden.contains(saved)) return (language: saved, announce: false);
      final next = device != null && !hidden.contains(device)
          ? device
          : fallback;
      return (language: next, announce: true);
    }
    if (device != null && hidden.contains(device)) {
      return (language: fallback, announce: true);
    }
    return (language: null, announce: false);
  }
}
