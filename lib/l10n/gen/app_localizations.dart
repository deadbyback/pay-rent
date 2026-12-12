import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_pl.dart';
import 'app_localizations_ru.dart';
import 'app_localizations_uk.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'gen/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('pl'),
    Locale('ru'),
    Locale('uk'),
  ];

  /// App name shown in the task switcher.
  ///
  /// In en, this message translates to:
  /// **'PayRent'**
  String get appTitle;

  /// Bottom navigation tab: current month overview.
  ///
  /// In en, this message translates to:
  /// **'Month'**
  String get navMonth;

  /// Bottom navigation tab: list of meters.
  ///
  /// In en, this message translates to:
  /// **'Meters'**
  String get navMeters;

  /// Bottom navigation tab: monthly bills.
  ///
  /// In en, this message translates to:
  /// **'Bills'**
  String get navBills;

  /// Bottom navigation tab: tariffs, settings and other options.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get navMore;

  /// Empty state title on the Month tab when no property exists.
  ///
  /// In en, this message translates to:
  /// **'No place yet'**
  String get monthEmptyTitle;

  /// Empty state hint on the Month tab.
  ///
  /// In en, this message translates to:
  /// **'Add your place to start tracking meters and bills.'**
  String get monthEmptyBody;

  /// Empty state title on the Meters tab.
  ///
  /// In en, this message translates to:
  /// **'No meters yet'**
  String get metersEmptyTitle;

  /// Empty state hint on the Meters tab.
  ///
  /// In en, this message translates to:
  /// **'Add the meters you pay for.'**
  String get metersEmptyBody;

  /// Empty state title on the Bills tab.
  ///
  /// In en, this message translates to:
  /// **'No bills yet'**
  String get billsEmptyTitle;

  /// Empty state hint on the Bills tab.
  ///
  /// In en, this message translates to:
  /// **'Bills appear here after your first readings.'**
  String get billsEmptyBody;

  /// Settings item that opens the interface language picker.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get settingsLanguage;

  /// Language option that follows the device language.
  ///
  /// In en, this message translates to:
  /// **'System default'**
  String get languageSystem;

  /// Settings switch: ask for the phone screen lock when the app opens.
  ///
  /// In en, this message translates to:
  /// **'App lock'**
  String get appLockSetting;

  /// Subtitle of the app lock switch.
  ///
  /// In en, this message translates to:
  /// **'Fingerprint, face or the phone’s PIN when the app opens'**
  String get appLockSettingHint;

  /// Snack bar: the phone has no screen lock.
  ///
  /// In en, this message translates to:
  /// **'Set up a screen lock on the phone first.'**
  String get appLockUnavailable;

  /// System prompt reason.
  ///
  /// In en, this message translates to:
  /// **'Unlock PayRent'**
  String get appLockReason;

  /// Lock screen title.
  ///
  /// In en, this message translates to:
  /// **'PayRent is locked'**
  String get appLockTitle;

  /// Lock screen button.
  ///
  /// In en, this message translates to:
  /// **'Unlock'**
  String get appLockUnlock;

  /// Settings item for light or dark appearance.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get settingsTheme;

  /// No description provided for @settingsVersion.
  ///
  /// In en, this message translates to:
  /// **'Version'**
  String get settingsVersion;

  /// No description provided for @updateAvailableTitle.
  ///
  /// In en, this message translates to:
  /// **'Update available'**
  String get updateAvailableTitle;

  /// No description provided for @updateAvailableBody.
  ///
  /// In en, this message translates to:
  /// **'Version {version} is ready to install'**
  String updateAvailableBody(String version);

  /// No description provided for @updateInstall.
  ///
  /// In en, this message translates to:
  /// **'Update'**
  String get updateInstall;

  /// No description provided for @updateOpenFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t open the download link'**
  String get updateOpenFailed;

  /// No description provided for @updateChecks.
  ///
  /// In en, this message translates to:
  /// **'Check for updates'**
  String get updateChecks;

  /// No description provided for @updateChecksSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Once a day, on the app\'s GitHub page'**
  String get updateChecksSubtitle;

  /// No description provided for @feedbackTitle.
  ///
  /// In en, this message translates to:
  /// **'Send feedback'**
  String get feedbackTitle;

  /// No description provided for @feedbackSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Report a bug or suggest an idea'**
  String get feedbackSubtitle;

  /// No description provided for @feedbackIntro.
  ///
  /// In en, this message translates to:
  /// **'Found a bug or have an idea? Write it here. If a reading wasn\'t recognized, attach a photo of the meter.'**
  String get feedbackIntro;

  /// No description provided for @feedbackMessage.
  ///
  /// In en, this message translates to:
  /// **'Your message'**
  String get feedbackMessage;

  /// No description provided for @feedbackContact.
  ///
  /// In en, this message translates to:
  /// **'How to reach you (optional)'**
  String get feedbackContact;

  /// No description provided for @feedbackContactHint.
  ///
  /// In en, this message translates to:
  /// **'Email or Telegram'**
  String get feedbackContactHint;

  /// No description provided for @feedbackSentWith.
  ///
  /// In en, this message translates to:
  /// **'Sent with the app version and phone model, nothing else.'**
  String get feedbackSentWith;

  /// No description provided for @feedbackShareInstead.
  ///
  /// In en, this message translates to:
  /// **'Crash reports are off, so the share menu opens: pick email or a messenger.'**
  String get feedbackShareInstead;

  /// No description provided for @feedbackShareNoDirect.
  ///
  /// In en, this message translates to:
  /// **'This build can\'t send feedback directly, so the share menu opens: pick email or a messenger.'**
  String get feedbackShareNoDirect;

  /// No description provided for @feedbackSend.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get feedbackSend;

  /// No description provided for @feedbackSent.
  ///
  /// In en, this message translates to:
  /// **'Thanks! Your feedback is sent.'**
  String get feedbackSent;

  /// No description provided for @feedbackFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t send feedback. Try again later.'**
  String get feedbackFailed;

  /// No description provided for @crashReports.
  ///
  /// In en, this message translates to:
  /// **'Send crash reports'**
  String get crashReports;

  /// No description provided for @crashReportsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Error details and the app version, without your data'**
  String get crashReportsSubtitle;

  /// Theme option that follows the device setting.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get themeSystem;

  /// Light theme option.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeLight;

  /// Dark theme option.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeDark;

  /// Fallback error message.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Restart the app and try again.'**
  String get errorGeneric;

  /// Button that starts the first-run wizard.
  ///
  /// In en, this message translates to:
  /// **'Add your place'**
  String get propertyAdd;

  /// Title of the property screen and its item in More.
  ///
  /// In en, this message translates to:
  /// **'Your place'**
  String get propertyTitle;

  /// Subtitle in More when no property exists.
  ///
  /// In en, this message translates to:
  /// **'Not set up yet'**
  String get propertyNotSet;

  /// Property name field label.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get propertyName;

  /// Example names in the property name field.
  ///
  /// In en, this message translates to:
  /// **'Home, Kyiv flat'**
  String get propertyNameHint;

  /// Validation error for an empty property name.
  ///
  /// In en, this message translates to:
  /// **'Enter a name'**
  String get propertyNameRequired;

  /// Property address field label.
  ///
  /// In en, this message translates to:
  /// **'Address'**
  String get propertyAddress;

  /// Floor area field label.
  ///
  /// In en, this message translates to:
  /// **'Area'**
  String get propertyArea;

  /// Why the area is asked.
  ///
  /// In en, this message translates to:
  /// **'For heating and building fees'**
  String get propertyAreaHelper;

  /// Validation error.
  ///
  /// In en, this message translates to:
  /// **'Area must be more than 0'**
  String get propertyAreaNotPositive;

  /// Validation error.
  ///
  /// In en, this message translates to:
  /// **'That looks too large. Check the number.'**
  String get propertyAreaTooLarge;

  /// Validation error.
  ///
  /// In en, this message translates to:
  /// **'Use at most two decimal places'**
  String get propertyAreaTooPrecise;

  /// Number of people living in the property.
  ///
  /// In en, this message translates to:
  /// **'Residents'**
  String get propertyResidents;

  /// Validation error for the number of residents.
  ///
  /// In en, this message translates to:
  /// **'From {min} to {max}'**
  String propertyResidentsInvalid(int min, int max);

  /// Heading above the property role choice.
  ///
  /// In en, this message translates to:
  /// **'How you use it'**
  String get propertyRole;

  /// Role: owner-occupier.
  ///
  /// In en, this message translates to:
  /// **'I live in my own place'**
  String get propertyRoleOwn;

  /// Role: tenant.
  ///
  /// In en, this message translates to:
  /// **'I rent it and report bills to the landlord'**
  String get propertyRoleTenant;

  /// Role: landlord.
  ///
  /// In en, this message translates to:
  /// **'I rent it out'**
  String get propertyRoleLandlord;

  /// Wizard progress in the app bar.
  ///
  /// In en, this message translates to:
  /// **'Step {step} of {total}'**
  String onboardingStep(int step, int total);

  /// Wizard step 1 title.
  ///
  /// In en, this message translates to:
  /// **'Your place'**
  String get onboardingPlaceTitle;

  /// Wizard step 1 hint.
  ///
  /// In en, this message translates to:
  /// **'Area and residents are used to split bills that are not metered.'**
  String get onboardingPlaceBody;

  /// Wizard step 2 title.
  ///
  /// In en, this message translates to:
  /// **'Your meters'**
  String get onboardingMetersTitle;

  /// Wizard step 2 hint.
  ///
  /// In en, this message translates to:
  /// **'Tick the meters you have and enter what they show today. Serial numbers can be added later.'**
  String get onboardingMetersBody;

  /// Meters tab when no property exists.
  ///
  /// In en, this message translates to:
  /// **'Add your place first, then its meters.'**
  String get metersNoPlaceBody;

  /// Button that opens the new meter form.
  ///
  /// In en, this message translates to:
  /// **'Add meter'**
  String get meterAdd;

  /// Title of the new meter form.
  ///
  /// In en, this message translates to:
  /// **'New meter'**
  String get meterAddTitle;

  /// Title of the meter edit form.
  ///
  /// In en, this message translates to:
  /// **'Edit meter'**
  String get meterEditTitle;

  /// Meter type.
  ///
  /// In en, this message translates to:
  /// **'Cold water'**
  String get meterTypeColdWater;

  /// Meter type.
  ///
  /// In en, this message translates to:
  /// **'Hot water'**
  String get meterTypeHotWater;

  /// Meter type.
  ///
  /// In en, this message translates to:
  /// **'Electricity'**
  String get meterTypeElectricity;

  /// Meter type.
  ///
  /// In en, this message translates to:
  /// **'Gas'**
  String get meterTypeGas;

  /// Meter type: heat meter.
  ///
  /// In en, this message translates to:
  /// **'Heat'**
  String get meterTypeHeat;

  /// Meter type field label.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get meterType;

  /// Helper under the disabled type field.
  ///
  /// In en, this message translates to:
  /// **'To change the type, delete the meter and add a new one'**
  String get meterTypeLocked;

  /// Heading of the electricity zone scheme choice.
  ///
  /// In en, this message translates to:
  /// **'Tariff'**
  String get meterScheme;

  /// Scheme: one tariff.
  ///
  /// In en, this message translates to:
  /// **'Single'**
  String get meterSchemeSingle;

  /// Scheme: day and night tariffs.
  ///
  /// In en, this message translates to:
  /// **'Day/night'**
  String get meterSchemeDayNight;

  /// Date the new scheme starts.
  ///
  /// In en, this message translates to:
  /// **'New tariff since'**
  String get meterSchemeSince;

  /// Helper for the scheme start date.
  ///
  /// In en, this message translates to:
  /// **'Earlier months keep the old tariff'**
  String get meterSchemeSinceHelper;

  /// Reading at installation or first use in the app.
  ///
  /// In en, this message translates to:
  /// **'Starting reading'**
  String get meterInitialReading;

  /// Day-zone starting reading.
  ///
  /// In en, this message translates to:
  /// **'Starting reading, day'**
  String get meterInitialReadingDay;

  /// Night-zone starting reading.
  ///
  /// In en, this message translates to:
  /// **'Starting reading, night'**
  String get meterInitialReadingNight;

  /// Wizard reading field.
  ///
  /// In en, this message translates to:
  /// **'Reading today'**
  String get meterReadingNow;

  /// Wizard day-zone reading field.
  ///
  /// In en, this message translates to:
  /// **'Day reading today'**
  String get meterReadingDay;

  /// Wizard night-zone reading field.
  ///
  /// In en, this message translates to:
  /// **'Night reading today'**
  String get meterReadingNight;

  /// Date of the starting reading.
  ///
  /// In en, this message translates to:
  /// **'Starting reading date'**
  String get meterInstalledAt;

  /// Helper for the starting date.
  ///
  /// In en, this message translates to:
  /// **'When the meter was installed or first read'**
  String get meterInstalledAtHelper;

  /// Meter serial number field.
  ///
  /// In en, this message translates to:
  /// **'Serial number'**
  String get meterSerial;

  /// Serial number in the meter list.
  ///
  /// In en, this message translates to:
  /// **'No. {serial}'**
  String meterSerialShort(String serial);

  /// Section with the unit and number of drums.
  ///
  /// In en, this message translates to:
  /// **'Meter face'**
  String get meterFace;

  /// Subtitle of the meter face section.
  ///
  /// In en, this message translates to:
  /// **'Unit and number of digits'**
  String get meterFaceHelper;

  /// Unit of measure field.
  ///
  /// In en, this message translates to:
  /// **'Unit'**
  String get meterUnit;

  /// Validation error.
  ///
  /// In en, this message translates to:
  /// **'Enter a unit'**
  String get meterUnitRequired;

  /// Number of black drums.
  ///
  /// In en, this message translates to:
  /// **'Whole digits'**
  String get meterDigits;

  /// Number of red (fractional) drums.
  ///
  /// In en, this message translates to:
  /// **'Red digits'**
  String get meterFractionDigits;

  /// Delete confirmation title.
  ///
  /// In en, this message translates to:
  /// **'Delete {meter} meter?'**
  String meterDeleteTitle(String meter);

  /// Delete confirmation text.
  ///
  /// In en, this message translates to:
  /// **'It disappears from the list and from future bills.'**
  String get meterDeleteBody;

  /// Validation error.
  ///
  /// In en, this message translates to:
  /// **'A reading cannot be negative'**
  String get readingErrorNegative;

  /// Validation error: too many whole digits.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{The meter has 1 whole digit} other{The meter has {count} whole digits}}'**
  String readingErrorTooManyDigits(int count);

  /// Validation error: too many decimal places.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{The meter shows whole numbers only} =1{The meter has 1 red digit} other{The meter has {count} red digits}}'**
  String readingErrorTooManyFractionDigits(int count);

  /// Validation error for a malformed number.
  ///
  /// In en, this message translates to:
  /// **'Enter a number, for example 142.371'**
  String get numberInvalid;

  /// Unit: cubic meters.
  ///
  /// In en, this message translates to:
  /// **'m³'**
  String get unitCubicMeters;

  /// No description provided for @unitCubicMetersPerYear.
  ///
  /// In en, this message translates to:
  /// **'m³/yr'**
  String get unitCubicMetersPerYear;

  /// Unit: kilowatt-hours.
  ///
  /// In en, this message translates to:
  /// **'kWh'**
  String get unitKilowattHours;

  /// Unit: gigacalories.
  ///
  /// In en, this message translates to:
  /// **'Gcal'**
  String get unitGigacalories;

  /// Unit: square meters.
  ///
  /// In en, this message translates to:
  /// **'m²'**
  String get unitSquareMeters;

  /// Helper under optional fields.
  ///
  /// In en, this message translates to:
  /// **'Optional'**
  String get optional;

  /// Save button.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// Snackbar when saving fails.
  ///
  /// In en, this message translates to:
  /// **'Could not save. Try again.'**
  String get saveFailed;

  /// Cancel button.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// Delete button.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// Wizard back button.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get back;

  /// Wizard next button.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get next;

  /// Wizard finish button.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get done;

  /// Reading source: typed by the user.
  ///
  /// In en, this message translates to:
  /// **'Typed'**
  String get readingSourceManual;

  /// Reading source: recognized from a photo.
  ///
  /// In en, this message translates to:
  /// **'Scanned'**
  String get readingSourceOcr;

  /// Reading source: recognized, then corrected.
  ///
  /// In en, this message translates to:
  /// **'Corrected'**
  String get readingSourceOcrEdited;

  /// Date validation error.
  ///
  /// In en, this message translates to:
  /// **'This is before the meter\'s starting reading'**
  String get readingDateBeforeStart;

  /// Date validation error.
  ///
  /// In en, this message translates to:
  /// **'The date cannot be in the future'**
  String get readingDateInFuture;

  /// Date validation error.
  ///
  /// In en, this message translates to:
  /// **'There is already a reading on this day. Edit it instead.'**
  String get readingDateDuplicate;

  /// Value is below the previous reading.
  ///
  /// In en, this message translates to:
  /// **'This is lower than the previous reading {value}. Check the digits or replace the meter.'**
  String readingBelowPrevious(String value);

  /// Value is above a later reading.
  ///
  /// In en, this message translates to:
  /// **'This is higher than the next reading {value}. Check the digits.'**
  String readingAboveNext(String value);

  /// Delete confirmation title.
  ///
  /// In en, this message translates to:
  /// **'Delete this reading?'**
  String get readingDeleteTitle;

  /// Delete confirmation text.
  ///
  /// In en, this message translates to:
  /// **'Consumption is recalculated from the readings around it.'**
  String get readingDeleteBody;

  /// Unusual consumption warning.
  ///
  /// In en, this message translates to:
  /// **'That is over {factor} times your usual consumption. Check the digits before saving.'**
  String readingAnomaly(int factor);

  /// Unusually low consumption warning.
  ///
  /// In en, this message translates to:
  /// **'That is far below your usual consumption. Check the digits before saving.'**
  String get readingAnomalyLow;

  /// Warning: a recognized value gives unusual consumption.
  ///
  /// In en, this message translates to:
  /// **'The scanned value is far from your usual consumption. Compare it with the drums before saving.'**
  String get readingAnomalyScanned;

  /// Warning: months without a reading before this one.
  ///
  /// In en, this message translates to:
  /// **'No reading for {months}: the usage covers that time too.'**
  String readingMissedMonths(String months);

  /// Moves the reading to the last day of the missed month.
  ///
  /// In en, this message translates to:
  /// **'Record for {date}'**
  String readingMoveToDate(String date);

  /// Reading form: the supplier window is open now.
  ///
  /// In en, this message translates to:
  /// **'The supplier takes readings until {date}'**
  String readingSupplierUntil(String date);

  /// Reading form: the next supplier window.
  ///
  /// In en, this message translates to:
  /// **'The supplier takes readings {from} – {to}'**
  String readingSupplierWindow(String from, String to);

  /// Reading value field.
  ///
  /// In en, this message translates to:
  /// **'Reading'**
  String get readingValue;

  /// Day zone value.
  ///
  /// In en, this message translates to:
  /// **'Day reading'**
  String get readingValueDay;

  /// Night zone value.
  ///
  /// In en, this message translates to:
  /// **'Night reading'**
  String get readingValueNight;

  /// Reading date field.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get readingDate;

  /// Photo section title.
  ///
  /// In en, this message translates to:
  /// **'Photo'**
  String get readingPhoto;

  /// Opens the camera.
  ///
  /// In en, this message translates to:
  /// **'Take photo'**
  String get readingPhotoTake;

  /// Opens the gallery.
  ///
  /// In en, this message translates to:
  /// **'From gallery'**
  String get readingPhotoPick;

  /// Removes the attached photo.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get readingPhotoRemove;

  /// Reading note field.
  ///
  /// In en, this message translates to:
  /// **'Note'**
  String get readingNote;

  /// Button that opens the new reading form.
  ///
  /// In en, this message translates to:
  /// **'Add reading'**
  String get readingAdd;

  /// Label of the latest reading in the list.
  ///
  /// In en, this message translates to:
  /// **'Last reading'**
  String get readingLatest;

  /// Latest day reading.
  ///
  /// In en, this message translates to:
  /// **'Last reading, day'**
  String get readingLatestDay;

  /// Latest night reading.
  ///
  /// In en, this message translates to:
  /// **'Last reading, night'**
  String get readingLatestNight;

  /// Menu item.
  ///
  /// In en, this message translates to:
  /// **'Replace meter'**
  String get meterReplace;

  /// Chart section title.
  ///
  /// In en, this message translates to:
  /// **'Consumption'**
  String get meterUsageTitle;

  /// Reading history section title.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get meterHistoryTitle;

  /// Link to the meter this one replaced.
  ///
  /// In en, this message translates to:
  /// **'Previous meter'**
  String get meterPrevious;

  /// Meter has only its starting reading.
  ///
  /// In en, this message translates to:
  /// **'Started on {date}'**
  String meterStartedOn(String date);

  /// Date of the latest reading.
  ///
  /// In en, this message translates to:
  /// **'Last read on {date}'**
  String meterLastReadOn(String date);

  /// Shown on a replaced meter.
  ///
  /// In en, this message translates to:
  /// **'This meter was replaced. Its history is kept for past bills.'**
  String get meterReplacedNote;

  /// Replace screen title.
  ///
  /// In en, this message translates to:
  /// **'Replace {meter} meter'**
  String meterReplaceTitle(String meter);

  /// Explains replacement.
  ///
  /// In en, this message translates to:
  /// **'The old meter keeps its history. The new one starts from its own reading, so the swap never shows negative consumption.'**
  String get meterReplaceBody;

  /// Replacement date field.
  ///
  /// In en, this message translates to:
  /// **'Replacement date'**
  String get meterReplaceDate;

  /// Replacement date validation.
  ///
  /// In en, this message translates to:
  /// **'The old meter has readings after this date'**
  String get meterReplaceDateTooEarly;

  /// Section title.
  ///
  /// In en, this message translates to:
  /// **'Old meter'**
  String get meterReplaceOld;

  /// Old meter final reading.
  ///
  /// In en, this message translates to:
  /// **'Final reading'**
  String get meterReplaceFinal;

  /// Helper under the final reading.
  ///
  /// In en, this message translates to:
  /// **'Optional. Counts towards this month\'s bill.'**
  String get meterReplaceFinalHelper;

  /// Section title.
  ///
  /// In en, this message translates to:
  /// **'New meter'**
  String get meterReplaceNew;

  /// Tariffs screen and its entry in More.
  ///
  /// In en, this message translates to:
  /// **'Tariffs'**
  String get tariffsTitle;

  /// Subtitle of the Tariffs entry in More.
  ///
  /// In en, this message translates to:
  /// **'Prices and regular payments'**
  String get tariffsSubtitle;

  /// Tariffs screen with no charges.
  ///
  /// In en, this message translates to:
  /// **'No charges yet'**
  String get tariffsEmptyTitle;

  /// No description provided for @tariffsEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Add what you pay every month: utilities by meter, rent, heating and other fees. Tap a suggestion to start.'**
  String get tariffsEmptyBody;

  /// Section of one-tap charge suggestions.
  ///
  /// In en, this message translates to:
  /// **'Suggested'**
  String get tariffsSuggested;

  /// No description provided for @chargeAdd.
  ///
  /// In en, this message translates to:
  /// **'Add charge'**
  String get chargeAdd;

  /// No description provided for @chargeAddTitle.
  ///
  /// In en, this message translates to:
  /// **'New charge'**
  String get chargeAddTitle;

  /// No description provided for @chargeEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit charge'**
  String get chargeEditTitle;

  /// Charge kind field.
  ///
  /// In en, this message translates to:
  /// **'How it’s calculated'**
  String get chargeKind;

  /// No description provided for @chargeKindLocked.
  ///
  /// In en, this message translates to:
  /// **'The calculation can’t be changed after saving. Delete the charge and add a new one instead.'**
  String get chargeKindLocked;

  /// No description provided for @chargeKindPerUnit.
  ///
  /// In en, this message translates to:
  /// **'By meter'**
  String get chargeKindPerUnit;

  /// No description provided for @chargeKindPerArea.
  ///
  /// In en, this message translates to:
  /// **'Per m² of area'**
  String get chargeKindPerArea;

  /// No description provided for @chargeKindFixed.
  ///
  /// In en, this message translates to:
  /// **'Fixed monthly amount'**
  String get chargeKindFixed;

  /// No description provided for @chargeKindPerPerson.
  ///
  /// In en, this message translates to:
  /// **'Per resident'**
  String get chargeKindPerPerson;

  /// No description provided for @chargeKindPerCapacity.
  ///
  /// In en, this message translates to:
  /// **'By annual capacity (gas distribution)'**
  String get chargeKindPerCapacity;

  /// No description provided for @chargeTitle.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get chargeTitle;

  /// No description provided for @chargeTitleRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter a name'**
  String get chargeTitleRequired;

  /// Default title of a day-zone charge.
  ///
  /// In en, this message translates to:
  /// **'{meter}, day'**
  String chargeTitleDay(String meter);

  /// Default title of a night-zone charge.
  ///
  /// In en, this message translates to:
  /// **'{meter}, night'**
  String chargeTitleNight(String meter);

  /// No description provided for @chargeMeter.
  ///
  /// In en, this message translates to:
  /// **'Meter'**
  String get chargeMeter;

  /// No description provided for @chargeMeterRequired.
  ///
  /// In en, this message translates to:
  /// **'No meters yet. Add one on the Meters tab first.'**
  String get chargeMeterRequired;

  /// Day/night zone billed by a charge.
  ///
  /// In en, this message translates to:
  /// **'Zone'**
  String get chargeZone;

  /// Both zones at one price.
  ///
  /// In en, this message translates to:
  /// **'Both'**
  String get chargeZoneAny;

  /// No description provided for @chargeZoneDay.
  ///
  /// In en, this message translates to:
  /// **'Day'**
  String get chargeZoneDay;

  /// No description provided for @chargeZoneNight.
  ///
  /// In en, this message translates to:
  /// **'Night'**
  String get chargeZoneNight;

  /// No description provided for @chargePrice.
  ///
  /// In en, this message translates to:
  /// **'Price'**
  String get chargePrice;

  /// No description provided for @chargePriceInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a price with up to {digits} decimal places'**
  String chargePriceInvalid(int digits);

  /// No description provided for @chargeValidFrom.
  ///
  /// In en, this message translates to:
  /// **'Price applies from'**
  String get chargeValidFrom;

  /// No description provided for @chargeAllYear.
  ///
  /// In en, this message translates to:
  /// **'All year'**
  String get chargeAllYear;

  /// No description provided for @chargeSeasonHelper.
  ///
  /// In en, this message translates to:
  /// **'Turn off to bill only in some months, like heating.'**
  String get chargeSeasonHelper;

  /// No description provided for @chargeMonthsRequired.
  ///
  /// In en, this message translates to:
  /// **'Pick at least one month'**
  String get chargeMonthsRequired;

  /// No description provided for @chargeAreaMissing.
  ///
  /// In en, this message translates to:
  /// **'Set the area in the property settings so this charge can be calculated.'**
  String get chargeAreaMissing;

  /// Field of a per-capacity charge: contracted gas capacity in m³ a year.
  ///
  /// In en, this message translates to:
  /// **'Annual capacity'**
  String get chargeCapacity;

  /// No description provided for @chargeCapacityHelper.
  ///
  /// In en, this message translates to:
  /// **'Usually your consumption over the last gas year (October to September). It is on the gas distribution bill or in the operator’s online account. Each month: capacity ÷ 12 × price.'**
  String get chargeCapacityHelper;

  /// No description provided for @chargeCapacityInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter m³ a year, for example 1200'**
  String get chargeCapacityInvalid;

  /// No description provided for @chargeRates.
  ///
  /// In en, this message translates to:
  /// **'Price history'**
  String get chargeRates;

  /// No description provided for @chargeRateAdd.
  ///
  /// In en, this message translates to:
  /// **'New price'**
  String get chargeRateAdd;

  /// Start date of a price.
  ///
  /// In en, this message translates to:
  /// **'since {date}'**
  String chargeRateSince(String date);

  /// The price in effect today.
  ///
  /// In en, this message translates to:
  /// **'current'**
  String get chargeRateCurrent;

  /// A price that starts later.
  ///
  /// In en, this message translates to:
  /// **'upcoming'**
  String get chargeRateUpcoming;

  /// No description provided for @chargeRateDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this price?'**
  String get chargeRateDeleteTitle;

  /// No description provided for @chargeDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete “{charge}”?'**
  String chargeDeleteTitle(String charge);

  /// No description provided for @chargeDeleteBody.
  ///
  /// In en, this message translates to:
  /// **'Closed months keep their amounts.'**
  String get chargeDeleteBody;

  /// No description provided for @chargePresetRent.
  ///
  /// In en, this message translates to:
  /// **'Rent'**
  String get chargePresetRent;

  /// No description provided for @chargePresetHeating.
  ///
  /// In en, this message translates to:
  /// **'Heating'**
  String get chargePresetHeating;

  /// No description provided for @chargePresetMaintenance.
  ///
  /// In en, this message translates to:
  /// **'Building maintenance'**
  String get chargePresetMaintenance;

  /// No description provided for @chargePresetGasDistribution.
  ///
  /// In en, this message translates to:
  /// **'Gas distribution'**
  String get chargePresetGasDistribution;

  /// No description provided for @chargePresetGarbage.
  ///
  /// In en, this message translates to:
  /// **'Waste collection'**
  String get chargePresetGarbage;

  /// No description provided for @chargePresetInternet.
  ///
  /// In en, this message translates to:
  /// **'Internet'**
  String get chargePresetInternet;

  /// Price per month, as in ₴/month.
  ///
  /// In en, this message translates to:
  /// **'month'**
  String get unitMonth;

  /// Price per resident, as in ₴/person.
  ///
  /// In en, this message translates to:
  /// **'person'**
  String get unitPerson;

  /// No description provided for @statementStatusDraft.
  ///
  /// In en, this message translates to:
  /// **'Draft'**
  String get statementStatusDraft;

  /// Status of a closed bill.
  ///
  /// In en, this message translates to:
  /// **'Closed'**
  String get statementStatusClosed;

  /// Status of a paid bill.
  ///
  /// In en, this message translates to:
  /// **'Paid'**
  String get statementStatusPaid;

  /// No description provided for @statementTotal.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get statementTotal;

  /// Total while some readings are missing.
  ///
  /// In en, this message translates to:
  /// **'Estimated total'**
  String get statementEstimate;

  /// No description provided for @statementLinesMissing.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{{count} line still needs data} other{{count} lines still need data}}'**
  String statementLinesMissing(int count);

  /// No description provided for @statementClosedOn.
  ///
  /// In en, this message translates to:
  /// **'Closed on {date}'**
  String statementClosedOn(String date);

  /// No description provided for @statementMissingReading.
  ///
  /// In en, this message translates to:
  /// **'No reading this month'**
  String get statementMissingReading;

  /// No description provided for @statementMissingArea.
  ///
  /// In en, this message translates to:
  /// **'The area of the place is not set'**
  String get statementMissingArea;

  /// No description provided for @statementMissingCapacity.
  ///
  /// In en, this message translates to:
  /// **'The annual capacity is not set'**
  String get statementMissingCapacity;

  /// Button that opens the reading form.
  ///
  /// In en, this message translates to:
  /// **'Enter'**
  String get statementEnterReading;

  /// Button that opens the property settings.
  ///
  /// In en, this message translates to:
  /// **'Set area'**
  String get statementSetArea;

  /// No description provided for @statementSetCapacity.
  ///
  /// In en, this message translates to:
  /// **'Set'**
  String get statementSetCapacity;

  /// No description provided for @statementNoCharges.
  ///
  /// In en, this message translates to:
  /// **'Nothing to bill yet'**
  String get statementNoCharges;

  /// No description provided for @statementNoChargesBody.
  ///
  /// In en, this message translates to:
  /// **'Add tariffs to see the bill for the month.'**
  String get statementNoChargesBody;

  /// No description provided for @statementAdjustHint.
  ///
  /// In en, this message translates to:
  /// **'Tap a line to adjust it, for example after a recalculation or for a discount.'**
  String get statementAdjustHint;

  /// No description provided for @statementAdjustment.
  ///
  /// In en, this message translates to:
  /// **'Adjustment {amount}'**
  String statementAdjustment(String amount);

  /// No description provided for @statementAdjustTitle.
  ///
  /// In en, this message translates to:
  /// **'Adjust “{line}”'**
  String statementAdjustTitle(String line);

  /// No description provided for @statementAdjustAmount.
  ///
  /// In en, this message translates to:
  /// **'Amount to add'**
  String get statementAdjustAmount;

  /// No description provided for @statementAdjustAmountHelper.
  ///
  /// In en, this message translates to:
  /// **'Use a minus for a discount or a refund. Empty removes the adjustment.'**
  String get statementAdjustAmountHelper;

  /// No description provided for @statementAdjustComment.
  ///
  /// In en, this message translates to:
  /// **'Comment'**
  String get statementAdjustComment;

  /// No description provided for @statementAmountInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter an amount with up to 2 decimal places'**
  String get statementAmountInvalid;

  /// No description provided for @statementClose.
  ///
  /// In en, this message translates to:
  /// **'Close month'**
  String get statementClose;

  /// No description provided for @statementCloseTitle.
  ///
  /// In en, this message translates to:
  /// **'Close {period}?'**
  String statementCloseTitle(String period);

  /// No description provided for @statementCloseBody.
  ///
  /// In en, this message translates to:
  /// **'The bill will be fixed: later changes to readings and tariffs won’t alter it. You can reopen it.'**
  String get statementCloseBody;

  /// No description provided for @statementCloseBlocked.
  ///
  /// In en, this message translates to:
  /// **'Fill in the missing lines to close the month.'**
  String get statementCloseBlocked;

  /// No description provided for @statementReopen.
  ///
  /// In en, this message translates to:
  /// **'Reopen'**
  String get statementReopen;

  /// No description provided for @statementMarkUnpaid.
  ///
  /// In en, this message translates to:
  /// **'Clear payments'**
  String get statementMarkUnpaid;

  /// No description provided for @statementPaidDate.
  ///
  /// In en, this message translates to:
  /// **'Paid on'**
  String get statementPaidDate;

  /// No description provided for @statementPaidAmount.
  ///
  /// In en, this message translates to:
  /// **'Amount paid'**
  String get statementPaidAmount;

  /// Report screen title.
  ///
  /// In en, this message translates to:
  /// **'Report'**
  String get reportTitle;

  /// Report range: last N months.
  ///
  /// In en, this message translates to:
  /// **'{months} mo'**
  String reportRangeMonths(int months);

  /// Report range: all time.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get reportRangeAll;

  /// Report tile: total for the period.
  ///
  /// In en, this message translates to:
  /// **'Spent'**
  String get reportTotal;

  /// Report tile: average month.
  ///
  /// In en, this message translates to:
  /// **'Per month'**
  String get reportAverage;

  /// Report tile: the most expensive month.
  ///
  /// In en, this message translates to:
  /// **'Highest'**
  String get reportMax;

  /// Report section: stacked bars per month.
  ///
  /// In en, this message translates to:
  /// **'By month'**
  String get reportByMonth;

  /// Caption under the month chart.
  ///
  /// In en, this message translates to:
  /// **'Dashed line: average month, {amount}'**
  String reportAverageLine(String amount);

  /// Report section: shares of services.
  ///
  /// In en, this message translates to:
  /// **'By service'**
  String get reportShares;

  /// Report section: which months have full data.
  ///
  /// In en, this message translates to:
  /// **'Data completeness'**
  String get reportData;

  /// Legend: every line has an amount.
  ///
  /// In en, this message translates to:
  /// **'Complete'**
  String get reportDataComplete;

  /// Legend: some lines lack data.
  ///
  /// In en, this message translates to:
  /// **'Estimate'**
  String get reportDataPartial;

  /// Legend: nothing billed.
  ///
  /// In en, this message translates to:
  /// **'No bill'**
  String get reportDataEmpty;

  /// Report section: usage charts per meter.
  ///
  /// In en, this message translates to:
  /// **'Usage by meter'**
  String get reportUsage;

  /// Report empty state.
  ///
  /// In en, this message translates to:
  /// **'No bills in this period yet'**
  String get reportEmpty;

  /// No description provided for @monthOpenBill.
  ///
  /// In en, this message translates to:
  /// **'Open bill'**
  String get monthOpenBill;

  /// No description provided for @monthPrevious.
  ///
  /// In en, this message translates to:
  /// **'Previous month'**
  String get monthPrevious;

  /// No description provided for @monthNext.
  ///
  /// In en, this message translates to:
  /// **'Next month'**
  String get monthNext;

  /// No description provided for @monthReadingsDue.
  ///
  /// In en, this message translates to:
  /// **'Readings to enter'**
  String get monthReadingsDue;

  /// Title of the card that explains how the bill changed.
  ///
  /// In en, this message translates to:
  /// **'Against last month'**
  String get billChangeTitle;

  /// The bill is the same as last month.
  ///
  /// In en, this message translates to:
  /// **'No change'**
  String get billChangeNone;

  /// Change cause: more or less consumed, at last month’s price.
  ///
  /// In en, this message translates to:
  /// **'Usage'**
  String get billChangeUsage;

  /// Change cause: prices changed.
  ///
  /// In en, this message translates to:
  /// **'Tariffs'**
  String get billChangeTariff;

  /// Change cause: fixed charges such as subscription fees changed.
  ///
  /// In en, this message translates to:
  /// **'Fixed charges'**
  String get billChangeFixed;

  /// Change cause: charges not billed last month.
  ///
  /// In en, this message translates to:
  /// **'New charges'**
  String get billChangeAdded;

  /// Change cause: charges billed last month only.
  ///
  /// In en, this message translates to:
  /// **'Charges gone'**
  String get billChangeRemoved;

  /// Change cause: manual adjustments differ.
  ///
  /// In en, this message translates to:
  /// **'Adjustments'**
  String get billChangeAdjustments;

  /// Note under the change breakdown.
  ///
  /// In en, this message translates to:
  /// **'Lines still missing data in either month are left out.'**
  String get billChangeIncomplete;

  /// Meter round card when every meter is read this month.
  ///
  /// In en, this message translates to:
  /// **'All readings are in'**
  String get monthRoundDone;

  /// Meter round progress.
  ///
  /// In en, this message translates to:
  /// **'{done} of {total}'**
  String monthRoundProgress(int done, int total);

  /// Opens the camera for the next meter to read.
  ///
  /// In en, this message translates to:
  /// **'Scan {meter}'**
  String monthRoundNext(String meter);

  /// Change in consumption, like +12 %.
  ///
  /// In en, this message translates to:
  /// **'{value} %'**
  String monthChangePercent(String value);

  /// Tooltip of the consumption change chip.
  ///
  /// In en, this message translates to:
  /// **'Daily consumption against the reading before'**
  String get monthChangeHint;

  /// Chip: the reading is sent to the supplier.
  ///
  /// In en, this message translates to:
  /// **'Sent'**
  String get monthSubmitSent;

  /// Chip: the supplier takes readings now.
  ///
  /// In en, this message translates to:
  /// **'Send by {date}'**
  String monthSubmitDue(String date);

  /// Chip: the supplier window opens later.
  ///
  /// In en, this message translates to:
  /// **'Send from {date}'**
  String monthSubmitLater(String date);

  /// No description provided for @remindersTitle.
  ///
  /// In en, this message translates to:
  /// **'Reminders'**
  String get remindersTitle;

  /// No description provided for @remindersSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Meter readings and payment'**
  String get remindersSubtitle;

  /// No description provided for @reminderReadings.
  ///
  /// In en, this message translates to:
  /// **'Read the meters'**
  String get reminderReadings;

  /// No description provided for @reminderReadingsBody.
  ///
  /// In en, this message translates to:
  /// **'On the chosen day, and on the last day of the month if a reading is still missing.'**
  String get reminderReadingsBody;

  /// No description provided for @reminderPayment.
  ///
  /// In en, this message translates to:
  /// **'Pay the bill'**
  String get reminderPayment;

  /// No description provided for @reminderPaymentBody.
  ///
  /// In en, this message translates to:
  /// **'Two days before the due day, on it, and once the day after if the bill isn’t paid in full.'**
  String get reminderPaymentBody;

  /// No description provided for @reminderDay.
  ///
  /// In en, this message translates to:
  /// **'Day of the month'**
  String get reminderDay;

  /// A month's bill is due on this day of the following month.
  ///
  /// In en, this message translates to:
  /// **'Due day of the next month'**
  String get reminderDueDay;

  /// No description provided for @reminderTime.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get reminderTime;

  /// No description provided for @remindersQuietHours.
  ///
  /// In en, this message translates to:
  /// **'No notifications from 22:00 to 8:00, and at most one a day.'**
  String get remindersQuietHours;

  /// No description provided for @remindersPermissionDenied.
  ///
  /// In en, this message translates to:
  /// **'Notifications are off for PayRent. Turn them on in Android settings.'**
  String get remindersPermissionDenied;

  /// Android notification channel.
  ///
  /// In en, this message translates to:
  /// **'Meter readings'**
  String get notificationChannelReadings;

  /// Android notification channel.
  ///
  /// In en, this message translates to:
  /// **'Payments'**
  String get notificationChannelPayments;

  /// No description provided for @notifyReadingsDueTitle.
  ///
  /// In en, this message translates to:
  /// **'Time to read your meters'**
  String get notifyReadingsDueTitle;

  /// No description provided for @notifyReadingsDueBody.
  ///
  /// In en, this message translates to:
  /// **'{month}: {count, plural, one{{count} meter} other{{count} meters}} to read'**
  String notifyReadingsDueBody(String month, int count);

  /// No description provided for @notifyReadingMissingTitle.
  ///
  /// In en, this message translates to:
  /// **'{meter} reading is still missing'**
  String notifyReadingMissingTitle(String meter);

  /// No description provided for @notifyReadingsMissingTitle.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{{count} reading is still missing} other{{count} readings are still missing}}'**
  String notifyReadingsMissingTitle(int count);

  /// No description provided for @notifyReadingsMissingBody.
  ///
  /// In en, this message translates to:
  /// **'Enter them to close the month.'**
  String get notifyReadingsMissingBody;

  /// No description provided for @notifyPaymentTitle.
  ///
  /// In en, this message translates to:
  /// **'{month} bill: {amount}'**
  String notifyPaymentTitle(String month, String amount);

  /// No description provided for @notifyPaymentDueOn.
  ///
  /// In en, this message translates to:
  /// **'Due on {date}'**
  String notifyPaymentDueOn(String date);

  /// No description provided for @notifyPaymentDueToday.
  ///
  /// In en, this message translates to:
  /// **'Due today'**
  String get notifyPaymentDueToday;

  /// No description provided for @notifyOverdueTitle.
  ///
  /// In en, this message translates to:
  /// **'{month} bill is overdue'**
  String notifyOverdueTitle(String month);

  /// No description provided for @notifyOverdueBody.
  ///
  /// In en, this message translates to:
  /// **'{amount} was due on {date}'**
  String notifyOverdueBody(String amount, String date);

  /// No description provided for @notifyAlso.
  ///
  /// In en, this message translates to:
  /// **'Also: {text}'**
  String notifyAlso(String text);

  /// Notification button: opens the camera for the meter's reading.
  ///
  /// In en, this message translates to:
  /// **'Scan'**
  String get notifyActionScan;

  /// Notification button: opens the bill with the payment dialog.
  ///
  /// In en, this message translates to:
  /// **'Mark as paid'**
  String get notifyActionPay;

  /// Notification button: hides the reminder until the same time tomorrow.
  ///
  /// In en, this message translates to:
  /// **'Remind tomorrow'**
  String get notifyActionSnooze;

  /// Status of a closed bill with no payments.
  ///
  /// In en, this message translates to:
  /// **'Unpaid'**
  String get statementStatusUnpaid;

  /// Status of a bill paid only in part.
  ///
  /// In en, this message translates to:
  /// **'Underpaid'**
  String get statementStatusUnderpaid;

  /// Status of a bill paid more than its total.
  ///
  /// In en, this message translates to:
  /// **'Overpaid'**
  String get statementStatusOverpaid;

  /// No description provided for @statementPaidOf.
  ///
  /// In en, this message translates to:
  /// **'Paid {paid} of {total}'**
  String statementPaidOf(String paid, String total);

  /// No description provided for @statementLeftToPay.
  ///
  /// In en, this message translates to:
  /// **'{amount} left to pay'**
  String statementLeftToPay(String amount);

  /// No description provided for @statementOverpaidBy.
  ///
  /// In en, this message translates to:
  /// **'Overpaid by {amount}'**
  String statementOverpaidBy(String amount);

  /// No description provided for @statementLastPayment.
  ///
  /// In en, this message translates to:
  /// **'Last payment on {date}'**
  String statementLastPayment(String date);

  /// No description provided for @statementAddPayment.
  ///
  /// In en, this message translates to:
  /// **'Add payment'**
  String get statementAddPayment;

  /// No description provided for @billsSummaryTitle.
  ///
  /// In en, this message translates to:
  /// **'Closed bills'**
  String get billsSummaryTitle;

  /// No description provided for @billsSummaryAttention.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Everything is paid} one{{count} bill needs payment} other{{count} bills need payment}}'**
  String billsSummaryAttention(int count);

  /// Export preview screen title and bill screen action.
  ///
  /// In en, this message translates to:
  /// **'Send bill'**
  String get exportTitle;

  /// No description provided for @exportFormatPdf.
  ///
  /// In en, this message translates to:
  /// **'PDF'**
  String get exportFormatPdf;

  /// Export format: a PNG picture for messengers.
  ///
  /// In en, this message translates to:
  /// **'Image'**
  String get exportFormatImage;

  /// Export format: a plain-text message.
  ///
  /// In en, this message translates to:
  /// **'Text'**
  String get exportFormatText;

  /// Hint above the text message options.
  ///
  /// In en, this message translates to:
  /// **'A ready message for Telegram, Viber or WhatsApp. What you leave out is remembered for this property.'**
  String get exportTextHint;

  /// Switch: include meter values in the message.
  ///
  /// In en, this message translates to:
  /// **'Meter values (previous → current)'**
  String get exportTextReadings;

  /// Copies the message.
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get exportCopy;

  /// Snack bar after copying the message.
  ///
  /// In en, this message translates to:
  /// **'Message copied'**
  String get exportCopied;

  /// Signature at the end of a bill message.
  ///
  /// In en, this message translates to:
  /// **'Calculated in PayRent'**
  String get messageSignature;

  /// No description provided for @exportLanguage.
  ///
  /// In en, this message translates to:
  /// **'Document language'**
  String get exportLanguage;

  /// No description provided for @exportPhotos.
  ///
  /// In en, this message translates to:
  /// **'Meter photos'**
  String get exportPhotos;

  /// No description provided for @exportPhotosCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No photos this month} one{{count} photo} other{{count} photos}}'**
  String exportPhotosCount(int count);

  /// No description provided for @exportPdfHint.
  ///
  /// In en, this message translates to:
  /// **'The PDF holds the same, with full-size photos on their own pages.'**
  String get exportPdfHint;

  /// No description provided for @exportImageHint.
  ///
  /// In en, this message translates to:
  /// **'A compact picture for messengers, with photo thumbnails.'**
  String get exportImageHint;

  /// No description provided for @exportShare.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get exportShare;

  /// No description provided for @exportFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t create the file. Try again.'**
  String get exportFailed;

  /// Exported document subtitle under the month.
  ///
  /// In en, this message translates to:
  /// **'Utility bill'**
  String get docSubtitle;

  /// No description provided for @docCharges.
  ///
  /// In en, this message translates to:
  /// **'Charges'**
  String get docCharges;

  /// No description provided for @docService.
  ///
  /// In en, this message translates to:
  /// **'Service'**
  String get docService;

  /// No description provided for @docCalculation.
  ///
  /// In en, this message translates to:
  /// **'Calculation'**
  String get docCalculation;

  /// No description provided for @docAmount.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get docAmount;

  /// No description provided for @docReadings.
  ///
  /// In en, this message translates to:
  /// **'Meter readings'**
  String get docReadings;

  /// No description provided for @docMeter.
  ///
  /// In en, this message translates to:
  /// **'Meter'**
  String get docMeter;

  /// Previous meter reading column.
  ///
  /// In en, this message translates to:
  /// **'Previous'**
  String get docPrevious;

  /// Current meter reading column.
  ///
  /// In en, this message translates to:
  /// **'Current'**
  String get docCurrent;

  /// No description provided for @docUsage.
  ///
  /// In en, this message translates to:
  /// **'Usage'**
  String get docUsage;

  /// Day tariff zone, after a value.
  ///
  /// In en, this message translates to:
  /// **'day'**
  String get docDay;

  /// Night tariff zone, after a value.
  ///
  /// In en, this message translates to:
  /// **'night'**
  String get docNight;

  /// No description provided for @docPhotoTaken.
  ///
  /// In en, this message translates to:
  /// **'Taken {date}'**
  String docPhotoTaken(String date);

  /// No description provided for @docDraft.
  ///
  /// In en, this message translates to:
  /// **'Preliminary: the month is not closed yet.'**
  String get docDraft;

  /// No description provided for @docMadeWith.
  ///
  /// In en, this message translates to:
  /// **'Made with PayRent on {date}'**
  String docMadeWith(String date);

  /// No description provided for @docPage.
  ///
  /// In en, this message translates to:
  /// **'Page {page} of {pages}'**
  String docPage(int page, int pages);

  /// No description provided for @backupTitle.
  ///
  /// In en, this message translates to:
  /// **'Backup'**
  String get backupTitle;

  /// No description provided for @backupSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Save or restore all data'**
  String get backupSubtitle;

  /// No description provided for @backupCreateTitle.
  ///
  /// In en, this message translates to:
  /// **'Create a backup'**
  String get backupCreateTitle;

  /// No description provided for @backupCreateBody.
  ///
  /// In en, this message translates to:
  /// **'One zip file with everything: properties, meters, readings, photos, tariffs, bills and reminders. Keep it in Google Drive, Telegram Saved Messages or your email.'**
  String get backupCreateBody;

  /// No description provided for @backupCreate.
  ///
  /// In en, this message translates to:
  /// **'Create and share'**
  String get backupCreate;

  /// No description provided for @backupRestoreTitle.
  ///
  /// In en, this message translates to:
  /// **'Restore from a backup'**
  String get backupRestoreTitle;

  /// No description provided for @backupRestoreBody.
  ///
  /// In en, this message translates to:
  /// **'Everything on this phone is replaced with the data from the file.'**
  String get backupRestoreBody;

  /// No description provided for @backupRestore.
  ///
  /// In en, this message translates to:
  /// **'Choose file'**
  String get backupRestore;

  /// No description provided for @backupConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Restore the backup of {date}?'**
  String backupConfirmTitle(String date);

  /// No description provided for @backupConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'It holds {contents}. Everything now on this phone will be replaced.'**
  String backupConfirmBody(String contents);

  /// No description provided for @backupCountProperties.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{{count} property} other{{count} properties}}'**
  String backupCountProperties(int count);

  /// No description provided for @backupCountReadings.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{{count} reading} other{{count} readings}}'**
  String backupCountReadings(int count);

  /// No description provided for @backupCountPhotos.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{{count} photo} other{{count} photos}}'**
  String backupCountPhotos(int count);

  /// No description provided for @backupRestoreAction.
  ///
  /// In en, this message translates to:
  /// **'Restore'**
  String get backupRestoreAction;

  /// No description provided for @backupRestored.
  ///
  /// In en, this message translates to:
  /// **'Data restored'**
  String get backupRestored;

  /// No description provided for @backupErrorNotABackup.
  ///
  /// In en, this message translates to:
  /// **'This file isn’t a PayRent backup.'**
  String get backupErrorNotABackup;

  /// No description provided for @backupErrorTooNew.
  ///
  /// In en, this message translates to:
  /// **'This backup was made by a newer version of PayRent. Update the app first.'**
  String get backupErrorTooNew;

  /// No description provided for @backupErrorDamaged.
  ///
  /// In en, this message translates to:
  /// **'The backup is damaged and can’t be restored. Your data was not changed.'**
  String get backupErrorDamaged;

  /// No description provided for @backupFailed.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Try again.'**
  String get backupFailed;

  /// No description provided for @scanHint.
  ///
  /// In en, this message translates to:
  /// **'Fit the digits into the frame. Drag it, pull a corner or turn it to match the meter.'**
  String get scanHint;

  /// No description provided for @scanCameraFailed.
  ///
  /// In en, this message translates to:
  /// **'Can’t open the camera. Check the permission in system settings.'**
  String get scanCameraFailed;

  /// No description provided for @scanTorch.
  ///
  /// In en, this message translates to:
  /// **'Flashlight'**
  String get scanTorch;

  /// No description provided for @scanMeter.
  ///
  /// In en, this message translates to:
  /// **'Scan the meter'**
  String get scanMeter;

  /// No description provided for @scanMeterDay.
  ///
  /// In en, this message translates to:
  /// **'Scan the day reading'**
  String get scanMeterDay;

  /// No description provided for @scanMeterNight.
  ///
  /// In en, this message translates to:
  /// **'Scan the night reading'**
  String get scanMeterNight;

  /// No description provided for @scanRecognizing.
  ///
  /// In en, this message translates to:
  /// **'Reading the digits…'**
  String get scanRecognizing;

  /// No description provided for @scanNothingFound.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t read the digits. Enter the reading by hand.'**
  String get scanNothingFound;

  /// Label before the recognized values chips
  ///
  /// In en, this message translates to:
  /// **'Recognized:'**
  String get scanRecognized;

  /// No description provided for @scanRotate.
  ///
  /// In en, this message translates to:
  /// **'Turn the frame'**
  String get scanRotate;

  /// No description provided for @scanTypeFraction.
  ///
  /// In en, this message translates to:
  /// **'The red digits didn’t read. Type the digits after the point.'**
  String get scanTypeFraction;

  /// Notification title: a supplier's window for readings opened.
  ///
  /// In en, this message translates to:
  /// **'Send readings to {supplier}'**
  String notifySubmitTitle(String supplier);

  /// Notification title: several suppliers take readings now.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{Send {count} reading to suppliers} other{Send {count} readings to suppliers}}'**
  String notifySubmitManyTitle(int count);

  /// Notification title on the last day of a supplier's window.
  ///
  /// In en, this message translates to:
  /// **'Last day to send readings to {supplier}'**
  String notifySubmitLastDayTitle(String supplier);

  /// Notification title: last day for several meters.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{Last day to send {count} reading} other{Last day to send {count} readings}}'**
  String notifySubmitLastDayManyTitle(int count);

  /// Notification body: the window's last day, like Dec 5.
  ///
  /// In en, this message translates to:
  /// **'Accepted until {date}. Tap to send.'**
  String notifySubmitBody(String date);

  /// Notification body on the last day of a window.
  ///
  /// In en, this message translates to:
  /// **'Readings sent later may be billed by average use.'**
  String get notifySubmitLastDayBody;

  /// A day of the month inside a window phrase.
  ///
  /// In en, this message translates to:
  /// **'day {day}'**
  String supplierDayOfMonth(int day);

  /// A day counted from the month's end inside a window phrase.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{the last day} =2{the day before last} other{day {count} from the end}}'**
  String supplierDayFromEnd(int count);

  /// Submission window inside one month, like: from day 1 to day 5.
  ///
  /// In en, this message translates to:
  /// **'Accepted from {from} to {to}'**
  String supplierWindowSameMonth(String from, String to);

  /// Submission window that runs into the next month.
  ///
  /// In en, this message translates to:
  /// **'Accepted from {from} of the month to {to} of the next'**
  String supplierWindowNextMonth(String from, String to);

  /// A day in the window day picker, counted from the month's end.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Last day} =2{Day before last} other{Day {count} from the end}}'**
  String supplierDayFromEndOption(int count);

  /// Channel: the supplier's mobile app.
  ///
  /// In en, this message translates to:
  /// **'App'**
  String get channelApp;

  /// Channel: a form on the supplier's site.
  ///
  /// In en, this message translates to:
  /// **'Web form'**
  String get channelWebForm;

  /// Channel: the supplier's online personal account.
  ///
  /// In en, this message translates to:
  /// **'Personal account'**
  String get channelCabinet;

  /// Channel: a phone line.
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get channelPhone;

  /// Channel: a link the user added.
  ///
  /// In en, this message translates to:
  /// **'Link'**
  String get channelLink;

  /// Action that clears the meter's supplier.
  ///
  /// In en, this message translates to:
  /// **'Remove supplier'**
  String get supplierRemove;

  /// Intro on the supplier settings screen.
  ///
  /// In en, this message translates to:
  /// **'Pick who takes this meter\'s readings. The app reminds you when they accept them and opens their bot or form with your account number copied.'**
  String get supplierIntro;

  /// Field: the supplier from the directory.
  ///
  /// In en, this message translates to:
  /// **'Supplier'**
  String get supplierName;

  /// Supplier option for one not in the directory.
  ///
  /// In en, this message translates to:
  /// **'Other…'**
  String get supplierOther;

  /// Field: name of a supplier not in the directory.
  ///
  /// In en, this message translates to:
  /// **'Supplier name'**
  String get supplierOtherName;

  /// Validation error for an empty supplier name.
  ///
  /// In en, this message translates to:
  /// **'Enter the supplier\'s name'**
  String get supplierOtherNameRequired;

  /// Field: personal account number at the supplier.
  ///
  /// In en, this message translates to:
  /// **'Account number'**
  String get supplierAccount;

  /// Helper under the account number field.
  ///
  /// In en, this message translates to:
  /// **'As on the bill. Optional'**
  String get supplierAccountHelper;

  /// Helper when the supplier has one account format.
  ///
  /// In en, this message translates to:
  /// **'{count} digits, as on the bill. Optional'**
  String supplierAccountDigits(int count);

  /// Field: the user's own channel.
  ///
  /// In en, this message translates to:
  /// **'Your link or phone'**
  String get supplierLink;

  /// Helper for the user's link with a custom supplier.
  ///
  /// In en, this message translates to:
  /// **'A bot, a form or a phone number from the bill. Optional'**
  String get supplierLinkHelper;

  /// Helper for the user's link with a directory supplier.
  ///
  /// In en, this message translates to:
  /// **'Added to the supplier\'s own channels, if yours is missing. Optional'**
  String get supplierLinkHelperKnown;

  /// Validation error for the user's link.
  ///
  /// In en, this message translates to:
  /// **'Enter a link like t.me/bot or a phone number'**
  String get supplierLinkInvalid;

  /// Section title: the submission window.
  ///
  /// In en, this message translates to:
  /// **'When readings are accepted'**
  String get supplierWindow;

  /// Window start picker.
  ///
  /// In en, this message translates to:
  /// **'From'**
  String get supplierWindowFrom;

  /// Window end picker.
  ///
  /// In en, this message translates to:
  /// **'To'**
  String get supplierWindowTo;

  /// Note about the bundled supplier directory.
  ///
  /// In en, this message translates to:
  /// **'Supplier channels were checked on Nov 30, 2026 and can change. If one stops working, add your own link above.'**
  String get supplierDirectoryNote;

  /// Snackbar after copying.
  ///
  /// In en, this message translates to:
  /// **'Copied: {text}'**
  String supplierCopied(String text);

  /// Snackbar when a channel can't be opened.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t open it. Is the app installed?'**
  String get supplierOpenFailed;

  /// Tooltip of the copy button.
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get supplierCopy;

  /// Title of the send sheet.
  ///
  /// In en, this message translates to:
  /// **'Send to {supplier}'**
  String supplierSubmitTitle(String supplier);

  /// Hint on the send sheet with an account number.
  ///
  /// In en, this message translates to:
  /// **'Pick a channel: we copy your account number and open it. Paste it there, then send the reading.'**
  String get supplierSubmitHint;

  /// Hint on the send sheet without an account number.
  ///
  /// In en, this message translates to:
  /// **'Pick a channel: we copy the reading and open it. Paste it there and send.'**
  String get supplierSubmitHintNoAccount;

  /// Send sheet without channels.
  ///
  /// In en, this message translates to:
  /// **'No channels for this supplier yet. Add a link or phone in its settings.'**
  String get supplierNoChannels;

  /// Title of the mark-as-sent sheet.
  ///
  /// In en, this message translates to:
  /// **'Mark as sent'**
  String get supplierMarkTitle;

  /// Hint on the mark-as-sent sheet.
  ///
  /// In en, this message translates to:
  /// **'Keep proof in case of a dispute: the request number or a screenshot of the reply.'**
  String get supplierMarkHint;

  /// Field: channel used.
  ///
  /// In en, this message translates to:
  /// **'Sent via'**
  String get supplierMarkChannel;

  /// Channel option: not specified.
  ///
  /// In en, this message translates to:
  /// **'Not specified'**
  String get supplierMarkChannelNone;

  /// Field: confirmation text.
  ///
  /// In en, this message translates to:
  /// **'Request number or reply'**
  String get supplierMarkConfirmation;

  /// Row after a screenshot is attached.
  ///
  /// In en, this message translates to:
  /// **'Screenshot attached'**
  String get supplierMarkScreenshotAdded;

  /// Button that picks a screenshot.
  ///
  /// In en, this message translates to:
  /// **'Attach screenshot'**
  String get supplierMarkScreenshot;

  /// Save button of the mark-as-sent sheet.
  ///
  /// In en, this message translates to:
  /// **'Mark as sent'**
  String get supplierMarkSave;

  /// Card title on a meter without a supplier.
  ///
  /// In en, this message translates to:
  /// **'Send readings to the supplier'**
  String get supplierSetUpTitle;

  /// Card body on a meter without a supplier.
  ///
  /// In en, this message translates to:
  /// **'Add the supplier and account number to get a reminder when they accept readings and send them in a tap.'**
  String get supplierSetUpBody;

  /// Button that opens supplier settings.
  ///
  /// In en, this message translates to:
  /// **'Set up'**
  String get supplierSetUp;

  /// Snackbar after opening a channel.
  ///
  /// In en, this message translates to:
  /// **'Sent it? Mark it to keep proof.'**
  String get supplierSentQuestion;

  /// Button: mark the reading as sent.
  ///
  /// In en, this message translates to:
  /// **'Mark as sent'**
  String get supplierMark;

  /// Confirmation dialog title.
  ///
  /// In en, this message translates to:
  /// **'Remove the sent mark?'**
  String get supplierUnmarkTitle;

  /// Button: remove the sent mark.
  ///
  /// In en, this message translates to:
  /// **'Remove mark'**
  String get supplierUnmark;

  /// Status: no reading to send.
  ///
  /// In en, this message translates to:
  /// **'Take a reading first'**
  String get supplierStatusNoReading;

  /// Status: window open.
  ///
  /// In en, this message translates to:
  /// **'Not sent. Accepted now, until {date}'**
  String supplierStatusDue(String date);

  /// Status: window closed.
  ///
  /// In en, this message translates to:
  /// **'Not sent. Next window opens {date}'**
  String supplierStatusNotSent(String date);

  /// Status: latest reading sent.
  ///
  /// In en, this message translates to:
  /// **'Sent {date}'**
  String supplierStatusSent(String date);

  /// Account number under the supplier name.
  ///
  /// In en, this message translates to:
  /// **'Account {account}'**
  String supplierAccountShort(String account);

  /// Tooltip of the edit button.
  ///
  /// In en, this message translates to:
  /// **'Supplier settings'**
  String get supplierEdit;

  /// Button: open the send sheet.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get supplierSend;

  /// Button: send an already sent reading again.
  ///
  /// In en, this message translates to:
  /// **'Send again'**
  String get supplierSendAgain;

  /// Tooltip: view the screenshot.
  ///
  /// In en, this message translates to:
  /// **'Screenshot'**
  String get supplierScreenshot;

  /// Reminder section title.
  ///
  /// In en, this message translates to:
  /// **'Sending to suppliers'**
  String get reminderSubmission;

  /// Reminder section body.
  ///
  /// In en, this message translates to:
  /// **'When a meter\'s supplier starts and stops accepting readings'**
  String get reminderSubmissionBody;

  /// No description provided for @welcomeTagline.
  ///
  /// In en, this message translates to:
  /// **'Meter readings, bills and rent in one place. Snap the meter, and the month adds itself up.'**
  String get welcomeTagline;

  /// No description provided for @samplesConsentTitle.
  ///
  /// In en, this message translates to:
  /// **'Help improve recognition?'**
  String get samplesConsentTitle;

  /// No description provided for @samplesConsentBody.
  ///
  /// In en, this message translates to:
  /// **'PayRent can keep the photo of the digits from each scan, together with the value you saved, and send them to the developer over Wi-Fi to improve recognition. Only the digits are sent: no address, meter number or anything else about you. You can stop sending or delete the samples in Backup.'**
  String get samplesConsentBody;

  /// No description provided for @samplesConsentDecline.
  ///
  /// In en, this message translates to:
  /// **'No, thanks'**
  String get samplesConsentDecline;

  /// No description provided for @samplesConsentAccept.
  ///
  /// In en, this message translates to:
  /// **'Allow'**
  String get samplesConsentAccept;

  /// Backup screen: CSV export section.
  ///
  /// In en, this message translates to:
  /// **'Spreadsheet'**
  String get csvTitle;

  /// CSV export description.
  ///
  /// In en, this message translates to:
  /// **'Readings, bills and payments of this place as CSV tables for Excel or Google Sheets.'**
  String get csvBody;

  /// Exports and shares the CSV tables.
  ///
  /// In en, this message translates to:
  /// **'Export CSV'**
  String get csvExport;

  /// No description provided for @samplesTitle.
  ///
  /// In en, this message translates to:
  /// **'Recognition samples'**
  String get samplesTitle;

  /// No description provided for @samplesBody.
  ///
  /// In en, this message translates to:
  /// **'Photos of meter digits with the values you confirmed. They stay on this phone until you share them or turn on sending, to help improve recognition.'**
  String get samplesBody;

  /// No description provided for @samplesKeep.
  ///
  /// In en, this message translates to:
  /// **'Keep scanned digits'**
  String get samplesKeep;

  /// No description provided for @samplesUploadBody.
  ///
  /// In en, this message translates to:
  /// **'Over Wi-Fi only. Turning this off or deleting the samples also deletes the ones already sent.'**
  String get samplesUploadBody;

  /// No description provided for @samplesUpload.
  ///
  /// In en, this message translates to:
  /// **'Send samples automatically'**
  String get samplesUpload;

  /// No description provided for @samplesCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No samples yet} one{{count} sample} other{{count} samples}}'**
  String samplesCount(int count);

  /// No description provided for @samplesShare.
  ///
  /// In en, this message translates to:
  /// **'Share samples'**
  String get samplesShare;

  /// No description provided for @samplesDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete samples'**
  String get samplesDelete;

  /// No description provided for @samplesDeleted.
  ///
  /// In en, this message translates to:
  /// **'Samples deleted'**
  String get samplesDeleted;

  /// Helper under a price prefilled from the tariff directory.
  ///
  /// In en, this message translates to:
  /// **'From the directory: {source}, since {date}. Change it if your price differs.'**
  String chargeFromCatalog(String source, String date);

  /// A newer directory price for an existing charge.
  ///
  /// In en, this message translates to:
  /// **'The directory has a new price: {price} since {date}.'**
  String chargeCatalogUpdate(String price, String date);

  /// No description provided for @chargeCatalogApply.
  ///
  /// In en, this message translates to:
  /// **'Apply'**
  String get chargeCatalogApply;

  /// No description provided for @catalogUpdatesTitle.
  ///
  /// In en, this message translates to:
  /// **'New prices in the directory'**
  String get catalogUpdatesTitle;

  /// No description provided for @catalogUpdatesBody.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{{count} charge has a newer published price.} other{{count} charges have newer published prices.}}'**
  String catalogUpdatesBody(int count);

  /// No description provided for @catalogUpdateLine.
  ///
  /// In en, this message translates to:
  /// **'{title}: {price} since {date}'**
  String catalogUpdateLine(String title, String price, String date);

  /// No description provided for @catalogUpdatesApply.
  ///
  /// In en, this message translates to:
  /// **'Update'**
  String get catalogUpdatesApply;

  /// No description provided for @catalogUpdatesDismiss.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get catalogUpdatesDismiss;

  /// Snackbar after charges were created from the tariff directory.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{Tariff added from the directory: {price}} other{{count} tariffs added from the directory}}'**
  String catalogChargesAdded(int count, String price);

  /// Button under the address field: opens the map to find the address.
  ///
  /// In en, this message translates to:
  /// **'Find on the map'**
  String get propertyFindAddress;

  /// Property region (oblast) field label.
  ///
  /// In en, this message translates to:
  /// **'Region'**
  String get propertyRegion;

  /// Helper under the region field.
  ///
  /// In en, this message translates to:
  /// **'Helps suggest your suppliers and tariffs. Optional'**
  String get propertyRegionHelper;

  /// Region dropdown option: no region.
  ///
  /// In en, this message translates to:
  /// **'Not set'**
  String get propertyRegionNone;

  /// No description provided for @propertyCurrency.
  ///
  /// In en, this message translates to:
  /// **'Currency'**
  String get propertyCurrency;

  /// No description provided for @propertyCurrencyHelper.
  ///
  /// In en, this message translates to:
  /// **'Choose it once: amounts are never converted afterwards.'**
  String get propertyCurrencyHelper;

  /// No description provided for @propertyCurrencyFixed.
  ///
  /// In en, this message translates to:
  /// **'Fixed once the place is created, because amounts are not converted.'**
  String get propertyCurrencyFixed;

  /// Title of the map screen for finding the address.
  ///
  /// In en, this message translates to:
  /// **'Your home on the map'**
  String get addressMapTitle;

  /// Hint at the top of the map.
  ///
  /// In en, this message translates to:
  /// **'Move the map so the pin is on your building.'**
  String get addressMapHint;

  /// Map button: move to the phone's position.
  ///
  /// In en, this message translates to:
  /// **'My location'**
  String get addressMapMyLocation;

  /// Map button: confirm the pin.
  ///
  /// In en, this message translates to:
  /// **'Use this place'**
  String get addressMapConfirm;

  /// Snackbar after the address was found.
  ///
  /// In en, this message translates to:
  /// **'Address filled in. Add the apartment number if there is one.'**
  String get addressFound;

  /// Snackbar when only the region was found.
  ///
  /// In en, this message translates to:
  /// **'Only the region was found here. Type the street and house.'**
  String get addressRegionOnly;

  /// Snackbar when reverse geocoding found nothing.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t find an address here. Check the internet or type it in.'**
  String get addressNotFound;

  /// Snackbar: system location is off.
  ///
  /// In en, this message translates to:
  /// **'Location is off. Turn it on or move the map by hand.'**
  String get locateServiceOff;

  /// Snackbar: location permission denied.
  ///
  /// In en, this message translates to:
  /// **'No access to location. You can still move the map by hand.'**
  String get locateDenied;

  /// Snackbar: location permission denied permanently.
  ///
  /// In en, this message translates to:
  /// **'Location access is off for PayRent. Allow it in settings or move the map by hand.'**
  String get locateDeniedForever;

  /// Snackbar: no location fix.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t find your position. Move the map by hand.'**
  String get locateUnavailable;

  /// Snackbar action: open system settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get locateOpenSettings;

  /// Supplier list subtitle when it serves the property's region.
  ///
  /// In en, this message translates to:
  /// **'Serves your address · {regions}'**
  String supplierServesProperty(String regions);

  /// Helper under the supplier list when the property has no region.
  ///
  /// In en, this message translates to:
  /// **'Set the region in your home\'s details to see your suppliers first.'**
  String get supplierAreaHint;

  /// Scan screen: the shutter button, for screen readers.
  ///
  /// In en, this message translates to:
  /// **'Take the photo'**
  String get scanShoot;

  /// Scan screen: button that closes the camera to type the reading by hand.
  ///
  /// In en, this message translates to:
  /// **'Type it instead'**
  String get scanTypeInstead;

  /// Scan screen subtitle: the meter's previous reading and its date.
  ///
  /// In en, this message translates to:
  /// **'Last {value} · {date}'**
  String scanLastReading(String value, String date);

  /// Confirm screen: short button that opens the camera.
  ///
  /// In en, this message translates to:
  /// **'Scan'**
  String get scanShort;

  /// Confirm screen: button that takes the photo again.
  ///
  /// In en, this message translates to:
  /// **'Retake'**
  String get scanRetake;

  /// Confirm screen chip: the value came from the photo and digits can be tapped to fix.
  ///
  /// In en, this message translates to:
  /// **'Recognized · tap a digit to fix'**
  String get scanRecognizedFix;

  /// Confirm screen chip: the recognized value was changed by the user.
  ///
  /// In en, this message translates to:
  /// **'Recognized and corrected'**
  String get scanRecognizedEdited;

  /// Title of the reading screen after a scan.
  ///
  /// In en, this message translates to:
  /// **'Confirm reading'**
  String get readingConfirmTitle;

  /// Button that saves a recognized reading.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get readingConfirm;

  /// Confirm screen fact: the previous reading.
  ///
  /// In en, this message translates to:
  /// **'Previous'**
  String get readingFactPrevious;

  /// Confirm screen fact: consumption since the previous reading.
  ///
  /// In en, this message translates to:
  /// **'Usage'**
  String get readingFactUsage;

  /// Confirm screen fact: what the consumption costs.
  ///
  /// In en, this message translates to:
  /// **'Cost'**
  String get readingFactCost;

  /// Confirm screen: the meter's average consumption.
  ///
  /// In en, this message translates to:
  /// **'6-mo avg {value}'**
  String readingFactAverage(String value);

  /// Confirm screen: no tariff is set for this meter, so the cost is unknown.
  ///
  /// In en, this message translates to:
  /// **'no tariff'**
  String get readingFactNoTariff;

  /// A price per unit, such as ₴7.96 / m³.
  ///
  /// In en, this message translates to:
  /// **'{price} / {unit}'**
  String readingPricePerUnit(String price, String unit);

  /// Scan screen: shown under the frame while nothing reads yet.
  ///
  /// In en, this message translates to:
  /// **'Looking for the digits…'**
  String get scanLiveSearching;

  /// Scan screen: shown while a gallery photo is being read.
  ///
  /// In en, this message translates to:
  /// **'Reading the photo…'**
  String get scanLiveReading;

  /// Scan screen: the recognizer failed, so the user types the value.
  ///
  /// In en, this message translates to:
  /// **'Recognition isn’t working. Type the reading in'**
  String get scanLiveFailed;

  /// Scan screen: under a value read surely before the shot.
  ///
  /// In en, this message translates to:
  /// **'Read. Take the photo'**
  String get scanLiveSure;

  /// Scan screen: under a value whose whole part read but the red (fraction) digits didn't.
  ///
  /// In en, this message translates to:
  /// **'You’ll type the red digits'**
  String get scanLivePartial;

  /// Scan screen: under a value read but not surely yet.
  ///
  /// In en, this message translates to:
  /// **'Not sure yet. Hold still'**
  String get scanLiveUnsure;

  /// Scan screen with a gallery photo: how to aim the frame.
  ///
  /// In en, this message translates to:
  /// **'Move the frame onto the digits. Drag the photo with one finger, zoom with two.'**
  String get scanPhotoHint;

  /// Scan screen with a gallery photo: the button that takes it.
  ///
  /// In en, this message translates to:
  /// **'Use this photo'**
  String get scanUsePhoto;

  /// Scan screen with a gallery photo: button that returns to the camera.
  ///
  /// In en, this message translates to:
  /// **'Back to the camera'**
  String get scanBackToCamera;

  /// Scan screen: a gallery photo failed to load.
  ///
  /// In en, this message translates to:
  /// **'Can’t open this photo'**
  String get scanPhotoFailed;

  /// Meter form: the attached photo that proves the initial reading.
  ///
  /// In en, this message translates to:
  /// **'Photo of the initial reading'**
  String get meterInitialPhoto;

  /// Meter form: button that opens the camera (or a gallery photo) to read the initial reading.
  ///
  /// In en, this message translates to:
  /// **'Read from a photo'**
  String get meterInitialPhotoScan;

  /// Meter form: hint under the initial reading.
  ///
  /// In en, this message translates to:
  /// **'Have a photo of the meter from move-in day? Tap the scan icon, then pick it from the gallery: the reading and its date are filled in.'**
  String get meterInitialPhotoHint;

  /// Meter form: recognition found values but none sure enough.
  ///
  /// In en, this message translates to:
  /// **'Not sure about these digits. Pick a value below or type it in.'**
  String get meterInitialPhotoPick;

  /// Helper under a date set from a gallery photo's EXIF date.
  ///
  /// In en, this message translates to:
  /// **'Date from the photo'**
  String get readingDateFromPhoto;

  /// Scan screen: under a value read that is lower than the previous reading.
  ///
  /// In en, this message translates to:
  /// **'Lower than the previous reading {previous}. A typo in it?'**
  String scanLiveBelowPrevious(String previous);

  /// Reading form: a recognized value is below the previous reading, so it was not filled in.
  ///
  /// In en, this message translates to:
  /// **'{value} was read: lower than the previous reading {previous}. Is the previous one a typo?'**
  String readingOcrBelowPrevious(String value, String previous);

  /// Reading form: fill in a recognized value lower than the previous reading.
  ///
  /// In en, this message translates to:
  /// **'Use it'**
  String get readingOcrUseAnyway;

  /// Reading form: open the previous reading to correct it.
  ///
  /// In en, this message translates to:
  /// **'Fix the previous one'**
  String get readingEditPrevious;

  /// Section and setting that picks the app's interface design.
  ///
  /// In en, this message translates to:
  /// **'Design'**
  String get designTitle;

  /// Name of the classic interface design.
  ///
  /// In en, this message translates to:
  /// **'Classic'**
  String get designClassic;

  /// Name of the new interface design.
  ///
  /// In en, this message translates to:
  /// **'New'**
  String get designNew;

  /// Design setting subtitle outside the design test.
  ///
  /// In en, this message translates to:
  /// **'How the app looks'**
  String get designSubtitle;

  /// Design setting subtitle during the two-period design test.
  ///
  /// In en, this message translates to:
  /// **'Design test: day {day} of {total}'**
  String designTestDay(int day, int total);

  /// Design setting subtitle after a manual switch during a test period.
  ///
  /// In en, this message translates to:
  /// **'Your pick holds until this period ends'**
  String get designTestManual;

  /// Switch: send anonymous usage numbers for the design test.
  ///
  /// In en, this message translates to:
  /// **'Help compare designs'**
  String get usageStats;

  /// Subtitle of the usage stats switch.
  ///
  /// In en, this message translates to:
  /// **'Anonymous counts and times, without your data'**
  String get usageStatsSubtitle;

  /// Subtitle of the usage stats switch while crash reports are off.
  ///
  /// In en, this message translates to:
  /// **'Works together with crash reports'**
  String get usageStatsNeedsCrashReports;

  /// Title of the sheet that asks to join the design test with usage stats.
  ///
  /// In en, this message translates to:
  /// **'Help pick the design'**
  String get designConsentTitle;

  /// Body of the design test consent sheet.
  ///
  /// In en, this message translates to:
  /// **'For the next few weeks you’ll try both designs of PayRent, one after the other, and then keep the one you like.\n\nIf you agree, the app sends anonymous numbers: which design is on, how long a reading takes, how often you open and share bills, and your scores. Never readings, amounts, photos or addresses. You can turn it off in More.'**
  String get designConsentBody;

  /// Consent sheet button: agree to send usage stats.
  ///
  /// In en, this message translates to:
  /// **'Help'**
  String get designConsentAgree;

  /// Consent sheet button: decline usage stats.
  ///
  /// In en, this message translates to:
  /// **'No, thanks'**
  String get designConsentDecline;

  /// Title of the score dialog after a period with the classic design.
  ///
  /// In en, this message translates to:
  /// **'How was the classic design?'**
  String get designRatingTitleClassic;

  /// Title of the score dialog after a period with the new design.
  ///
  /// In en, this message translates to:
  /// **'How was the new design?'**
  String get designRatingTitleNew;

  /// Body of the design score dialog.
  ///
  /// In en, this message translates to:
  /// **'Your score for the period that just ended, from 1 to 5.'**
  String get designRatingBody;

  /// Accessibility label of one score star.
  ///
  /// In en, this message translates to:
  /// **'{score} of 5'**
  String designRatingStar(int score);

  /// Score dialog: close without a score.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get designRatingSkip;

  /// Score dialog: send the score.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get designRatingSend;

  /// Shown when the next test period switches to the classic design.
  ///
  /// In en, this message translates to:
  /// **'Now the classic design. You can switch in More.'**
  String get designNextClassic;

  /// Shown when the next test period switches to the new design.
  ///
  /// In en, this message translates to:
  /// **'Now the new design. You can switch in More.'**
  String get designNextNew;

  /// Title of the dialog after both test periods.
  ///
  /// In en, this message translates to:
  /// **'Which design do you keep?'**
  String get designChoiceTitle;

  /// Body of the design choice dialog.
  ///
  /// In en, this message translates to:
  /// **'You’ve tried both. You can change it later in More.'**
  String get designChoiceBody;

  /// Home total plate: label next to the countdown drum with the number of days until readings are due.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Submit today} =1{day to submit} other{days to submit}}'**
  String monthDaysToSubmit(int count);

  /// Screen reader label of the countdown on the home plate.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Readings are due today} =1{1 day until readings are due} other{{count} days until readings are due}}'**
  String monthDaysLeftLabel(int count);

  /// Home: how many meters are read this month.
  ///
  /// In en, this message translates to:
  /// **'Read {done} of {total}'**
  String monthReadCount(int done, int total);

  /// Home: dark plate of a meter without a reading this month.
  ///
  /// In en, this message translates to:
  /// **'Not read in {month}'**
  String monthMeterUnread(String month);

  /// Home: short button that opens the camera for one meter.
  ///
  /// In en, this message translates to:
  /// **'Scan'**
  String get monthScanShort;

  /// Month list: opens the camera for this meter.
  ///
  /// In en, this message translates to:
  /// **'Take reading'**
  String get monthTakeReading;

  /// Month list: opens the reading form for this meter.
  ///
  /// In en, this message translates to:
  /// **'Enter manually'**
  String get monthEnterManually;

  /// Month list: opens the reading taken this month.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get monthEditReading;

  /// Month list: label of the dimmed drum with the last reading.
  ///
  /// In en, this message translates to:
  /// **'Previous reading'**
  String get monthPreviousReading;

  /// Bill receipt: label of the tear-off stub with the amount paid.
  ///
  /// In en, this message translates to:
  /// **'Stub · paid'**
  String get billStubPaid;

  /// Bill receipt: pill on the stub with what is left to pay.
  ///
  /// In en, this message translates to:
  /// **'left {amount}'**
  String billStubLeft(String amount);

  /// Bill receipt: pill on the stub when nothing is left to pay.
  ///
  /// In en, this message translates to:
  /// **'paid in full'**
  String get billStubSettled;

  /// Bill receipt: hint under the receipt.
  ///
  /// In en, this message translates to:
  /// **'Pull the stub down: the receipt tears off and opens Share. The stub with the payment stays in history.'**
  String get billTearHint;

  /// Bill: main button that exports the receipt.
  ///
  /// In en, this message translates to:
  /// **'Tear off and send'**
  String get billTearOff;

  /// Bill receipt: stamp of a month that is not closed yet.
  ///
  /// In en, this message translates to:
  /// **'Draft'**
  String get billDraftStamp;

  /// Bills tab: subtitle with the number of months.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 month} other{{count} months}}'**
  String billsMonthCount(int count);

  /// Settings item and screen title: sign in and sync data between phones.
  ///
  /// In en, this message translates to:
  /// **'Account and sync'**
  String get syncTitle;

  /// No description provided for @syncSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in to keep your data on all your phones'**
  String get syncSubtitle;

  /// No description provided for @syncSignInTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get syncSignInTitle;

  /// No description provided for @syncSignInBody.
  ///
  /// In en, this message translates to:
  /// **'Your readings, bills and settings will be kept on the server and appear on every phone you sign in on. There is no password: we send a code by email.'**
  String get syncSignInBody;

  /// No description provided for @syncEmailLabel.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get syncEmailLabel;

  /// No description provided for @syncSendCode.
  ///
  /// In en, this message translates to:
  /// **'Send code'**
  String get syncSendCode;

  /// No description provided for @syncCodeSent.
  ///
  /// In en, this message translates to:
  /// **'We sent a 6-digit code to {email}'**
  String syncCodeSent(String email);

  /// No description provided for @syncCodeLabel.
  ///
  /// In en, this message translates to:
  /// **'Code'**
  String get syncCodeLabel;

  /// No description provided for @syncVerify.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get syncVerify;

  /// No description provided for @syncChangeEmail.
  ///
  /// In en, this message translates to:
  /// **'Use another email'**
  String get syncChangeEmail;

  /// No description provided for @syncGoogle.
  ///
  /// In en, this message translates to:
  /// **'Sign in with Google'**
  String get syncGoogle;

  /// No description provided for @syncOr.
  ///
  /// In en, this message translates to:
  /// **'or'**
  String get syncOr;

  /// No description provided for @syncErrorEmail.
  ///
  /// In en, this message translates to:
  /// **'Check the email address.'**
  String get syncErrorEmail;

  /// No description provided for @syncErrorCode.
  ///
  /// In en, this message translates to:
  /// **'The code is wrong or has expired.'**
  String get syncErrorCode;

  /// No description provided for @syncErrorOffline.
  ///
  /// In en, this message translates to:
  /// **'No connection. Try again later.'**
  String get syncErrorOffline;

  /// No description provided for @syncErrorRate.
  ///
  /// In en, this message translates to:
  /// **'Too many attempts. Wait a few minutes.'**
  String get syncErrorRate;

  /// No description provided for @syncErrorServer.
  ///
  /// In en, this message translates to:
  /// **'The server is not answering. Try again later.'**
  String get syncErrorServer;

  /// No description provided for @syncErrorGoogle.
  ///
  /// In en, this message translates to:
  /// **'Google sign-in did not work. Try the email code.'**
  String get syncErrorGoogle;

  /// No description provided for @syncSignedInAs.
  ///
  /// In en, this message translates to:
  /// **'Signed in as {email}'**
  String syncSignedInAs(String email);

  /// No description provided for @syncSwitch.
  ///
  /// In en, this message translates to:
  /// **'Synchronize'**
  String get syncSwitch;

  /// No description provided for @syncSwitchSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Send changes to the server and get changes from your other phones.'**
  String get syncSwitchSubtitle;

  /// No description provided for @syncNow.
  ///
  /// In en, this message translates to:
  /// **'Sync now'**
  String get syncNow;

  /// No description provided for @syncStatusOff.
  ///
  /// In en, this message translates to:
  /// **'Sync is off'**
  String get syncStatusOff;

  /// No description provided for @syncStatusRunning.
  ///
  /// In en, this message translates to:
  /// **'Syncing…'**
  String get syncStatusRunning;

  /// Sync status; {when} is a date and time.
  ///
  /// In en, this message translates to:
  /// **'Synced {when}'**
  String syncStatusIdle(String when);

  /// No description provided for @syncStatusNever.
  ///
  /// In en, this message translates to:
  /// **'Not synced yet'**
  String get syncStatusNever;

  /// No description provided for @syncPending.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{{count} change waiting to be sent} other{{count} changes waiting to be sent}}'**
  String syncPending(int count);

  /// No description provided for @syncProblemOffline.
  ///
  /// In en, this message translates to:
  /// **'No connection. Changes will be sent when it returns.'**
  String get syncProblemOffline;

  /// No description provided for @syncProblemSignIn.
  ///
  /// In en, this message translates to:
  /// **'The session ended. Sign in again.'**
  String get syncProblemSignIn;

  /// No description provided for @syncProblemUpgrade.
  ///
  /// In en, this message translates to:
  /// **'This version of the app is too old for the server. Update the app.'**
  String get syncProblemUpgrade;

  /// No description provided for @syncProblemServer.
  ///
  /// In en, this message translates to:
  /// **'The server could not process the sync. We will try again.'**
  String get syncProblemServer;

  /// No description provided for @syncRejected.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{The server refused {count} change} other{The server refused {count} changes}}'**
  String syncRejected(int count);

  /// No description provided for @syncPhotosNote.
  ///
  /// In en, this message translates to:
  /// **'Photos of meters stay on this phone for now.'**
  String get syncPhotosNote;

  /// No description provided for @syncSignOut.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get syncSignOut;

  /// No description provided for @syncSignOutBody.
  ///
  /// In en, this message translates to:
  /// **'Your data stays on this phone, but sync stops until you sign in again.'**
  String get syncSignOutBody;

  /// Label above the list of interface languages.
  ///
  /// In en, this message translates to:
  /// **'App language'**
  String get languageAppGroup;

  /// Label above the list of languages the shared bill can be written in.
  ///
  /// In en, this message translates to:
  /// **'Language of the bill you send'**
  String get languageReceiptGroup;

  /// Option of the bill language that follows the app language.
  ///
  /// In en, this message translates to:
  /// **'Same as the app'**
  String get languageAsInApp;

  /// Line under the bill language list.
  ///
  /// In en, this message translates to:
  /// **'Only service names and totals are translated, never your notes.'**
  String get languageReceiptHint;

  /// Subtitle of a language whose translation a native speaker has not checked yet.
  ///
  /// In en, this message translates to:
  /// **'Translation is being proofread'**
  String get languageProofreading;

  /// Shown once when a hidden language is replaced by another; says where to change it.
  ///
  /// In en, this message translates to:
  /// **'Language changed to {language}. You can change it in More → Language.'**
  String languageChangedNotice(String language);

  /// Row warning: consumption far above the meter's usual.
  ///
  /// In en, this message translates to:
  /// **'Much more than usual'**
  String get monthAnomalyHigh;

  /// Row warning: consumption far below the meter's usual.
  ///
  /// In en, this message translates to:
  /// **'Much less than usual'**
  String get monthAnomalyLow;

  /// Banner in an open meter row whose usage looks unusual; what is the short warning.
  ///
  /// In en, this message translates to:
  /// **'{what}. If the digits are right, nothing to do; if not, change the reading.'**
  String monthAnomalyCheck(String what);
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'pl', 'ru', 'uk'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'pl':
      return AppLocalizationsPl();
    case 'ru':
      return AppLocalizationsRu();
    case 'uk':
      return AppLocalizationsUk();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
