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
  String get metersEmptyBody => 'Додайте лічильники, за якими платите.';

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

  @override
  String get propertyAdd => 'Додати житло';

  @override
  String get propertyTitle => 'Ваше житло';

  @override
  String get propertyNotSet => 'Ще не додано';

  @override
  String get propertyName => 'Назва';

  @override
  String get propertyNameHint => 'Дім, квартира в Києві';

  @override
  String get propertyNameRequired => 'Введіть назву';

  @override
  String get propertyAddress => 'Адреса';

  @override
  String get propertyArea => 'Площа';

  @override
  String get propertyAreaHelper => 'Для опалення та внесків за будинок';

  @override
  String get propertyAreaNotPositive => 'Площа має бути більшою за 0';

  @override
  String get propertyAreaTooLarge => 'Завелика площа. Перевірте число.';

  @override
  String get propertyAreaTooPrecise => 'Не більше двох знаків після коми';

  @override
  String get propertyResidents => 'Мешканців';

  @override
  String propertyResidentsInvalid(int min, int max) {
    return 'Від $min до $max';
  }

  @override
  String get propertyRole => 'Хто ви тут';

  @override
  String get propertyRoleOwn => 'Живу у власному житлі';

  @override
  String get propertyRoleTenant => 'Орендую й звітую орендодавцю';

  @override
  String get propertyRoleLandlord => 'Здаю в оренду';

  @override
  String onboardingStep(int step, int total) {
    return 'Крок $step з $total';
  }

  @override
  String get onboardingPlaceTitle => 'Ваше житло';

  @override
  String get onboardingPlaceBody =>
      'Площа і кількість мешканців потрібні для рахунків без лічильника.';

  @override
  String get onboardingMetersTitle => 'Ваші лічильники';

  @override
  String get onboardingMetersBody =>
      'Позначте свої лічильники й введіть, що вони показують сьогодні. Серійні номери можна додати пізніше.';

  @override
  String get monthNoReadingsTitle => 'Показань ще немає';

  @override
  String get monthNoReadingsBody =>
      'Тут з\'являться показання й рахунок за місяць.';

  @override
  String get metersNoPlaceBody =>
      'Спершу додайте житло, потім його лічильники.';

  @override
  String get meterAdd => 'Додати лічильник';

  @override
  String get meterAddTitle => 'Новий лічильник';

  @override
  String get meterEditTitle => 'Редагувати лічильник';

  @override
  String get meterTypeColdWater => 'Холодна вода';

  @override
  String get meterTypeHotWater => 'Гаряча вода';

  @override
  String get meterTypeElectricity => 'Електроенергія';

  @override
  String get meterTypeGas => 'Газ';

  @override
  String get meterTypeHeat => 'Тепло';

  @override
  String get meterType => 'Тип';

  @override
  String get meterTypeLocked =>
      'Щоб змінити тип, видаліть лічильник і додайте новий';

  @override
  String get meterScheme => 'Тариф';

  @override
  String get meterSchemeSingle => 'Однозонний';

  @override
  String get meterSchemeDayNight => 'День/ніч';

  @override
  String get meterSchemeSince => 'Новий тариф з';

  @override
  String get meterSchemeSinceHelper =>
      'Попередні місяці лишаться за старим тарифом';

  @override
  String get meterInitialReading => 'Початкове показання';

  @override
  String get meterInitialReadingDay => 'Початкове показання, день';

  @override
  String get meterInitialReadingNight => 'Початкове показання, ніч';

  @override
  String get meterReadingNow => 'Показання сьогодні';

  @override
  String get meterReadingDay => 'Показання «день» сьогодні';

  @override
  String get meterReadingNight => 'Показання «ніч» сьогодні';

  @override
  String get meterInstalledAt => 'Дата початкового показання';

  @override
  String get meterInstalledAtHelper =>
      'Коли лічильник встановили або вперше зняли показання';

  @override
  String get meterSerial => 'Серійний номер';

  @override
  String meterSerialShort(String serial) {
    return '№ $serial';
  }

  @override
  String get meterFace => 'Циферблат';

  @override
  String get meterFaceHelper => 'Одиниця й кількість цифр';

  @override
  String get meterUnit => 'Одиниця';

  @override
  String get meterUnitRequired => 'Введіть одиницю';

  @override
  String get meterDigits => 'Цілих цифр';

  @override
  String get meterFractionDigits => 'Червоних цифр';

  @override
  String meterDeleteTitle(String meter) {
    return 'Видалити лічильник «$meter»?';
  }

  @override
  String get meterDeleteBody => 'Він зникне зі списку й майбутніх рахунків.';

  @override
  String get readingErrorNegative => 'Показання не може бути від\'ємним';

  @override
  String readingErrorTooManyDigits(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Лічильник має $count цілих цифр',
      few: 'Лічильник має $count цілі цифри',
      one: 'Лічильник має $count цілу цифру',
    );
    return '$_temp0';
  }

  @override
  String readingErrorTooManyFractionDigits(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Лічильник має $count червоних цифр',
      few: 'Лічильник має $count червоні цифри',
      one: 'Лічильник має $count червону цифру',
      zero: 'Лічильник показує лише цілі числа',
    );
    return '$_temp0';
  }

  @override
  String get numberInvalid => 'Введіть число, наприклад 142,371';

  @override
  String get unitCubicMeters => 'м³';

  @override
  String get unitKilowattHours => 'кВт·год';

  @override
  String get unitGigacalories => 'Гкал';

  @override
  String get unitSquareMeters => 'м²';

  @override
  String get optional => 'Необов\'язково';

  @override
  String get save => 'Зберегти';

  @override
  String get saveFailed => 'Не вдалося зберегти. Спробуйте ще раз.';

  @override
  String get cancel => 'Скасувати';

  @override
  String get delete => 'Видалити';

  @override
  String get back => 'Назад';

  @override
  String get next => 'Далі';

  @override
  String get done => 'Готово';
}
