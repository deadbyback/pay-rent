import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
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
    Locale('ru'),
    Locale('uk'),
  ];

  /// App name shown in the task switcher.
  ///
  /// In en, this message translates to:
  /// **'Pay Rent'**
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

  /// Settings item for light or dark appearance.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get settingsTheme;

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

  /// Month tab when the property exists but has no readings.
  ///
  /// In en, this message translates to:
  /// **'No readings yet'**
  String get monthNoReadingsTitle;

  /// Month tab hint.
  ///
  /// In en, this message translates to:
  /// **'Readings and this month\'s bill will appear here.'**
  String get monthNoReadingsBody;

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
      <String>['en', 'ru', 'uk'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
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
