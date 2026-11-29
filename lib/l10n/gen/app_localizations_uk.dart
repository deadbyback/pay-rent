// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Ukrainian (`uk`).
class AppLocalizationsUk extends AppLocalizations {
  AppLocalizationsUk([String locale = 'uk']) : super(locale);

  @override
  String get appTitle => 'Pay Rent';

  @override
  String get navMonth => 'Місяць';

  @override
  String get navMeters => 'Лічильники';

  @override
  String get navBills => 'Рахунки';

  @override
  String get navMore => 'Ще';

  @override
  String get monthEmptyTitle => 'Ще немає житла';

  @override
  String get monthEmptyBody => 'Додайте житло, щоб вести лічильники й рахунки.';

  @override
  String get metersEmptyTitle => 'Ще немає лічильників';

  @override
  String get metersEmptyBody => 'Спершу додайте житло, потім його лічильники.';

  @override
  String get billsEmptyTitle => 'Ще немає рахунків';

  @override
  String get billsEmptyBody =>
      'Рахунки з\'являться тут після перших показників.';

  @override
  String get settingsLanguage => 'Мова';

  @override
  String get languageSystem => 'Як у системі';

  @override
  String get settingsTheme => 'Тема';

  @override
  String get themeSystem => 'Системна';

  @override
  String get themeLight => 'Світла';

  @override
  String get themeDark => 'Темна';

  @override
  String get errorGeneric =>
      'Щось пішло не так. Перезапустіть застосунок і спробуйте ще раз.';
}
