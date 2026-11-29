// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Pay Rent';

  @override
  String get navMonth => 'Month';

  @override
  String get navMeters => 'Meters';

  @override
  String get navBills => 'Bills';

  @override
  String get navMore => 'More';

  @override
  String get monthEmptyTitle => 'No place yet';

  @override
  String get monthEmptyBody =>
      'Add your place to start tracking meters and bills.';

  @override
  String get metersEmptyTitle => 'No meters yet';

  @override
  String get metersEmptyBody => 'Add a place first, then add its meters.';

  @override
  String get billsEmptyTitle => 'No bills yet';

  @override
  String get billsEmptyBody => 'Bills appear here after your first readings.';

  @override
  String get settingsLanguage => 'Language';

  @override
  String get languageSystem => 'System default';

  @override
  String get settingsTheme => 'Theme';

  @override
  String get themeSystem => 'System';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get errorGeneric =>
      'Something went wrong. Restart the app and try again.';
}
