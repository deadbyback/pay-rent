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
  String get metersEmptyBody => 'Add the meters you pay for.';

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

  @override
  String get propertyAdd => 'Add your place';

  @override
  String get propertyTitle => 'Your place';

  @override
  String get propertyNotSet => 'Not set up yet';

  @override
  String get propertyName => 'Name';

  @override
  String get propertyNameHint => 'Home, Kyiv flat';

  @override
  String get propertyNameRequired => 'Enter a name';

  @override
  String get propertyAddress => 'Address';

  @override
  String get propertyArea => 'Area';

  @override
  String get propertyAreaHelper => 'For heating and building fees';

  @override
  String get propertyAreaNotPositive => 'Area must be more than 0';

  @override
  String get propertyAreaTooLarge => 'That looks too large. Check the number.';

  @override
  String get propertyAreaTooPrecise => 'Use at most two decimal places';

  @override
  String get propertyResidents => 'Residents';

  @override
  String propertyResidentsInvalid(int min, int max) {
    return 'From $min to $max';
  }

  @override
  String get propertyRole => 'How you use it';

  @override
  String get propertyRoleOwn => 'I live in my own place';

  @override
  String get propertyRoleTenant => 'I rent it and report bills to the landlord';

  @override
  String get propertyRoleLandlord => 'I rent it out';

  @override
  String onboardingStep(int step, int total) {
    return 'Step $step of $total';
  }

  @override
  String get onboardingPlaceTitle => 'Your place';

  @override
  String get onboardingPlaceBody =>
      'Area and residents are used to split bills that are not metered.';

  @override
  String get onboardingMetersTitle => 'Your meters';

  @override
  String get onboardingMetersBody =>
      'Tick the meters you have and enter what they show today. Serial numbers can be added later.';

  @override
  String get monthNoReadingsTitle => 'No readings yet';

  @override
  String get monthNoReadingsBody =>
      'Readings and this month\'s bill will appear here.';

  @override
  String get metersNoPlaceBody => 'Add your place first, then its meters.';

  @override
  String get meterAdd => 'Add meter';

  @override
  String get meterAddTitle => 'New meter';

  @override
  String get meterEditTitle => 'Edit meter';

  @override
  String get meterTypeColdWater => 'Cold water';

  @override
  String get meterTypeHotWater => 'Hot water';

  @override
  String get meterTypeElectricity => 'Electricity';

  @override
  String get meterTypeGas => 'Gas';

  @override
  String get meterTypeHeat => 'Heat';

  @override
  String get meterType => 'Type';

  @override
  String get meterTypeLocked =>
      'To change the type, delete the meter and add a new one';

  @override
  String get meterScheme => 'Tariff';

  @override
  String get meterSchemeSingle => 'Single';

  @override
  String get meterSchemeDayNight => 'Day/night';

  @override
  String get meterSchemeSince => 'New tariff since';

  @override
  String get meterSchemeSinceHelper => 'Earlier months keep the old tariff';

  @override
  String get meterInitialReading => 'Starting reading';

  @override
  String get meterInitialReadingDay => 'Starting reading, day';

  @override
  String get meterInitialReadingNight => 'Starting reading, night';

  @override
  String get meterReadingNow => 'Reading today';

  @override
  String get meterReadingDay => 'Day reading today';

  @override
  String get meterReadingNight => 'Night reading today';

  @override
  String get meterInstalledAt => 'Starting reading date';

  @override
  String get meterInstalledAtHelper =>
      'When the meter was installed or first read';

  @override
  String get meterSerial => 'Serial number';

  @override
  String meterSerialShort(String serial) {
    return 'No. $serial';
  }

  @override
  String get meterFace => 'Meter face';

  @override
  String get meterFaceHelper => 'Unit and number of digits';

  @override
  String get meterUnit => 'Unit';

  @override
  String get meterUnitRequired => 'Enter a unit';

  @override
  String get meterDigits => 'Whole digits';

  @override
  String get meterFractionDigits => 'Red digits';

  @override
  String meterDeleteTitle(String meter) {
    return 'Delete $meter meter?';
  }

  @override
  String get meterDeleteBody =>
      'It disappears from the list and from future bills.';

  @override
  String get readingErrorNegative => 'A reading cannot be negative';

  @override
  String readingErrorTooManyDigits(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'The meter has $count whole digits',
      one: 'The meter has 1 whole digit',
    );
    return '$_temp0';
  }

  @override
  String readingErrorTooManyFractionDigits(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'The meter has $count red digits',
      one: 'The meter has 1 red digit',
      zero: 'The meter shows whole numbers only',
    );
    return '$_temp0';
  }

  @override
  String get numberInvalid => 'Enter a number, for example 142.371';

  @override
  String get unitCubicMeters => 'm³';

  @override
  String get unitKilowattHours => 'kWh';

  @override
  String get unitGigacalories => 'Gcal';

  @override
  String get unitSquareMeters => 'm²';

  @override
  String get optional => 'Optional';

  @override
  String get save => 'Save';

  @override
  String get saveFailed => 'Could not save. Try again.';

  @override
  String get cancel => 'Cancel';

  @override
  String get delete => 'Delete';

  @override
  String get back => 'Back';

  @override
  String get next => 'Next';

  @override
  String get done => 'Done';

  @override
  String get readingSourceManual => 'Typed';

  @override
  String get readingSourceOcr => 'Scanned';

  @override
  String get readingSourceOcrEdited => 'Corrected';

  @override
  String get readingDateBeforeStart =>
      'This is before the meter\'s starting reading';

  @override
  String get readingDateInFuture => 'The date cannot be in the future';

  @override
  String get readingDateDuplicate =>
      'There is already a reading on this day. Edit it instead.';

  @override
  String readingBelowPrevious(String value) {
    return 'This is lower than the previous reading $value. Check the digits or replace the meter.';
  }

  @override
  String readingAboveNext(String value) {
    return 'This is higher than the next reading $value. Check the digits.';
  }

  @override
  String get readingDeleteTitle => 'Delete this reading?';

  @override
  String get readingDeleteBody =>
      'Consumption is recalculated from the readings around it.';

  @override
  String readingPrevious(String value, String date) {
    return 'Previous: $value on $date';
  }

  @override
  String readingUsage(String usage) {
    return 'Used: $usage';
  }

  @override
  String readingAnomaly(int factor) {
    return 'That is over $factor times your usual consumption. Check the digits before saving.';
  }

  @override
  String get readingValue => 'Reading';

  @override
  String get readingValueDay => 'Day reading';

  @override
  String get readingValueNight => 'Night reading';

  @override
  String get readingDate => 'Date';

  @override
  String get readingPhoto => 'Photo';

  @override
  String get readingPhotoTake => 'Take photo';

  @override
  String get readingPhotoPick => 'From gallery';

  @override
  String get readingPhotoRemove => 'Remove';

  @override
  String get readingNote => 'Note';

  @override
  String get readingAdd => 'Add reading';

  @override
  String get readingLatest => 'Last reading';

  @override
  String get readingLatestDay => 'Last reading, day';

  @override
  String get readingLatestNight => 'Last reading, night';

  @override
  String get meterReplace => 'Replace meter';

  @override
  String get meterUsageTitle => 'Consumption';

  @override
  String get meterHistoryTitle => 'History';

  @override
  String get meterPrevious => 'Previous meter';

  @override
  String meterStartedOn(String date) {
    return 'Started on $date';
  }

  @override
  String meterLastReadOn(String date) {
    return 'Last read on $date';
  }

  @override
  String get meterReplacedNote =>
      'This meter was replaced. Its history is kept for past bills.';

  @override
  String meterReplaceTitle(String meter) {
    return 'Replace $meter meter';
  }

  @override
  String get meterReplaceBody =>
      'The old meter keeps its history. The new one starts from its own reading, so the swap never shows negative consumption.';

  @override
  String get meterReplaceDate => 'Replacement date';

  @override
  String get meterReplaceDateTooEarly =>
      'The old meter has readings after this date';

  @override
  String get meterReplaceOld => 'Old meter';

  @override
  String get meterReplaceFinal => 'Final reading';

  @override
  String get meterReplaceFinalHelper =>
      'Optional. Counts towards this month\'s bill.';

  @override
  String get meterReplaceNew => 'New meter';
}
