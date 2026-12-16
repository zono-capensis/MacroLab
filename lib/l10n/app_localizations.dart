import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_es.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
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

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('es'),
  ];

  /// Application display name
  ///
  /// In en, this message translates to:
  /// **'MacroLab'**
  String get appTitle;

  /// Main dashboard navigation destination label
  ///
  /// In en, this message translates to:
  /// **'Dashboard'**
  String get dashboard;

  /// Food diary and search navigation destination label
  ///
  /// In en, this message translates to:
  /// **'Diary'**
  String get diary;

  /// Weight and progress navigation destination label
  ///
  /// In en, this message translates to:
  /// **'Progress'**
  String get progress;

  /// Settings navigation label
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// Breakfast meal category label
  ///
  /// In en, this message translates to:
  /// **'Breakfast'**
  String get breakfast;

  /// Lunch meal category label
  ///
  /// In en, this message translates to:
  /// **'Lunch'**
  String get lunch;

  /// Dinner meal category label
  ///
  /// In en, this message translates to:
  /// **'Dinner'**
  String get dinner;

  /// Snack meal category label
  ///
  /// In en, this message translates to:
  /// **'Snack'**
  String get snack;

  /// Calories energy label
  ///
  /// In en, this message translates to:
  /// **'Calories'**
  String get calories;

  /// Protein macronutrient label
  ///
  /// In en, this message translates to:
  /// **'Protein'**
  String get protein;

  /// Carbohydrates macronutrient label
  ///
  /// In en, this message translates to:
  /// **'Carbs'**
  String get carbs;

  /// Fats macronutrient label
  ///
  /// In en, this message translates to:
  /// **'Fats'**
  String get fats;

  /// Remaining daily intake label
  ///
  /// In en, this message translates to:
  /// **'Remaining'**
  String get remaining;

  /// Consumed daily intake label
  ///
  /// In en, this message translates to:
  /// **'Consumed'**
  String get consumed;

  /// Daily target goal label
  ///
  /// In en, this message translates to:
  /// **'Goal'**
  String get goal;

  /// Onboarding welcome headline
  ///
  /// In en, this message translates to:
  /// **'Welcome to MacroLab'**
  String get welcomeTitle;

  /// Onboarding welcome supporting copy
  ///
  /// In en, this message translates to:
  /// **'Track your daily calories and macronutrients completely offline.'**
  String get welcomeSubtitle;

  /// Primary call-to-action button on onboarding screen
  ///
  /// In en, this message translates to:
  /// **'Get Started'**
  String get getStarted;

  /// Food search screen title
  ///
  /// In en, this message translates to:
  /// **'Food Search'**
  String get foodSearch;

  /// Placeholder description on dashboard screen
  ///
  /// In en, this message translates to:
  /// **'Your daily calorie ring and macro summary will appear here.'**
  String get dashboardPlaceholder;

  /// Placeholder description on food search screen
  ///
  /// In en, this message translates to:
  /// **'Search and log foods completely offline.'**
  String get foodSearchPlaceholder;

  /// Placeholder description on progress screen
  ///
  /// In en, this message translates to:
  /// **'Your weight history and progress charts will appear here.'**
  String get progressPlaceholder;

  /// Section label for biological sex selector
  ///
  /// In en, this message translates to:
  /// **'Sex'**
  String get sex;

  /// Male biological sex option
  ///
  /// In en, this message translates to:
  /// **'Male'**
  String get male;

  /// Female biological sex option
  ///
  /// In en, this message translates to:
  /// **'Female'**
  String get female;

  /// Age input label
  ///
  /// In en, this message translates to:
  /// **'Age'**
  String get age;

  /// Height in centimeters input label
  ///
  /// In en, this message translates to:
  /// **'Height (cm)'**
  String get heightCm;

  /// Current weight in kilograms input label
  ///
  /// In en, this message translates to:
  /// **'Current weight (kg)'**
  String get currentWeightKg;

  /// Target weight in kilograms input label
  ///
  /// In en, this message translates to:
  /// **'Target weight (kg)'**
  String get targetWeightKg;

  /// Section label for physical activity level
  ///
  /// In en, this message translates to:
  /// **'Activity level'**
  String get activityLevel;

  /// Sedentary activity level title
  ///
  /// In en, this message translates to:
  /// **'Sedentary'**
  String get sedentary;

  /// Sedentary activity level brief description
  ///
  /// In en, this message translates to:
  /// **'Little or no exercise, desk job'**
  String get sedentaryDesc;

  /// Light activity level title
  ///
  /// In en, this message translates to:
  /// **'Light activity'**
  String get lightActivity;

  /// Light activity level brief description
  ///
  /// In en, this message translates to:
  /// **'Light exercise 1–3 days per week'**
  String get lightActivityDesc;

  /// Moderate activity level title
  ///
  /// In en, this message translates to:
  /// **'Moderate activity'**
  String get moderateActivity;

  /// Moderate activity level brief description
  ///
  /// In en, this message translates to:
  /// **'Moderate exercise 3–5 days per week'**
  String get moderateActivityDesc;

  /// Active level title
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get active;

  /// Active level brief description
  ///
  /// In en, this message translates to:
  /// **'Hard exercise 6–7 days per week'**
  String get activeDesc;

  /// Very active level title
  ///
  /// In en, this message translates to:
  /// **'Very active'**
  String get veryActive;

  /// Very active level brief description
  ///
  /// In en, this message translates to:
  /// **'Intense daily training or physical job'**
  String get veryActiveDesc;

  /// Section label for fitness goal selector
  ///
  /// In en, this message translates to:
  /// **'Your goal'**
  String get fitnessGoal;

  /// Weight loss goal option
  ///
  /// In en, this message translates to:
  /// **'Lose weight'**
  String get loseWeight;

  /// Weight maintenance goal option
  ///
  /// In en, this message translates to:
  /// **'Maintain'**
  String get maintainWeight;

  /// Muscle gain goal option
  ///
  /// In en, this message translates to:
  /// **'Gain muscle'**
  String get gainMuscle;

  /// Title for calculated daily calories preview
  ///
  /// In en, this message translates to:
  /// **'Daily calorie target'**
  String get dailyCalorieTarget;

  /// Title for recommended daily macronutrients preview
  ///
  /// In en, this message translates to:
  /// **'Recommended macros'**
  String get recommendedMacros;

  /// Basal metabolic rate short label
  ///
  /// In en, this message translates to:
  /// **'BMR'**
  String get bmrLabel;

  /// Total daily energy expenditure short label
  ///
  /// In en, this message translates to:
  /// **'TDEE'**
  String get tdeeLabel;

  /// Kilocalories unit abbreviation
  ///
  /// In en, this message translates to:
  /// **'kcal'**
  String get kcalUnit;

  /// Grams unit abbreviation
  ///
  /// In en, this message translates to:
  /// **'g'**
  String get gramsUnit;

  /// Primary action button to save onboarding profile and proceed
  ///
  /// In en, this message translates to:
  /// **'Save & Continue'**
  String get saveAndContinue;

  /// Message shown in live preview card when required numeric fields are invalid
  ///
  /// In en, this message translates to:
  /// **'Enter valid age, height, and weight to preview your daily targets.'**
  String get previewIncompleteHint;

  /// Validation error when a required field is empty
  ///
  /// In en, this message translates to:
  /// **'This field is required'**
  String get validationRequired;

  /// Validation error when numeric input cannot be parsed
  ///
  /// In en, this message translates to:
  /// **'Enter a valid number'**
  String get validationInvalidNumber;

  /// Validation error when age is outside acceptable bounds
  ///
  /// In en, this message translates to:
  /// **'Enter an age between 13 and 100'**
  String get validationAgeRange;

  /// Validation error when height is outside acceptable bounds
  ///
  /// In en, this message translates to:
  /// **'Enter a height between 100 and 250 cm'**
  String get validationHeightRange;

  /// Validation error when weight is outside acceptable bounds
  ///
  /// In en, this message translates to:
  /// **'Enter a weight between 30 and 300 kg'**
  String get validationWeightRange;

  /// Label representing the current calendar date
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get today;

  /// Label representing the previous calendar date
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get yesterday;

  /// Label representing the next calendar date
  ///
  /// In en, this message translates to:
  /// **'Tomorrow'**
  String get tomorrow;

  /// Subtitle inside calorie ring when under daily goal
  ///
  /// In en, this message translates to:
  /// **'kcal remaining'**
  String get kcalRemaining;

  /// Subtitle inside calorie ring when over daily goal
  ///
  /// In en, this message translates to:
  /// **'kcal over'**
  String get kcalOver;

  /// Button label to add a food entry to a meal
  ///
  /// In en, this message translates to:
  /// **'Add food'**
  String get addFood;

  /// Empty state text for a meal section with no logged foods
  ///
  /// In en, this message translates to:
  /// **'No foods logged yet'**
  String get noFoodsLogged;

  /// Confirmation dialog title when deleting a logged food
  ///
  /// In en, this message translates to:
  /// **'Delete entry?'**
  String get deleteLogTitle;

  /// Confirmation dialog message when deleting a logged food
  ///
  /// In en, this message translates to:
  /// **'Remove this food from your daily diary?'**
  String get deleteLogConfirm;

  /// Cancel action button label
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// Delete action button label and tooltip
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// Title of bottom sheet for editing logged food quantity
  ///
  /// In en, this message translates to:
  /// **'Edit quantity'**
  String get editQuantity;

  /// Save action button label
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// Short unit suffix for grams
  ///
  /// In en, this message translates to:
  /// **'g'**
  String get gramsShort;

  /// Tooltip for navigating to the previous calendar day
  ///
  /// In en, this message translates to:
  /// **'Previous day'**
  String get previousDay;

  /// Tooltip for navigating to the next calendar day
  ///
  /// In en, this message translates to:
  /// **'Next day'**
  String get nextDay;

  /// Tooltip for opening the calendar date picker
  ///
  /// In en, this message translates to:
  /// **'Select date'**
  String get selectDate;

  /// Label for portion quantity input field
  ///
  /// In en, this message translates to:
  /// **'Quantity'**
  String get quantity;

  /// Validation error when quantity must be strictly positive
  ///
  /// In en, this message translates to:
  /// **'Enter a value greater than 0'**
  String get validationPositiveNumber;

  /// Error message shown if the daily dashboard stream fails
  ///
  /// In en, this message translates to:
  /// **'Could not load your daily summary.'**
  String get dashboardError;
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
      <String>['en', 'es'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
