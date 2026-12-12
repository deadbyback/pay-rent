// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Polish (`pl`).
class AppLocalizationsPl extends AppLocalizations {
  AppLocalizationsPl([String locale = 'pl']) : super(locale);

  @override
  String get appTitle => 'PayRent';

  @override
  String get navMonth => 'Miesiąc';

  @override
  String get navMeters => 'Liczniki';

  @override
  String get navBills => 'Rachunki';

  @override
  String get navMore => 'Więcej';

  @override
  String get monthEmptyTitle => 'Brak mieszkania';

  @override
  String get monthEmptyBody =>
      'Dodaj swoje mieszkanie, aby zacząć śledzić liczniki i rachunki.';

  @override
  String get metersEmptyTitle => 'Brak liczników';

  @override
  String get metersEmptyBody => 'Dodaj liczniki, za które płacisz.';

  @override
  String get billsEmptyTitle => 'Brak rachunków';

  @override
  String get billsEmptyBody =>
      'Rachunki pojawią się tutaj po pierwszych odczytach.';

  @override
  String get settingsLanguage => 'Język';

  @override
  String get languageSystem => 'Domyślny systemowy';

  @override
  String get appLockSetting => 'Blokada aplikacji';

  @override
  String get appLockSettingHint =>
      'Odcisk palca, twarz lub PIN telefonu przy otwieraniu aplikacji';

  @override
  String get appLockUnavailable => 'Najpierw ustaw blokadę ekranu w telefonie.';

  @override
  String get appLockReason => 'Odblokuj PayRent';

  @override
  String get appLockTitle => 'PayRent jest zablokowany';

  @override
  String get appLockUnlock => 'Odblokuj';

  @override
  String get settingsTheme => 'Motyw';

  @override
  String get settingsVersion => 'Wersja';

  @override
  String get updateAvailableTitle => 'Dostępna aktualizacja';

  @override
  String updateAvailableBody(String version) {
    return 'Wersja $version jest gotowa do instalacji';
  }

  @override
  String get updateInstall => 'Zaktualizuj';

  @override
  String get updateOpenFailed => 'Nie udało się otworzyć linku do pobrania';

  @override
  String get updateChecks => 'Sprawdzaj aktualizacje';

  @override
  String get updateChecksSubtitle =>
      'Raz dziennie, na stronie aplikacji w GitHub';

  @override
  String get feedbackTitle => 'Wyślij opinię';

  @override
  String get feedbackSubtitle => 'Zgłoś błąd lub zaproponuj pomysł';

  @override
  String get feedbackIntro =>
      'Masz uwagę albo pomysł? Napisz tutaj. Jeśli odczyt nie został rozpoznany, dołącz zdjęcie licznika.';

  @override
  String get feedbackMessage => 'Twoja wiadomość';

  @override
  String get feedbackContact => 'Jak się z Tobą skontaktować (opcjonalnie)';

  @override
  String get feedbackContactHint => 'E-mail lub Telegram';

  @override
  String get feedbackSentWith =>
      'Wysyłamy razem z wersją aplikacji i modelem telefonu, nic więcej.';

  @override
  String get feedbackShareInstead =>
      'Raporty o awariach są wyłączone, więc otworzy się menu udostępniania: wybierz e-mail lub komunikator.';

  @override
  String get feedbackShareNoDirect =>
      'Ta wersja nie może wysłać opinii bezpośrednio, więc otworzy się menu udostępniania: wybierz e-mail lub komunikator.';

  @override
  String get feedbackSend => 'Wyślij';

  @override
  String get feedbackSent => 'Dziękujemy! Opinia została wysłana.';

  @override
  String get feedbackFailed => 'Nie udało się wysłać opinii. Spróbuj później.';

  @override
  String get crashReports => 'Wysyłaj raporty o awariach';

  @override
  String get crashReportsSubtitle =>
      'Szczegóły błędu i wersja aplikacji, bez Twoich danych';

  @override
  String get themeSystem => 'Systemowy';

  @override
  String get themeLight => 'Jasny';

  @override
  String get themeDark => 'Ciemny';

  @override
  String get errorGeneric =>
      'Coś poszło nie tak. Uruchom aplikację ponownie i spróbuj jeszcze raz.';

  @override
  String get propertyAdd => 'Dodaj swoje mieszkanie';

  @override
  String get propertyTitle => 'Twoje mieszkanie';

  @override
  String get propertyNotSet => 'Jeszcze nie skonfigurowano';

  @override
  String get propertyName => 'Nazwa';

  @override
  String get propertyNameHint => 'Dom, mieszkanie w Warszawie';

  @override
  String get propertyNameRequired => 'Podaj nazwę';

  @override
  String get propertyAddress => 'Adres';

  @override
  String get propertyArea => 'Powierzchnia';

  @override
  String get propertyAreaHelper => 'Do ogrzewania i opłat za budynek';

  @override
  String get propertyAreaNotPositive => 'Powierzchnia musi być większa niż 0';

  @override
  String get propertyAreaTooLarge => 'To wygląda na za dużo. Sprawdź liczbę.';

  @override
  String get propertyAreaTooPrecise =>
      'Użyj co najwyżej dwóch miejsc po przecinku';

  @override
  String get propertyResidents => 'Mieszkańcy';

  @override
  String propertyResidentsInvalid(int min, int max) {
    return 'Od $min do $max';
  }

  @override
  String get propertyRole => 'Jak z niego korzystasz';

  @override
  String get propertyRoleOwn => 'Mieszkam we własnym mieszkaniu';

  @override
  String get propertyRoleTenant =>
      'Wynajmuję je i rozliczam rachunki z właścicielem';

  @override
  String get propertyRoleLandlord => 'Wynajmuję je innym';

  @override
  String onboardingStep(int step, int total) {
    return 'Krok $step z $total';
  }

  @override
  String get onboardingPlaceTitle => 'Twoje mieszkanie';

  @override
  String get onboardingPlaceBody =>
      'Powierzchnia i liczba mieszkańców służą do podziału opłat, których nie mierzą liczniki.';

  @override
  String get onboardingMetersTitle => 'Twoje liczniki';

  @override
  String get onboardingMetersBody =>
      'Zaznacz liczniki, które masz, i wpisz dzisiejsze odczyty. Numery seryjne możesz dodać później.';

  @override
  String get metersNoPlaceBody =>
      'Najpierw dodaj mieszkanie, potem jego liczniki.';

  @override
  String get meterAdd => 'Dodaj licznik';

  @override
  String get meterAddTitle => 'Nowy licznik';

  @override
  String get meterEditTitle => 'Edytuj licznik';

  @override
  String get meterTypeColdWater => 'Zimna woda';

  @override
  String get meterTypeHotWater => 'Ciepła woda';

  @override
  String get meterTypeElectricity => 'Prąd';

  @override
  String get meterTypeGas => 'Gaz';

  @override
  String get meterTypeHeat => 'Ciepło';

  @override
  String get meterType => 'Typ';

  @override
  String get meterTypeLocked => 'Aby zmienić typ, usuń licznik i dodaj nowy';

  @override
  String get meterScheme => 'Taryfa';

  @override
  String get meterSchemeSingle => 'Jednostrefowa';

  @override
  String get meterSchemeDayNight => 'Dzień/noc';

  @override
  String get meterSchemeSince => 'Nowa taryfa od';

  @override
  String get meterSchemeSinceHelper =>
      'Wcześniejsze miesiące zachowają starą taryfę';

  @override
  String get meterInitialReading => 'Odczyt początkowy';

  @override
  String get meterInitialReadingDay => 'Odczyt początkowy, dzień';

  @override
  String get meterInitialReadingNight => 'Odczyt początkowy, noc';

  @override
  String get meterReadingNow => 'Dzisiejszy odczyt';

  @override
  String get meterReadingDay => 'Dzisiejszy odczyt, dzień';

  @override
  String get meterReadingNight => 'Dzisiejszy odczyt, noc';

  @override
  String get meterInstalledAt => 'Data odczytu początkowego';

  @override
  String get meterInstalledAtHelper =>
      'Kiedy licznik zamontowano lub odczytano po raz pierwszy';

  @override
  String get meterSerial => 'Numer seryjny';

  @override
  String meterSerialShort(String serial) {
    return 'Nr $serial';
  }

  @override
  String get meterFace => 'Tarcza licznika';

  @override
  String get meterFaceHelper => 'Jednostka i liczba cyfr';

  @override
  String get meterUnit => 'Jednostka';

  @override
  String get meterUnitRequired => 'Podaj jednostkę';

  @override
  String get meterDigits => 'Cyfry całkowite';

  @override
  String get meterFractionDigits => 'Czerwone cyfry';

  @override
  String meterDeleteTitle(String meter) {
    return 'Usunąć licznik: $meter?';
  }

  @override
  String get meterDeleteBody => 'Zniknie z listy i z przyszłych rachunków.';

  @override
  String get readingErrorNegative => 'Odczyt nie może być ujemny';

  @override
  String readingErrorTooManyDigits(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Licznik ma $count cyfry całkowitej',
      many: 'Licznik ma $count cyfr całkowitych',
      few: 'Licznik ma $count cyfry całkowite',
      one: 'Licznik ma 1 cyfrę całkowitą',
    );
    return '$_temp0';
  }

  @override
  String readingErrorTooManyFractionDigits(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Licznik ma $count czerwonej cyfry',
      many: 'Licznik ma $count czerwonych cyfr',
      few: 'Licznik ma $count czerwone cyfry',
      one: 'Licznik ma 1 czerwoną cyfrę',
      zero: 'Licznik pokazuje tylko liczby całkowite',
    );
    return '$_temp0';
  }

  @override
  String get numberInvalid => 'Wpisz liczbę, na przykład 142,371';

  @override
  String get unitCubicMeters => 'm³';

  @override
  String get unitCubicMetersPerYear => 'm³/rok';

  @override
  String get unitKilowattHours => 'kWh';

  @override
  String get unitGigacalories => 'Gcal';

  @override
  String get unitSquareMeters => 'm²';

  @override
  String get optional => 'Opcjonalnie';

  @override
  String get save => 'Zapisz';

  @override
  String get saveFailed => 'Nie udało się zapisać. Spróbuj ponownie.';

  @override
  String get cancel => 'Anuluj';

  @override
  String get delete => 'Usuń';

  @override
  String get back => 'Wstecz';

  @override
  String get next => 'Dalej';

  @override
  String get done => 'Gotowe';

  @override
  String get readingSourceManual => 'Wpisany';

  @override
  String get readingSourceOcr => 'Zeskanowany';

  @override
  String get readingSourceOcrEdited => 'Poprawiony';

  @override
  String get readingDateBeforeStart =>
      'To jest przed odczytem początkowym licznika';

  @override
  String get readingDateInFuture => 'Data nie może być z przyszłości';

  @override
  String get readingDateDuplicate => 'Tego dnia jest już odczyt. Edytuj go.';

  @override
  String readingBelowPrevious(String value) {
    return 'Ta wartość jest niższa niż poprzedni odczyt $value. Sprawdź cyfry lub wymień licznik.';
  }

  @override
  String readingAboveNext(String value) {
    return 'Ta wartość jest wyższa niż następny odczyt $value. Sprawdź cyfry.';
  }

  @override
  String get readingDeleteTitle => 'Usunąć ten odczyt?';

  @override
  String get readingDeleteBody =>
      'Zużycie zostanie przeliczone na podstawie sąsiednich odczytów.';

  @override
  String readingAnomaly(int factor) {
    return 'To ponad $factor razy więcej niż zwykle zużywasz. Sprawdź cyfry przed zapisem.';
  }

  @override
  String get readingAnomalyLow =>
      'To znacznie mniej niż zwykle zużywasz. Sprawdź cyfry przed zapisem.';

  @override
  String get readingAnomalyScanned =>
      'Zeskanowana wartość mocno odbiega od Twojego zwykłego zużycia. Porównaj ją z bębnami przed zapisem.';

  @override
  String readingMissedMonths(String months) {
    return 'Brak odczytu za $months: zużycie obejmuje także ten czas.';
  }

  @override
  String readingMoveToDate(String date) {
    return 'Zapisz na $date';
  }

  @override
  String readingSupplierUntil(String date) {
    return 'Dostawca przyjmuje odczyty do $date';
  }

  @override
  String readingSupplierWindow(String from, String to) {
    return 'Dostawca przyjmuje odczyty $from – $to';
  }

  @override
  String get readingValue => 'Odczyt';

  @override
  String get readingValueDay => 'Odczyt dzienny';

  @override
  String get readingValueNight => 'Odczyt nocny';

  @override
  String get readingDate => 'Data';

  @override
  String get readingPhoto => 'Zdjęcie';

  @override
  String get readingPhotoTake => 'Zrób zdjęcie';

  @override
  String get readingPhotoPick => 'Z galerii';

  @override
  String get readingPhotoRemove => 'Usuń';

  @override
  String get readingNote => 'Notatka';

  @override
  String get readingAdd => 'Dodaj odczyt';

  @override
  String get readingLatest => 'Ostatni odczyt';

  @override
  String get readingLatestDay => 'Ostatni odczyt, dzień';

  @override
  String get readingLatestNight => 'Ostatni odczyt, noc';

  @override
  String get meterReplace => 'Wymień licznik';

  @override
  String get meterUsageTitle => 'Zużycie';

  @override
  String get meterHistoryTitle => 'Historia';

  @override
  String get meterPrevious => 'Poprzedni licznik';

  @override
  String meterStartedOn(String date) {
    return 'Od $date';
  }

  @override
  String meterLastReadOn(String date) {
    return 'Ostatni odczyt $date';
  }

  @override
  String get meterReplacedNote =>
      'Ten licznik został wymieniony. Jego historia jest zachowana dla minionych rachunków.';

  @override
  String meterReplaceTitle(String meter) {
    return 'Wymień licznik: $meter';
  }

  @override
  String get meterReplaceBody =>
      'Stary licznik zachowuje historię. Nowy zaczyna od własnego odczytu, więc wymiana nigdy nie pokaże ujemnego zużycia.';

  @override
  String get meterReplaceDate => 'Data wymiany';

  @override
  String get meterReplaceDateTooEarly =>
      'Stary licznik ma odczyty po tej dacie';

  @override
  String get meterReplaceOld => 'Stary licznik';

  @override
  String get meterReplaceFinal => 'Odczyt końcowy';

  @override
  String get meterReplaceFinalHelper =>
      'Opcjonalnie. Liczy się do rachunku za ten miesiąc.';

  @override
  String get meterReplaceNew => 'Nowy licznik';

  @override
  String get tariffsTitle => 'Taryfy';

  @override
  String get tariffsSubtitle => 'Ceny i stałe płatności';

  @override
  String get tariffsEmptyTitle => 'Brak opłat';

  @override
  String get tariffsEmptyBody =>
      'Dodaj to, co płacisz co miesiąc: media według liczników, czynsz, ogrzewanie i inne opłaty. Dotknij podpowiedzi, aby zacząć.';

  @override
  String get tariffsSuggested => 'Podpowiedzi';

  @override
  String get chargeAdd => 'Dodaj opłatę';

  @override
  String get chargeAddTitle => 'Nowa opłata';

  @override
  String get chargeEditTitle => 'Edytuj opłatę';

  @override
  String get chargeKind => 'Jak jest liczona';

  @override
  String get chargeKindLocked =>
      'Sposobu naliczania nie można zmienić po zapisie. Usuń opłatę i dodaj nową.';

  @override
  String get chargeKindPerUnit => 'Według licznika';

  @override
  String get chargeKindPerArea => 'Za m² powierzchni';

  @override
  String get chargeKindFixed => 'Stała kwota miesięczna';

  @override
  String get chargeKindPerPerson => 'Na mieszkańca';

  @override
  String get chargeKindPerCapacity => 'Według rocznej mocy (dystrybucja gazu)';

  @override
  String get chargeTitle => 'Nazwa';

  @override
  String get chargeTitleRequired => 'Podaj nazwę';

  @override
  String chargeTitleDay(String meter) {
    return '$meter, dzień';
  }

  @override
  String chargeTitleNight(String meter) {
    return '$meter, noc';
  }

  @override
  String get chargeMeter => 'Licznik';

  @override
  String get chargeMeterRequired =>
      'Nie ma jeszcze liczników. Najpierw dodaj licznik w zakładce Liczniki.';

  @override
  String get chargeZone => 'Strefa';

  @override
  String get chargeZoneAny => 'Obie';

  @override
  String get chargeZoneDay => 'Dzień';

  @override
  String get chargeZoneNight => 'Noc';

  @override
  String get chargePrice => 'Cena';

  @override
  String chargePriceInvalid(int digits) {
    return 'Podaj cenę z maksymalnie $digits miejscami po przecinku';
  }

  @override
  String get chargeValidFrom => 'Cena obowiązuje od';

  @override
  String get chargeAllYear => 'Cały rok';

  @override
  String get chargeSeasonHelper =>
      'Wyłącz, aby naliczać tylko w niektórych miesiącach, np. ogrzewanie.';

  @override
  String get chargeMonthsRequired => 'Wybierz co najmniej jeden miesiąc';

  @override
  String get chargeAreaMissing =>
      'Ustaw powierzchnię w ustawieniach mieszkania, aby można było policzyć tę opłatę.';

  @override
  String get chargeCapacity => 'Roczna moc';

  @override
  String get chargeCapacityHelper =>
      'Zwykle Twoje zużycie z ostatniego roku gazowego (od października do września). Znajdziesz je na rachunku za dystrybucję gazu lub na koncie online operatora. Co miesiąc: moc ÷ 12 × cena.';

  @override
  String get chargeCapacityInvalid => 'Podaj m³ rocznie, na przykład 1200';

  @override
  String get chargeRates => 'Historia cen';

  @override
  String get chargeRateAdd => 'Nowa cena';

  @override
  String chargeRateSince(String date) {
    return 'od $date';
  }

  @override
  String get chargeRateCurrent => 'obecna';

  @override
  String get chargeRateUpcoming => 'przyszła';

  @override
  String get chargeRateDeleteTitle => 'Usunąć tę cenę?';

  @override
  String chargeDeleteTitle(String charge) {
    return 'Usunąć „$charge”?';
  }

  @override
  String get chargeDeleteBody => 'Zamknięte miesiące zachowają swoje kwoty.';

  @override
  String get chargePresetRent => 'Czynsz';

  @override
  String get chargePresetHeating => 'Ogrzewanie';

  @override
  String get chargePresetMaintenance => 'Opłaty administracyjne';

  @override
  String get chargePresetGasDistribution => 'Dystrybucja gazu';

  @override
  String get chargePresetGarbage => 'Odpady';

  @override
  String get chargePresetInternet => 'Internet';

  @override
  String get unitMonth => 'miesiąc';

  @override
  String get unitPerson => 'osoba';

  @override
  String get statementStatusDraft => 'Szkic';

  @override
  String get statementStatusClosed => 'Zamknięty';

  @override
  String get statementStatusPaid => 'Zapłacony';

  @override
  String get statementTotal => 'Razem';

  @override
  String get statementEstimate => 'Szacunkowa suma';

  @override
  String statementLinesMissing(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pozycji wymaga jeszcze danych',
      many: '$count pozycji wymaga jeszcze danych',
      few: '$count pozycje wymagają jeszcze danych',
      one: '$count pozycja wymaga jeszcze danych',
    );
    return '$_temp0';
  }

  @override
  String statementClosedOn(String date) {
    return 'Zamknięty $date';
  }

  @override
  String get statementMissingReading => 'Brak odczytu w tym miesiącu';

  @override
  String get statementMissingArea => 'Nie ustawiono powierzchni mieszkania';

  @override
  String get statementMissingCapacity => 'Nie ustawiono rocznej mocy';

  @override
  String get statementEnterReading => 'Wpisz';

  @override
  String get statementSetArea => 'Ustaw powierzchnię';

  @override
  String get statementSetCapacity => 'Ustaw';

  @override
  String get statementNoCharges => 'Na razie nic do rozliczenia';

  @override
  String get statementNoChargesBody =>
      'Dodaj taryfy, aby zobaczyć rachunek za miesiąc.';

  @override
  String get statementAdjustHint =>
      'Dotknij pozycji, aby ją skorygować, na przykład po przeliczeniu lub przy rabacie.';

  @override
  String statementAdjustment(String amount) {
    return 'Korekta $amount';
  }

  @override
  String statementAdjustTitle(String line) {
    return 'Korekta: „$line”';
  }

  @override
  String get statementAdjustAmount => 'Kwota do dodania';

  @override
  String get statementAdjustAmountHelper =>
      'Użyj minusa dla rabatu lub zwrotu. Puste pole usuwa korektę.';

  @override
  String get statementAdjustComment => 'Komentarz';

  @override
  String get statementAmountInvalid =>
      'Podaj kwotę z maksymalnie 2 miejscami po przecinku';

  @override
  String get statementClose => 'Zamknij miesiąc';

  @override
  String statementCloseTitle(String period) {
    return 'Zamknąć $period?';
  }

  @override
  String get statementCloseBody =>
      'Rachunek zostanie zamrożony: późniejsze zmiany odczytów i taryf go nie zmienią. Możesz go ponownie otworzyć.';

  @override
  String get statementCloseBlocked =>
      'Uzupełnij brakujące pozycje, aby zamknąć miesiąc.';

  @override
  String get statementReopen => 'Otwórz ponownie';

  @override
  String get statementMarkUnpaid => 'Wyczyść płatności';

  @override
  String get statementPaidDate => 'Zapłacono';

  @override
  String get statementPaidAmount => 'Zapłacona kwota';

  @override
  String get reportTitle => 'Raport';

  @override
  String reportRangeMonths(int months) {
    return '$months mies.';
  }

  @override
  String get reportRangeAll => 'Wszystko';

  @override
  String get reportTotal => 'Wydano';

  @override
  String get reportAverage => 'Miesięcznie';

  @override
  String get reportMax => 'Najwięcej';

  @override
  String get reportByMonth => 'Według miesięcy';

  @override
  String reportAverageLine(String amount) {
    return 'Linia przerywana: średni miesiąc, $amount';
  }

  @override
  String get reportShares => 'Według usług';

  @override
  String get reportData => 'Kompletność danych';

  @override
  String get reportDataComplete => 'Komplet';

  @override
  String get reportDataPartial => 'Szacunek';

  @override
  String get reportDataEmpty => 'Brak rachunku';

  @override
  String get reportUsage => 'Zużycie według liczników';

  @override
  String get reportEmpty => 'W tym okresie nie ma jeszcze rachunków';

  @override
  String get monthOpenBill => 'Otwórz rachunek';

  @override
  String get monthPrevious => 'Poprzedni miesiąc';

  @override
  String get monthNext => 'Następny miesiąc';

  @override
  String get monthReadingsDue => 'Odczyty do wpisania';

  @override
  String get billChangeTitle => 'W porównaniu z poprzednim miesiącem';

  @override
  String get billChangeNone => 'Bez zmian';

  @override
  String get billChangeUsage => 'Zużycie';

  @override
  String get billChangeTariff => 'Taryfy';

  @override
  String get billChangeFixed => 'Stałe opłaty';

  @override
  String get billChangeAdded => 'Nowe opłaty';

  @override
  String get billChangeRemoved => 'Opłaty, które zniknęły';

  @override
  String get billChangeAdjustments => 'Korekty';

  @override
  String get billChangeIncomplete =>
      'Pozycje, w których w którymkolwiek z miesięcy brakuje danych, są pomijane.';

  @override
  String get monthRoundDone => 'Wszystkie odczyty wpisane';

  @override
  String monthRoundProgress(int done, int total) {
    return '$done z $total';
  }

  @override
  String monthRoundNext(String meter) {
    return 'Zeskanuj: $meter';
  }

  @override
  String monthChangePercent(String value) {
    return '$value %';
  }

  @override
  String get monthChangeHint =>
      'Dzienne zużycie w porównaniu z poprzednim odczytem';

  @override
  String get monthSubmitSent => 'Wysłano';

  @override
  String monthSubmitDue(String date) {
    return 'Wyślij do $date';
  }

  @override
  String monthSubmitLater(String date) {
    return 'Wyślij od $date';
  }

  @override
  String get remindersTitle => 'Przypomnienia';

  @override
  String get remindersSubtitle => 'Odczyty liczników i płatności';

  @override
  String get reminderReadings => 'Odczytaj liczniki';

  @override
  String get reminderReadingsBody =>
      'W wybranym dniu oraz ostatniego dnia miesiąca, jeśli odczytu jeszcze brakuje.';

  @override
  String get reminderPayment => 'Zapłać rachunek';

  @override
  String get reminderPaymentBody =>
      'Dwa dni przed terminem, w dniu terminu i raz dzień po, jeśli rachunek nie jest opłacony w całości.';

  @override
  String get reminderDay => 'Dzień miesiąca';

  @override
  String get reminderDueDay => 'Termin płatności w następnym miesiącu';

  @override
  String get reminderTime => 'Godzina';

  @override
  String get remindersQuietHours =>
      'Bez powiadomień od 22:00 do 8:00 i najwyżej jedno dziennie.';

  @override
  String get remindersPermissionDenied =>
      'Powiadomienia dla PayRent są wyłączone. Włącz je w ustawieniach Androida.';

  @override
  String get notificationChannelReadings => 'Odczyty liczników';

  @override
  String get notificationChannelPayments => 'Płatności';

  @override
  String get notifyReadingsDueTitle => 'Czas odczytać liczniki';

  @override
  String notifyReadingsDueBody(String month, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count licznika',
      many: '$count liczników',
      few: '$count liczniki',
      one: '$count licznik',
    );
    return '$month: $_temp0 do odczytu';
  }

  @override
  String notifyReadingMissingTitle(String meter) {
    return 'Brakuje odczytu: $meter';
  }

  @override
  String notifyReadingsMissingTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Brakuje jeszcze $count odczytu',
      many: 'Brakuje jeszcze $count odczytów',
      few: 'Brakuje jeszcze $count odczytów',
      one: 'Brakuje jeszcze $count odczytu',
    );
    return '$_temp0';
  }

  @override
  String get notifyReadingsMissingBody => 'Wpisz je, aby zamknąć miesiąc.';

  @override
  String notifyPaymentTitle(String month, String amount) {
    return 'Rachunek za $month: $amount';
  }

  @override
  String notifyPaymentDueOn(String date) {
    return 'Termin: $date';
  }

  @override
  String get notifyPaymentDueToday => 'Termin dziś';

  @override
  String notifyOverdueTitle(String month) {
    return 'Rachunek za $month jest po terminie';
  }

  @override
  String notifyOverdueBody(String amount, String date) {
    return '$amount miało być zapłacone do $date';
  }

  @override
  String notifyAlso(String text) {
    return 'Także: $text';
  }

  @override
  String get notifyActionScan => 'Skanuj';

  @override
  String get notifyActionPay => 'Oznacz jako zapłacone';

  @override
  String get notifyActionSnooze => 'Przypomnij jutro';

  @override
  String get statementStatusUnpaid => 'Niezapłacony';

  @override
  String get statementStatusUnderpaid => 'Zapłacony częściowo';

  @override
  String get statementStatusOverpaid => 'Nadpłacony';

  @override
  String statementPaidOf(String paid, String total) {
    return 'Zapłacono $paid z $total';
  }

  @override
  String statementLeftToPay(String amount) {
    return 'Do zapłaty $amount';
  }

  @override
  String statementOverpaidBy(String amount) {
    return 'Nadpłata $amount';
  }

  @override
  String statementLastPayment(String date) {
    return 'Ostatnia płatność $date';
  }

  @override
  String get statementAddPayment => 'Dodaj płatność';

  @override
  String get billsSummaryTitle => 'Zamknięte rachunki';

  @override
  String billsSummaryAttention(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count rachunku czeka na zapłatę',
      many: '$count rachunków czeka na zapłatę',
      few: '$count rachunki czekają na zapłatę',
      one: '$count rachunek czeka na zapłatę',
      zero: 'Wszystko zapłacone',
    );
    return '$_temp0';
  }

  @override
  String get exportTitle => 'Wyślij rachunek';

  @override
  String get exportFormatPdf => 'PDF';

  @override
  String get exportFormatImage => 'Obraz';

  @override
  String get exportFormatText => 'Tekst';

  @override
  String get exportTextHint =>
      'Gotowa wiadomość na Telegram, Viber lub WhatsApp. To, co pominiesz, zostanie zapamiętane dla tego mieszkania.';

  @override
  String get exportTextReadings => 'Wartości liczników (poprzedni → obecny)';

  @override
  String get exportCopy => 'Kopiuj';

  @override
  String get exportCopied => 'Wiadomość skopiowana';

  @override
  String get messageSignature => 'Obliczono w PayRent';

  @override
  String get exportLanguage => 'Język dokumentu';

  @override
  String get exportPhotos => 'Zdjęcia liczników';

  @override
  String exportPhotosCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count zdjęcia',
      many: '$count zdjęć',
      few: '$count zdjęcia',
      one: '$count zdjęcie',
      zero: 'Brak zdjęć w tym miesiącu',
    );
    return '$_temp0';
  }

  @override
  String get exportPdfHint =>
      'PDF zawiera to samo, a zdjęcia w pełnym rozmiarze są na osobnych stronach.';

  @override
  String get exportImageHint =>
      'Zwarty obraz do komunikatorów, z miniaturami zdjęć.';

  @override
  String get exportShare => 'Udostępnij';

  @override
  String get exportFailed => 'Nie udało się utworzyć pliku. Spróbuj ponownie.';

  @override
  String get docSubtitle => 'Rachunek za media';

  @override
  String get docCharges => 'Opłaty';

  @override
  String get docService => 'Usługa';

  @override
  String get docCalculation => 'Obliczenie';

  @override
  String get docAmount => 'Kwota';

  @override
  String get docReadings => 'Odczyty liczników';

  @override
  String get docMeter => 'Licznik';

  @override
  String get docPrevious => 'Poprzedni';

  @override
  String get docCurrent => 'Obecny';

  @override
  String get docUsage => 'Zużycie';

  @override
  String get docDay => 'dzień';

  @override
  String get docNight => 'noc';

  @override
  String docPhotoTaken(String date) {
    return 'Zrobiono $date';
  }

  @override
  String get docDraft => 'Wstępnie: miesiąc nie jest jeszcze zamknięty.';

  @override
  String docMadeWith(String date) {
    return 'Wygenerowano w PayRent $date';
  }

  @override
  String docPage(int page, int pages) {
    return 'Strona $page z $pages';
  }

  @override
  String get backupTitle => 'Kopia zapasowa';

  @override
  String get backupSubtitle => 'Zapisz lub przywróć wszystkie dane';

  @override
  String get backupCreateTitle => 'Utwórz kopię zapasową';

  @override
  String get backupCreateBody =>
      'Jeden plik zip ze wszystkim: mieszkaniami, licznikami, odczytami, zdjęciami, taryfami, rachunkami i przypomnieniami. Trzymaj go na Dysku Google, w zapisanych wiadomościach Telegrama lub w poczcie.';

  @override
  String get backupCreate => 'Utwórz i udostępnij';

  @override
  String get backupRestoreTitle => 'Przywróć z kopii zapasowej';

  @override
  String get backupRestoreBody =>
      'Wszystko na tym telefonie zostanie zastąpione danymi z pliku.';

  @override
  String get backupRestore => 'Wybierz plik';

  @override
  String backupConfirmTitle(String date) {
    return 'Przywrócić kopię z dnia $date?';
  }

  @override
  String backupConfirmBody(String contents) {
    return 'Zawiera: $contents. Wszystko, co jest teraz na tym telefonie, zostanie zastąpione.';
  }

  @override
  String backupCountProperties(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count mieszkania',
      many: '$count mieszkań',
      few: '$count mieszkania',
      one: '$count mieszkanie',
    );
    return '$_temp0';
  }

  @override
  String backupCountReadings(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count odczytu',
      many: '$count odczytów',
      few: '$count odczyty',
      one: '$count odczyt',
    );
    return '$_temp0';
  }

  @override
  String backupCountPhotos(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count zdjęcia',
      many: '$count zdjęć',
      few: '$count zdjęcia',
      one: '$count zdjęcie',
    );
    return '$_temp0';
  }

  @override
  String get backupRestoreAction => 'Przywróć';

  @override
  String get backupRestored => 'Dane przywrócone';

  @override
  String get backupErrorNotABackup =>
      'Ten plik nie jest kopią zapasową PayRent.';

  @override
  String get backupErrorTooNew =>
      'Ta kopia została utworzona w nowszej wersji PayRent. Najpierw zaktualizuj aplikację.';

  @override
  String get backupErrorDamaged =>
      'Kopia jest uszkodzona i nie można jej przywrócić. Twoje dane nie zostały zmienione.';

  @override
  String get backupFailed => 'Coś poszło nie tak. Spróbuj ponownie.';

  @override
  String get scanHint =>
      'Dopasuj cyfry do ramki. Przeciągnij ją, pociągnij za róg lub obróć, aby pasowała do licznika.';

  @override
  String get scanCameraFailed =>
      'Nie można otworzyć aparatu. Sprawdź uprawnienie w ustawieniach systemu.';

  @override
  String get scanTorch => 'Latarka';

  @override
  String get scanMeter => 'Zeskanuj licznik';

  @override
  String get scanMeterDay => 'Zeskanuj odczyt dzienny';

  @override
  String get scanMeterNight => 'Zeskanuj odczyt nocny';

  @override
  String get scanRecognizing => 'Odczytuję cyfry…';

  @override
  String get scanNothingFound =>
      'Nie udało się odczytać cyfr. Wpisz odczyt ręcznie.';

  @override
  String get scanRecognized => 'Rozpoznano:';

  @override
  String get scanRotate => 'Obróć ramkę';

  @override
  String get scanTypeFraction =>
      'Czerwone cyfry nie zostały odczytane. Wpisz cyfry po przecinku.';

  @override
  String notifySubmitTitle(String supplier) {
    return 'Wyślij odczyty do: $supplier';
  }

  @override
  String notifySubmitManyTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Wyślij $count odczytu do dostawców',
      many: 'Wyślij $count odczytów do dostawców',
      few: 'Wyślij $count odczyty do dostawców',
      one: 'Wyślij $count odczyt do dostawców',
    );
    return '$_temp0';
  }

  @override
  String notifySubmitLastDayTitle(String supplier) {
    return 'Ostatni dzień na wysłanie odczytów do: $supplier';
  }

  @override
  String notifySubmitLastDayManyTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Ostatni dzień na wysłanie $count odczytu',
      many: 'Ostatni dzień na wysłanie $count odczytów',
      few: 'Ostatni dzień na wysłanie $count odczytów',
      one: 'Ostatni dzień na wysłanie $count odczytu',
    );
    return '$_temp0';
  }

  @override
  String notifySubmitBody(String date) {
    return 'Przyjmowane do $date. Dotknij, aby wysłać.';
  }

  @override
  String get notifySubmitLastDayBody =>
      'Odczyty wysłane później mogą zostać rozliczone według średniego zużycia.';

  @override
  String supplierDayOfMonth(int day) {
    return 'dzień $day';
  }

  @override
  String supplierDayFromEnd(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count. dzień od końca',
      two: 'przedostatni dzień',
      one: 'ostatni dzień',
    );
    return '$_temp0';
  }

  @override
  String supplierWindowSameMonth(String from, String to) {
    return 'Przyjmowane od $from do $to';
  }

  @override
  String supplierWindowNextMonth(String from, String to) {
    return 'Przyjmowane od $from miesiąca do $to następnego';
  }

  @override
  String supplierDayFromEndOption(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count. dzień od końca',
      two: 'Przedostatni dzień',
      one: 'Ostatni dzień',
    );
    return '$_temp0';
  }

  @override
  String get channelApp => 'Aplikacja';

  @override
  String get channelWebForm => 'Formularz internetowy';

  @override
  String get channelCabinet => 'Panel klienta';

  @override
  String get channelPhone => 'Telefon';

  @override
  String get channelLink => 'Link';

  @override
  String get supplierRemove => 'Usuń dostawcę';

  @override
  String get supplierIntro =>
      'Wybierz, kto przyjmuje odczyty z tego licznika. Aplikacja przypomni, kiedy je przyjmuje, i otworzy jego bota lub formularz ze skopiowanym numerem konta.';

  @override
  String get supplierName => 'Dostawca';

  @override
  String get supplierOther => 'Inny…';

  @override
  String get supplierOtherName => 'Nazwa dostawcy';

  @override
  String get supplierOtherNameRequired => 'Podaj nazwę dostawcy';

  @override
  String get supplierAccount => 'Numer konta';

  @override
  String get supplierAccountHelper => 'Jak na rachunku. Opcjonalnie';

  @override
  String supplierAccountDigits(int count) {
    return '$count cyfr, jak na rachunku. Opcjonalnie';
  }

  @override
  String get supplierLink => 'Twój link lub telefon';

  @override
  String get supplierLinkHelper =>
      'Bot, formularz lub numer telefonu z rachunku. Opcjonalnie';

  @override
  String get supplierLinkHelperKnown =>
      'Dodawane do własnych kanałów dostawcy, jeśli brakuje Twojego. Opcjonalnie';

  @override
  String get supplierLinkInvalid =>
      'Podaj link, na przykład t.me/bot, lub numer telefonu';

  @override
  String get supplierWindow => 'Kiedy przyjmowane są odczyty';

  @override
  String get supplierWindowFrom => 'Od';

  @override
  String get supplierWindowTo => 'Do';

  @override
  String get supplierDirectoryNote =>
      'Kanały dostawców sprawdzono 30 listopada 2026 i mogą się zmienić. Jeśli któryś przestanie działać, dodaj własny link powyżej.';

  @override
  String supplierCopied(String text) {
    return 'Skopiowano: $text';
  }

  @override
  String get supplierOpenFailed =>
      'Nie udało się otworzyć. Czy aplikacja jest zainstalowana?';

  @override
  String get supplierCopy => 'Kopiuj';

  @override
  String supplierSubmitTitle(String supplier) {
    return 'Wyślij do: $supplier';
  }

  @override
  String get supplierSubmitHint =>
      'Wybierz kanał: skopiujemy numer konta i go otworzymy. Wklej go tam, a potem wyślij odczyt.';

  @override
  String get supplierSubmitHintNoAccount =>
      'Wybierz kanał: skopiujemy odczyt i go otworzymy. Wklej go tam i wyślij.';

  @override
  String get supplierNoChannels =>
      'Ten dostawca nie ma jeszcze kanałów. Dodaj link lub telefon w jego ustawieniach.';

  @override
  String get supplierMarkTitle => 'Oznacz jako wysłane';

  @override
  String get supplierMarkHint =>
      'Zachowaj dowód na wypadek sporu: numer zgłoszenia lub zrzut ekranu odpowiedzi.';

  @override
  String get supplierMarkChannel => 'Wysłano przez';

  @override
  String get supplierMarkChannelNone => 'Nie podano';

  @override
  String get supplierMarkConfirmation => 'Numer zgłoszenia lub odpowiedź';

  @override
  String get supplierMarkScreenshotAdded => 'Zrzut ekranu dołączony';

  @override
  String get supplierMarkScreenshot => 'Dołącz zrzut ekranu';

  @override
  String get supplierMarkSave => 'Oznacz jako wysłane';

  @override
  String get supplierSetUpTitle => 'Wysyłaj odczyty dostawcy';

  @override
  String get supplierSetUpBody =>
      'Dodaj dostawcę i numer konta, aby dostać przypomnienie, gdy przyjmuje odczyty, i wysłać je jednym dotknięciem.';

  @override
  String get supplierSetUp => 'Skonfiguruj';

  @override
  String get supplierSentQuestion => 'Wysłano? Oznacz, aby zachować dowód.';

  @override
  String get supplierMark => 'Oznacz jako wysłane';

  @override
  String get supplierUnmarkTitle => 'Usunąć oznaczenie wysłania?';

  @override
  String get supplierUnmark => 'Usuń oznaczenie';

  @override
  String get supplierStatusNoReading => 'Najpierw zrób odczyt';

  @override
  String supplierStatusDue(String date) {
    return 'Nie wysłano. Przyjmowane teraz, do $date';
  }

  @override
  String supplierStatusNotSent(String date) {
    return 'Nie wysłano. Następne okno otwiera się $date';
  }

  @override
  String supplierStatusSent(String date) {
    return 'Wysłano $date';
  }

  @override
  String supplierAccountShort(String account) {
    return 'Konto $account';
  }

  @override
  String get supplierEdit => 'Ustawienia dostawcy';

  @override
  String get supplierSend => 'Wyślij';

  @override
  String get supplierSendAgain => 'Wyślij ponownie';

  @override
  String get supplierScreenshot => 'Zrzut ekranu';

  @override
  String get reminderSubmission => 'Wysyłanie do dostawców';

  @override
  String get reminderSubmissionBody =>
      'Kiedy dostawca licznika zaczyna i przestaje przyjmować odczyty';

  @override
  String get welcomeTagline =>
      'Odczyty liczników, rachunki i czynsz w jednym miejscu. Zrób zdjęcie licznika, a miesiąc policzy się sam.';

  @override
  String get samplesConsentTitle => 'Pomóc ulepszyć rozpoznawanie?';

  @override
  String get samplesConsentBody =>
      'PayRent może zachować zdjęcie cyfr z każdego skanu razem z zapisaną przez Ciebie wartością i wysyłać je deweloperowi przez Wi-Fi, aby ulepszać rozpoznawanie. Wysyłane są tylko cyfry: bez adresu, numeru licznika i niczego innego o Tobie. Wysyłanie możesz wyłączyć, a próbki usunąć w kopii zapasowej.';

  @override
  String get samplesConsentDecline => 'Nie, dziękuję';

  @override
  String get samplesConsentAccept => 'Zezwól';

  @override
  String get csvTitle => 'Arkusz kalkulacyjny';

  @override
  String get csvBody =>
      'Odczyty, rachunki i płatności tego mieszkania jako tabele CSV dla Excela lub Arkuszy Google.';

  @override
  String get csvExport => 'Eksportuj CSV';

  @override
  String get samplesTitle => 'Próbki rozpoznawania';

  @override
  String get samplesBody =>
      'Zdjęcia cyfr licznika wraz z wartościami, które zostały przez Ciebie potwierdzone. Zostają na tym telefonie, dopóki ich nie udostępnisz lub nie włączysz wysyłania, aby pomóc ulepszać rozpoznawanie.';

  @override
  String get samplesKeep => 'Zachowuj zeskanowane cyfry';

  @override
  String get samplesUploadBody =>
      'Tylko przez Wi-Fi. Wyłączenie tej opcji lub usunięcie próbek usuwa też te już wysłane.';

  @override
  String get samplesUpload => 'Wysyłaj próbki automatycznie';

  @override
  String samplesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count próbki',
      many: '$count próbek',
      few: '$count próbki',
      one: '$count próbka',
      zero: 'Brak próbek',
    );
    return '$_temp0';
  }

  @override
  String get samplesShare => 'Udostępnij próbki';

  @override
  String get samplesDelete => 'Usuń próbki';

  @override
  String get samplesDeleted => 'Próbki usunięte';

  @override
  String chargeFromCatalog(String source, String date) {
    return 'Z katalogu: $source, od $date. Zmień, jeśli Twoja cena jest inna.';
  }

  @override
  String chargeCatalogUpdate(String price, String date) {
    return 'W katalogu jest nowa cena: $price od $date.';
  }

  @override
  String get chargeCatalogApply => 'Zastosuj';

  @override
  String get catalogUpdatesTitle => 'Nowe ceny w katalogu';

  @override
  String catalogUpdatesBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count opłaty ma nowsze opublikowane ceny.',
      many: '$count opłat ma nowsze opublikowane ceny.',
      few: '$count opłaty mają nowsze opublikowane ceny.',
      one: '$count opłata ma nowszą opublikowaną cenę.',
    );
    return '$_temp0';
  }

  @override
  String catalogUpdateLine(String title, String price, String date) {
    return '$title: $price od $date';
  }

  @override
  String get catalogUpdatesApply => 'Zaktualizuj';

  @override
  String get catalogUpdatesDismiss => 'Nie teraz';

  @override
  String catalogChargesAdded(int count, String price) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count taryfy dodanej z katalogu',
      many: '$count taryf dodanych z katalogu',
      few: '$count taryfy dodane z katalogu',
      one: 'Taryfa dodana z katalogu: $price',
    );
    return '$_temp0';
  }

  @override
  String get propertyFindAddress => 'Znajdź na mapie';

  @override
  String get propertyRegion => 'Region';

  @override
  String get propertyRegionHelper =>
      'Pomaga podpowiedzieć Twoich dostawców i taryfy. Opcjonalnie';

  @override
  String get propertyRegionNone => 'Nie ustawiono';

  @override
  String get propertyCurrency => 'Waluta';

  @override
  String get propertyCurrencyHelper =>
      'Wybierasz ją raz: kwoty nie są później przeliczane.';

  @override
  String get propertyCurrencyFixed =>
      'Nie można jej zmienić po utworzeniu mieszkania, bo kwoty nie są przeliczane.';

  @override
  String get addressMapTitle => 'Twój dom na mapie';

  @override
  String get addressMapHint =>
      'Przesuń mapę tak, aby pinezka wskazywała Twój budynek.';

  @override
  String get addressMapMyLocation => 'Moja lokalizacja';

  @override
  String get addressMapConfirm => 'Użyj tego miejsca';

  @override
  String get addressFound =>
      'Adres uzupełniony. Dodaj numer mieszkania, jeśli jest.';

  @override
  String get addressRegionOnly =>
      'Znaleziono tu tylko region. Wpisz ulicę i numer domu.';

  @override
  String get addressNotFound =>
      'Nie udało się znaleźć adresu. Sprawdź internet lub wpisz go ręcznie.';

  @override
  String get locateServiceOff =>
      'Lokalizacja jest wyłączona. Włącz ją lub przesuń mapę ręcznie.';

  @override
  String get locateDenied =>
      'Brak dostępu do lokalizacji. Nadal możesz przesunąć mapę ręcznie.';

  @override
  String get locateDeniedForever =>
      'Dostęp do lokalizacji dla PayRent jest wyłączony. Zezwól w ustawieniach lub przesuń mapę ręcznie.';

  @override
  String get locateUnavailable =>
      'Nie udało się ustalić Twojej pozycji. Przesuń mapę ręcznie.';

  @override
  String get locateOpenSettings => 'Ustawienia';

  @override
  String supplierServesProperty(String regions) {
    return 'Obsługuje Twój adres · $regions';
  }

  @override
  String get supplierAreaHint =>
      'Ustaw region w danych mieszkania, aby najpierw zobaczyć swoich dostawców.';

  @override
  String get scanShoot => 'Zrób zdjęcie';

  @override
  String get scanTypeInstead => 'Wpisz ręcznie';

  @override
  String scanLastReading(String value, String date) {
    return 'Ostatni $value · $date';
  }

  @override
  String get scanShort => 'Skanuj';

  @override
  String get scanRetake => 'Zrób ponownie';

  @override
  String get scanRecognizedFix => 'Rozpoznano · dotknij cyfry, aby poprawić';

  @override
  String get scanRecognizedEdited => 'Rozpoznano i poprawiono';

  @override
  String get readingConfirmTitle => 'Potwierdź odczyt';

  @override
  String get readingConfirm => 'Potwierdź';

  @override
  String get readingFactPrevious => 'Poprzedni';

  @override
  String get readingFactUsage => 'Zużycie';

  @override
  String get readingFactCost => 'Koszt';

  @override
  String readingFactAverage(String value) {
    return 'Średnia z 6 mies. $value';
  }

  @override
  String get readingFactNoTariff => 'brak taryfy';

  @override
  String readingPricePerUnit(String price, String unit) {
    return '$price / $unit';
  }

  @override
  String get scanLiveSearching => 'Szukam cyfr…';

  @override
  String get scanLiveReading => 'Odczytuję zdjęcie…';

  @override
  String get scanLiveFailed => 'Rozpoznawanie nie działa. Wpisz odczyt';

  @override
  String get scanLiveSure => 'Odczytano. Zrób zdjęcie';

  @override
  String get scanLivePartial => 'Czerwone cyfry wpiszesz ręcznie';

  @override
  String get scanLiveUnsure => 'Jeszcze nie mam pewności. Trzymaj nieruchomo';

  @override
  String get scanPhotoHint =>
      'Przesuń ramkę na cyfry. Przeciągaj zdjęcie jednym palcem, powiększaj dwoma.';

  @override
  String get scanUsePhoto => 'Użyj tego zdjęcia';

  @override
  String get scanBackToCamera => 'Wróć do aparatu';

  @override
  String get scanPhotoFailed => 'Nie można otworzyć tego zdjęcia';

  @override
  String get meterInitialPhoto => 'Zdjęcie odczytu początkowego';

  @override
  String get meterInitialPhotoScan => 'Odczytaj ze zdjęcia';

  @override
  String get meterInitialPhotoHint =>
      'Masz zdjęcie licznika z dnia wprowadzenia się? Dotknij ikony skanowania, a potem wybierz je z galerii: odczyt i jego data zostaną uzupełnione.';

  @override
  String get meterInitialPhotoPick =>
      'Nie mam pewności co do tych cyfr. Wybierz wartość poniżej lub wpisz ją.';

  @override
  String get readingDateFromPhoto => 'Data ze zdjęcia';

  @override
  String scanLiveBelowPrevious(String previous) {
    return 'Mniej niż poprzedni odczyt $previous. Literówka w nim?';
  }

  @override
  String readingOcrBelowPrevious(String value, String previous) {
    return 'Odczytano $value: mniej niż poprzedni odczyt $previous. Czy poprzedni to literówka?';
  }

  @override
  String get readingOcrUseAnyway => 'Użyj mimo to';

  @override
  String get readingEditPrevious => 'Popraw poprzedni';

  @override
  String get designTitle => 'Wygląd';

  @override
  String get designClassic => 'Klasyczny';

  @override
  String get designNew => 'Nowy';

  @override
  String get designSubtitle => 'Jak wygląda aplikacja';

  @override
  String designTestDay(int day, int total) {
    return 'Test wyglądu: dzień $day z $total';
  }

  @override
  String get designTestManual => 'Twój wybór obowiązuje do końca tego okresu';

  @override
  String get usageStats => 'Pomóż porównać wyglądy';

  @override
  String get usageStatsSubtitle =>
      'Anonimowe liczby i czasy, bez Twoich danych';

  @override
  String get usageStatsNeedsCrashReports =>
      'Działa razem z raportami o awariach';

  @override
  String get designConsentTitle => 'Pomóż wybrać wygląd';

  @override
  String get designConsentBody =>
      'Przez kilka najbliższych tygodni wypróbujesz oba wyglądy PayRent, jeden po drugim, a potem zostaniesz przy tym, który lubisz.\n\nJeśli się zgodzisz, aplikacja wyśle anonimowe liczby: który wygląd jest włączony, ile trwa wpisanie odczytu, jak często otwierasz i udostępniasz rachunki oraz Twoje oceny. Nigdy odczyty, kwoty, zdjęcia ani adresy. Możesz to wyłączyć w Więcej.';

  @override
  String get designConsentAgree => 'Pomagam';

  @override
  String get designConsentDecline => 'Nie, dziękuję';

  @override
  String get designRatingTitleClassic => 'Jak oceniasz wygląd klasyczny?';

  @override
  String get designRatingTitleNew => 'Jak oceniasz nowy wygląd?';

  @override
  String get designRatingBody =>
      'Twoja ocena za okres, który właśnie się skończył, od 1 do 5.';

  @override
  String designRatingStar(int score) {
    return '$score z 5';
  }

  @override
  String get designRatingSkip => 'Pomiń';

  @override
  String get designRatingSend => 'Wyślij';

  @override
  String get designNextClassic =>
      'Teraz wygląd klasyczny. Możesz go zmienić w Więcej.';

  @override
  String get designNextNew => 'Teraz nowy wygląd. Możesz go zmienić w Więcej.';

  @override
  String get designChoiceTitle => 'Który wygląd zostawiasz?';

  @override
  String get designChoiceBody =>
      'Oba zostały wypróbowane. Możesz to zmienić później w Więcej.';

  @override
  String monthDaysToSubmit(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'dni na wysłanie',
      one: 'dzień na wysłanie',
      zero: 'Wyślij dzisiaj',
    );
    return '$_temp0';
  }

  @override
  String monthDaysLeftLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dni do terminu odczytów',
      one: '1 dzień do terminu odczytów',
      zero: 'Odczyty trzeba wpisać dzisiaj',
    );
    return '$_temp0';
  }

  @override
  String monthReadCount(int done, int total) {
    return 'Odczytano $done z $total';
  }

  @override
  String monthMeterUnread(String month) {
    return 'Nie odczytano: $month';
  }

  @override
  String get monthScanShort => 'Skanuj';

  @override
  String get monthTakeReading => 'Zrób odczyt';

  @override
  String get monthEnterManually => 'Wpisz ręcznie';

  @override
  String get monthEditReading => 'Zmień';

  @override
  String get monthPreviousReading => 'Poprzedni odczyt';

  @override
  String get billStubPaid => 'Odcinek · zapłacony';

  @override
  String billStubLeft(String amount) {
    return 'zostało $amount';
  }

  @override
  String get billStubSettled => 'zapłacono w całości';

  @override
  String get billTearHint =>
      'Pociągnij odcinek w dół: pokwitowanie się oderwie i otworzy Udostępnianie. Odcinek z płatnością zostanie w historii.';

  @override
  String get billTearOff => 'Oderwij i wyślij';

  @override
  String get billDraftStamp => 'Szkic';

  @override
  String billsMonthCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count miesiąca',
      many: '$count miesięcy',
      few: '$count miesiące',
      one: '1 miesiąc',
    );
    return '$_temp0';
  }

  @override
  String get syncTitle => 'Konto i synchronizacja';

  @override
  String get syncSubtitle =>
      'Zaloguj się, aby mieć dane na wszystkich telefonach';

  @override
  String get syncSignInTitle => 'Logowanie';

  @override
  String get syncSignInBody =>
      'Odczyty, rachunki i ustawienia będą przechowywane na serwerze i pojawią się na każdym telefonie, na którym się zalogujesz. Nie ma hasła: wyślemy kod e-mailem.';

  @override
  String get syncEmailLabel => 'E-mail';

  @override
  String get syncSendCode => 'Wyślij kod';

  @override
  String syncCodeSent(String email) {
    return 'Wysłaliśmy 6-cyfrowy kod na adres $email';
  }

  @override
  String get syncCodeLabel => 'Kod';

  @override
  String get syncVerify => 'Zaloguj się';

  @override
  String get syncChangeEmail => 'Użyj innego adresu';

  @override
  String get syncGoogle => 'Zaloguj się przez Google';

  @override
  String get syncOr => 'lub';

  @override
  String get syncErrorEmail => 'Sprawdź adres e-mail.';

  @override
  String get syncErrorCode => 'Kod jest nieprawidłowy lub wygasł.';

  @override
  String get syncErrorOffline => 'Brak połączenia. Spróbuj później.';

  @override
  String get syncErrorRate => 'Za dużo prób. Poczekaj kilka minut.';

  @override
  String get syncErrorServer => 'Serwer nie odpowiada. Spróbuj później.';

  @override
  String get syncErrorGoogle =>
      'Logowanie przez Google nie zadziałało. Użyj kodu z e-maila.';

  @override
  String syncSignedInAs(String email) {
    return 'Zalogowano jako $email';
  }

  @override
  String get syncSwitch => 'Synchronizuj';

  @override
  String get syncSwitchSubtitle =>
      'Wysyłaj zmiany na serwer i pobieraj zmiany z innych telefonów.';

  @override
  String get syncNow => 'Synchronizuj teraz';

  @override
  String get syncStatusOff => 'Synchronizacja wyłączona';

  @override
  String get syncStatusRunning => 'Synchronizacja…';

  @override
  String syncStatusIdle(String when) {
    return 'Zsynchronizowano $when';
  }

  @override
  String get syncStatusNever => 'Jeszcze nie zsynchronizowano';

  @override
  String syncPending(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count zmiany czekają na wysłanie',
      many: '$count zmian czeka na wysłanie',
      few: '$count zmiany czekają na wysłanie',
      one: '$count zmiana czeka na wysłanie',
    );
    return '$_temp0';
  }

  @override
  String get syncProblemOffline =>
      'Brak połączenia. Zmiany zostaną wysłane, gdy wróci.';

  @override
  String get syncProblemSignIn => 'Sesja wygasła. Zaloguj się ponownie.';

  @override
  String get syncProblemUpgrade =>
      'Ta wersja aplikacji jest zbyt stara dla serwera. Zaktualizuj aplikację.';

  @override
  String get syncProblemServer =>
      'Serwer nie mógł przetworzyć synchronizacji. Spróbujemy ponownie.';

  @override
  String syncRejected(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Serwer odrzucił $count zmiany',
      many: 'Serwer odrzucił $count zmian',
      few: 'Serwer odrzucił $count zmiany',
      one: 'Serwer odrzucił $count zmianę',
    );
    return '$_temp0';
  }

  @override
  String get syncPhotosNote =>
      'Zdjęcia liczników na razie zostają na tym telefonie.';

  @override
  String get syncSignOut => 'Wyloguj się';

  @override
  String get syncSignOutBody =>
      'Dane zostaną na tym telefonie, ale synchronizacja zatrzyma się do ponownego zalogowania.';

  @override
  String get languageAppGroup => 'Język aplikacji';

  @override
  String get languageReceiptGroup => 'Język rachunku, który wysyłasz';

  @override
  String get languageAsInApp => 'Jak w aplikacji';

  @override
  String get languageReceiptHint =>
      'Tłumaczymy tylko nazwy usług i sumy, nigdy Twoje notatki.';

  @override
  String get languageProofreading => 'Tłumaczenie jest sprawdzane';

  @override
  String languageChangedNotice(String language) {
    return 'Zmieniono język na: $language. Możesz to zmienić w Więcej → Język.';
  }

  @override
  String get monthAnomalyHigh => 'Wyraźnie więcej niż zwykle';

  @override
  String get monthAnomalyLow => 'Wyraźnie mniej niż zwykle';

  @override
  String monthAnomalyCheck(String what) {
    return '$what. Jeśli cyfry się zgadzają, nic nie rób, jeśli nie — popraw odczyt.';
  }
}
