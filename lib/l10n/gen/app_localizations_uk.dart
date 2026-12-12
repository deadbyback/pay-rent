// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Ukrainian (`uk`).
class AppLocalizationsUk extends AppLocalizations {
  AppLocalizationsUk([String locale = 'uk']) : super(locale);

  @override
  String get appTitle => 'PayRent';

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
  String get billsEmptyBody => 'Рахунки з\'являться тут після перших показань.';

  @override
  String get settingsLanguage => 'Мова';

  @override
  String get languageSystem => 'Як у системі';

  @override
  String get appLockSetting => 'Блокування застосунку';

  @override
  String get appLockSettingHint =>
      'Відбиток, обличчя або PIN телефона під час входу';

  @override
  String get appLockUnavailable =>
      'Спершу ввімкніть блокування екрана на телефоні.';

  @override
  String get appLockReason => 'Розблокувати PayRent';

  @override
  String get appLockTitle => 'PayRent заблоковано';

  @override
  String get appLockUnlock => 'Розблокувати';

  @override
  String get settingsTheme => 'Тема';

  @override
  String get settingsVersion => 'Версія';

  @override
  String get updateAvailableTitle => 'Доступне оновлення';

  @override
  String updateAvailableBody(String version) {
    return 'Версія $version готова до встановлення';
  }

  @override
  String get updateInstall => 'Оновити';

  @override
  String get updateOpenFailed =>
      'Не вдалося відкрити посилання для завантаження';

  @override
  String get updateChecks => 'Перевіряти оновлення';

  @override
  String get updateChecksSubtitle =>
      'Раз на день, на сторінці застосунку в GitHub';

  @override
  String get feedbackTitle => 'Надіслати відгук';

  @override
  String get feedbackSubtitle =>
      'Повідомити про помилку або запропонувати ідею';

  @override
  String get feedbackIntro =>
      'Знайшли помилку чи маєте ідею? Напишіть тут. Якщо показання не розпізналося, додайте фото лічильника.';

  @override
  String get feedbackMessage => 'Ваше повідомлення';

  @override
  String get feedbackContact => 'Як із вами зв’язатися (необов’язково)';

  @override
  String get feedbackContactHint => 'Пошта або Telegram';

  @override
  String get feedbackSentWith =>
      'Разом із відгуком надсилаються лише версія застосунку та модель телефона.';

  @override
  String get feedbackShareInstead =>
      'Звіти про збої вимкнено, тому відкриється меню «Поділитися»: виберіть пошту або месенджер.';

  @override
  String get feedbackShareNoDirect =>
      'Ця збірка не може надіслати відгук напряму, тому відкриється меню «Поділитися»: виберіть пошту або месенджер.';

  @override
  String get feedbackSend => 'Надіслати';

  @override
  String get feedbackSent => 'Дякуємо! Відгук надіслано.';

  @override
  String get feedbackFailed =>
      'Не вдалося надіслати відгук. Спробуйте пізніше.';

  @override
  String get crashReports => 'Надсилати звіти про збої';

  @override
  String get crashReportsSubtitle =>
      'Опис помилки та версія застосунку, без ваших даних';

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
  String get propertyResidents => 'Кількість мешканців';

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
  String get unitCubicMetersPerYear => 'м³/рік';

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

  @override
  String get readingSourceManual => 'Введено';

  @override
  String get readingSourceOcr => 'Розпізнано';

  @override
  String get readingSourceOcrEdited => 'Виправлено';

  @override
  String get readingDateBeforeStart =>
      'Це раніше за початкове показання лічильника';

  @override
  String get readingDateInFuture => 'Дата не може бути в майбутньому';

  @override
  String get readingDateDuplicate =>
      'На цей день уже є показання. Відредагуйте його.';

  @override
  String readingBelowPrevious(String value) {
    return 'Це менше за попереднє показання $value. Перевірте цифри або замініть лічильник.';
  }

  @override
  String readingAboveNext(String value) {
    return 'Це більше за наступне показання $value. Перевірте цифри.';
  }

  @override
  String get readingDeleteTitle => 'Видалити це показання?';

  @override
  String get readingDeleteBody =>
      'Споживання буде перераховано за сусідніми показаннями.';

  @override
  String readingAnomaly(int factor) {
    return 'Це перевищує звичайне споживання більш ніж у $factor рази. Перевірте цифри перед збереженням.';
  }

  @override
  String get readingAnomalyLow =>
      'Це набагато менше за звичайне споживання. Перевірте цифри перед збереженням.';

  @override
  String get readingAnomalyScanned =>
      'Розпізнане значення сильно відрізняється від звичайного споживання. Звірте його з барабанами перед збереженням.';

  @override
  String readingMissedMonths(String months) {
    return 'Немає показань за $months: споживання пораховано і за цей час.';
  }

  @override
  String readingMoveToDate(String date) {
    return 'Записати на $date';
  }

  @override
  String readingSupplierUntil(String date) {
    return 'Постачальник приймає показання до $date';
  }

  @override
  String readingSupplierWindow(String from, String to) {
    return 'Постачальник приймає показання з $from по $to';
  }

  @override
  String get readingValue => 'Показання';

  @override
  String get readingValueDay => 'Показання «день»';

  @override
  String get readingValueNight => 'Показання «ніч»';

  @override
  String get readingDate => 'Дата';

  @override
  String get readingPhoto => 'Фото';

  @override
  String get readingPhotoTake => 'Зробити фото';

  @override
  String get readingPhotoPick => 'З галереї';

  @override
  String get readingPhotoRemove => 'Прибрати';

  @override
  String get readingNote => 'Примітка';

  @override
  String get readingAdd => 'Додати показання';

  @override
  String get readingLatest => 'Останнє показання';

  @override
  String get readingLatestDay => 'Останнє показання, день';

  @override
  String get readingLatestNight => 'Останнє показання, ніч';

  @override
  String get meterReplace => 'Замінити лічильник';

  @override
  String get meterUsageTitle => 'Споживання';

  @override
  String get meterHistoryTitle => 'Історія';

  @override
  String get meterPrevious => 'Попередній лічильник';

  @override
  String meterStartedOn(String date) {
    return 'Початок: $date';
  }

  @override
  String meterLastReadOn(String date) {
    return 'Останнє показання: $date';
  }

  @override
  String get meterReplacedNote =>
      'Цей лічильник замінено. Його історію збережено для минулих рахунків.';

  @override
  String meterReplaceTitle(String meter) {
    return 'Заміна: $meter';
  }

  @override
  String get meterReplaceBody =>
      'Старий лічильник зберігає історію. Новий починає з власного показання, тож заміна не дасть від\'ємного споживання.';

  @override
  String get meterReplaceDate => 'Дата заміни';

  @override
  String get meterReplaceDateTooEarly =>
      'Старий лічильник має показання після цієї дати';

  @override
  String get meterReplaceOld => 'Старий лічильник';

  @override
  String get meterReplaceFinal => 'Останнє показання';

  @override
  String get meterReplaceFinalHelper =>
      'Необов\'язково. Враховується в рахунку за місяць.';

  @override
  String get meterReplaceNew => 'Новий лічильник';

  @override
  String get tariffsTitle => 'Тарифи';

  @override
  String get tariffsSubtitle => 'Ціни та регулярні платежі';

  @override
  String get tariffsEmptyTitle => 'Нарахувань ще немає';

  @override
  String get tariffsEmptyBody =>
      'Додайте те, що сплачуєте щомісяця: комуналку за лічильниками, оренду, опалення та інші внески. Почніть з пропозиції нижче.';

  @override
  String get tariffsSuggested => 'Пропозиції';

  @override
  String get chargeAdd => 'Додати нарахування';

  @override
  String get chargeAddTitle => 'Нове нарахування';

  @override
  String get chargeEditTitle => 'Редагувати нарахування';

  @override
  String get chargeKind => 'Як рахується';

  @override
  String get chargeKindLocked =>
      'Спосіб розрахунку не можна змінити після збереження. Видаліть нарахування й додайте нове.';

  @override
  String get chargeKindPerUnit => 'За лічильником';

  @override
  String get chargeKindPerArea => 'За м² площі';

  @override
  String get chargeKindFixed => 'Фіксована сума на місяць';

  @override
  String get chargeKindPerPerson => 'За кожного мешканця';

  @override
  String get chargeKindPerCapacity => 'За річною потужністю (розподіл газу)';

  @override
  String get chargeTitle => 'Назва';

  @override
  String get chargeTitleRequired => 'Вкажіть назву';

  @override
  String chargeTitleDay(String meter) {
    return '$meter, день';
  }

  @override
  String chargeTitleNight(String meter) {
    return '$meter, ніч';
  }

  @override
  String get chargeMeter => 'Лічильник';

  @override
  String get chargeMeterRequired =>
      'Лічильників ще немає. Спершу додайте його на вкладці «Лічильники».';

  @override
  String get chargeZone => 'Зона';

  @override
  String get chargeZoneAny => 'Обидві';

  @override
  String get chargeZoneDay => 'День';

  @override
  String get chargeZoneNight => 'Ніч';

  @override
  String get chargePrice => 'Ціна';

  @override
  String chargePriceInvalid(int digits) {
    return 'Вкажіть ціну, до $digits знаків після коми';
  }

  @override
  String get chargeValidFrom => 'Ціна діє з';

  @override
  String get chargeAllYear => 'Цілий рік';

  @override
  String get chargeSeasonHelper =>
      'Вимкніть, щоб нараховувати лише в певні місяці, як-от опалення.';

  @override
  String get chargeMonthsRequired => 'Оберіть хоча б один місяць';

  @override
  String get chargeAreaMissing =>
      'Вкажіть площу в налаштуваннях житла, щоб це нарахування можна було розрахувати.';

  @override
  String get chargeCapacity => 'Річна замовлена потужність';

  @override
  String get chargeCapacityHelper =>
      'Зазвичай це ваше споживання за минулий газовий рік (з жовтня по вересень). Є в платіжці за розподіл газу або в особистому кабінеті оператора. Щомісяця: потужність ÷ 12 × ціна.';

  @override
  String get chargeCapacityInvalid => 'Вкажіть м³ на рік, наприклад 1200';

  @override
  String get chargeRates => 'Історія цін';

  @override
  String get chargeRateAdd => 'Нова ціна';

  @override
  String chargeRateSince(String date) {
    return 'з $date';
  }

  @override
  String get chargeRateCurrent => 'діє зараз';

  @override
  String get chargeRateUpcoming => 'майбутня';

  @override
  String get chargeRateDeleteTitle => 'Видалити цю ціну?';

  @override
  String chargeDeleteTitle(String charge) {
    return 'Видалити «$charge»?';
  }

  @override
  String get chargeDeleteBody => 'Закриті місяці збережуть свої суми.';

  @override
  String get chargePresetRent => 'Оренда';

  @override
  String get chargePresetHeating => 'Опалення';

  @override
  String get chargePresetMaintenance => 'Утримання будинку';

  @override
  String get chargePresetGasDistribution => 'Розподіл газу';

  @override
  String get chargePresetGarbage => 'Вивезення сміття';

  @override
  String get chargePresetInternet => 'Інтернет';

  @override
  String get unitMonth => 'міс.';

  @override
  String get unitPerson => 'особу';

  @override
  String get statementStatusDraft => 'Чернетка';

  @override
  String get statementStatusClosed => 'Закрито';

  @override
  String get statementStatusPaid => 'Оплачено';

  @override
  String get statementTotal => 'Разом';

  @override
  String get statementEstimate => 'Орієнтовно';

  @override
  String statementLinesMissing(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Ще бракує даних для $count рядка',
      many: 'Ще бракує даних для $count рядків',
      few: 'Ще бракує даних для $count рядків',
      one: 'Ще бракує даних для $count рядка',
    );
    return '$_temp0';
  }

  @override
  String statementClosedOn(String date) {
    return 'Закрито $date';
  }

  @override
  String get statementMissingReading => 'Немає показання за цей місяць';

  @override
  String get statementMissingArea => 'Не вказано площу житла';

  @override
  String get statementMissingCapacity => 'Не вказано річну потужність';

  @override
  String get statementEnterReading => 'Внести';

  @override
  String get statementSetArea => 'Вказати';

  @override
  String get statementSetCapacity => 'Вказати';

  @override
  String get statementNoCharges => 'Поки нічого нараховувати';

  @override
  String get statementNoChargesBody =>
      'Додайте тарифи, щоб побачити рахунок за місяць.';

  @override
  String get statementAdjustHint =>
      'Торкніться рядка, щоб скоригувати його, наприклад після перерахунку чи для знижки.';

  @override
  String statementAdjustment(String amount) {
    return 'Коригування $amount';
  }

  @override
  String statementAdjustTitle(String line) {
    return 'Коригування: «$line»';
  }

  @override
  String get statementAdjustAmount => 'Сума до рахунку';

  @override
  String get statementAdjustAmountHelper =>
      'Мінус для знижки чи повернення. Порожнє поле прибирає коригування.';

  @override
  String get statementAdjustComment => 'Коментар';

  @override
  String get statementAmountInvalid => 'Вкажіть суму, до 2 знаків після коми';

  @override
  String get statementClose => 'Закрити місяць';

  @override
  String statementCloseTitle(String period) {
    return 'Закрити $period?';
  }

  @override
  String get statementCloseBody =>
      'Рахунок буде зафіксовано: подальші зміни показань і тарифів його не змінять. Його можна відкрити знову.';

  @override
  String get statementCloseBlocked =>
      'Заповніть рядки без даних, щоб закрити місяць.';

  @override
  String get statementReopen => 'Відкрити знову';

  @override
  String get statementMarkUnpaid => 'Скинути оплати';

  @override
  String get statementPaidDate => 'Дата оплати';

  @override
  String get statementPaidAmount => 'Сплачена сума';

  @override
  String get reportTitle => 'Звіт';

  @override
  String reportRangeMonths(int months) {
    return '$months міс.';
  }

  @override
  String get reportRangeAll => 'Усе';

  @override
  String get reportTotal => 'Витрачено';

  @override
  String get reportAverage => 'На місяць';

  @override
  String get reportMax => 'Максимум';

  @override
  String get reportByMonth => 'За місяцями';

  @override
  String reportAverageLine(String amount) {
    return 'Пунктир: середній місяць, $amount';
  }

  @override
  String get reportShares => 'За послугами';

  @override
  String get reportData => 'Повнота даних';

  @override
  String get reportDataComplete => 'Повні';

  @override
  String get reportDataPartial => 'Оцінка';

  @override
  String get reportDataEmpty => 'Немає рахунку';

  @override
  String get reportUsage => 'Споживання за лічильниками';

  @override
  String get reportEmpty => 'За цей період рахунків поки немає';

  @override
  String get monthOpenBill => 'Відкрити рахунок';

  @override
  String get monthPrevious => 'Попередній місяць';

  @override
  String get monthNext => 'Наступний місяць';

  @override
  String get monthReadingsDue => 'Треба внести показання';

  @override
  String get billChangeTitle => 'До минулого місяця';

  @override
  String get billChangeNone => 'Без змін';

  @override
  String get billChangeUsage => 'Споживання';

  @override
  String get billChangeTariff => 'Тарифи';

  @override
  String get billChangeFixed => 'Фіксовані платежі';

  @override
  String get billChangeAdded => 'Нові нарахування';

  @override
  String get billChangeRemoved => 'Прибрані нарахування';

  @override
  String get billChangeAdjustments => 'Коригування';

  @override
  String get billChangeIncomplete =>
      'Рядки, де в одному з місяців бракує даних, не враховано.';

  @override
  String get monthRoundDone => 'Усі показання зняті';

  @override
  String monthRoundProgress(int done, int total) {
    return '$done з $total';
  }

  @override
  String monthRoundNext(String meter) {
    return 'Зняти: $meter';
  }

  @override
  String monthChangePercent(String value) {
    return '$value %';
  }

  @override
  String get monthChangeHint =>
      'Споживання за день порівняно з минулим показанням';

  @override
  String get monthSubmitSent => 'Передано';

  @override
  String monthSubmitDue(String date) {
    return 'Передати до $date';
  }

  @override
  String monthSubmitLater(String date) {
    return 'Передати з $date';
  }

  @override
  String get remindersTitle => 'Нагадування';

  @override
  String get remindersSubtitle => 'Показання та оплата';

  @override
  String get reminderReadings => 'Зняти показання';

  @override
  String get reminderReadingsBody =>
      'У вибраний день і в останній день місяця, якщо якогось показання ще немає.';

  @override
  String get reminderPayment => 'Сплатити рахунок';

  @override
  String get reminderPaymentBody =>
      'За два дні до терміну, у день терміну й один раз наступного дня, якщо рахунок не сплачено повністю.';

  @override
  String get reminderDay => 'День місяця';

  @override
  String get reminderDueDay => 'Термін: число наступного місяця';

  @override
  String get reminderTime => 'Час';

  @override
  String get remindersQuietHours =>
      'Без сповіщень з 22:00 до 8:00 і не більше одного на день.';

  @override
  String get remindersPermissionDenied =>
      'Сповіщення для PayRent вимкнено. Увімкніть їх у налаштуваннях Android.';

  @override
  String get notificationChannelReadings => 'Показання лічильників';

  @override
  String get notificationChannelPayments => 'Платежі';

  @override
  String get notifyReadingsDueTitle => 'Час зняти показання';

  @override
  String notifyReadingsDueBody(String month, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count лічильника',
      many: '$count лічильників',
      few: '$count лічильники',
      one: '$count лічильник',
    );
    return '$month: $_temp0';
  }

  @override
  String notifyReadingMissingTitle(String meter) {
    return 'Бракує показання: $meter';
  }

  @override
  String notifyReadingsMissingTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Бракує $count показання',
      many: 'Бракує $count показань',
      few: 'Бракує $count показань',
      one: 'Бракує $count показання',
    );
    return '$_temp0';
  }

  @override
  String get notifyReadingsMissingBody => 'Внесіть їх, щоб закрити місяць.';

  @override
  String notifyPaymentTitle(String month, String amount) {
    return 'Рахунок за $month: $amount';
  }

  @override
  String notifyPaymentDueOn(String date) {
    return 'Сплатити до $date';
  }

  @override
  String get notifyPaymentDueToday => 'Сплатити сьогодні';

  @override
  String notifyOverdueTitle(String month) {
    return 'Рахунок за $month прострочено';
  }

  @override
  String notifyOverdueBody(String amount, String date) {
    return '$amount, термін був $date';
  }

  @override
  String notifyAlso(String text) {
    return 'Також: $text';
  }

  @override
  String get notifyActionScan => 'Сфотографувати';

  @override
  String get notifyActionPay => 'Позначити оплату';

  @override
  String get notifyActionSnooze => 'Нагадати завтра';

  @override
  String get statementStatusUnpaid => 'Не сплачено';

  @override
  String get statementStatusUnderpaid => 'Недоплата';

  @override
  String get statementStatusOverpaid => 'Переплата';

  @override
  String statementPaidOf(String paid, String total) {
    return 'Сплачено $paid з $total';
  }

  @override
  String statementLeftToPay(String amount) {
    return 'Залишилось сплатити $amount';
  }

  @override
  String statementOverpaidBy(String amount) {
    return 'Переплата $amount';
  }

  @override
  String statementLastPayment(String date) {
    return 'Остання оплата $date';
  }

  @override
  String get statementAddPayment => 'Додати оплату';

  @override
  String get billsSummaryTitle => 'Закриті рахунки';

  @override
  String billsSummaryAttention(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count рахунку чекають оплати',
      many: '$count рахунків чекають оплати',
      few: '$count рахунки чекають оплати',
      one: '$count рахунок чекає оплати',
      zero: 'Усе сплачено',
    );
    return '$_temp0';
  }

  @override
  String get exportTitle => 'Надіслати рахунок';

  @override
  String get exportFormatPdf => 'PDF';

  @override
  String get exportFormatImage => 'Зображення';

  @override
  String get exportFormatText => 'Текст';

  @override
  String get exportTextHint =>
      'Готове повідомлення для Telegram, Viber або WhatsApp. Що ви приберете, запам’ятається для цього житла.';

  @override
  String get exportTextReadings => 'Показання (було → стало)';

  @override
  String get exportCopy => 'Копіювати';

  @override
  String get exportCopied => 'Повідомлення скопійовано';

  @override
  String get messageSignature => 'Пораховано в PayRent';

  @override
  String get exportLanguage => 'Мова документа';

  @override
  String get exportPhotos => 'Фото лічильників';

  @override
  String exportPhotosCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count фото',
      many: '$count фото',
      few: '$count фото',
      one: '$count фото',
      zero: 'Цього місяця фото немає',
    );
    return '$_temp0';
  }

  @override
  String get exportPdfHint =>
      'У PDF те самі дані, а фото на окремих сторінках у повному розмірі.';

  @override
  String get exportImageHint =>
      'Компактна картинка для месенджерів, з мініатюрами фото.';

  @override
  String get exportShare => 'Поділитися';

  @override
  String get exportFailed => 'Не вдалося створити файл. Спробуйте ще раз.';

  @override
  String get docSubtitle => 'Рахунок за комунальні послуги';

  @override
  String get docCharges => 'Нарахування';

  @override
  String get docService => 'Послуга';

  @override
  String get docCalculation => 'Розрахунок';

  @override
  String get docAmount => 'Сума';

  @override
  String get docReadings => 'Показання лічильників';

  @override
  String get docMeter => 'Лічильник';

  @override
  String get docPrevious => 'Попереднє';

  @override
  String get docCurrent => 'Поточне';

  @override
  String get docUsage => 'Спожито';

  @override
  String get docDay => 'день';

  @override
  String get docNight => 'ніч';

  @override
  String docPhotoTaken(String date) {
    return 'Знято $date';
  }

  @override
  String get docDraft => 'Попередній розрахунок: місяць ще не закрито.';

  @override
  String docMadeWith(String date) {
    return 'Створено в PayRent $date';
  }

  @override
  String docPage(int page, int pages) {
    return 'Сторінка $page з $pages';
  }

  @override
  String get backupTitle => 'Резервна копія';

  @override
  String get backupSubtitle => 'Зберегти або відновити всі дані';

  @override
  String get backupCreateTitle => 'Створити копію';

  @override
  String get backupCreateBody =>
      'Один zip-файл з усім: житло, лічильники, показання, фото, тарифи, рахунки й нагадування. Збережіть його в Google Drive, «Збережених» Telegram або на пошті.';

  @override
  String get backupCreate => 'Створити й поділитися';

  @override
  String get backupRestoreTitle => 'Відновити з копії';

  @override
  String get backupRestoreBody =>
      'Усі дані на цьому телефоні буде замінено даними з файлу.';

  @override
  String get backupRestore => 'Вибрати файл';

  @override
  String backupConfirmTitle(String date) {
    return 'Відновити копію від $date?';
  }

  @override
  String backupConfirmBody(String contents) {
    return 'У ній $contents. Усе, що зараз є на телефоні, буде замінено.';
  }

  @override
  String backupCountProperties(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count житла',
      many: '$count житл',
      few: '$count житла',
      one: '$count житло',
    );
    return '$_temp0';
  }

  @override
  String backupCountReadings(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count показання',
      many: '$count показань',
      few: '$count показання',
      one: '$count показання',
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
  String get backupRestoreAction => 'Відновити';

  @override
  String get backupRestored => 'Дані відновлено';

  @override
  String get backupErrorNotABackup => 'Цей файл не є резервною копією PayRent.';

  @override
  String get backupErrorTooNew =>
      'Цю копію створено новішою версією PayRent. Спершу оновіть застосунок.';

  @override
  String get backupErrorDamaged =>
      'Копія пошкоджена, її не можна відновити. Ваші дані не змінено.';

  @override
  String get backupFailed => 'Щось пішло не так. Спробуйте ще раз.';

  @override
  String get scanHint =>
      'Наведіть рамку на цифри. Її можна перетягнути, розтягнути за кут або повернути під лічильник.';

  @override
  String get scanCameraFailed =>
      'Не вдалося відкрити камеру. Перевірте дозвіл у налаштуваннях системи.';

  @override
  String get scanTorch => 'Ліхтарик';

  @override
  String get scanMeter => 'Сфотографувати лічильник';

  @override
  String get scanMeterDay => 'Сфотографувати денне показання';

  @override
  String get scanMeterNight => 'Сфотографувати нічне показання';

  @override
  String get scanRecognizing => 'Розпізнаю цифри…';

  @override
  String get scanNothingFound =>
      'Не вдалося розпізнати цифри. Введіть показання вручну.';

  @override
  String get scanRecognized => 'Розпізнано:';

  @override
  String get scanRotate => 'Повернути рамку';

  @override
  String get scanTypeFraction =>
      'Червоні цифри не розпізналися. Допишіть цифри після крапки.';

  @override
  String notifySubmitTitle(String supplier) {
    return 'Передайте показання: $supplier';
  }

  @override
  String notifySubmitManyTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Передайте $count показання постачальникам',
      many: 'Передайте $count показань постачальникам',
      few: 'Передайте $count показання постачальникам',
      one: 'Передайте $count показання постачальникам',
    );
    return '$_temp0';
  }

  @override
  String notifySubmitLastDayTitle(String supplier) {
    return 'Останній день подачі показань: $supplier';
  }

  @override
  String notifySubmitLastDayManyTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Останній день, щоб передати $count показання',
      many: 'Останній день, щоб передати $count показань',
      few: 'Останній день, щоб передати $count показання',
      one: 'Останній день, щоб передати $count показання',
    );
    return '$_temp0';
  }

  @override
  String notifySubmitBody(String date) {
    return 'Приймають до $date. Торкніться, щоб передати.';
  }

  @override
  String get notifySubmitLastDayBody =>
      'Пізніше можуть нарахувати за середнім споживанням.';

  @override
  String supplierDayOfMonth(int day) {
    return '$day числа';
  }

  @override
  String supplierDayFromEnd(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count-го дня з кінця',
      two: 'передостаннього дня',
      one: 'останнього дня',
    );
    return '$_temp0';
  }

  @override
  String supplierWindowSameMonth(String from, String to) {
    return 'Приймають з $from до $to';
  }

  @override
  String supplierWindowNextMonth(String from, String to) {
    return 'Приймають з $from місяця до $to наступного';
  }

  @override
  String supplierDayFromEndOption(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count-й день з кінця',
      two: 'Передостанній день',
      one: 'Останній день',
    );
    return '$_temp0';
  }

  @override
  String get channelApp => 'Застосунок';

  @override
  String get channelWebForm => 'Форма на сайті';

  @override
  String get channelCabinet => 'Особистий кабінет';

  @override
  String get channelPhone => 'Телефон';

  @override
  String get channelLink => 'Посилання';

  @override
  String get supplierRemove => 'Прибрати постачальника';

  @override
  String get supplierIntro =>
      'Оберіть, хто приймає показання цього лічильника. Застосунок нагадає, коли їх приймають, і відкриє бот чи форму з уже скопійованим особовим рахунком.';

  @override
  String get supplierName => 'Постачальник';

  @override
  String get supplierOther => 'Інший…';

  @override
  String get supplierOtherName => 'Назва постачальника';

  @override
  String get supplierOtherNameRequired => 'Вкажіть назву постачальника';

  @override
  String get supplierAccount => 'Особовий рахунок';

  @override
  String get supplierAccountHelper => 'Як у квитанції. Необов\'язково';

  @override
  String supplierAccountDigits(int count) {
    return '$count цифр, як у квитанції. Необов\'язково';
  }

  @override
  String get supplierLink => 'Ваше посилання або телефон';

  @override
  String get supplierLinkHelper =>
      'Бот, форма чи телефон із квитанції. Необов\'язково';

  @override
  String get supplierLinkHelperKnown =>
      'Додасться до каналів постачальника, якщо вашого там немає. Необов\'язково';

  @override
  String get supplierLinkInvalid =>
      'Вкажіть посилання на кшталт t.me/bot або номер телефону';

  @override
  String get supplierWindow => 'Коли приймають показання';

  @override
  String get supplierWindowFrom => 'З';

  @override
  String get supplierWindowTo => 'До';

  @override
  String get supplierDirectoryNote =>
      'Канали постачальників перевірено 30.11.2026, вони можуть змінюватися. Якщо якийсь перестав працювати, додайте власне посилання вище.';

  @override
  String supplierCopied(String text) {
    return 'Скопійовано: $text';
  }

  @override
  String get supplierOpenFailed =>
      'Не вдалося відкрити. Застосунок встановлено?';

  @override
  String get supplierCopy => 'Копіювати';

  @override
  String supplierSubmitTitle(String supplier) {
    return 'Передати: $supplier';
  }

  @override
  String get supplierSubmitHint =>
      'Оберіть канал: ми скопіюємо особовий рахунок і відкриємо його. Вставте рахунок, потім надішліть показання.';

  @override
  String get supplierSubmitHintNoAccount =>
      'Оберіть канал: ми скопіюємо показання і відкриємо його. Вставте та надішліть.';

  @override
  String get supplierNoChannels =>
      'Для цього постачальника ще немає каналів. Додайте посилання або телефон у налаштуваннях.';

  @override
  String get supplierMarkTitle => 'Позначити переданим';

  @override
  String get supplierMarkHint =>
      'Збережіть доказ на випадок суперечки: номер звернення або знімок відповіді.';

  @override
  String get supplierMarkChannel => 'Як передано';

  @override
  String get supplierMarkChannelNone => 'Не вказано';

  @override
  String get supplierMarkConfirmation => 'Номер звернення або відповідь';

  @override
  String get supplierMarkScreenshotAdded => 'Знімок додано';

  @override
  String get supplierMarkScreenshot => 'Додати знімок екрана';

  @override
  String get supplierMarkSave => 'Позначити переданим';

  @override
  String get supplierSetUpTitle => 'Передавати показання постачальнику';

  @override
  String get supplierSetUpBody =>
      'Додайте постачальника й особовий рахунок, щоб отримати нагадування, коли приймають показання, і передавати їх в один дотик.';

  @override
  String get supplierSetUp => 'Налаштувати';

  @override
  String get supplierSentQuestion => 'Передали? Позначте, щоб зберегти доказ.';

  @override
  String get supplierMark => 'Позначити';

  @override
  String get supplierUnmarkTitle => 'Прибрати позначку про передачу?';

  @override
  String get supplierUnmark => 'Прибрати позначку';

  @override
  String get supplierStatusNoReading => 'Спершу внесіть показання';

  @override
  String supplierStatusDue(String date) {
    return 'Не передано. Приймають зараз, до $date';
  }

  @override
  String supplierStatusNotSent(String date) {
    return 'Не передано. Наступне вікно з $date';
  }

  @override
  String supplierStatusSent(String date) {
    return 'Передано $date';
  }

  @override
  String supplierAccountShort(String account) {
    return 'Особовий рахунок $account';
  }

  @override
  String get supplierEdit => 'Налаштування постачальника';

  @override
  String get supplierSend => 'Передати';

  @override
  String get supplierSendAgain => 'Передати ще раз';

  @override
  String get supplierScreenshot => 'Знімок екрана';

  @override
  String get reminderSubmission => 'Передача постачальникам';

  @override
  String get reminderSubmissionBody =>
      'Коли постачальник лічильника починає й закінчує приймати показання';

  @override
  String get welcomeTagline =>
      'Показання лічильників, рахунки й оренда в одному місці. Сфотографуйте лічильник — і місяць порахується сам.';

  @override
  String get samplesConsentTitle => 'Допомогти покращити розпізнавання?';

  @override
  String get samplesConsentBody =>
      'PayRent може зберігати фото цифр із кожного сканування разом зі збереженим значенням і надсилати їх розробнику через Wi-Fi, щоб покращити розпізнавання. Надсилаються лише цифри: без адреси, номера лічильника та інших даних про вас. Вимкнути надсилання чи видалити зразки можна в розділі «Резервна копія».';

  @override
  String get samplesConsentDecline => 'Ні, дякую';

  @override
  String get samplesConsentAccept => 'Дозволити';

  @override
  String get csvTitle => 'Таблиці';

  @override
  String get csvBody =>
      'Показання, рахунки й оплати цього житла в таблицях CSV для Excel або Google Таблиць.';

  @override
  String get csvExport => 'Вивантажити CSV';

  @override
  String get samplesTitle => 'Зразки для розпізнавання';

  @override
  String get samplesBody =>
      'Фото цифр лічильників зі значеннями, які ви підтвердили. Вони лишаються на телефоні, доки ви не надішлете їх або не ввімкнете надсилання, щоб допомогти покращити розпізнавання.';

  @override
  String get samplesKeep => 'Зберігати відскановані цифри';

  @override
  String get samplesUploadBody =>
      'Лише через Wi-Fi. Якщо вимкнути надсилання або видалити зразки, вже надіслані теж буде видалено.';

  @override
  String get samplesUpload => 'Надсилати зразки автоматично';

  @override
  String samplesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count зразка',
      many: '$count зразків',
      few: '$count зразки',
      one: '$count зразок',
      zero: 'Зразків поки немає',
    );
    return '$_temp0';
  }

  @override
  String get samplesShare => 'Надіслати зразки';

  @override
  String get samplesDelete => 'Видалити зразки';

  @override
  String get samplesDeleted => 'Зразки видалено';

  @override
  String chargeFromCatalog(String source, String date) {
    return 'З довідника: $source, з $date. Змініть, якщо ваша ціна інша.';
  }

  @override
  String chargeCatalogUpdate(String price, String date) {
    return 'У довіднику нова ціна: $price з $date.';
  }

  @override
  String get chargeCatalogApply => 'Застосувати';

  @override
  String get catalogUpdatesTitle => 'Нові ціни в довіднику';

  @override
  String catalogUpdatesBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Для $count нарахувань опубліковано нові ціни.',
      few: 'Для $count нарахувань опубліковано нові ціни.',
      one: 'Для $count нарахування опубліковано нову ціну.',
    );
    return '$_temp0';
  }

  @override
  String catalogUpdateLine(String title, String price, String date) {
    return '$title: $price з $date';
  }

  @override
  String get catalogUpdatesApply => 'Оновити';

  @override
  String get catalogUpdatesDismiss => 'Не зараз';

  @override
  String catalogChargesAdded(int count, String price) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Додано $count тарифів з довідника',
      few: 'Додано $count тарифи з довідника',
      one: 'Тариф додано з довідника: $price',
    );
    return '$_temp0';
  }

  @override
  String get propertyFindAddress => 'Знайти на мапі';

  @override
  String get propertyRegion => 'Область';

  @override
  String get propertyRegionHelper =>
      'Допомагає підібрати постачальників і тарифи. Необов\'язково';

  @override
  String get propertyRegionNone => 'Не вказано';

  @override
  String get propertyCurrency => 'Валюта';

  @override
  String get propertyCurrencyHelper =>
      'Обирається один раз: суми потім не переводяться.';

  @override
  String get propertyCurrencyFixed =>
      'Не змінюється після створення житла, бо суми не переводяться.';

  @override
  String get addressMapTitle => 'Житло на мапі';

  @override
  String get addressMapHint =>
      'Посуньте мапу, щоб позначка стала на ваш будинок.';

  @override
  String get addressMapMyLocation => 'Моє місцезнаходження';

  @override
  String get addressMapConfirm => 'Обрати це місце';

  @override
  String get addressFound =>
      'Адресу заповнено. Додайте номер квартири, якщо є.';

  @override
  String get addressRegionOnly =>
      'Тут знайшлася лише область. Введіть вулицю й будинок.';

  @override
  String get addressNotFound =>
      'Не вдалося знайти адресу. Перевірте інтернет або введіть її вручну.';

  @override
  String get locateServiceOff =>
      'Геолокацію вимкнено. Увімкніть її або посуньте мапу вручну.';

  @override
  String get locateDenied =>
      'Немає доступу до геолокації. Мапу можна посунути вручну.';

  @override
  String get locateDeniedForever =>
      'Доступ до геолокації для PayRent вимкнено. Дозвольте його в налаштуваннях або посуньте мапу вручну.';

  @override
  String get locateUnavailable =>
      'Не вдалося визначити місцезнаходження. Посуньте мапу вручну.';

  @override
  String get locateOpenSettings => 'Налаштування';

  @override
  String supplierServesProperty(String regions) {
    return 'Обслуговує вашу адресу · $regions';
  }

  @override
  String get supplierAreaHint =>
      'Вкажіть область у даних житла, і ваші постачальники стануть першими у списку.';

  @override
  String get scanShoot => 'Зробити фото';

  @override
  String get scanTypeInstead => 'Ввести вручну';

  @override
  String scanLastReading(String value, String date) {
    return 'Останнє $value · $date';
  }

  @override
  String get scanShort => 'Сканувати';

  @override
  String get scanRetake => 'Перезняти';

  @override
  String get scanRecognizedFix =>
      'Розпізнано · торкніться цифри, щоб виправити';

  @override
  String get scanRecognizedEdited => 'Розпізнано й виправлено';

  @override
  String get readingConfirmTitle => 'Підтвердіть показник';

  @override
  String get readingConfirm => 'Підтвердити';

  @override
  String get readingFactPrevious => 'Попередній';

  @override
  String get readingFactUsage => 'Споживання';

  @override
  String get readingFactCost => 'Вартість';

  @override
  String readingFactAverage(String value) {
    return 'сер. за 6 міс. $value';
  }

  @override
  String get readingFactNoTariff => 'немає тарифу';

  @override
  String readingPricePerUnit(String price, String unit) {
    return '$price / $unit';
  }

  @override
  String get scanLiveSearching => 'Шукаю цифри…';

  @override
  String get scanLiveReading => 'Читаю фото…';

  @override
  String get scanLiveFailed =>
      'Розпізнавання не працює. Введіть показання вручну';

  @override
  String get scanLiveSure => 'Розпізнано. Можна знімати';

  @override
  String get scanLivePartial => 'Червоні цифри введете самі';

  @override
  String get scanLiveUnsure => 'Ще не впевнено. Тримайте рівно';

  @override
  String get scanPhotoHint =>
      'Наведіть рамку на цифри. Фото рухається одним пальцем, масштаб — двома.';

  @override
  String get scanUsePhoto => 'Використати фото';

  @override
  String get scanBackToCamera => 'Назад до камери';

  @override
  String get scanPhotoFailed => 'Не вдалося відкрити фото';

  @override
  String get meterInitialPhoto => 'Фото початкового показання';

  @override
  String get meterInitialPhotoScan => 'Зчитати з фото';

  @override
  String get meterInitialPhotoHint =>
      'Є фото лічильника з дня заїзду? Торкніться значка сканування й оберіть його в галереї: показання і дата заповняться самі.';

  @override
  String get meterInitialPhotoPick =>
      'Цифри розпізнано неточно. Оберіть значення нижче або введіть його.';

  @override
  String get readingDateFromPhoto => 'Дата з фото';

  @override
  String scanLiveBelowPrevious(String previous) {
    return 'Менше за попереднє показання $previous. Помилка в попередньому?';
  }

  @override
  String readingOcrBelowPrevious(String value, String previous) {
    return 'Розпізнано $value: менше за попереднє показання $previous. Помилка в попередньому показанні?';
  }

  @override
  String get readingOcrUseAnyway => 'Підставити';

  @override
  String get readingEditPrevious => 'Виправити попереднє';

  @override
  String get designTitle => 'Дизайн';

  @override
  String get designClassic => 'Класичний';

  @override
  String get designNew => 'Новий';

  @override
  String get designSubtitle => 'Як виглядає застосунок';

  @override
  String designTestDay(int day, int total) {
    return 'Тест дизайну: день $day з $total';
  }

  @override
  String get designTestManual => 'Ваш вибір діє до кінця періоду';

  @override
  String get usageStats => 'Допомагати порівнювати дизайни';

  @override
  String get usageStatsSubtitle => 'Анонімні лічильники й час, без ваших даних';

  @override
  String get usageStatsNeedsCrashReports => 'Працює разом зі звітами про збої';

  @override
  String get designConsentTitle => 'Допоможіть обрати дизайн';

  @override
  String get designConsentBody =>
      'Найближчими тижнями ви спробуєте обидва дизайни PayRent, один за одним, а потім залишите той, що сподобається.\n\nЯкщо погодитеся, застосунок надсилатиме анонімні цифри: який дизайн увімкнено, скільки часу займає показник, як часто ви відкриваєте й надсилаєте рахунки, ваші оцінки. Жодних показників, сум, фото й адрес. Вимкнути можна в «Ще».';

  @override
  String get designConsentAgree => 'Допомогти';

  @override
  String get designConsentDecline => 'Ні, дякую';

  @override
  String get designRatingTitleClassic => 'Як вам класичний дизайн?';

  @override
  String get designRatingTitleNew => 'Як вам новий дизайн?';

  @override
  String get designRatingBody => 'Оцінка за минулий період, від 1 до 5.';

  @override
  String designRatingStar(int score) {
    return '$score з 5';
  }

  @override
  String get designRatingSkip => 'Пропустити';

  @override
  String get designRatingSend => 'Надіслати';

  @override
  String get designNextClassic =>
      'Тепер класичний дизайн. Перемкнути можна в «Ще».';

  @override
  String get designNextNew => 'Тепер новий дизайн. Перемкнути можна в «Ще».';

  @override
  String get designChoiceTitle => 'Який дизайн залишити?';

  @override
  String get designChoiceBody =>
      'Ви спробували обидва. Змінити можна згодом у «Ще».';

  @override
  String monthDaysToSubmit(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'дня до передачі',
      many: 'днів до передачі',
      few: 'дні до передачі',
      one: 'день до передачі',
      zero: 'Передати сьогодні',
    );
    return '$_temp0';
  }

  @override
  String monthDaysLeftLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count дня до передачі показань',
      many: '$count днів до передачі показань',
      few: '$count дні до передачі показань',
      one: '$count день до передачі показань',
      zero: 'Показання передати сьогодні',
    );
    return '$_temp0';
  }

  @override
  String monthReadCount(int done, int total) {
    return 'Знято $done з $total';
  }

  @override
  String monthMeterUnread(String month) {
    return 'Не знято за $month';
  }

  @override
  String get monthScanShort => 'Зняти';

  @override
  String get monthTakeReading => 'Зняти показання';

  @override
  String get monthEnterManually => 'Ввести вручну';

  @override
  String get monthEditReading => 'Змінити';

  @override
  String get monthPreviousReading => 'Минуле показання';

  @override
  String get billStubPaid => 'Корінець · сплачено';

  @override
  String billStubLeft(String amount) {
    return 'залишилось $amount';
  }

  @override
  String get billStubSettled => 'сплачено повністю';

  @override
  String get billTearHint =>
      'Потягніть корінець униз: чек відірветься і відкриється «Поділитися». Корінець з оплатою залишиться в історії.';

  @override
  String get billTearOff => 'Відірвати й надіслати';

  @override
  String get billDraftStamp => 'Чернетка';

  @override
  String billsMonthCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count місяця',
      many: '$count місяців',
      few: '$count місяці',
      one: '$count місяць',
    );
    return '$_temp0';
  }

  @override
  String get syncTitle => 'Обліковий запис і синхронізація';

  @override
  String get syncSubtitle => 'Увійдіть, щоб дані були на всіх ваших телефонах';

  @override
  String get syncSignInTitle => 'Вхід';

  @override
  String get syncSignInBody =>
      'Показання, рахунки й налаштування зберігатимуться на сервері та з’являться на кожному телефоні, де ви увійдете. Пароля немає: ми надішлемо код на пошту.';

  @override
  String get syncEmailLabel => 'Електронна пошта';

  @override
  String get syncSendCode => 'Надіслати код';

  @override
  String syncCodeSent(String email) {
    return 'Ми надіслали 6-значний код на $email';
  }

  @override
  String get syncCodeLabel => 'Код';

  @override
  String get syncVerify => 'Увійти';

  @override
  String get syncChangeEmail => 'Інша пошта';

  @override
  String get syncGoogle => 'Увійти через Google';

  @override
  String get syncOr => 'або';

  @override
  String get syncErrorEmail => 'Перевірте адресу пошти.';

  @override
  String get syncErrorCode => 'Код неправильний або застарів.';

  @override
  String get syncErrorOffline => 'Немає зв’язку. Спробуйте пізніше.';

  @override
  String get syncErrorRate => 'Забагато спроб. Зачекайте кілька хвилин.';

  @override
  String get syncErrorServer => 'Сервер не відповідає. Спробуйте пізніше.';

  @override
  String get syncErrorGoogle =>
      'Вхід через Google не вдався. Спробуйте код із пошти.';

  @override
  String syncSignedInAs(String email) {
    return 'Ви увійшли як $email';
  }

  @override
  String get syncSwitch => 'Синхронізувати';

  @override
  String get syncSwitchSubtitle =>
      'Надсилати зміни на сервер і отримувати зміни з інших ваших телефонів.';

  @override
  String get syncNow => 'Синхронізувати зараз';

  @override
  String get syncStatusOff => 'Синхронізацію вимкнено';

  @override
  String get syncStatusRunning => 'Синхронізація…';

  @override
  String syncStatusIdle(String when) {
    return 'Синхронізовано $when';
  }

  @override
  String get syncStatusNever => 'Ще не синхронізовано';

  @override
  String syncPending(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count зміни чекають на надсилання',
      many: '$count змін чекають на надсилання',
      few: '$count зміни чекають на надсилання',
      one: '$count зміна чекає на надсилання',
    );
    return '$_temp0';
  }

  @override
  String get syncProblemOffline =>
      'Немає зв’язку. Зміни буде надіслано, щойно він з’явиться.';

  @override
  String get syncProblemSignIn => 'Сеанс завершено. Увійдіть знову.';

  @override
  String get syncProblemUpgrade =>
      'Ця версія застосунку надто стара для сервера. Оновіть застосунок.';

  @override
  String get syncProblemServer =>
      'Сервер не зміг обробити синхронізацію. Спробуємо ще раз.';

  @override
  String syncRejected(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Сервер відхилив $count зміни',
      many: 'Сервер відхилив $count змін',
      few: 'Сервер відхилив $count зміни',
      one: 'Сервер відхилив $count зміну',
    );
    return '$_temp0';
  }

  @override
  String get syncPhotosNote =>
      'Фото лічильників поки що залишаються на цьому телефоні.';

  @override
  String get syncSignOut => 'Вийти';

  @override
  String get syncSignOutBody =>
      'Дані залишаться на цьому телефоні, але синхронізація зупиниться, доки ви не увійдете знову.';

  @override
  String get languageAppGroup => 'Мова застосунку';

  @override
  String get languageReceiptGroup => 'Мова чека, який ви надсилаєте';

  @override
  String get languageAsInApp => 'Як у застосунку';

  @override
  String get languageReceiptHint =>
      'Перекладаються лише назви послуг і підсумки, ваші нотатки не перекладаються.';

  @override
  String get languageProofreading => 'Переклад перевіряється';

  @override
  String languageChangedNotice(String language) {
    return 'Мову змінено на «$language». Змінити можна в «Ще → Мова».';
  }

  @override
  String get monthAnomalyHigh => 'Помітно більше за звичне';

  @override
  String get monthAnomalyLow => 'Помітно менше за звичне';

  @override
  String monthAnomalyCheck(String what) {
    return '$what. Якщо цифри правильні, нічого робити не треба, якщо ні — змініть показання.';
  }
}
