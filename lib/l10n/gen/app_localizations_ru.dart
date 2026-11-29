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
  String get metersEmptyBody => 'Добавьте счётчики, по которым платите.';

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

  @override
  String get propertyAdd => 'Добавить жильё';

  @override
  String get propertyTitle => 'Ваше жильё';

  @override
  String get propertyNotSet => 'Ещё не добавлено';

  @override
  String get propertyName => 'Название';

  @override
  String get propertyNameHint => 'Дом, квартира в Киеве';

  @override
  String get propertyNameRequired => 'Введите название';

  @override
  String get propertyAddress => 'Адрес';

  @override
  String get propertyArea => 'Площадь';

  @override
  String get propertyAreaHelper => 'Для отопления и взносов за дом';

  @override
  String get propertyAreaNotPositive => 'Площадь должна быть больше 0';

  @override
  String get propertyAreaTooLarge =>
      'Слишком большая площадь. Проверьте число.';

  @override
  String get propertyAreaTooPrecise => 'Не больше двух знаков после запятой';

  @override
  String get propertyResidents => 'Жильцов';

  @override
  String propertyResidentsInvalid(int min, int max) {
    return 'От $min до $max';
  }

  @override
  String get propertyRole => 'Кто вы здесь';

  @override
  String get propertyRoleOwn => 'Живу в своём жилье';

  @override
  String get propertyRoleTenant => 'Снимаю и отчитываюсь арендодателю';

  @override
  String get propertyRoleLandlord => 'Сдаю в аренду';

  @override
  String onboardingStep(int step, int total) {
    return 'Шаг $step из $total';
  }

  @override
  String get onboardingPlaceTitle => 'Ваше жильё';

  @override
  String get onboardingPlaceBody =>
      'Площадь и число жильцов нужны для счетов без счётчика.';

  @override
  String get onboardingMetersTitle => 'Ваши счётчики';

  @override
  String get onboardingMetersBody =>
      'Отметьте свои счётчики и введите, что они показывают сегодня. Серийные номера можно добавить позже.';

  @override
  String get monthNoReadingsTitle => 'Показаний пока нет';

  @override
  String get monthNoReadingsBody => 'Здесь появятся показания и счёт за месяц.';

  @override
  String get metersNoPlaceBody => 'Сначала добавьте жильё, затем его счётчики.';

  @override
  String get meterAdd => 'Добавить счётчик';

  @override
  String get meterAddTitle => 'Новый счётчик';

  @override
  String get meterEditTitle => 'Изменить счётчик';

  @override
  String get meterTypeColdWater => 'Холодная вода';

  @override
  String get meterTypeHotWater => 'Горячая вода';

  @override
  String get meterTypeElectricity => 'Электроэнергия';

  @override
  String get meterTypeGas => 'Газ';

  @override
  String get meterTypeHeat => 'Тепло';

  @override
  String get meterType => 'Тип';

  @override
  String get meterTypeLocked =>
      'Чтобы сменить тип, удалите счётчик и добавьте новый';

  @override
  String get meterScheme => 'Тариф';

  @override
  String get meterSchemeSingle => 'Однозонный';

  @override
  String get meterSchemeDayNight => 'День/ночь';

  @override
  String get meterSchemeSince => 'Новый тариф с';

  @override
  String get meterSchemeSinceHelper =>
      'Прошлые месяцы останутся по старому тарифу';

  @override
  String get meterInitialReading => 'Начальное показание';

  @override
  String get meterInitialReadingDay => 'Начальное показание, день';

  @override
  String get meterInitialReadingNight => 'Начальное показание, ночь';

  @override
  String get meterReadingNow => 'Показание сегодня';

  @override
  String get meterReadingDay => 'Показание «день» сегодня';

  @override
  String get meterReadingNight => 'Показание «ночь» сегодня';

  @override
  String get meterInstalledAt => 'Дата начального показания';

  @override
  String get meterInstalledAtHelper =>
      'Когда счётчик установили или впервые сняли показания';

  @override
  String get meterSerial => 'Серийный номер';

  @override
  String meterSerialShort(String serial) {
    return '№ $serial';
  }

  @override
  String get meterFace => 'Циферблат';

  @override
  String get meterFaceHelper => 'Единица и количество цифр';

  @override
  String get meterUnit => 'Единица';

  @override
  String get meterUnitRequired => 'Введите единицу';

  @override
  String get meterDigits => 'Целых цифр';

  @override
  String get meterFractionDigits => 'Красных цифр';

  @override
  String meterDeleteTitle(String meter) {
    return 'Удалить счётчик «$meter»?';
  }

  @override
  String get meterDeleteBody => 'Он исчезнет из списка и будущих счетов.';

  @override
  String get readingErrorNegative => 'Показание не может быть отрицательным';

  @override
  String readingErrorTooManyDigits(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'У счётчика $count целых цифр',
      few: 'У счётчика $count целые цифры',
      one: 'У счётчика $count целая цифра',
    );
    return '$_temp0';
  }

  @override
  String readingErrorTooManyFractionDigits(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'У счётчика $count красных цифр',
      few: 'У счётчика $count красные цифры',
      one: 'У счётчика $count красная цифра',
      zero: 'Счётчик показывает только целые числа',
    );
    return '$_temp0';
  }

  @override
  String get numberInvalid => 'Введите число, например 142,371';

  @override
  String get unitCubicMeters => 'м³';

  @override
  String get unitKilowattHours => 'кВт·ч';

  @override
  String get unitGigacalories => 'Гкал';

  @override
  String get unitSquareMeters => 'м²';

  @override
  String get optional => 'Необязательно';

  @override
  String get save => 'Сохранить';

  @override
  String get saveFailed => 'Не удалось сохранить. Попробуйте ещё раз.';

  @override
  String get cancel => 'Отмена';

  @override
  String get delete => 'Удалить';

  @override
  String get back => 'Назад';

  @override
  String get next => 'Далее';

  @override
  String get done => 'Готово';

  @override
  String get readingSourceManual => 'Введено';

  @override
  String get readingSourceOcr => 'Распознано';

  @override
  String get readingSourceOcrEdited => 'Исправлено';

  @override
  String get readingDateBeforeStart =>
      'Это раньше начального показания счётчика';

  @override
  String get readingDateInFuture => 'Дата не может быть в будущем';

  @override
  String get readingDateDuplicate =>
      'На этот день уже есть показание. Измените его.';

  @override
  String readingBelowPrevious(String value) {
    return 'Это меньше предыдущего показания $value. Проверьте цифры или замените счётчик.';
  }

  @override
  String readingAboveNext(String value) {
    return 'Это больше следующего показания $value. Проверьте цифры.';
  }

  @override
  String get readingDeleteTitle => 'Удалить это показание?';

  @override
  String get readingDeleteBody =>
      'Расход пересчитается по соседним показаниям.';

  @override
  String readingPrevious(String value, String date) {
    return 'Предыдущее: $value, $date';
  }

  @override
  String readingUsage(String usage) {
    return 'Расход: $usage';
  }

  @override
  String readingAnomaly(int factor) {
    return 'Это больше чем в $factor раза выше обычного расхода. Проверьте цифры перед сохранением.';
  }

  @override
  String get readingValue => 'Показание';

  @override
  String get readingValueDay => 'Показание «день»';

  @override
  String get readingValueNight => 'Показание «ночь»';

  @override
  String get readingDate => 'Дата';

  @override
  String get readingPhoto => 'Фото';

  @override
  String get readingPhotoTake => 'Сделать фото';

  @override
  String get readingPhotoPick => 'Из галереи';

  @override
  String get readingPhotoRemove => 'Убрать';

  @override
  String get readingNote => 'Заметка';

  @override
  String get readingAdd => 'Добавить показание';

  @override
  String get readingLatest => 'Последнее показание';

  @override
  String get readingLatestDay => 'Последнее показание, день';

  @override
  String get readingLatestNight => 'Последнее показание, ночь';

  @override
  String get meterReplace => 'Заменить счётчик';

  @override
  String get meterUsageTitle => 'Расход';

  @override
  String get meterHistoryTitle => 'История';

  @override
  String get meterPrevious => 'Предыдущий счётчик';

  @override
  String meterStartedOn(String date) {
    return 'Начало: $date';
  }

  @override
  String meterLastReadOn(String date) {
    return 'Последнее показание: $date';
  }

  @override
  String get meterReplacedNote =>
      'Этот счётчик заменён. Его история сохранена для прошлых счетов.';

  @override
  String meterReplaceTitle(String meter) {
    return 'Замена: $meter';
  }

  @override
  String get meterReplaceBody =>
      'Старый счётчик сохраняет историю. Новый начинает со своего показания, поэтому замена не даст отрицательного расхода.';

  @override
  String get meterReplaceDate => 'Дата замены';

  @override
  String get meterReplaceDateTooEarly =>
      'У старого счётчика есть показания после этой даты';

  @override
  String get meterReplaceOld => 'Старый счётчик';

  @override
  String get meterReplaceFinal => 'Последнее показание';

  @override
  String get meterReplaceFinalHelper =>
      'Необязательно. Учитывается в счёте за месяц.';

  @override
  String get meterReplaceNew => 'Новый счётчик';
}
