// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Russian (`ru`).
class AppLocalizationsRu extends AppLocalizations {
  AppLocalizationsRu([String locale = 'ru']) : super(locale);

  @override
  String get appTitle => 'Pay Rent';

  @override
  String get navMonth => 'Месяц';

  @override
  String get navMeters => 'Счётчики';

  @override
  String get navBills => 'Счета';

  @override
  String get navMore => 'Ещё';

  @override
  String get monthEmptyTitle => 'Пока нет жилья';

  @override
  String get monthEmptyBody => 'Добавьте жильё, чтобы вести счётчики и счета.';

  @override
  String get metersEmptyTitle => 'Пока нет счётчиков';

  @override
  String get metersEmptyBody => 'Сначала добавьте жильё, затем его счётчики.';

  @override
  String get billsEmptyTitle => 'Пока нет счетов';

  @override
  String get billsEmptyBody => 'Счета появятся здесь после первых показаний.';

  @override
  String get settingsLanguage => 'Язык';

  @override
  String get languageSystem => 'Как в системе';

  @override
  String get settingsTheme => 'Тема';

  @override
  String get themeSystem => 'Системная';

  @override
  String get themeLight => 'Светлая';

  @override
  String get themeDark => 'Тёмная';

  @override
  String get errorGeneric =>
      'Что-то пошло не так. Перезапустите приложение и попробуйте снова.';
}
