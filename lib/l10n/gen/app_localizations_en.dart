// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'PayRent';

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
  String get appLockSetting => 'App lock';

  @override
  String get appLockSettingHint =>
      'Fingerprint, face or the phone’s PIN when the app opens';

  @override
  String get appLockUnavailable => 'Set up a screen lock on the phone first.';

  @override
  String get appLockReason => 'Unlock PayRent';

  @override
  String get appLockTitle => 'PayRent is locked';

  @override
  String get appLockUnlock => 'Unlock';

  @override
  String get settingsTheme => 'Theme';

  @override
  String get settingsVersion => 'Version';

  @override
  String get updateAvailableTitle => 'Update available';

  @override
  String updateAvailableBody(String version) {
    return 'Version $version is ready to install';
  }

  @override
  String get updateInstall => 'Update';

  @override
  String get updateOpenFailed => 'Couldn\'t open the download link';

  @override
  String get updateChecks => 'Check for updates';

  @override
  String get updateChecksSubtitle => 'Once a day, on the app\'s GitHub page';

  @override
  String get feedbackTitle => 'Send feedback';

  @override
  String get feedbackSubtitle => 'Report a bug or suggest an idea';

  @override
  String get feedbackIntro =>
      'Found a bug or have an idea? Write it here. If a reading wasn\'t recognized, attach a photo of the meter.';

  @override
  String get feedbackMessage => 'Your message';

  @override
  String get feedbackContact => 'How to reach you (optional)';

  @override
  String get feedbackContactHint => 'Email or Telegram';

  @override
  String get feedbackSentWith =>
      'Sent with the app version and phone model, nothing else.';

  @override
  String get feedbackShareInstead =>
      'Crash reports are off, so the share menu opens: pick email or a messenger.';

  @override
  String get feedbackShareNoDirect =>
      'This build can\'t send feedback directly, so the share menu opens: pick email or a messenger.';

  @override
  String get feedbackSend => 'Send';

  @override
  String get feedbackSent => 'Thanks! Your feedback is sent.';

  @override
  String get feedbackFailed => 'Couldn\'t send feedback. Try again later.';

  @override
  String get crashReports => 'Send crash reports';

  @override
  String get crashReportsSubtitle =>
      'Error details and the app version, without your data';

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
  String get unitCubicMetersPerYear => 'm³/yr';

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
  String readingAnomaly(int factor) {
    return 'That is over $factor times your usual consumption. Check the digits before saving.';
  }

  @override
  String get readingAnomalyLow =>
      'That is far below your usual consumption. Check the digits before saving.';

  @override
  String get readingAnomalyScanned =>
      'The scanned value is far from your usual consumption. Compare it with the drums before saving.';

  @override
  String readingMissedMonths(String months) {
    return 'No reading for $months: the usage covers that time too.';
  }

  @override
  String readingMoveToDate(String date) {
    return 'Record for $date';
  }

  @override
  String readingSupplierUntil(String date) {
    return 'The supplier takes readings until $date';
  }

  @override
  String readingSupplierWindow(String from, String to) {
    return 'The supplier takes readings $from – $to';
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

  @override
  String get tariffsTitle => 'Tariffs';

  @override
  String get tariffsSubtitle => 'Prices and regular payments';

  @override
  String get tariffsEmptyTitle => 'No charges yet';

  @override
  String get tariffsEmptyBody =>
      'Add what you pay every month: utilities by meter, rent, heating and other fees. Tap a suggestion to start.';

  @override
  String get tariffsSuggested => 'Suggested';

  @override
  String get chargeAdd => 'Add charge';

  @override
  String get chargeAddTitle => 'New charge';

  @override
  String get chargeEditTitle => 'Edit charge';

  @override
  String get chargeKind => 'How it’s calculated';

  @override
  String get chargeKindLocked =>
      'The calculation can’t be changed after saving. Delete the charge and add a new one instead.';

  @override
  String get chargeKindPerUnit => 'By meter';

  @override
  String get chargeKindPerArea => 'Per m² of area';

  @override
  String get chargeKindFixed => 'Fixed monthly amount';

  @override
  String get chargeKindPerPerson => 'Per resident';

  @override
  String get chargeKindPerCapacity => 'By annual capacity (gas distribution)';

  @override
  String get chargeTitle => 'Name';

  @override
  String get chargeTitleRequired => 'Enter a name';

  @override
  String chargeTitleDay(String meter) {
    return '$meter, day';
  }

  @override
  String chargeTitleNight(String meter) {
    return '$meter, night';
  }

  @override
  String get chargeMeter => 'Meter';

  @override
  String get chargeMeterRequired =>
      'No meters yet. Add one on the Meters tab first.';

  @override
  String get chargeZone => 'Zone';

  @override
  String get chargeZoneAny => 'Both';

  @override
  String get chargeZoneDay => 'Day';

  @override
  String get chargeZoneNight => 'Night';

  @override
  String get chargePrice => 'Price';

  @override
  String chargePriceInvalid(int digits) {
    return 'Enter a price with up to $digits decimal places';
  }

  @override
  String get chargeValidFrom => 'Price applies from';

  @override
  String get chargeAllYear => 'All year';

  @override
  String get chargeSeasonHelper =>
      'Turn off to bill only in some months, like heating.';

  @override
  String get chargeMonthsRequired => 'Pick at least one month';

  @override
  String get chargeAreaMissing =>
      'Set the area in the property settings so this charge can be calculated.';

  @override
  String get chargeCapacity => 'Annual capacity';

  @override
  String get chargeCapacityHelper =>
      'Usually your consumption over the last gas year (October to September). It is on the gas distribution bill or in the operator’s online account. Each month: capacity ÷ 12 × price.';

  @override
  String get chargeCapacityInvalid => 'Enter m³ a year, for example 1200';

  @override
  String get chargeRates => 'Price history';

  @override
  String get chargeRateAdd => 'New price';

  @override
  String chargeRateSince(String date) {
    return 'since $date';
  }

  @override
  String get chargeRateCurrent => 'current';

  @override
  String get chargeRateUpcoming => 'upcoming';

  @override
  String get chargeRateDeleteTitle => 'Delete this price?';

  @override
  String chargeDeleteTitle(String charge) {
    return 'Delete “$charge”?';
  }

  @override
  String get chargeDeleteBody => 'Closed months keep their amounts.';

  @override
  String get chargePresetRent => 'Rent';

  @override
  String get chargePresetHeating => 'Heating';

  @override
  String get chargePresetMaintenance => 'Building maintenance';

  @override
  String get chargePresetGasDistribution => 'Gas distribution';

  @override
  String get chargePresetGarbage => 'Waste collection';

  @override
  String get chargePresetInternet => 'Internet';

  @override
  String get unitMonth => 'month';

  @override
  String get unitPerson => 'person';

  @override
  String get statementStatusDraft => 'Draft';

  @override
  String get statementStatusClosed => 'Closed';

  @override
  String get statementStatusPaid => 'Paid';

  @override
  String get statementTotal => 'Total';

  @override
  String get statementEstimate => 'Estimated total';

  @override
  String statementLinesMissing(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count lines still need data',
      one: '$count line still needs data',
    );
    return '$_temp0';
  }

  @override
  String statementClosedOn(String date) {
    return 'Closed on $date';
  }

  @override
  String get statementMissingReading => 'No reading this month';

  @override
  String get statementMissingArea => 'The area of the place is not set';

  @override
  String get statementMissingCapacity => 'The annual capacity is not set';

  @override
  String get statementEnterReading => 'Enter';

  @override
  String get statementSetArea => 'Set area';

  @override
  String get statementSetCapacity => 'Set';

  @override
  String get statementNoCharges => 'Nothing to bill yet';

  @override
  String get statementNoChargesBody =>
      'Add tariffs to see the bill for the month.';

  @override
  String get statementAdjustHint =>
      'Tap a line to adjust it, for example after a recalculation or for a discount.';

  @override
  String statementAdjustment(String amount) {
    return 'Adjustment $amount';
  }

  @override
  String statementAdjustTitle(String line) {
    return 'Adjust “$line”';
  }

  @override
  String get statementAdjustAmount => 'Amount to add';

  @override
  String get statementAdjustAmountHelper =>
      'Use a minus for a discount or a refund. Empty removes the adjustment.';

  @override
  String get statementAdjustComment => 'Comment';

  @override
  String get statementAmountInvalid =>
      'Enter an amount with up to 2 decimal places';

  @override
  String get statementClose => 'Close month';

  @override
  String statementCloseTitle(String period) {
    return 'Close $period?';
  }

  @override
  String get statementCloseBody =>
      'The bill will be fixed: later changes to readings and tariffs won’t alter it. You can reopen it.';

  @override
  String get statementCloseBlocked =>
      'Fill in the missing lines to close the month.';

  @override
  String get statementReopen => 'Reopen';

  @override
  String get statementMarkUnpaid => 'Clear payments';

  @override
  String get statementPaidDate => 'Paid on';

  @override
  String get statementPaidAmount => 'Amount paid';

  @override
  String get reportTitle => 'Report';

  @override
  String reportRangeMonths(int months) {
    return '$months mo';
  }

  @override
  String get reportRangeAll => 'All';

  @override
  String get reportTotal => 'Spent';

  @override
  String get reportAverage => 'Per month';

  @override
  String get reportMax => 'Highest';

  @override
  String get reportByMonth => 'By month';

  @override
  String reportAverageLine(String amount) {
    return 'Dashed line: average month, $amount';
  }

  @override
  String get reportShares => 'By service';

  @override
  String get reportData => 'Data completeness';

  @override
  String get reportDataComplete => 'Complete';

  @override
  String get reportDataPartial => 'Estimate';

  @override
  String get reportDataEmpty => 'No bill';

  @override
  String get reportUsage => 'Usage by meter';

  @override
  String get reportEmpty => 'No bills in this period yet';

  @override
  String get monthOpenBill => 'Open bill';

  @override
  String get monthPrevious => 'Previous month';

  @override
  String get monthNext => 'Next month';

  @override
  String get monthReadingsDue => 'Readings to enter';

  @override
  String get billChangeTitle => 'Against last month';

  @override
  String get billChangeNone => 'No change';

  @override
  String get billChangeUsage => 'Usage';

  @override
  String get billChangeTariff => 'Tariffs';

  @override
  String get billChangeFixed => 'Fixed charges';

  @override
  String get billChangeAdded => 'New charges';

  @override
  String get billChangeRemoved => 'Charges gone';

  @override
  String get billChangeAdjustments => 'Adjustments';

  @override
  String get billChangeIncomplete =>
      'Lines still missing data in either month are left out.';

  @override
  String get monthRoundDone => 'All readings are in';

  @override
  String monthRoundProgress(int done, int total) {
    return '$done of $total';
  }

  @override
  String monthRoundNext(String meter) {
    return 'Scan $meter';
  }

  @override
  String monthChangePercent(String value) {
    return '$value %';
  }

  @override
  String get monthChangeHint => 'Daily consumption against the reading before';

  @override
  String get monthSubmitSent => 'Sent';

  @override
  String monthSubmitDue(String date) {
    return 'Send by $date';
  }

  @override
  String monthSubmitLater(String date) {
    return 'Send from $date';
  }

  @override
  String get remindersTitle => 'Reminders';

  @override
  String get remindersSubtitle => 'Meter readings and payment';

  @override
  String get reminderReadings => 'Read the meters';

  @override
  String get reminderReadingsBody =>
      'On the chosen day, and on the last day of the month if a reading is still missing.';

  @override
  String get reminderPayment => 'Pay the bill';

  @override
  String get reminderPaymentBody =>
      'Two days before the due day, on it, and once the day after if the bill isn’t paid in full.';

  @override
  String get reminderDay => 'Day of the month';

  @override
  String get reminderDueDay => 'Due day of the next month';

  @override
  String get reminderTime => 'Time';

  @override
  String get remindersQuietHours =>
      'No notifications from 22:00 to 8:00, and at most one a day.';

  @override
  String get remindersPermissionDenied =>
      'Notifications are off for PayRent. Turn them on in Android settings.';

  @override
  String get notificationChannelReadings => 'Meter readings';

  @override
  String get notificationChannelPayments => 'Payments';

  @override
  String get notifyReadingsDueTitle => 'Time to read your meters';

  @override
  String notifyReadingsDueBody(String month, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count meters',
      one: '$count meter',
    );
    return '$month: $_temp0 to read';
  }

  @override
  String notifyReadingMissingTitle(String meter) {
    return '$meter reading is still missing';
  }

  @override
  String notifyReadingsMissingTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count readings are still missing',
      one: '$count reading is still missing',
    );
    return '$_temp0';
  }

  @override
  String get notifyReadingsMissingBody => 'Enter them to close the month.';

  @override
  String notifyPaymentTitle(String month, String amount) {
    return '$month bill: $amount';
  }

  @override
  String notifyPaymentDueOn(String date) {
    return 'Due on $date';
  }

  @override
  String get notifyPaymentDueToday => 'Due today';

  @override
  String notifyOverdueTitle(String month) {
    return '$month bill is overdue';
  }

  @override
  String notifyOverdueBody(String amount, String date) {
    return '$amount was due on $date';
  }

  @override
  String notifyAlso(String text) {
    return 'Also: $text';
  }

  @override
  String get notifyActionScan => 'Scan';

  @override
  String get notifyActionPay => 'Mark as paid';

  @override
  String get notifyActionSnooze => 'Remind tomorrow';

  @override
  String get statementStatusUnpaid => 'Unpaid';

  @override
  String get statementStatusUnderpaid => 'Underpaid';

  @override
  String get statementStatusOverpaid => 'Overpaid';

  @override
  String statementPaidOf(String paid, String total) {
    return 'Paid $paid of $total';
  }

  @override
  String statementLeftToPay(String amount) {
    return '$amount left to pay';
  }

  @override
  String statementOverpaidBy(String amount) {
    return 'Overpaid by $amount';
  }

  @override
  String statementLastPayment(String date) {
    return 'Last payment on $date';
  }

  @override
  String get statementAddPayment => 'Add payment';

  @override
  String get billsSummaryTitle => 'Closed bills';

  @override
  String billsSummaryAttention(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count bills need payment',
      one: '$count bill needs payment',
      zero: 'Everything is paid',
    );
    return '$_temp0';
  }

  @override
  String get exportTitle => 'Send bill';

  @override
  String get exportFormatPdf => 'PDF';

  @override
  String get exportFormatImage => 'Image';

  @override
  String get exportFormatText => 'Text';

  @override
  String get exportTextHint =>
      'A ready message for Telegram, Viber or WhatsApp. What you leave out is remembered for this property.';

  @override
  String get exportTextReadings => 'Meter values (previous → current)';

  @override
  String get exportCopy => 'Copy';

  @override
  String get exportCopied => 'Message copied';

  @override
  String get messageSignature => 'Calculated in PayRent';

  @override
  String get exportLanguage => 'Document language';

  @override
  String get exportPhotos => 'Meter photos';

  @override
  String exportPhotosCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count photos',
      one: '$count photo',
      zero: 'No photos this month',
    );
    return '$_temp0';
  }

  @override
  String get exportPdfHint =>
      'The PDF holds the same, with full-size photos on their own pages.';

  @override
  String get exportImageHint =>
      'A compact picture for messengers, with photo thumbnails.';

  @override
  String get exportShare => 'Share';

  @override
  String get exportFailed => 'Couldn’t create the file. Try again.';

  @override
  String get docSubtitle => 'Utility bill';

  @override
  String get docCharges => 'Charges';

  @override
  String get docService => 'Service';

  @override
  String get docCalculation => 'Calculation';

  @override
  String get docAmount => 'Amount';

  @override
  String get docReadings => 'Meter readings';

  @override
  String get docMeter => 'Meter';

  @override
  String get docPrevious => 'Previous';

  @override
  String get docCurrent => 'Current';

  @override
  String get docUsage => 'Usage';

  @override
  String get docDay => 'day';

  @override
  String get docNight => 'night';

  @override
  String docPhotoTaken(String date) {
    return 'Taken $date';
  }

  @override
  String get docDraft => 'Preliminary: the month is not closed yet.';

  @override
  String docMadeWith(String date) {
    return 'Made with PayRent on $date';
  }

  @override
  String docPage(int page, int pages) {
    return 'Page $page of $pages';
  }

  @override
  String get backupTitle => 'Backup';

  @override
  String get backupSubtitle => 'Save or restore all data';

  @override
  String get backupCreateTitle => 'Create a backup';

  @override
  String get backupCreateBody =>
      'One zip file with everything: properties, meters, readings, photos, tariffs, bills and reminders. Keep it in Google Drive, Telegram Saved Messages or your email.';

  @override
  String get backupCreate => 'Create and share';

  @override
  String get backupRestoreTitle => 'Restore from a backup';

  @override
  String get backupRestoreBody =>
      'Everything on this phone is replaced with the data from the file.';

  @override
  String get backupRestore => 'Choose file';

  @override
  String backupConfirmTitle(String date) {
    return 'Restore the backup of $date?';
  }

  @override
  String backupConfirmBody(String contents) {
    return 'It holds $contents. Everything now on this phone will be replaced.';
  }

  @override
  String backupCountProperties(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count properties',
      one: '$count property',
    );
    return '$_temp0';
  }

  @override
  String backupCountReadings(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count readings',
      one: '$count reading',
    );
    return '$_temp0';
  }

  @override
  String backupCountPhotos(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count photos',
      one: '$count photo',
    );
    return '$_temp0';
  }

  @override
  String get backupRestoreAction => 'Restore';

  @override
  String get backupRestored => 'Data restored';

  @override
  String get backupErrorNotABackup => 'This file isn’t a PayRent backup.';

  @override
  String get backupErrorTooNew =>
      'This backup was made by a newer version of PayRent. Update the app first.';

  @override
  String get backupErrorDamaged =>
      'The backup is damaged and can’t be restored. Your data was not changed.';

  @override
  String get backupFailed => 'Something went wrong. Try again.';

  @override
  String get scanHint =>
      'Fit the digits into the frame. Drag it, pull a corner or turn it to match the meter.';

  @override
  String get scanCameraFailed =>
      'Can’t open the camera. Check the permission in system settings.';

  @override
  String get scanTorch => 'Flashlight';

  @override
  String get scanMeter => 'Scan the meter';

  @override
  String get scanMeterDay => 'Scan the day reading';

  @override
  String get scanMeterNight => 'Scan the night reading';

  @override
  String get scanRecognizing => 'Reading the digits…';

  @override
  String get scanNothingFound =>
      'Couldn’t read the digits. Enter the reading by hand.';

  @override
  String get scanRecognized => 'Recognized:';

  @override
  String get scanRotate => 'Turn the frame';

  @override
  String get scanTypeFraction =>
      'The red digits didn’t read. Type the digits after the point.';

  @override
  String notifySubmitTitle(String supplier) {
    return 'Send readings to $supplier';
  }

  @override
  String notifySubmitManyTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Send $count readings to suppliers',
      one: 'Send $count reading to suppliers',
    );
    return '$_temp0';
  }

  @override
  String notifySubmitLastDayTitle(String supplier) {
    return 'Last day to send readings to $supplier';
  }

  @override
  String notifySubmitLastDayManyTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Last day to send $count readings',
      one: 'Last day to send $count reading',
    );
    return '$_temp0';
  }

  @override
  String notifySubmitBody(String date) {
    return 'Accepted until $date. Tap to send.';
  }

  @override
  String get notifySubmitLastDayBody =>
      'Readings sent later may be billed by average use.';

  @override
  String supplierDayOfMonth(int day) {
    return 'day $day';
  }

  @override
  String supplierDayFromEnd(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'day $count from the end',
      two: 'the day before last',
      one: 'the last day',
    );
    return '$_temp0';
  }

  @override
  String supplierWindowSameMonth(String from, String to) {
    return 'Accepted from $from to $to';
  }

  @override
  String supplierWindowNextMonth(String from, String to) {
    return 'Accepted from $from of the month to $to of the next';
  }

  @override
  String supplierDayFromEndOption(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Day $count from the end',
      two: 'Day before last',
      one: 'Last day',
    );
    return '$_temp0';
  }

  @override
  String get channelApp => 'App';

  @override
  String get channelWebForm => 'Web form';

  @override
  String get channelCabinet => 'Personal account';

  @override
  String get channelPhone => 'Phone';

  @override
  String get channelLink => 'Link';

  @override
  String get supplierRemove => 'Remove supplier';

  @override
  String get supplierIntro =>
      'Pick who takes this meter\'s readings. The app reminds you when they accept them and opens their bot or form with your account number copied.';

  @override
  String get supplierName => 'Supplier';

  @override
  String get supplierOther => 'Other…';

  @override
  String get supplierOtherName => 'Supplier name';

  @override
  String get supplierOtherNameRequired => 'Enter the supplier\'s name';

  @override
  String get supplierAccount => 'Account number';

  @override
  String get supplierAccountHelper => 'As on the bill. Optional';

  @override
  String supplierAccountDigits(int count) {
    return '$count digits, as on the bill. Optional';
  }

  @override
  String get supplierLink => 'Your link or phone';

  @override
  String get supplierLinkHelper =>
      'A bot, a form or a phone number from the bill. Optional';

  @override
  String get supplierLinkHelperKnown =>
      'Added to the supplier\'s own channels, if yours is missing. Optional';

  @override
  String get supplierLinkInvalid =>
      'Enter a link like t.me/bot or a phone number';

  @override
  String get supplierWindow => 'When readings are accepted';

  @override
  String get supplierWindowFrom => 'From';

  @override
  String get supplierWindowTo => 'To';

  @override
  String get supplierDirectoryNote =>
      'Supplier channels were checked on Nov 30, 2026 and can change. If one stops working, add your own link above.';

  @override
  String supplierCopied(String text) {
    return 'Copied: $text';
  }

  @override
  String get supplierOpenFailed => 'Couldn\'t open it. Is the app installed?';

  @override
  String get supplierCopy => 'Copy';

  @override
  String supplierSubmitTitle(String supplier) {
    return 'Send to $supplier';
  }

  @override
  String get supplierSubmitHint =>
      'Pick a channel: we copy your account number and open it. Paste it there, then send the reading.';

  @override
  String get supplierSubmitHintNoAccount =>
      'Pick a channel: we copy the reading and open it. Paste it there and send.';

  @override
  String get supplierNoChannels =>
      'No channels for this supplier yet. Add a link or phone in its settings.';

  @override
  String get supplierMarkTitle => 'Mark as sent';

  @override
  String get supplierMarkHint =>
      'Keep proof in case of a dispute: the request number or a screenshot of the reply.';

  @override
  String get supplierMarkChannel => 'Sent via';

  @override
  String get supplierMarkChannelNone => 'Not specified';

  @override
  String get supplierMarkConfirmation => 'Request number or reply';

  @override
  String get supplierMarkScreenshotAdded => 'Screenshot attached';

  @override
  String get supplierMarkScreenshot => 'Attach screenshot';

  @override
  String get supplierMarkSave => 'Mark as sent';

  @override
  String get supplierSetUpTitle => 'Send readings to the supplier';

  @override
  String get supplierSetUpBody =>
      'Add the supplier and account number to get a reminder when they accept readings and send them in a tap.';

  @override
  String get supplierSetUp => 'Set up';

  @override
  String get supplierSentQuestion => 'Sent it? Mark it to keep proof.';

  @override
  String get supplierMark => 'Mark as sent';

  @override
  String get supplierUnmarkTitle => 'Remove the sent mark?';

  @override
  String get supplierUnmark => 'Remove mark';

  @override
  String get supplierStatusNoReading => 'Take a reading first';

  @override
  String supplierStatusDue(String date) {
    return 'Not sent. Accepted now, until $date';
  }

  @override
  String supplierStatusNotSent(String date) {
    return 'Not sent. Next window opens $date';
  }

  @override
  String supplierStatusSent(String date) {
    return 'Sent $date';
  }

  @override
  String supplierAccountShort(String account) {
    return 'Account $account';
  }

  @override
  String get supplierEdit => 'Supplier settings';

  @override
  String get supplierSend => 'Send';

  @override
  String get supplierSendAgain => 'Send again';

  @override
  String get supplierScreenshot => 'Screenshot';

  @override
  String get reminderSubmission => 'Sending to suppliers';

  @override
  String get reminderSubmissionBody =>
      'When a meter\'s supplier starts and stops accepting readings';

  @override
  String get welcomeTagline =>
      'Meter readings, bills and rent in one place. Snap the meter, and the month adds itself up.';

  @override
  String get samplesConsentTitle => 'Help improve recognition?';

  @override
  String get samplesConsentBody =>
      'PayRent can keep the photo of the digits from each scan, together with the value you saved, and send them to the developer over Wi-Fi to improve recognition. Only the digits are sent: no address, meter number or anything else about you. You can stop sending or delete the samples in Backup.';

  @override
  String get samplesConsentDecline => 'No, thanks';

  @override
  String get samplesConsentAccept => 'Allow';

  @override
  String get csvTitle => 'Spreadsheet';

  @override
  String get csvBody =>
      'Readings, bills and payments of this place as CSV tables for Excel or Google Sheets.';

  @override
  String get csvExport => 'Export CSV';

  @override
  String get samplesTitle => 'Recognition samples';

  @override
  String get samplesBody =>
      'Photos of meter digits with the values you confirmed. They stay on this phone until you share them or turn on sending, to help improve recognition.';

  @override
  String get samplesKeep => 'Keep scanned digits';

  @override
  String get samplesUploadBody =>
      'Over Wi-Fi only. Turning this off or deleting the samples also deletes the ones already sent.';

  @override
  String get samplesUpload => 'Send samples automatically';

  @override
  String samplesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count samples',
      one: '$count sample',
      zero: 'No samples yet',
    );
    return '$_temp0';
  }

  @override
  String get samplesShare => 'Share samples';

  @override
  String get samplesDelete => 'Delete samples';

  @override
  String get samplesDeleted => 'Samples deleted';

  @override
  String chargeFromCatalog(String source, String date) {
    return 'From the directory: $source, since $date. Change it if your price differs.';
  }

  @override
  String chargeCatalogUpdate(String price, String date) {
    return 'The directory has a new price: $price since $date.';
  }

  @override
  String get chargeCatalogApply => 'Apply';

  @override
  String get catalogUpdatesTitle => 'New prices in the directory';

  @override
  String catalogUpdatesBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count charges have newer published prices.',
      one: '$count charge has a newer published price.',
    );
    return '$_temp0';
  }

  @override
  String catalogUpdateLine(String title, String price, String date) {
    return '$title: $price since $date';
  }

  @override
  String get catalogUpdatesApply => 'Update';

  @override
  String get catalogUpdatesDismiss => 'Not now';

  @override
  String catalogChargesAdded(int count, String price) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tariffs added from the directory',
      one: 'Tariff added from the directory: $price',
    );
    return '$_temp0';
  }

  @override
  String get propertyFindAddress => 'Find on the map';

  @override
  String get propertyRegion => 'Region';

  @override
  String get propertyRegionHelper =>
      'Helps suggest your suppliers and tariffs. Optional';

  @override
  String get propertyRegionNone => 'Not set';

  @override
  String get propertyCurrency => 'Currency';

  @override
  String get propertyCurrencyHelper =>
      'Choose it once: amounts are never converted afterwards.';

  @override
  String get propertyCurrencyFixed =>
      'Fixed once the place is created, because amounts are not converted.';

  @override
  String get addressMapTitle => 'Your home on the map';

  @override
  String get addressMapHint => 'Move the map so the pin is on your building.';

  @override
  String get addressMapMyLocation => 'My location';

  @override
  String get addressMapConfirm => 'Use this place';

  @override
  String get addressFound =>
      'Address filled in. Add the apartment number if there is one.';

  @override
  String get addressRegionOnly =>
      'Only the region was found here. Type the street and house.';

  @override
  String get addressNotFound =>
      'Couldn\'t find an address here. Check the internet or type it in.';

  @override
  String get locateServiceOff =>
      'Location is off. Turn it on or move the map by hand.';

  @override
  String get locateDenied =>
      'No access to location. You can still move the map by hand.';

  @override
  String get locateDeniedForever =>
      'Location access is off for PayRent. Allow it in settings or move the map by hand.';

  @override
  String get locateUnavailable =>
      'Couldn\'t find your position. Move the map by hand.';

  @override
  String get locateOpenSettings => 'Settings';

  @override
  String supplierServesProperty(String regions) {
    return 'Serves your address · $regions';
  }

  @override
  String get supplierAreaHint =>
      'Set the region in your home\'s details to see your suppliers first.';

  @override
  String get scanShoot => 'Take the photo';

  @override
  String get scanTypeInstead => 'Type it instead';

  @override
  String scanLastReading(String value, String date) {
    return 'Last $value · $date';
  }

  @override
  String get scanShort => 'Scan';

  @override
  String get scanRetake => 'Retake';

  @override
  String get scanRecognizedFix => 'Recognized · tap a digit to fix';

  @override
  String get scanRecognizedEdited => 'Recognized and corrected';

  @override
  String get readingConfirmTitle => 'Confirm reading';

  @override
  String get readingConfirm => 'Confirm';

  @override
  String get readingFactPrevious => 'Previous';

  @override
  String get readingFactUsage => 'Usage';

  @override
  String get readingFactCost => 'Cost';

  @override
  String readingFactAverage(String value) {
    return '6-mo avg $value';
  }

  @override
  String get readingFactNoTariff => 'no tariff';

  @override
  String readingPricePerUnit(String price, String unit) {
    return '$price / $unit';
  }

  @override
  String get scanLiveSearching => 'Looking for the digits…';

  @override
  String get scanLiveReading => 'Reading the photo…';

  @override
  String get scanLiveFailed => 'Recognition isn’t working. Type the reading in';

  @override
  String get scanLiveSure => 'Read. Take the photo';

  @override
  String get scanLivePartial => 'You’ll type the red digits';

  @override
  String get scanLiveUnsure => 'Not sure yet. Hold still';

  @override
  String get scanPhotoHint =>
      'Move the frame onto the digits. Drag the photo with one finger, zoom with two.';

  @override
  String get scanUsePhoto => 'Use this photo';

  @override
  String get scanBackToCamera => 'Back to the camera';

  @override
  String get scanPhotoFailed => 'Can’t open this photo';

  @override
  String get meterInitialPhoto => 'Photo of the initial reading';

  @override
  String get meterInitialPhotoScan => 'Read from a photo';

  @override
  String get meterInitialPhotoHint =>
      'Have a photo of the meter from move-in day? Tap the scan icon, then pick it from the gallery: the reading and its date are filled in.';

  @override
  String get meterInitialPhotoPick =>
      'Not sure about these digits. Pick a value below or type it in.';

  @override
  String get readingDateFromPhoto => 'Date from the photo';

  @override
  String scanLiveBelowPrevious(String previous) {
    return 'Lower than the previous reading $previous. A typo in it?';
  }

  @override
  String readingOcrBelowPrevious(String value, String previous) {
    return '$value was read: lower than the previous reading $previous. Is the previous one a typo?';
  }

  @override
  String get readingOcrUseAnyway => 'Use it';

  @override
  String get readingEditPrevious => 'Fix the previous one';

  @override
  String get designTitle => 'Design';

  @override
  String get designClassic => 'Classic';

  @override
  String get designNew => 'New';

  @override
  String get designSubtitle => 'How the app looks';

  @override
  String designTestDay(int day, int total) {
    return 'Design test: day $day of $total';
  }

  @override
  String get designTestManual => 'Your pick holds until this period ends';

  @override
  String get usageStats => 'Help compare designs';

  @override
  String get usageStatsSubtitle =>
      'Anonymous counts and times, without your data';

  @override
  String get usageStatsNeedsCrashReports => 'Works together with crash reports';

  @override
  String get designConsentTitle => 'Help pick the design';

  @override
  String get designConsentBody =>
      'For the next few weeks you’ll try both designs of PayRent, one after the other, and then keep the one you like.\n\nIf you agree, the app sends anonymous numbers: which design is on, how long a reading takes, how often you open and share bills, and your scores. Never readings, amounts, photos or addresses. You can turn it off in More.';

  @override
  String get designConsentAgree => 'Help';

  @override
  String get designConsentDecline => 'No, thanks';

  @override
  String get designRatingTitleClassic => 'How was the classic design?';

  @override
  String get designRatingTitleNew => 'How was the new design?';

  @override
  String get designRatingBody =>
      'Your score for the period that just ended, from 1 to 5.';

  @override
  String designRatingStar(int score) {
    return '$score of 5';
  }

  @override
  String get designRatingSkip => 'Skip';

  @override
  String get designRatingSend => 'Send';

  @override
  String get designNextClassic =>
      'Now the classic design. You can switch in More.';

  @override
  String get designNextNew => 'Now the new design. You can switch in More.';

  @override
  String get designChoiceTitle => 'Which design do you keep?';

  @override
  String get designChoiceBody =>
      'You’ve tried both. You can change it later in More.';

  @override
  String monthDaysToSubmit(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'days to submit',
      one: 'day to submit',
      zero: 'Submit today',
    );
    return '$_temp0';
  }

  @override
  String monthDaysLeftLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days until readings are due',
      one: '1 day until readings are due',
      zero: 'Readings are due today',
    );
    return '$_temp0';
  }

  @override
  String monthReadCount(int done, int total) {
    return 'Read $done of $total';
  }

  @override
  String monthMeterUnread(String month) {
    return 'Not read in $month';
  }

  @override
  String get monthScanShort => 'Scan';

  @override
  String get monthTakeReading => 'Take reading';

  @override
  String get monthEnterManually => 'Enter manually';

  @override
  String get monthEditReading => 'Edit';

  @override
  String get monthPreviousReading => 'Previous reading';

  @override
  String get billStubPaid => 'Stub · paid';

  @override
  String billStubLeft(String amount) {
    return 'left $amount';
  }

  @override
  String get billStubSettled => 'paid in full';

  @override
  String get billTearHint =>
      'Pull the stub down: the receipt tears off and opens Share. The stub with the payment stays in history.';

  @override
  String get billTearOff => 'Tear off and send';

  @override
  String get billDraftStamp => 'Draft';

  @override
  String billsMonthCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count months',
      one: '1 month',
    );
    return '$_temp0';
  }

  @override
  String get syncTitle => 'Account and sync';

  @override
  String get syncSubtitle => 'Sign in to keep your data on all your phones';

  @override
  String get syncSignInTitle => 'Sign in';

  @override
  String get syncSignInBody =>
      'Your readings, bills and settings will be kept on the server and appear on every phone you sign in on. There is no password: we send a code by email.';

  @override
  String get syncEmailLabel => 'Email';

  @override
  String get syncSendCode => 'Send code';

  @override
  String syncCodeSent(String email) {
    return 'We sent a 6-digit code to $email';
  }

  @override
  String get syncCodeLabel => 'Code';

  @override
  String get syncVerify => 'Sign in';

  @override
  String get syncChangeEmail => 'Use another email';

  @override
  String get syncGoogle => 'Sign in with Google';

  @override
  String get syncOr => 'or';

  @override
  String get syncErrorEmail => 'Check the email address.';

  @override
  String get syncErrorCode => 'The code is wrong or has expired.';

  @override
  String get syncErrorOffline => 'No connection. Try again later.';

  @override
  String get syncErrorRate => 'Too many attempts. Wait a few minutes.';

  @override
  String get syncErrorServer => 'The server is not answering. Try again later.';

  @override
  String get syncErrorGoogle =>
      'Google sign-in did not work. Try the email code.';

  @override
  String syncSignedInAs(String email) {
    return 'Signed in as $email';
  }

  @override
  String get syncSwitch => 'Synchronize';

  @override
  String get syncSwitchSubtitle =>
      'Send changes to the server and get changes from your other phones.';

  @override
  String get syncNow => 'Sync now';

  @override
  String get syncStatusOff => 'Sync is off';

  @override
  String get syncStatusRunning => 'Syncing…';

  @override
  String syncStatusIdle(String when) {
    return 'Synced $when';
  }

  @override
  String get syncStatusNever => 'Not synced yet';

  @override
  String syncPending(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count changes waiting to be sent',
      one: '$count change waiting to be sent',
    );
    return '$_temp0';
  }

  @override
  String get syncProblemOffline =>
      'No connection. Changes will be sent when it returns.';

  @override
  String get syncProblemSignIn => 'The session ended. Sign in again.';

  @override
  String get syncProblemUpgrade =>
      'This version of the app is too old for the server. Update the app.';

  @override
  String get syncProblemServer =>
      'The server could not process the sync. We will try again.';

  @override
  String syncRejected(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'The server refused $count changes',
      one: 'The server refused $count change',
    );
    return '$_temp0';
  }

  @override
  String get syncPhotosNote => 'Photos of meters stay on this phone for now.';

  @override
  String get syncSignOut => 'Sign out';

  @override
  String get syncSignOutBody =>
      'Your data stays on this phone, but sync stops until you sign in again.';

  @override
  String get languageAppGroup => 'App language';

  @override
  String get languageReceiptGroup => 'Language of the bill you send';

  @override
  String get languageAsInApp => 'Same as the app';

  @override
  String get languageReceiptHint =>
      'Only service names and totals are translated, never your notes.';

  @override
  String get languageProofreading => 'Translation is being proofread';

  @override
  String languageChangedNotice(String language) {
    return 'Language changed to $language. You can change it in More → Language.';
  }

  @override
  String get monthAnomalyHigh => 'Much more than usual';

  @override
  String get monthAnomalyLow => 'Much less than usual';

  @override
  String monthAnomalyCheck(String what) {
    return '$what. If the digits are right, nothing to do; if not, change the reading.';
  }
}
