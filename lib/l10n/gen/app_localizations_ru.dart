// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Russian (`ru`).
class AppLocalizationsRu extends AppLocalizations {
  AppLocalizationsRu([String locale = 'ru']) : super(locale);

  @override
  String get appTitle => 'PayRent';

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
  String get appLockSetting => 'Блокировка приложения';

  @override
  String get appLockSettingHint => 'Отпечаток, лицо или PIN телефона при входе';

  @override
  String get appLockUnavailable =>
      'Сначала включите блокировку экрана на телефоне.';

  @override
  String get appLockReason => 'Разблокировать PayRent';

  @override
  String get appLockTitle => 'PayRent заблокирован';

  @override
  String get appLockUnlock => 'Разблокировать';

  @override
  String get settingsTheme => 'Тема';

  @override
  String get settingsVersion => 'Версия';

  @override
  String get updateAvailableTitle => 'Доступно обновление';

  @override
  String updateAvailableBody(String version) {
    return 'Версия $version готова к установке';
  }

  @override
  String get updateInstall => 'Обновить';

  @override
  String get updateOpenFailed => 'Не удалось открыть ссылку для загрузки';

  @override
  String get updateChecks => 'Проверять обновления';

  @override
  String get updateChecksSubtitle =>
      'Раз в день, на странице приложения в GitHub';

  @override
  String get feedbackTitle => 'Отправить отзыв';

  @override
  String get feedbackSubtitle => 'Сообщить об ошибке или предложить идею';

  @override
  String get feedbackIntro =>
      'Нашли ошибку или есть идея? Напишите здесь. Если показание не распозналось, приложите фото счётчика.';

  @override
  String get feedbackMessage => 'Ваше сообщение';

  @override
  String get feedbackContact => 'Как с вами связаться (необязательно)';

  @override
  String get feedbackContactHint => 'Почта или Telegram';

  @override
  String get feedbackSentWith =>
      'Вместе с отзывом уходят только версия приложения и модель телефона.';

  @override
  String get feedbackShareInstead =>
      'Отчёты о сбоях выключены, поэтому откроется меню «Поделиться»: выберите почту или мессенджер.';

  @override
  String get feedbackShareNoDirect =>
      'Эта сборка не умеет отправлять отзыв напрямую, поэтому откроется меню «Поделиться»: выберите почту или мессенджер.';

  @override
  String get feedbackSend => 'Отправить';

  @override
  String get feedbackSent => 'Спасибо! Отзыв отправлен.';

  @override
  String get feedbackFailed => 'Не удалось отправить отзыв. Попробуйте позже.';

  @override
  String get crashReports => 'Отправлять отчёты о сбоях';

  @override
  String get crashReportsSubtitle =>
      'Описание ошибки и версия приложения, без ваших данных';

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
  String get propertyResidents => 'Число жильцов';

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
  String get unitCubicMetersPerYear => 'м³/год';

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
  String readingAnomaly(int factor) {
    return 'Расход больше обычного более чем в $factor раза. Проверьте цифры перед сохранением.';
  }

  @override
  String get readingAnomalyLow =>
      'Это намного меньше обычного расхода. Проверьте цифры перед сохранением.';

  @override
  String get readingAnomalyScanned =>
      'Распознанное значение сильно отличается от обычного расхода. Сверьте его с барабанами перед сохранением.';

  @override
  String readingMissedMonths(String months) {
    return 'Нет показаний за $months: расход посчитан и за это время.';
  }

  @override
  String readingMoveToDate(String date) {
    return 'Записать на $date';
  }

  @override
  String readingSupplierUntil(String date) {
    return 'Поставщик принимает показания до $date';
  }

  @override
  String readingSupplierWindow(String from, String to) {
    return 'Поставщик принимает показания с $from по $to';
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

  @override
  String get tariffsTitle => 'Тарифы';

  @override
  String get tariffsSubtitle => 'Цены и регулярные платежи';

  @override
  String get tariffsEmptyTitle => 'Начислений пока нет';

  @override
  String get tariffsEmptyBody =>
      'Добавьте то, что платите каждый месяц: коммуналку по счётчикам, аренду, отопление и другие взносы. Начните с предложения ниже.';

  @override
  String get tariffsSuggested => 'Предложения';

  @override
  String get chargeAdd => 'Добавить начисление';

  @override
  String get chargeAddTitle => 'Новое начисление';

  @override
  String get chargeEditTitle => 'Изменить начисление';

  @override
  String get chargeKind => 'Как считается';

  @override
  String get chargeKindLocked =>
      'Способ расчёта нельзя изменить после сохранения. Удалите начисление и добавьте новое.';

  @override
  String get chargeKindPerUnit => 'По счётчику';

  @override
  String get chargeKindPerArea => 'За м² площади';

  @override
  String get chargeKindFixed => 'Фиксированная сумма в месяц';

  @override
  String get chargeKindPerPerson => 'За каждого жильца';

  @override
  String get chargeKindPerCapacity =>
      'По годовой мощности (распределение газа)';

  @override
  String get chargeTitle => 'Название';

  @override
  String get chargeTitleRequired => 'Укажите название';

  @override
  String chargeTitleDay(String meter) {
    return '$meter, день';
  }

  @override
  String chargeTitleNight(String meter) {
    return '$meter, ночь';
  }

  @override
  String get chargeMeter => 'Счётчик';

  @override
  String get chargeMeterRequired =>
      'Счётчиков пока нет. Сначала добавьте его на вкладке «Счётчики».';

  @override
  String get chargeZone => 'Зона';

  @override
  String get chargeZoneAny => 'Обе';

  @override
  String get chargeZoneDay => 'День';

  @override
  String get chargeZoneNight => 'Ночь';

  @override
  String get chargePrice => 'Цена';

  @override
  String chargePriceInvalid(int digits) {
    return 'Укажите цену, до $digits знаков после запятой';
  }

  @override
  String get chargeValidFrom => 'Цена действует с';

  @override
  String get chargeAllYear => 'Круглый год';

  @override
  String get chargeSeasonHelper =>
      'Выключите, чтобы начислять только в некоторые месяцы, как, например, отопление.';

  @override
  String get chargeMonthsRequired => 'Выберите хотя бы один месяц';

  @override
  String get chargeAreaMissing =>
      'Укажите площадь в настройках жилья, чтобы это начисление можно было рассчитать.';

  @override
  String get chargeCapacity => 'Годовая заказанная мощность';

  @override
  String get chargeCapacityHelper =>
      'Обычно это ваше потребление за прошлый газовый год (с октября по сентябрь). Есть в платёжке за распределение газа или в личном кабинете оператора. Каждый месяц: мощность ÷ 12 × цена.';

  @override
  String get chargeCapacityInvalid => 'Укажите м³ в год, например 1200';

  @override
  String get chargeRates => 'История цен';

  @override
  String get chargeRateAdd => 'Новая цена';

  @override
  String chargeRateSince(String date) {
    return 'с $date';
  }

  @override
  String get chargeRateCurrent => 'действует сейчас';

  @override
  String get chargeRateUpcoming => 'будущая';

  @override
  String get chargeRateDeleteTitle => 'Удалить эту цену?';

  @override
  String chargeDeleteTitle(String charge) {
    return 'Удалить «$charge»?';
  }

  @override
  String get chargeDeleteBody => 'Закрытые месяцы сохранят свои суммы.';

  @override
  String get chargePresetRent => 'Аренда';

  @override
  String get chargePresetHeating => 'Отопление';

  @override
  String get chargePresetMaintenance => 'Содержание дома';

  @override
  String get chargePresetGasDistribution => 'Распределение газа';

  @override
  String get chargePresetGarbage => 'Вывоз мусора';

  @override
  String get chargePresetInternet => 'Интернет';

  @override
  String get unitMonth => 'мес.';

  @override
  String get unitPerson => 'чел.';

  @override
  String get statementStatusDraft => 'Черновик';

  @override
  String get statementStatusClosed => 'Закрыт';

  @override
  String get statementStatusPaid => 'Оплачен';

  @override
  String get statementTotal => 'Итого';

  @override
  String get statementEstimate => 'Ориентировочно';

  @override
  String statementLinesMissing(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Не хватает данных для $count строки',
      many: 'Не хватает данных для $count строк',
      few: 'Не хватает данных для $count строк',
      one: 'Не хватает данных для $count строки',
    );
    return '$_temp0';
  }

  @override
  String statementClosedOn(String date) {
    return 'Закрыт $date';
  }

  @override
  String get statementMissingReading => 'Нет показания за этот месяц';

  @override
  String get statementMissingArea => 'Не указана площадь жилья';

  @override
  String get statementMissingCapacity => 'Не указана годовая мощность';

  @override
  String get statementEnterReading => 'Внести';

  @override
  String get statementSetArea => 'Указать';

  @override
  String get statementSetCapacity => 'Указать';

  @override
  String get statementNoCharges => 'Пока нечего начислять';

  @override
  String get statementNoChargesBody =>
      'Добавьте тарифы, чтобы увидеть счёт за месяц.';

  @override
  String get statementAdjustHint =>
      'Нажмите на строку, чтобы скорректировать её, например после перерасчёта или для скидки.';

  @override
  String statementAdjustment(String amount) {
    return 'Корректировка $amount';
  }

  @override
  String statementAdjustTitle(String line) {
    return 'Корректировка: «$line»';
  }

  @override
  String get statementAdjustAmount => 'Сумма к счёту';

  @override
  String get statementAdjustAmountHelper =>
      'Минус для скидки или возврата. Пустое поле убирает корректировку.';

  @override
  String get statementAdjustComment => 'Комментарий';

  @override
  String get statementAmountInvalid =>
      'Укажите сумму, до 2 знаков после запятой';

  @override
  String get statementClose => 'Закрыть месяц';

  @override
  String statementCloseTitle(String period) {
    return 'Закрыть $period?';
  }

  @override
  String get statementCloseBody =>
      'Счёт будет зафиксирован: дальнейшие изменения показаний и тарифов его не изменят. Его можно открыть снова.';

  @override
  String get statementCloseBlocked =>
      'Заполните строки без данных, чтобы закрыть месяц.';

  @override
  String get statementReopen => 'Открыть снова';

  @override
  String get statementMarkUnpaid => 'Сбросить оплаты';

  @override
  String get statementPaidDate => 'Дата оплаты';

  @override
  String get statementPaidAmount => 'Оплаченная сумма';

  @override
  String get reportTitle => 'Отчёт';

  @override
  String reportRangeMonths(int months) {
    return '$months мес.';
  }

  @override
  String get reportRangeAll => 'Всё';

  @override
  String get reportTotal => 'Потрачено';

  @override
  String get reportAverage => 'В месяц';

  @override
  String get reportMax => 'Максимум';

  @override
  String get reportByMonth => 'По месяцам';

  @override
  String reportAverageLine(String amount) {
    return 'Пунктир: средний месяц, $amount';
  }

  @override
  String get reportShares => 'По услугам';

  @override
  String get reportData => 'Полнота данных';

  @override
  String get reportDataComplete => 'Полные';

  @override
  String get reportDataPartial => 'Оценка';

  @override
  String get reportDataEmpty => 'Нет счёта';

  @override
  String get reportUsage => 'Расход по счётчикам';

  @override
  String get reportEmpty => 'За этот период счетов пока нет';

  @override
  String get monthOpenBill => 'Открыть счёт';

  @override
  String get monthPrevious => 'Предыдущий месяц';

  @override
  String get monthNext => 'Следующий месяц';

  @override
  String get monthReadingsDue => 'Нужно внести показания';

  @override
  String get billChangeTitle => 'К прошлому месяцу';

  @override
  String get billChangeNone => 'Без изменений';

  @override
  String get billChangeUsage => 'Расход';

  @override
  String get billChangeTariff => 'Тарифы';

  @override
  String get billChangeFixed => 'Фиксированные платежи';

  @override
  String get billChangeAdded => 'Новые начисления';

  @override
  String get billChangeRemoved => 'Убранные начисления';

  @override
  String get billChangeAdjustments => 'Корректировки';

  @override
  String get billChangeIncomplete =>
      'Строки, где в одном из месяцев не хватает данных, не учтены.';

  @override
  String get monthRoundDone => 'Все показания сняты';

  @override
  String monthRoundProgress(int done, int total) {
    return '$done из $total';
  }

  @override
  String monthRoundNext(String meter) {
    return 'Снять: $meter';
  }

  @override
  String monthChangePercent(String value) {
    return '$value %';
  }

  @override
  String get monthChangeHint =>
      'Расход в день по сравнению с прошлым показанием';

  @override
  String get monthSubmitSent => 'Передано';

  @override
  String monthSubmitDue(String date) {
    return 'Передать до $date';
  }

  @override
  String monthSubmitLater(String date) {
    return 'Передать с $date';
  }

  @override
  String get remindersTitle => 'Напоминания';

  @override
  String get remindersSubtitle => 'Показания и оплата';

  @override
  String get reminderReadings => 'Снять показания';

  @override
  String get reminderReadingsBody =>
      'В выбранный день и в последний день месяца, если какого-то показания ещё нет.';

  @override
  String get reminderPayment => 'Оплатить счёт';

  @override
  String get reminderPaymentBody =>
      'За два дня до срока, в день срока и один раз на следующий день, если счёт не оплачен полностью.';

  @override
  String get reminderDay => 'День месяца';

  @override
  String get reminderDueDay => 'Срок: число следующего месяца';

  @override
  String get reminderTime => 'Время';

  @override
  String get remindersQuietHours =>
      'Без уведомлений с 22:00 до 8:00 и не больше одного в день.';

  @override
  String get remindersPermissionDenied =>
      'Уведомления для PayRent выключены. Включите их в настройках Android.';

  @override
  String get notificationChannelReadings => 'Показания счётчиков';

  @override
  String get notificationChannelPayments => 'Платежи';

  @override
  String get notifyReadingsDueTitle => 'Пора снять показания';

  @override
  String notifyReadingsDueBody(String month, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count счётчика',
      many: '$count счётчиков',
      few: '$count счётчика',
      one: '$count счётчик',
    );
    return '$month: $_temp0';
  }

  @override
  String notifyReadingMissingTitle(String meter) {
    return 'Нет показания: $meter';
  }

  @override
  String notifyReadingsMissingTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Не хватает $count показания',
      many: 'Не хватает $count показаний',
      few: 'Не хватает $count показаний',
      one: 'Не хватает $count показания',
    );
    return '$_temp0';
  }

  @override
  String get notifyReadingsMissingBody => 'Внесите их, чтобы закрыть месяц.';

  @override
  String notifyPaymentTitle(String month, String amount) {
    return 'Счёт за $month: $amount';
  }

  @override
  String notifyPaymentDueOn(String date) {
    return 'Оплатить до $date';
  }

  @override
  String get notifyPaymentDueToday => 'Оплатить сегодня';

  @override
  String notifyOverdueTitle(String month) {
    return 'Счёт за $month просрочен';
  }

  @override
  String notifyOverdueBody(String amount, String date) {
    return '$amount, срок был $date';
  }

  @override
  String notifyAlso(String text) {
    return 'Также: $text';
  }

  @override
  String get notifyActionScan => 'Сфотографировать';

  @override
  String get notifyActionPay => 'Отметить оплату';

  @override
  String get notifyActionSnooze => 'Напомнить завтра';

  @override
  String get statementStatusUnpaid => 'Не оплачен';

  @override
  String get statementStatusUnderpaid => 'Недоплачен';

  @override
  String get statementStatusOverpaid => 'Переплачен';

  @override
  String statementPaidOf(String paid, String total) {
    return 'Оплачено $paid из $total';
  }

  @override
  String statementLeftToPay(String amount) {
    return 'Осталось оплатить $amount';
  }

  @override
  String statementOverpaidBy(String amount) {
    return 'Переплата $amount';
  }

  @override
  String statementLastPayment(String date) {
    return 'Последняя оплата $date';
  }

  @override
  String get statementAddPayment => 'Добавить оплату';

  @override
  String get billsSummaryTitle => 'Закрытые счета';

  @override
  String billsSummaryAttention(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count счёта ждут оплаты',
      many: '$count счетов ждут оплаты',
      few: '$count счёта ждут оплаты',
      one: '$count счёт ждёт оплаты',
      zero: 'Всё оплачено',
    );
    return '$_temp0';
  }

  @override
  String get exportTitle => 'Отправить счёт';

  @override
  String get exportFormatPdf => 'PDF';

  @override
  String get exportFormatImage => 'Изображение';

  @override
  String get exportFormatText => 'Текст';

  @override
  String get exportTextHint =>
      'Готовое сообщение для Telegram, Viber или WhatsApp. Что вы уберёте, запомнится для этого жилья.';

  @override
  String get exportTextReadings => 'Показания (было → стало)';

  @override
  String get exportCopy => 'Копировать';

  @override
  String get exportCopied => 'Сообщение скопировано';

  @override
  String get messageSignature => 'Посчитано в PayRent';

  @override
  String get exportLanguage => 'Язык документа';

  @override
  String get exportPhotos => 'Фото счётчиков';

  @override
  String exportPhotosCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count фото',
      many: '$count фото',
      few: '$count фото',
      one: '$count фото',
      zero: 'В этом месяце фото нет',
    );
    return '$_temp0';
  }

  @override
  String get exportPdfHint =>
      'В PDF те же данные, а фото на отдельных страницах в полном размере.';

  @override
  String get exportImageHint =>
      'Компактная картинка для мессенджеров, с миниатюрами фото.';

  @override
  String get exportShare => 'Поделиться';

  @override
  String get exportFailed => 'Не удалось создать файл. Попробуйте ещё раз.';

  @override
  String get docSubtitle => 'Счёт за коммунальные услуги';

  @override
  String get docCharges => 'Начисления';

  @override
  String get docService => 'Услуга';

  @override
  String get docCalculation => 'Расчёт';

  @override
  String get docAmount => 'Сумма';

  @override
  String get docReadings => 'Показания счётчиков';

  @override
  String get docMeter => 'Счётчик';

  @override
  String get docPrevious => 'Предыдущее';

  @override
  String get docCurrent => 'Текущее';

  @override
  String get docUsage => 'Расход';

  @override
  String get docDay => 'день';

  @override
  String get docNight => 'ночь';

  @override
  String docPhotoTaken(String date) {
    return 'Снято $date';
  }

  @override
  String get docDraft => 'Предварительный расчёт: месяц ещё не закрыт.';

  @override
  String docMadeWith(String date) {
    return 'Создано в PayRent $date';
  }

  @override
  String docPage(int page, int pages) {
    return 'Страница $page из $pages';
  }

  @override
  String get backupTitle => 'Резервная копия';

  @override
  String get backupSubtitle => 'Сохранить или восстановить все данные';

  @override
  String get backupCreateTitle => 'Создать копию';

  @override
  String get backupCreateBody =>
      'Один zip-файл со всем: жильё, счётчики, показания, фото, тарифы, счета и напоминания. Сохраните его в Google Drive, «Избранном» Telegram или на почте.';

  @override
  String get backupCreate => 'Создать и поделиться';

  @override
  String get backupRestoreTitle => 'Восстановить из копии';

  @override
  String get backupRestoreBody =>
      'Все данные на этом телефоне будут заменены данными из файла.';

  @override
  String get backupRestore => 'Выбрать файл';

  @override
  String backupConfirmTitle(String date) {
    return 'Восстановить копию от $date?';
  }

  @override
  String backupConfirmBody(String contents) {
    return 'В ней $contents. Всё, что сейчас есть на телефоне, будет заменено.';
  }

  @override
  String backupCountProperties(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count жилья',
      many: '$count жилищ',
      few: '$count жилья',
      one: '$count жильё',
    );
    return '$_temp0';
  }

  @override
  String backupCountReadings(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count показания',
      many: '$count показаний',
      few: '$count показания',
      one: '$count показание',
    );
    return '$_temp0';
  }

  @override
  String backupCountPhotos(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count фото',
      many: '$count фото',
      few: '$count фото',
      one: '$count фото',
    );
    return '$_temp0';
  }

  @override
  String get backupRestoreAction => 'Восстановить';

  @override
  String get backupRestored => 'Данные восстановлены';

  @override
  String get backupErrorNotABackup =>
      'Этот файл не является резервной копией PayRent.';

  @override
  String get backupErrorTooNew =>
      'Эта копия создана более новой версией PayRent. Сначала обновите приложение.';

  @override
  String get backupErrorDamaged =>
      'Копия повреждена, её нельзя восстановить. Ваши данные не изменены.';

  @override
  String get backupFailed => 'Что-то пошло не так. Попробуйте ещё раз.';

  @override
  String get scanHint =>
      'Наведите рамку на цифры. Её можно перетащить, растянуть за угол или повернуть под счётчик.';

  @override
  String get scanCameraFailed =>
      'Не удалось открыть камеру. Проверьте разрешение в настройках системы.';

  @override
  String get scanTorch => 'Фонарик';

  @override
  String get scanMeter => 'Сфотографировать счётчик';

  @override
  String get scanMeterDay => 'Сфотографировать дневное показание';

  @override
  String get scanMeterNight => 'Сфотографировать ночное показание';

  @override
  String get scanRecognizing => 'Распознаю цифры…';

  @override
  String get scanNothingFound =>
      'Не удалось распознать цифры. Введите показание вручную.';

  @override
  String get scanRecognized => 'Распознано:';

  @override
  String get scanRotate => 'Повернуть рамку';

  @override
  String get scanTypeFraction =>
      'Красные цифры не распознались. Допишите цифры после точки.';

  @override
  String notifySubmitTitle(String supplier) {
    return 'Передайте показания: $supplier';
  }

  @override
  String notifySubmitManyTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Передайте $count показания поставщикам',
      many: 'Передайте $count показаний поставщикам',
      few: 'Передайте $count показания поставщикам',
      one: 'Передайте $count показание поставщикам',
    );
    return '$_temp0';
  }

  @override
  String notifySubmitLastDayTitle(String supplier) {
    return 'Последний день передачи показаний: $supplier';
  }

  @override
  String notifySubmitLastDayManyTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Последний день, чтобы передать $count показания',
      many: 'Последний день, чтобы передать $count показаний',
      few: 'Последний день, чтобы передать $count показания',
      one: 'Последний день, чтобы передать $count показание',
    );
    return '$_temp0';
  }

  @override
  String notifySubmitBody(String date) {
    return 'Принимают до $date. Нажмите, чтобы передать.';
  }

  @override
  String get notifySubmitLastDayBody =>
      'Позже могут начислить по среднему потреблению.';

  @override
  String supplierDayOfMonth(int day) {
    return '$day числа';
  }

  @override
  String supplierDayFromEnd(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count-го дня с конца',
      two: 'предпоследнего дня',
      one: 'последнего дня',
    );
    return '$_temp0';
  }

  @override
  String supplierWindowSameMonth(String from, String to) {
    return 'Принимают с $from до $to';
  }

  @override
  String supplierWindowNextMonth(String from, String to) {
    return 'Принимают с $from месяца до $to следующего';
  }

  @override
  String supplierDayFromEndOption(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count-й день с конца',
      two: 'Предпоследний день',
      one: 'Последний день',
    );
    return '$_temp0';
  }

  @override
  String get channelApp => 'Приложение';

  @override
  String get channelWebForm => 'Форма на сайте';

  @override
  String get channelCabinet => 'Личный кабинет';

  @override
  String get channelPhone => 'Телефон';

  @override
  String get channelLink => 'Ссылка';

  @override
  String get supplierRemove => 'Убрать поставщика';

  @override
  String get supplierIntro =>
      'Выберите, кто принимает показания этого счётчика. Приложение напомнит, когда их принимают, и откроет бот или форму с уже скопированным лицевым счётом.';

  @override
  String get supplierName => 'Поставщик';

  @override
  String get supplierOther => 'Другой…';

  @override
  String get supplierOtherName => 'Название поставщика';

  @override
  String get supplierOtherNameRequired => 'Укажите название поставщика';

  @override
  String get supplierAccount => 'Лицевой счёт';

  @override
  String get supplierAccountHelper => 'Как в квитанции. Необязательно';

  @override
  String supplierAccountDigits(int count) {
    return '$count цифр, как в квитанции. Необязательно';
  }

  @override
  String get supplierLink => 'Ваша ссылка или телефон';

  @override
  String get supplierLinkHelper =>
      'Бот, форма или телефон из квитанции. Необязательно';

  @override
  String get supplierLinkHelperKnown =>
      'Добавится к каналам поставщика, если вашего там нет. Необязательно';

  @override
  String get supplierLinkInvalid =>
      'Укажите ссылку вида t.me/bot или номер телефона';

  @override
  String get supplierWindow => 'Когда принимают показания';

  @override
  String get supplierWindowFrom => 'С';

  @override
  String get supplierWindowTo => 'До';

  @override
  String get supplierDirectoryNote =>
      'Каналы поставщиков проверены 30.11.2026, они могут меняться. Если какой-то перестал работать, добавьте свою ссылку выше.';

  @override
  String supplierCopied(String text) {
    return 'Скопировано: $text';
  }

  @override
  String get supplierOpenFailed =>
      'Не удалось открыть. Приложение установлено?';

  @override
  String get supplierCopy => 'Копировать';

  @override
  String supplierSubmitTitle(String supplier) {
    return 'Передать: $supplier';
  }

  @override
  String get supplierSubmitHint =>
      'Выберите канал: мы скопируем лицевой счёт и откроем его. Вставьте счёт, потом отправьте показание.';

  @override
  String get supplierSubmitHintNoAccount =>
      'Выберите канал: мы скопируем показание и откроем его. Вставьте и отправьте.';

  @override
  String get supplierNoChannels =>
      'Для этого поставщика пока нет каналов. Добавьте ссылку или телефон в настройках.';

  @override
  String get supplierMarkTitle => 'Отметить переданным';

  @override
  String get supplierMarkHint =>
      'Сохраните доказательство на случай спора: номер обращения или снимок ответа.';

  @override
  String get supplierMarkChannel => 'Как передано';

  @override
  String get supplierMarkChannelNone => 'Не указано';

  @override
  String get supplierMarkConfirmation => 'Номер обращения или ответ';

  @override
  String get supplierMarkScreenshotAdded => 'Снимок добавлен';

  @override
  String get supplierMarkScreenshot => 'Добавить снимок экрана';

  @override
  String get supplierMarkSave => 'Отметить переданным';

  @override
  String get supplierSetUpTitle => 'Передавать показания поставщику';

  @override
  String get supplierSetUpBody =>
      'Добавьте поставщика и лицевой счёт, чтобы получать напоминание, когда принимают показания, и передавать их в одно касание.';

  @override
  String get supplierSetUp => 'Настроить';

  @override
  String get supplierSentQuestion =>
      'Передали? Отметьте, чтобы сохранить доказательство.';

  @override
  String get supplierMark => 'Отметить';

  @override
  String get supplierUnmarkTitle => 'Убрать отметку о передаче?';

  @override
  String get supplierUnmark => 'Убрать отметку';

  @override
  String get supplierStatusNoReading => 'Сначала внесите показание';

  @override
  String supplierStatusDue(String date) {
    return 'Не передано. Принимают сейчас, до $date';
  }

  @override
  String supplierStatusNotSent(String date) {
    return 'Не передано. Следующее окно с $date';
  }

  @override
  String supplierStatusSent(String date) {
    return 'Передано $date';
  }

  @override
  String supplierAccountShort(String account) {
    return 'Лицевой счёт $account';
  }

  @override
  String get supplierEdit => 'Настройки поставщика';

  @override
  String get supplierSend => 'Передать';

  @override
  String get supplierSendAgain => 'Передать ещё раз';

  @override
  String get supplierScreenshot => 'Снимок экрана';

  @override
  String get reminderSubmission => 'Передача поставщикам';

  @override
  String get reminderSubmissionBody =>
      'Когда поставщик счётчика начинает и заканчивает принимать показания';

  @override
  String get welcomeTagline =>
      'Показания счётчиков, счета и аренда в одном месте. Сфотографируйте счётчик — и месяц посчитается сам.';

  @override
  String get samplesConsentTitle => 'Помочь улучшить распознавание?';

  @override
  String get samplesConsentBody =>
      'PayRent может хранить фото цифр с каждого сканирования вместе с сохранённым значением и отправлять их разработчику по Wi-Fi, чтобы улучшить распознавание. Отправляются только цифры: без адреса, номера счётчика и других данных о вас. Выключить отправку или удалить образцы можно в разделе «Резервная копия».';

  @override
  String get samplesConsentDecline => 'Нет, спасибо';

  @override
  String get samplesConsentAccept => 'Разрешить';

  @override
  String get csvTitle => 'Таблицы';

  @override
  String get csvBody =>
      'Показания, счета и оплаты этого жилья в таблицах CSV для Excel или Google Таблиц.';

  @override
  String get csvExport => 'Выгрузить CSV';

  @override
  String get samplesTitle => 'Образцы для распознавания';

  @override
  String get samplesBody =>
      'Фото цифр счётчиков со значениями, которые вы подтвердили. Они остаются на телефоне, пока вы не отправите их или не включите отправку, чтобы помочь улучшить распознавание.';

  @override
  String get samplesKeep => 'Сохранять отсканированные цифры';

  @override
  String get samplesUploadBody =>
      'Только по Wi-Fi. Если выключить отправку или удалить образцы, уже отправленные тоже удалятся.';

  @override
  String get samplesUpload => 'Отправлять образцы автоматически';

  @override
  String samplesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count образца',
      many: '$count образцов',
      few: '$count образца',
      one: '$count образец',
      zero: 'Образцов пока нет',
    );
    return '$_temp0';
  }

  @override
  String get samplesShare => 'Отправить образцы';

  @override
  String get samplesDelete => 'Удалить образцы';

  @override
  String get samplesDeleted => 'Образцы удалены';

  @override
  String chargeFromCatalog(String source, String date) {
    return 'Из справочника: $source, с $date. Измените, если ваша цена другая.';
  }

  @override
  String chargeCatalogUpdate(String price, String date) {
    return 'В справочнике новая цена: $price с $date.';
  }

  @override
  String get chargeCatalogApply => 'Применить';

  @override
  String get catalogUpdatesTitle => 'Новые цены в справочнике';

  @override
  String catalogUpdatesBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Для $count начислений опубликованы новые цены.',
      few: 'Для $count начислений опубликованы новые цены.',
      one: 'Для $count начисления опубликована новая цена.',
    );
    return '$_temp0';
  }

  @override
  String catalogUpdateLine(String title, String price, String date) {
    return '$title: $price с $date';
  }

  @override
  String get catalogUpdatesApply => 'Обновить';

  @override
  String get catalogUpdatesDismiss => 'Не сейчас';

  @override
  String catalogChargesAdded(int count, String price) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Добавлено $count тарифов из справочника',
      few: 'Добавлено $count тарифа из справочника',
      one: 'Тариф добавлен из справочника: $price',
    );
    return '$_temp0';
  }

  @override
  String get propertyFindAddress => 'Найти на карте';

  @override
  String get propertyRegion => 'Область';

  @override
  String get propertyRegionHelper =>
      'Помогает подобрать поставщиков и тарифы. Необязательно';

  @override
  String get propertyRegionNone => 'Не указана';

  @override
  String get propertyCurrency => 'Валюта';

  @override
  String get propertyCurrencyHelper =>
      'Выбирается один раз: суммы потом не пересчитываются.';

  @override
  String get propertyCurrencyFixed =>
      'Не меняется после создания жилья, потому что суммы не пересчитываются.';

  @override
  String get addressMapTitle => 'Жильё на карте';

  @override
  String get addressMapHint => 'Сдвиньте карту, чтобы метка встала на ваш дом.';

  @override
  String get addressMapMyLocation => 'Моё местоположение';

  @override
  String get addressMapConfirm => 'Выбрать это место';

  @override
  String get addressFound =>
      'Адрес заполнен. Добавьте номер квартиры, если есть.';

  @override
  String get addressRegionOnly =>
      'Здесь нашлась только область. Введите улицу и дом.';

  @override
  String get addressNotFound =>
      'Не удалось найти адрес. Проверьте интернет или введите его вручную.';

  @override
  String get locateServiceOff =>
      'Геолокация выключена. Включите её или сдвиньте карту вручную.';

  @override
  String get locateDenied =>
      'Нет доступа к геолокации. Карту можно сдвинуть вручную.';

  @override
  String get locateDeniedForever =>
      'Доступ к геолокации для PayRent выключен. Разрешите его в настройках или сдвиньте карту вручную.';

  @override
  String get locateUnavailable =>
      'Не удалось определить местоположение. Сдвиньте карту вручную.';

  @override
  String get locateOpenSettings => 'Настройки';

  @override
  String supplierServesProperty(String regions) {
    return 'Обслуживает ваш адрес · $regions';
  }

  @override
  String get supplierAreaHint =>
      'Укажите область в данных жилья, и ваши поставщики будут первыми в списке.';

  @override
  String get scanShoot => 'Сделать фото';

  @override
  String get scanTypeInstead => 'Ввести вручную';

  @override
  String scanLastReading(String value, String date) {
    return 'Последнее $value · $date';
  }

  @override
  String get scanShort => 'Сканировать';

  @override
  String get scanRetake => 'Переснять';

  @override
  String get scanRecognizedFix =>
      'Распознано · нажмите на цифру, чтобы исправить';

  @override
  String get scanRecognizedEdited => 'Распознано и исправлено';

  @override
  String get readingConfirmTitle => 'Подтвердите показание';

  @override
  String get readingConfirm => 'Подтвердить';

  @override
  String get readingFactPrevious => 'Предыдущее';

  @override
  String get readingFactUsage => 'Расход';

  @override
  String get readingFactCost => 'Стоимость';

  @override
  String readingFactAverage(String value) {
    return 'ср. за 6 мес. $value';
  }

  @override
  String get readingFactNoTariff => 'нет тарифа';

  @override
  String readingPricePerUnit(String price, String unit) {
    return '$price / $unit';
  }

  @override
  String get scanLiveSearching => 'Ищу цифры…';

  @override
  String get scanLiveReading => 'Читаю фото…';

  @override
  String get scanLiveFailed =>
      'Распознавание не работает. Введите показание вручную';

  @override
  String get scanLiveSure => 'Распознано. Можно снимать';

  @override
  String get scanLivePartial => 'Красные цифры введёте сами';

  @override
  String get scanLiveUnsure => 'Пока не уверенно. Держите ровно';

  @override
  String get scanPhotoHint =>
      'Наведите рамку на цифры. Фото двигается одним пальцем, масштаб — двумя.';

  @override
  String get scanUsePhoto => 'Использовать фото';

  @override
  String get scanBackToCamera => 'Вернуться к камере';

  @override
  String get scanPhotoFailed => 'Не удалось открыть фото';

  @override
  String get meterInitialPhoto => 'Фото начального показания';

  @override
  String get meterInitialPhotoScan => 'Считать с фото';

  @override
  String get meterInitialPhotoHint =>
      'Есть фото счётчика со дня заезда? Нажмите значок сканирования и выберите его в галерее: показание и дата заполнятся сами.';

  @override
  String get meterInitialPhotoPick =>
      'Цифры распознаны неуверенно. Выберите значение ниже или введите его.';

  @override
  String get readingDateFromPhoto => 'Дата с фото';

  @override
  String scanLiveBelowPrevious(String previous) {
    return 'Меньше прошлого показания $previous. Ошибка в прошлом?';
  }

  @override
  String readingOcrBelowPrevious(String value, String previous) {
    return 'Распознано $value: меньше прошлого показания $previous. Ошибка в прошлом показании?';
  }

  @override
  String get readingOcrUseAnyway => 'Подставить';

  @override
  String get readingEditPrevious => 'Исправить прошлое';

  @override
  String get designTitle => 'Дизайн';

  @override
  String get designClassic => 'Классический';

  @override
  String get designNew => 'Новый';

  @override
  String get designSubtitle => 'Как выглядит приложение';

  @override
  String designTestDay(int day, int total) {
    return 'Тест дизайна: день $day из $total';
  }

  @override
  String get designTestManual => 'Ваш выбор действует до конца периода';

  @override
  String get usageStats => 'Помогать сравнивать дизайны';

  @override
  String get usageStatsSubtitle =>
      'Анонимные счётчики и время, без ваших данных';

  @override
  String get usageStatsNeedsCrashReports =>
      'Работает вместе с отчётами о сбоях';

  @override
  String get designConsentTitle => 'Помогите выбрать дизайн';

  @override
  String get designConsentBody =>
      'В ближайшие недели вы попробуете оба дизайна PayRent, один за другим, а потом оставите тот, что понравится.\n\nЕсли согласитесь, приложение будет отправлять анонимные цифры: какой дизайн включён, сколько времени занимает показание, как часто вы открываете и отправляете счета, ваши оценки. Никаких показаний, сумм, фото и адресов. Выключить можно в «Ещё».';

  @override
  String get designConsentAgree => 'Помочь';

  @override
  String get designConsentDecline => 'Нет, спасибо';

  @override
  String get designRatingTitleClassic => 'Как вам классический дизайн?';

  @override
  String get designRatingTitleNew => 'Как вам новый дизайн?';

  @override
  String get designRatingBody => 'Оценка за прошедший период, от 1 до 5.';

  @override
  String designRatingStar(int score) {
    return '$score из 5';
  }

  @override
  String get designRatingSkip => 'Пропустить';

  @override
  String get designRatingSend => 'Отправить';

  @override
  String get designNextClassic =>
      'Теперь классический дизайн. Переключить можно в «Ещё».';

  @override
  String get designNextNew => 'Теперь новый дизайн. Переключить можно в «Ещё».';

  @override
  String get designChoiceTitle => 'Какой дизайн оставить?';

  @override
  String get designChoiceBody =>
      'Вы попробовали оба. Поменять можно потом в «Ещё».';

  @override
  String monthDaysToSubmit(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'дня до передачи',
      many: 'дней до передачи',
      few: 'дня до передачи',
      one: 'день до передачи',
      zero: 'Передать сегодня',
    );
    return '$_temp0';
  }

  @override
  String monthDaysLeftLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count дня до передачи показаний',
      many: '$count дней до передачи показаний',
      few: '$count дня до передачи показаний',
      one: '$count день до передачи показаний',
      zero: 'Показания передать сегодня',
    );
    return '$_temp0';
  }

  @override
  String monthReadCount(int done, int total) {
    return 'Снято $done из $total';
  }

  @override
  String monthMeterUnread(String month) {
    return 'Не снят за $month';
  }

  @override
  String get monthScanShort => 'Снять';

  @override
  String get monthTakeReading => 'Снять показание';

  @override
  String get monthEnterManually => 'Ввести вручную';

  @override
  String get monthEditReading => 'Изменить';

  @override
  String get monthPreviousReading => 'Прошлое показание';

  @override
  String get billStubPaid => 'Корешок · оплачено';

  @override
  String billStubLeft(String amount) {
    return 'осталось $amount';
  }

  @override
  String get billStubSettled => 'оплачено полностью';

  @override
  String get billTearHint =>
      'Потяните корешок вниз: чек оторвётся и откроется «Поделиться». Корешок с оплатой останется в истории.';

  @override
  String get billTearOff => 'Оторвать и отправить';

  @override
  String get billDraftStamp => 'Черновик';

  @override
  String billsMonthCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count месяца',
      many: '$count месяцев',
      few: '$count месяца',
      one: '$count месяц',
    );
    return '$_temp0';
  }

  @override
  String get syncTitle => 'Аккаунт и синхронизация';

  @override
  String get syncSubtitle =>
      'Войдите, чтобы данные были на всех ваших телефонах';

  @override
  String get syncSignInTitle => 'Вход';

  @override
  String get syncSignInBody =>
      'Показания, счета и настройки будут храниться на сервере и появятся на каждом телефоне, где вы войдёте. Пароля нет: мы пришлём код на почту.';

  @override
  String get syncEmailLabel => 'Электронная почта';

  @override
  String get syncSendCode => 'Отправить код';

  @override
  String syncCodeSent(String email) {
    return 'Мы отправили 6-значный код на $email';
  }

  @override
  String get syncCodeLabel => 'Код';

  @override
  String get syncVerify => 'Войти';

  @override
  String get syncChangeEmail => 'Другая почта';

  @override
  String get syncGoogle => 'Войти через Google';

  @override
  String get syncOr => 'или';

  @override
  String get syncErrorEmail => 'Проверьте адрес почты.';

  @override
  String get syncErrorCode => 'Код неверный или устарел.';

  @override
  String get syncErrorOffline => 'Нет связи. Попробуйте позже.';

  @override
  String get syncErrorRate =>
      'Слишком много попыток. Подождите несколько минут.';

  @override
  String get syncErrorServer => 'Сервер не отвечает. Попробуйте позже.';

  @override
  String get syncErrorGoogle =>
      'Вход через Google не удался. Попробуйте код из почты.';

  @override
  String syncSignedInAs(String email) {
    return 'Вы вошли как $email';
  }

  @override
  String get syncSwitch => 'Синхронизировать';

  @override
  String get syncSwitchSubtitle =>
      'Отправлять изменения на сервер и получать изменения с других ваших телефонов.';

  @override
  String get syncNow => 'Синхронизировать сейчас';

  @override
  String get syncStatusOff => 'Синхронизация выключена';

  @override
  String get syncStatusRunning => 'Синхронизация…';

  @override
  String syncStatusIdle(String when) {
    return 'Синхронизировано $when';
  }

  @override
  String get syncStatusNever => 'Ещё не синхронизировано';

  @override
  String syncPending(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count изменения ждут отправки',
      many: '$count изменений ждут отправки',
      few: '$count изменения ждут отправки',
      one: '$count изменение ждёт отправки',
    );
    return '$_temp0';
  }

  @override
  String get syncProblemOffline =>
      'Нет связи. Изменения отправятся, когда она появится.';

  @override
  String get syncProblemSignIn => 'Сеанс завершён. Войдите снова.';

  @override
  String get syncProblemUpgrade =>
      'Эта версия приложения слишком старая для сервера. Обновите приложение.';

  @override
  String get syncProblemServer =>
      'Сервер не смог обработать синхронизацию. Попробуем ещё раз.';

  @override
  String syncRejected(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Сервер отклонил $count изменения',
      many: 'Сервер отклонил $count изменений',
      few: 'Сервер отклонил $count изменения',
      one: 'Сервер отклонил $count изменение',
    );
    return '$_temp0';
  }

  @override
  String get syncPhotosNote => 'Фото счётчиков пока остаются на этом телефоне.';

  @override
  String get syncSignOut => 'Выйти';

  @override
  String get syncSignOutBody =>
      'Данные останутся на этом телефоне, но синхронизация остановится, пока вы не войдёте снова.';

  @override
  String get languageAppGroup => 'Язык приложения';

  @override
  String get languageReceiptGroup => 'Язык чека, который вы отправляете';

  @override
  String get languageAsInApp => 'Как в приложении';

  @override
  String get languageReceiptHint =>
      'Переводятся только названия услуг и итоги, ваши заметки не переводятся.';

  @override
  String get languageProofreading => 'Перевод проверяется';

  @override
  String languageChangedNotice(String language) {
    return 'Язык изменён на «$language». Изменить можно в «Ещё → Язык».';
  }

  @override
  String get monthAnomalyHigh => 'Заметно больше обычного';

  @override
  String get monthAnomalyLow => 'Заметно меньше обычного';

  @override
  String monthAnomalyCheck(String what) {
    return '$what. Если цифры верны, ничего делать не нужно, если нет — измените показание.';
  }
}
