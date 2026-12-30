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
  /// **'Today'**
  String get dashboard;

  /// Food diary and search navigation destination label
  ///
  /// In en, this message translates to:
  /// **'Log'**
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
  /// **'Snacks'**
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

  /// Hint text inside the offline food search bar
  ///
  /// In en, this message translates to:
  /// **'Search foods or brand...'**
  String get searchFoodHint;

  /// Section title for recently logged foods
  ///
  /// In en, this message translates to:
  /// **'Recent foods'**
  String get recentFoods;

  /// Filter chip label to show all foods
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get allFoods;

  /// Filter chip label to show only custom foods
  ///
  /// In en, this message translates to:
  /// **'Custom'**
  String get customFoods;

  /// Button and screen title for creating a custom food
  ///
  /// In en, this message translates to:
  /// **'Create food'**
  String get createCustomFood;

  /// English food name form label
  ///
  /// In en, this message translates to:
  /// **'Name (English)'**
  String get foodNameEn;

  /// Spanish food name form label
  ///
  /// In en, this message translates to:
  /// **'Name (Spanish)'**
  String get foodNameEs;

  /// Optional food brand form label
  ///
  /// In en, this message translates to:
  /// **'Brand (optional)'**
  String get brandOptional;

  /// Food category dropdown label
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get category;

  /// Section label for selecting per 100g or per serving input
  ///
  /// In en, this message translates to:
  /// **'Nutrition basis'**
  String get nutritionBasis;

  /// Nutrition basis option per 100 grams
  ///
  /// In en, this message translates to:
  /// **'Per 100 g'**
  String get per100g;

  /// Nutrition basis option per custom serving size
  ///
  /// In en, this message translates to:
  /// **'Per serving'**
  String get perServing;

  /// Serving weight in grams input label
  ///
  /// In en, this message translates to:
  /// **'Serving size (g)'**
  String get servingSizeGrams;

  /// Optional fiber grams input label
  ///
  /// In en, this message translates to:
  /// **'Fiber (g, optional)'**
  String get fiberOptional;

  /// Section title for optional household portion unit
  ///
  /// In en, this message translates to:
  /// **'Household unit (optional)'**
  String get householdUnitOptional;

  /// English household unit name input label
  ///
  /// In en, this message translates to:
  /// **'Unit name (English)'**
  String get unitNameEn;

  /// Spanish household unit name input label
  ///
  /// In en, this message translates to:
  /// **'Unit name (Spanish)'**
  String get unitNameEs;

  /// Household unit weight in grams input label
  ///
  /// In en, this message translates to:
  /// **'Unit weight (g)'**
  String get unitGrams;

  /// Portion unit selector label
  ///
  /// In en, this message translates to:
  /// **'Unit'**
  String get unit;

  /// Grams full label
  ///
  /// In en, this message translates to:
  /// **'Grams'**
  String get grams;

  /// Label showing computed total grams for a selected portion
  ///
  /// In en, this message translates to:
  /// **'Total weight'**
  String get totalWeight;

  /// Primary confirm button to log a food portion
  ///
  /// In en, this message translates to:
  /// **'Add to meal'**
  String get addToMeal;

  /// Empty state text when food search yields no matches
  ///
  /// In en, this message translates to:
  /// **'No foods match your search'**
  String get noResultsFound;

  /// Tooltip for clearing the search text field
  ///
  /// In en, this message translates to:
  /// **'Clear search'**
  String get clearSearch;

  /// Confirmation snackbar message after logging a food
  ///
  /// In en, this message translates to:
  /// **'Food added to your diary'**
  String get foodAddedMessage;

  /// Confirmation snackbar message after saving a custom food
  ///
  /// In en, this message translates to:
  /// **'Custom food saved'**
  String get customFoodCreatedMessage;

  /// Section title for nutrition inputs in custom food creator
  ///
  /// In en, this message translates to:
  /// **'Nutritional values'**
  String get nutritionalValues;

  /// Single-letter abbreviation for protein
  ///
  /// In en, this message translates to:
  /// **'P'**
  String get macroProteinShort;

  /// Single-letter abbreviation for carbs
  ///
  /// In en, this message translates to:
  /// **'C'**
  String get macroCarbsShort;

  /// Single-letter abbreviation for fats
  ///
  /// In en, this message translates to:
  /// **'F'**
  String get macroFatsShort;

  /// Validation error when both food name fields are empty
  ///
  /// In en, this message translates to:
  /// **'Enter a name in English or Spanish'**
  String get validationAtLeastOneName;

  /// Validation error when a non-negative macro field is negative
  ///
  /// In en, this message translates to:
  /// **'Enter 0 or a positive number'**
  String get validationNonNegativeNumber;

  /// Validation error when optional household unit is partially filled
  ///
  /// In en, this message translates to:
  /// **'Complete both a unit name and weight, or leave them empty'**
  String get validationUnitIncomplete;

  /// Protein food category label
  ///
  /// In en, this message translates to:
  /// **'Protein'**
  String get categoryProtein;

  /// Grains food category label
  ///
  /// In en, this message translates to:
  /// **'Grains & Cereals'**
  String get categoryGrains;

  /// Fruits food category label
  ///
  /// In en, this message translates to:
  /// **'Fruits'**
  String get categoryFruits;

  /// Vegetables food category label
  ///
  /// In en, this message translates to:
  /// **'Vegetables'**
  String get categoryVegetables;

  /// Dairy food category label
  ///
  /// In en, this message translates to:
  /// **'Dairy'**
  String get categoryDairy;

  /// Fats food category label
  ///
  /// In en, this message translates to:
  /// **'Healthy Fats & Nuts'**
  String get categoryFats;

  /// Legumes food category label
  ///
  /// In en, this message translates to:
  /// **'Legumes'**
  String get categoryLegumes;

  /// Other food category label
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get categoryOther;

  /// Button and modal title to log a new body weight entry
  ///
  /// In en, this message translates to:
  /// **'Log weight'**
  String get logWeight;

  /// Section title for logged weight entries
  ///
  /// In en, this message translates to:
  /// **'Weight history'**
  String get weightHistory;

  /// Label for initial logged weight
  ///
  /// In en, this message translates to:
  /// **'Starting'**
  String get startingWeight;

  /// Label for current weight
  ///
  /// In en, this message translates to:
  /// **'Current'**
  String get currentWeight;

  /// Label for target weight
  ///
  /// In en, this message translates to:
  /// **'Target'**
  String get targetWeight;

  /// Label for cumulative weight change
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get weightChange;

  /// Action to recalculate calorie and macro targets from biometrics
  ///
  /// In en, this message translates to:
  /// **'Recalculate targets'**
  String get recalculateTargets;

  /// Action to manually edit daily calorie and macro targets
  ///
  /// In en, this message translates to:
  /// **'Edit daily goals'**
  String get editGoals;

  /// Settings label for app language
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// Option to follow device system default
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get systemDefault;

  /// English language option
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get english;

  /// Spanish language option
  ///
  /// In en, this message translates to:
  /// **'Español'**
  String get spanish;

  /// Settings label for app color theme
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get theme;

  /// Light theme mode option
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get lightMode;

  /// Dark theme mode option
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get darkMode;

  /// Settings section title for offline JSON backup and restore
  ///
  /// In en, this message translates to:
  /// **'Backup & Restore'**
  String get backupAndRestore;

  /// Button label to export local database to JSON
  ///
  /// In en, this message translates to:
  /// **'Export JSON backup'**
  String get exportBackupJson;

  /// Button label to import local database from JSON
  ///
  /// In en, this message translates to:
  /// **'Import JSON backup'**
  String get importBackupJson;

  /// Success message after exporting a JSON backup file
  ///
  /// In en, this message translates to:
  /// **'Backup exported successfully'**
  String get backupExportedSuccess;

  /// Success message after restoring a JSON backup
  ///
  /// In en, this message translates to:
  /// **'Backup restored successfully'**
  String get backupImportedSuccess;

  /// Error message when selected JSON backup is invalid
  ///
  /// In en, this message translates to:
  /// **'Invalid backup file format'**
  String get invalidBackupFile;

  /// Dialog title confirming database overwrite during restore
  ///
  /// In en, this message translates to:
  /// **'Restore backup?'**
  String get confirmRestoreTitle;

  /// Dialog warning message before restoring backup data
  ///
  /// In en, this message translates to:
  /// **'This will replace your current profile, custom foods, diary logs, and weight history with the selected backup.'**
  String get confirmRestoreMessage;

  /// Kilograms unit abbreviation
  ///
  /// In en, this message translates to:
  /// **'kg'**
  String get kgUnit;

  /// Optional note input label for weight log
  ///
  /// In en, this message translates to:
  /// **'Note (optional)'**
  String get noteOptional;

  /// Empty state copy when no weight entries exist
  ///
  /// In en, this message translates to:
  /// **'Log your weight to see your progress trend.'**
  String get noWeightLogsYet;

  /// Title for the weight trend line chart card
  ///
  /// In en, this message translates to:
  /// **'Weight trend'**
  String get weightTrend;

  /// Confirmation dialog title for deleting a weight log
  ///
  /// In en, this message translates to:
  /// **'Delete weight entry?'**
  String get deleteWeightTitle;

  /// Confirmation dialog message for deleting a weight log
  ///
  /// In en, this message translates to:
  /// **'Remove this weight entry from your history?'**
  String get deleteWeightConfirm;

  /// Settings section title for user profile and nutrition targets
  ///
  /// In en, this message translates to:
  /// **'Profile & Goals'**
  String get profileAndGoals;

  /// Settings section title for theme and locale preferences
  ///
  /// In en, this message translates to:
  /// **'Appearance & Language'**
  String get appearanceAndLanguage;

  /// Confirmation snackbar message after updating targets
  ///
  /// In en, this message translates to:
  /// **'Daily goals updated'**
  String get goalsUpdatedMessage;

  /// Confirmation snackbar message after logging body weight
  ///
  /// In en, this message translates to:
  /// **'Weight logged'**
  String get weightLoggedMessage;

  /// Label preceding exported backup file path
  ///
  /// In en, this message translates to:
  /// **'Saved to:'**
  String get backupSavedPathLabel;

  /// Action button to copy exported file path to clipboard
  ///
  /// In en, this message translates to:
  /// **'Copy path'**
  String get copyPath;

  /// Snackbar confirmation after copying file path
  ///
  /// In en, this message translates to:
  /// **'Path copied to clipboard'**
  String get pathCopiedMessage;

  /// Dialog title for choosing a JSON backup file to import
  ///
  /// In en, this message translates to:
  /// **'Select backup file'**
  String get selectBackupFile;

  /// Text field label for entering a custom JSON backup path
  ///
  /// In en, this message translates to:
  /// **'Backup file path'**
  String get backupFilePath;

  /// Helper message when default backup folder has no exported files
  ///
  /// In en, this message translates to:
  /// **'No backup files found in the default folder. Enter a file path below.'**
  String get noBackupsFound;

  /// Confirm button label to execute backup restore
  ///
  /// In en, this message translates to:
  /// **'Restore'**
  String get restore;

  /// Error message when the entered backup file path does not exist
  ///
  /// In en, this message translates to:
  /// **'File not found'**
  String get fileNotFound;

  /// Close dialog button label
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// Label for progress bar toward target weight
  ///
  /// In en, this message translates to:
  /// **'Goal progress'**
  String get weightProgressLabel;

  /// Subtitle for recalculate targets tile in settings
  ///
  /// In en, this message translates to:
  /// **'Update biometrics, activity, or goal with Mifflin-St Jeor'**
  String get recalculateTargetsDesc;

  /// Subtitle for manual goals editor tile in settings
  ///
  /// In en, this message translates to:
  /// **'Manually adjust daily calories and macro grams'**
  String get editGoalsDesc;

  /// Subtitle describing offline JSON backup in settings
  ///
  /// In en, this message translates to:
  /// **'Export or restore your offline data as a portable JSON file'**
  String get backupSubtitle;

  /// Body recomposition fitness goal label
  ///
  /// In en, this message translates to:
  /// **'Recomposition'**
  String get bodyRecomposition;

  /// Tooltip and title for scanning a product barcode
  ///
  /// In en, this message translates to:
  /// **'Scan barcode'**
  String get scanBarcode;

  /// Label for manually typing a product barcode
  ///
  /// In en, this message translates to:
  /// **'Enter barcode manually'**
  String get enterBarcodeManually;

  /// Message when a scanned barcode is neither in local cache nor Open Food Facts
  ///
  /// In en, this message translates to:
  /// **'Product not found. Create it once to save it offline.'**
  String get productNotFoundOffline;

  /// Sodium micronutrient label
  ///
  /// In en, this message translates to:
  /// **'Sodium'**
  String get sodium;

  /// Sugar micronutrient label
  ///
  /// In en, this message translates to:
  /// **'Sugar'**
  String get sugar;

  /// Saturated fat micronutrient label
  ///
  /// In en, this message translates to:
  /// **'Saturated fat'**
  String get saturatedFat;

  /// Dietary fiber label
  ///
  /// In en, this message translates to:
  /// **'Fiber'**
  String get fiber;

  /// Hydration tracking card title
  ///
  /// In en, this message translates to:
  /// **'Hydration'**
  String get waterIntake;

  /// Settings section title for local reminders
  ///
  /// In en, this message translates to:
  /// **'Reminders & Notifications'**
  String get notifications;

  /// Toggle label for daily meal logging reminders
  ///
  /// In en, this message translates to:
  /// **'Meal reminders'**
  String get mealReminders;

  /// Toggle label for periodic water intake reminders
  ///
  /// In en, this message translates to:
  /// **'Hydration reminders'**
  String get waterReminders;

  /// Toggle label for weekly weight logging reminder
  ///
  /// In en, this message translates to:
  /// **'Weekly weigh-in'**
  String get weeklyWeighInReminder;

  /// Optional EAN/UPC barcode input label
  ///
  /// In en, this message translates to:
  /// **'Barcode (optional)'**
  String get barcodeOptional;

  /// Hint example for Colombian EAN-13 barcode input
  ///
  /// In en, this message translates to:
  /// **'e.g. 7702177000018'**
  String get barcodeInputHint;

  /// Button label to look up a manually typed barcode
  ///
  /// In en, this message translates to:
  /// **'Lookup barcode'**
  String get searchBarcode;

  /// Camera guidance label on barcode scanner screen
  ///
  /// In en, this message translates to:
  /// **'Align the product barcode inside the frame'**
  String get scanningHint;

  /// Explanation shown on desktop/web instead of camera preview
  ///
  /// In en, this message translates to:
  /// **'Camera scanning is available on Android and iOS. Enter a barcode below to search offline or on Open Food Facts.'**
  String get desktopScannerFallback;

  /// Progress text while checking local cache and Open Food Facts
  ///
  /// In en, this message translates to:
  /// **'Looking up product...'**
  String get lookingUpBarcode;

  /// Expandable section title for sodium, fiber, sugar, and saturated fat
  ///
  /// In en, this message translates to:
  /// **'Daily micronutrients'**
  String get micronutrients;

  /// Milligrams unit abbreviation
  ///
  /// In en, this message translates to:
  /// **'mg'**
  String get mgUnit;

  /// Milliliters unit abbreviation
  ///
  /// In en, this message translates to:
  /// **'ml'**
  String get mlUnit;

  /// Button label for logging a custom water amount
  ///
  /// In en, this message translates to:
  /// **'Custom'**
  String get customWaterAmount;

  /// Dialog title and field label for logging custom water volume
  ///
  /// In en, this message translates to:
  /// **'Add water (ml)'**
  String get addWaterMl;

  /// Optional sodium in milligrams input label
  ///
  /// In en, this message translates to:
  /// **'Sodium (mg, optional)'**
  String get sodiumMgOptional;

  /// Optional sugar in grams input label
  ///
  /// In en, this message translates to:
  /// **'Sugar (g, optional)'**
  String get sugarOptional;

  /// Optional saturated fat in grams input label
  ///
  /// In en, this message translates to:
  /// **'Saturated fat (g, optional)'**
  String get saturatedFatOptional;

  /// Helper subtitle for notifications section in settings
  ///
  /// In en, this message translates to:
  /// **'Schedule local offline reminders without an internet connection'**
  String get notificationsDesc;

  /// Subtitle for meal reminders switch
  ///
  /// In en, this message translates to:
  /// **'Daily alerts at your chosen meal times'**
  String get mealRemindersDesc;

  /// Subtitle for water reminders switch
  ///
  /// In en, this message translates to:
  /// **'Periodic alerts throughout the day to stay hydrated'**
  String get waterRemindersDesc;

  /// Subtitle for weekly weigh-in reminder switch
  ///
  /// In en, this message translates to:
  /// **'Weekly alert every Monday morning'**
  String get weeklyWeighInDesc;

  /// Informational note displayed on desktop platforms
  ///
  /// In en, this message translates to:
  /// **'Scheduled local alerts run on Android and iOS. Your preferences are saved locally.'**
  String get desktopNotificationsNote;

  /// Notification body for breakfast reminder
  ///
  /// In en, this message translates to:
  /// **'Time to log your breakfast in MacroLab'**
  String get breakfastReminderBody;

  /// Notification body for lunch reminder
  ///
  /// In en, this message translates to:
  /// **'Time to log your lunch in MacroLab'**
  String get lunchReminderBody;

  /// Notification body for dinner reminder
  ///
  /// In en, this message translates to:
  /// **'Time to log your dinner in MacroLab'**
  String get dinnerReminderBody;

  /// Notification body for hydration reminder
  ///
  /// In en, this message translates to:
  /// **'Remember to drink a glass of water'**
  String get waterReminderBody;

  /// Notification body for weekly weigh-in reminder
  ///
  /// In en, this message translates to:
  /// **'Log your weekly weight to track your progress'**
  String get weighInReminderBody;

  /// Snackbar confirmation after logging water
  ///
  /// In en, this message translates to:
  /// **'Water logged'**
  String get waterAddedMessage;

  /// Button label to query Open Food Facts Colombia by name
  ///
  /// In en, this message translates to:
  /// **'Search online catalog'**
  String get searchOnlineCatalog;

  /// Section header for online search results
  ///
  /// In en, this message translates to:
  /// **'Online catalog (Open Food Facts)'**
  String get onlineResults;

  /// Progress text while querying Open Food Facts by name
  ///
  /// In en, this message translates to:
  /// **'Searching online catalog...'**
  String get searchingOnline;

  /// Error text when online food search fails
  ///
  /// In en, this message translates to:
  /// **'Could not reach the online catalog. Check your internet connection.'**
  String get onlineSearchError;

  /// Empty state text when online search returns zero items
  ///
  /// In en, this message translates to:
  /// **'No online products found for this search'**
  String get noOnlineResults;

  /// Action button on online search result to save offline and log portion
  ///
  /// In en, this message translates to:
  /// **'Save & log'**
  String get importAndLog;

  /// Settings label for optional USDA FoodData Central API key
  ///
  /// In en, this message translates to:
  /// **'USDA API key (optional)'**
  String get usdaApiKeyLabel;

  /// Hint text explaining default USDA DEMO_KEY behavior
  ///
  /// In en, this message translates to:
  /// **'Uses DEMO_KEY by default'**
  String get usdaApiKeyHint;

  /// Snackbar confirmation after saving USDA API key
  ///
  /// In en, this message translates to:
  /// **'USDA API key updated'**
  String get usdaApiKeySaved;

  /// Tooltip for navigating to the previous 7-day week
  ///
  /// In en, this message translates to:
  /// **'Previous week'**
  String get previousWeek;

  /// Tooltip for navigating to the next 7-day week
  ///
  /// In en, this message translates to:
  /// **'Next week'**
  String get nextWeek;

  /// Single-letter abbreviation for Monday
  ///
  /// In en, this message translates to:
  /// **'M'**
  String get weekdayMon;

  /// Single-letter abbreviation for Tuesday
  ///
  /// In en, this message translates to:
  /// **'T'**
  String get weekdayTue;

  /// Single-letter abbreviation for Wednesday
  ///
  /// In en, this message translates to:
  /// **'W'**
  String get weekdayWed;

  /// Single-letter abbreviation for Thursday
  ///
  /// In en, this message translates to:
  /// **'T'**
  String get weekdayThu;

  /// Single-letter abbreviation for Friday
  ///
  /// In en, this message translates to:
  /// **'F'**
  String get weekdayFri;

  /// Single-letter abbreviation for Saturday
  ///
  /// In en, this message translates to:
  /// **'S'**
  String get weekdaySat;

  /// Single-letter abbreviation for Sunday
  ///
  /// In en, this message translates to:
  /// **'S'**
  String get weekdaySun;

  /// Quick tab label for recently logged foods
  ///
  /// In en, this message translates to:
  /// **'Recent'**
  String get tabRecent;

  /// Quick tab label for most frequently logged foods
  ///
  /// In en, this message translates to:
  /// **'Frequent'**
  String get tabFrequent;

  /// Quick tab label for user-created custom foods
  ///
  /// In en, this message translates to:
  /// **'My Foods'**
  String get tabMyFoods;

  /// Quick tab label for saved composite recipes and meals
  ///
  /// In en, this message translates to:
  /// **'My Meals'**
  String get tabMyMeals;

  /// Button and screen title for creating a recipe or meal
  ///
  /// In en, this message translates to:
  /// **'Create meal'**
  String get createRecipe;

  /// Screen title when editing an existing recipe
  ///
  /// In en, this message translates to:
  /// **'Edit meal'**
  String get editRecipe;

  /// Input label for recipe display name
  ///
  /// In en, this message translates to:
  /// **'Meal / recipe name'**
  String get recipeName;

  /// Placeholder hint for recipe name input
  ///
  /// In en, this message translates to:
  /// **'e.g. High-protein breakfast'**
  String get recipeNameHint;

  /// Input label for how many servings a recipe produces
  ///
  /// In en, this message translates to:
  /// **'Servings yield'**
  String get servingsCount;

  /// Header for live macro calculation per recipe serving
  ///
  /// In en, this message translates to:
  /// **'Macros per serving'**
  String get perServingPreview;

  /// Section title for recipe ingredients list
  ///
  /// In en, this message translates to:
  /// **'Ingredients'**
  String get ingredients;

  /// Button label to pick and add a food ingredient to a recipe
  ///
  /// In en, this message translates to:
  /// **'Add ingredient'**
  String get addIngredient;

  /// Empty state hint inside recipe creator
  ///
  /// In en, this message translates to:
  /// **'Add ingredients from your offline catalog to calculate live macros.'**
  String get noIngredientsYet;

  /// Validation feedback when trying to save a recipe with zero ingredients
  ///
  /// In en, this message translates to:
  /// **'Add at least one ingredient before saving'**
  String get validationAtLeastOneIngredient;

  /// Empty state copy inside My Foods tab
  ///
  /// In en, this message translates to:
  /// **'You haven\'t created any custom foods yet.'**
  String get noCustomFoodsYet;

  /// Empty state copy inside My Meals tab
  ///
  /// In en, this message translates to:
  /// **'Save your favorite meal combos to log them in one tap.'**
  String get noRecipesYet;

  /// SnackBar action label to undo a quick-added log
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get undo;

  /// Tooltip for one-tap plus button on food and recipe rows
  ///
  /// In en, this message translates to:
  /// **'Quick add 1 serving'**
  String get quickAddTooltip;

  /// Short confirmation message after one-tap quick add
  ///
  /// In en, this message translates to:
  /// **'Added to diary'**
  String get quickAddedMessage;

  /// Confirmation message after logging a saved recipe
  ///
  /// In en, this message translates to:
  /// **'Meal logged to diary'**
  String get recipeLoggedMessage;

  /// Confirmation message after creating or updating a recipe
  ///
  /// In en, this message translates to:
  /// **'Meal saved'**
  String get recipeSavedMessage;

  /// Dialog title confirming recipe deletion
  ///
  /// In en, this message translates to:
  /// **'Delete meal?'**
  String get deleteRecipeTitle;

  /// Dialog body confirming recipe deletion
  ///
  /// In en, this message translates to:
  /// **'Remove this saved meal from My Meals?'**
  String get deleteRecipeConfirm;

  /// Input label for choosing servings multiplier when logging a recipe
  ///
  /// In en, this message translates to:
  /// **'Servings to log'**
  String get servingsToLog;

  /// Primary action button to log a recipe into a daily meal
  ///
  /// In en, this message translates to:
  /// **'Log meal'**
  String get logMeal;

  /// Short unit suffix for recipe servings
  ///
  /// In en, this message translates to:
  /// **'servings'**
  String get servingsShort;

  /// Pluralized count of ingredients in a saved recipe
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 ingredient} other{{count} ingredients}}'**
  String ingredientsCountLabel(int count);

  /// Screen title for offline smart meal plan generator
  ///
  /// In en, this message translates to:
  /// **'Smart Meal Plan'**
  String get smartPlanTitle;

  /// Primary CTA button on dashboard to open Smart Meal Plan
  ///
  /// In en, this message translates to:
  /// **'Generate Day Plan'**
  String get generateDayPlan;

  /// Supporting copy for the smart plan banner on dashboard
  ///
  /// In en, this message translates to:
  /// **'Build an optimized offline 4-meal plan matching your daily macros'**
  String get generateDayPlanDesc;

  /// Tooltip and button label to regenerate unlocked meals
  ///
  /// In en, this message translates to:
  /// **'Regenerate plan'**
  String get regeneratePlan;

  /// Primary button to insert all planned meals into DailyLogs
  ///
  /// In en, this message translates to:
  /// **'Apply plan to today'**
  String get applyPlanToDay;

  /// Snackbar confirmation after applying a generated plan
  ///
  /// In en, this message translates to:
  /// **'Meal plan applied to your diary'**
  String get planAppliedMessage;

  /// Title of the top summary card in SmartPlanScreen
  ///
  /// In en, this message translates to:
  /// **'Planned vs Daily Goal'**
  String get planSummaryTitle;

  /// Tooltip to lock a food item so regeneration keeps it
  ///
  /// In en, this message translates to:
  /// **'Lock food'**
  String get lockFood;

  /// Tooltip to unlock a previously locked food item
  ///
  /// In en, this message translates to:
  /// **'Unlock food'**
  String get unlockFood;

  /// Tooltip to replace a single food item with an equivalent alternative
  ///
  /// In en, this message translates to:
  /// **'Swap food'**
  String get swapFood;

  /// Fallback copy when no active profile exists
  ///
  /// In en, this message translates to:
  /// **'Complete your profile first to generate a meal plan.'**
  String get smartPlanNoProfile;

  /// Carbohydrate food role category label
  ///
  /// In en, this message translates to:
  /// **'Carbohydrates'**
  String get categoryCarb;

  /// Vegetables and fruits food role category label
  ///
  /// In en, this message translates to:
  /// **'Vegetables & Fruits'**
  String get categoryVeggieFruit;

  /// Dairy and other food role category label
  ///
  /// In en, this message translates to:
  /// **'Dairy & Other'**
  String get categoryDairyOther;

  /// Complete meals and full recipes food category label
  ///
  /// In en, this message translates to:
  /// **'Complete Meals'**
  String get categoryCompleteMeals;

  /// Action label and sheet title for logging calories and macros directly
  ///
  /// In en, this message translates to:
  /// **'Quick Add macros'**
  String get quickAddMacros;

  /// Helper subtitle inside the Quick Add macros sheet
  ///
  /// In en, this message translates to:
  /// **'Log calories and macros directly without creating a catalog item'**
  String get quickAddSubtitle;

  /// Optional description field label in Quick Add macros sheet
  ///
  /// In en, this message translates to:
  /// **'Description (optional)'**
  String get quickAddTitleOptional;

  /// Placeholder hint for Quick Add description input
  ///
  /// In en, this message translates to:
  /// **'e.g. Restaurant lunch'**
  String get quickAddTitleHint;

  /// Default title when user saves a Quick Add without typing a name
  ///
  /// In en, this message translates to:
  /// **'Quick Add'**
  String get quickAddDefaultTitle;

  /// Helper text explaining automatic calorie computation in Quick Add
  ///
  /// In en, this message translates to:
  /// **'Leave empty to auto-calculate (P×4 + C×4 + F×9)'**
  String get quickAddCaloriesAutoHint;

  /// Badge label when Quick Add calories are computed automatically
  ///
  /// In en, this message translates to:
  /// **'Auto-calculated from macros'**
  String get quickAddAutoCaloriesPreview;

  /// Validation error when all Quick Add numeric inputs are empty or zero
  ///
  /// In en, this message translates to:
  /// **'Enter calories or at least one macronutrient greater than 0'**
  String get quickAddValidationNeedValue;

  /// Snackbar confirmation after logging a Quick Add entry
  ///
  /// In en, this message translates to:
  /// **'Quick macros logged'**
  String get quickAddAddedMessage;

  /// Tooltip for contextual menu button on a meal card
  ///
  /// In en, this message translates to:
  /// **'Meal options'**
  String get mealOptions;

  /// Tooltip for contextual menu button on the daily date header
  ///
  /// In en, this message translates to:
  /// **'Day options'**
  String get dayOptions;

  /// Menu action to copy a meal's entries from yesterday
  ///
  /// In en, this message translates to:
  /// **'Copy from yesterday'**
  String get copyFromYesterday;

  /// Menu action to pick a date and copy a meal's entries
  ///
  /// In en, this message translates to:
  /// **'Copy from another date...'**
  String get copyFromAnotherDate;

  /// Menu action to duplicate all meals from yesterday
  ///
  /// In en, this message translates to:
  /// **'Copy full day from yesterday'**
  String get copyFullDayFromYesterday;

  /// Menu action to duplicate all meals from a chosen date
  ///
  /// In en, this message translates to:
  /// **'Copy full day from another date...'**
  String get copyFullDayFromDate;

  /// Snackbar confirmation showing how many meal entries were copied
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 entry copied} other{{count} entries copied}}'**
  String entriesCopiedMessage(int count);

  /// Snackbar message when the source date has no entries to copy
  ///
  /// In en, this message translates to:
  /// **'No food entries found on that date to copy'**
  String get noEntriesToCopy;

  /// Section title for Raw vs Cooked toggle in PortionSelectorSheet
  ///
  /// In en, this message translates to:
  /// **'Preparation state'**
  String get preparationState;

  /// Raw food preparation state label
  ///
  /// In en, this message translates to:
  /// **'Raw'**
  String get rawState;

  /// Cooked food preparation state label
  ///
  /// In en, this message translates to:
  /// **'Cooked'**
  String get cookedState;

  /// Label showing converted grams equivalent when toggling Raw vs Cooked
  ///
  /// In en, this message translates to:
  /// **'Nutritional equivalent'**
  String get nutritionalEquivalent;

  /// Quick logging option to open CreateFoodScreen with on-device OCR label scanner
  ///
  /// In en, this message translates to:
  /// **'Scan nutrition label (OCR)'**
  String get scanNutritionLabel;

  /// Option to capture a nutrition label photo using the camera
  ///
  /// In en, this message translates to:
  /// **'Take photo'**
  String get scanFromCamera;

  /// Option to pick a nutrition label photo from device gallery
  ///
  /// In en, this message translates to:
  /// **'Choose from gallery'**
  String get scanFromGallery;

  /// Progress text while ML Kit OCR analyzes the photo
  ///
  /// In en, this message translates to:
  /// **'Reading nutrition label...'**
  String get ocrScanning;

  /// Notice shown on desktop/web platforms where ML Kit OCR is unavailable
  ///
  /// In en, this message translates to:
  /// **'Offline OCR scanning is available on Android and iOS. Enter the nutrition values manually below.'**
  String get ocrDesktopUnsupported;

  /// Message when OCR completes without finding recognizable nutrition numbers
  ///
  /// In en, this message translates to:
  /// **'Could not detect nutrition values. Try a clearer photo or enter them manually.'**
  String get ocrNoValuesFound;

  /// Snackbar confirmation after autofilling CreateFoodScreen fields via OCR
  ///
  /// In en, this message translates to:
  /// **'Nutrition fields autofilled from label'**
  String get ocrFieldsAutofilled;

  /// Button label in SmartPlanScreen to generate a multi-day grocery checklist
  ///
  /// In en, this message translates to:
  /// **'Generate shopping list'**
  String get generateShoppingList;

  /// Title of the shopping list sheet generated from SmartMealPlan
  ///
  /// In en, this message translates to:
  /// **'Shopping List'**
  String get shoppingListTitle;

  /// Label for selecting 1 to 7 days multiplier in shopping list
  ///
  /// In en, this message translates to:
  /// **'Days to shop for'**
  String get shoppingListDaysLabel;

  /// Pluralized day count chip label
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 day} other{{count} days}}'**
  String daysCountLabel(int count);

  /// Button to copy the formatted shopping list to clipboard
  ///
  /// In en, this message translates to:
  /// **'Copy list'**
  String get copyShoppingList;

  /// Snackbar confirmation after copying shopping list
  ///
  /// In en, this message translates to:
  /// **'Shopping list copied to clipboard'**
  String get shoppingListCopied;

  /// Progress counter showing unchecked vs total items in shopping list
  ///
  /// In en, this message translates to:
  /// **'{remaining} of {total} items remaining'**
  String itemsRemainingLabel(int remaining, int total);

  /// Message when all items in the shopping list are marked complete
  ///
  /// In en, this message translates to:
  /// **'All ingredients checked off!'**
  String get shoppingListAllChecked;

  /// Settings section title for training vs rest day macro cycling
  ///
  /// In en, this message translates to:
  /// **'Calorie & Carb Cycling'**
  String get calorieCycling;

  /// Subtitle explaining calorie/carb cycling in Settings
  ///
  /// In en, this message translates to:
  /// **'Boost calories and carbs automatically on training days'**
  String get calorieCyclingDesc;

  /// Label above weekday selector for training days
  ///
  /// In en, this message translates to:
  /// **'Training days'**
  String get trainingDays;

  /// Badge label when the selected day is a configured training day
  ///
  /// In en, this message translates to:
  /// **'Training day'**
  String get trainingDayBadge;

  /// Badge label when the selected day is a rest day
  ///
  /// In en, this message translates to:
  /// **'Rest day'**
  String get restDayBadge;

  /// Input label for extra calories on training days
  ///
  /// In en, this message translates to:
  /// **'Training day calorie bonus (kcal)'**
  String get trainingCalorieBonusLabel;

  /// Input label for extra carbohydrate grams on training days
  ///
  /// In en, this message translates to:
  /// **'Training day extra carbs (g)'**
  String get trainingCarbBonusLabel;

  /// Snackbar confirmation after saving calorie cycling config
  ///
  /// In en, this message translates to:
  /// **'Cycling settings updated'**
  String get cyclingSavedMessage;

  /// Label showing cumulative adaptive calorie adjustment in Settings
  ///
  /// In en, this message translates to:
  /// **'Active adaptive adjustment: {delta} kcal'**
  String adaptiveAdjustmentActive(String delta);

  /// Button to reset cumulative adaptive calorie adjustment to 0
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get resetAdaptiveAdjustment;

  /// Card title for the daily supplements checklist on Dashboard
  ///
  /// In en, this message translates to:
  /// **'Daily Supplements'**
  String get supplementsTitle;

  /// Button and dialog title for creating a new tracked supplement
  ///
  /// In en, this message translates to:
  /// **'Add supplement'**
  String get addSupplement;

  /// Input label for supplement name
  ///
  /// In en, this message translates to:
  /// **'Supplement name'**
  String get supplementName;

  /// Placeholder hint for supplement name
  ///
  /// In en, this message translates to:
  /// **'e.g. Creatine monohydrate'**
  String get supplementNameHint;

  /// Input label for supplement dose
  ///
  /// In en, this message translates to:
  /// **'Dose'**
  String get supplementDose;

  /// Placeholder hint for supplement dose
  ///
  /// In en, this message translates to:
  /// **'e.g. 5 g'**
  String get supplementDoseHint;

  /// Empty state copy inside Daily Supplements card
  ///
  /// In en, this message translates to:
  /// **'Track daily creatine, whey, or vitamins in one tap.'**
  String get noSupplementsYet;

  /// Dialog title confirming supplement deletion
  ///
  /// In en, this message translates to:
  /// **'Delete supplement?'**
  String get deleteSupplementTitle;

  /// Dialog body confirming supplement deletion
  ///
  /// In en, this message translates to:
  /// **'Remove this supplement and its daily check-off history?'**
  String get deleteSupplementConfirm;

  /// Section title for anthropometric tape measurements on ProgressScreen
  ///
  /// In en, this message translates to:
  /// **'Body Measurements'**
  String get bodyMeasurements;

  /// Button and modal title for logging waist, neck, and hip measurements
  ///
  /// In en, this message translates to:
  /// **'Log measurement'**
  String get logMeasurement;

  /// Waist circumference input label in centimeters
  ///
  /// In en, this message translates to:
  /// **'Waist (cm)'**
  String get waistCm;

  /// Neck circumference input label in centimeters
  ///
  /// In en, this message translates to:
  /// **'Neck (cm)'**
  String get neckCm;

  /// Hip circumference input label in centimeters (used for women)
  ///
  /// In en, this message translates to:
  /// **'Hip (cm)'**
  String get hipCm;

  /// Metric label for U.S. Navy estimated body fat percentage
  ///
  /// In en, this message translates to:
  /// **'Est. Body Fat'**
  String get estimatedBodyFat;

  /// Metric label for estimated lean body mass in kg
  ///
  /// In en, this message translates to:
  /// **'Lean Mass'**
  String get leanBodyMass;

  /// Empty state hint inside Body Measurements section
  ///
  /// In en, this message translates to:
  /// **'Log waist and neck measurements to estimate body fat % (U.S. Navy formula).'**
  String get noMeasurementsYet;

  /// Snackbar confirmation after saving body measurement
  ///
  /// In en, this message translates to:
  /// **'Body measurement saved'**
  String get measurementSavedMessage;

  /// Dialog title confirming body measurement deletion
  ///
  /// In en, this message translates to:
  /// **'Delete measurement?'**
  String get deleteMeasurementTitle;

  /// Dialog body confirming body measurement deletion
  ///
  /// In en, this message translates to:
  /// **'Remove this body measurement from your history?'**
  String get deleteMeasurementConfirm;

  /// Title of the weekly adaptive calorie recommendation card
  ///
  /// In en, this message translates to:
  /// **'Weekly Adaptive Coach'**
  String get adaptiveCoachingTitle;

  /// Primary button to accept a suggested calorie delta
  ///
  /// In en, this message translates to:
  /// **'Apply {delta} kcal'**
  String acceptAdjustment(String delta);

  /// Secondary button to dismiss the current weekly coaching suggestion
  ///
  /// In en, this message translates to:
  /// **'Dismiss'**
  String get dismissAdjustment;

  /// Snackbar confirmation after applying adaptive coaching adjustment
  ///
  /// In en, this message translates to:
  /// **'Daily calorie target adjusted'**
  String get coachingAppliedMessage;

  /// Compact summary line showing adherence percentage and weekly weight trend
  ///
  /// In en, this message translates to:
  /// **'14-day adherence: {pct}% · Trend: {trend} kg/wk'**
  String coachingAdherenceSummary(int pct, String trend);

  /// Adaptive coaching explanation when fat loss stalls
  ///
  /// In en, this message translates to:
  /// **'Your weight trend is slower than expected for fat loss. A modest reduction helps restore steady progress.'**
  String get coachingReasonLoseTooSlow;

  /// Adaptive coaching explanation when weight loss is too rapid
  ///
  /// In en, this message translates to:
  /// **'You are losing weight faster than recommended. Adding calories protects lean muscle mass.'**
  String get coachingReasonLoseTooFast;

  /// Adaptive coaching explanation when gaining weight during recomposition
  ///
  /// In en, this message translates to:
  /// **'Weight is trending up during recomposition. Trimming a few calories keeps fat gain in check.'**
  String get coachingReasonRecompGaining;

  /// Adaptive coaching explanation when losing too quickly during recomposition
  ///
  /// In en, this message translates to:
  /// **'Weight is dropping faster than ideal for recomposition. Slightly higher calories support muscle retention.'**
  String get coachingReasonRecompLosingTooFast;

  /// Adaptive coaching explanation when bulking pace is too slow
  ///
  /// In en, this message translates to:
  /// **'Weight gain is below target pace. A small calorie bump supports lean muscle growth.'**
  String get coachingReasonGainTooSlow;

  /// Adaptive coaching explanation when bulking pace is too fast
  ///
  /// In en, this message translates to:
  /// **'Weight is increasing faster than planned. Dialing calories back slightly minimizes excess fat gain.'**
  String get coachingReasonGainTooFast;

  /// Adaptive coaching explanation when weight drifts up during maintenance
  ///
  /// In en, this message translates to:
  /// **'Weight is drifting upward from maintenance. A light reduction helps stabilize your weight.'**
  String get coachingReasonMaintainUp;

  /// Adaptive coaching explanation when weight drifts down during maintenance
  ///
  /// In en, this message translates to:
  /// **'Weight is drifting downward from maintenance. A small increase helps keep your weight steady.'**
  String get coachingReasonMaintainDown;

  /// Section and card title for intermittent fasting protocol and timer
  ///
  /// In en, this message translates to:
  /// **'Intermittent Fasting'**
  String get intermittentFasting;

  /// Helper subtitle for intermittent fasting settings
  ///
  /// In en, this message translates to:
  /// **'Track your daily fasting and eating windows offline'**
  String get intermittentFastingDesc;

  /// Disabled state for intermittent fasting protocol
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get fastingOff;

  /// Button label to start a new fasting timer
  ///
  /// In en, this message translates to:
  /// **'Start fast'**
  String get startFast;

  /// Button label to end the active fast
  ///
  /// In en, this message translates to:
  /// **'Break fast'**
  String get breakFast;

  /// Label for elapsed fasting time
  ///
  /// In en, this message translates to:
  /// **'Elapsed'**
  String get fastingElapsed;

  /// Label for remaining fasting time until eating window opens
  ///
  /// In en, this message translates to:
  /// **'Remaining'**
  String get fastingRemaining;

  /// Status message once target fasting duration is reached
  ///
  /// In en, this message translates to:
  /// **'Eating window open!'**
  String get fastingWindowOpen;

  /// Idle prompt inside FastingTimerCard when no fast is running
  ///
  /// In en, this message translates to:
  /// **'Tap Start fast after your last meal to begin tracking your {protocol} window.'**
  String fastingReadyPrompt(String protocol);

  /// Section title for 7 and 30 day adherence analytics in ProgressScreen
  ///
  /// In en, this message translates to:
  /// **'Nutrition Analytics'**
  String get adherenceAnalyticsTitle;

  /// Label for consecutive logged days streak
  ///
  /// In en, this message translates to:
  /// **'Current streak'**
  String get currentStreakLabel;

  /// 7-day analytics window selector label
  ///
  /// In en, this message translates to:
  /// **'7 days'**
  String get window7Days;

  /// 30-day analytics window selector label
  ///
  /// In en, this message translates to:
  /// **'30 days'**
  String get window30Days;

  /// Subheader for real daily macro averages in analytics
  ///
  /// In en, this message translates to:
  /// **'Daily averages vs goal'**
  String get dailyAverages;

  /// Logged days count inside analytics window
  ///
  /// In en, this message translates to:
  /// **'{logged} of {total} days logged'**
  String loggedDaysLabel(int logged, int total);

  /// Subheader for top 5 most frequent foods of the month
  ///
  /// In en, this message translates to:
  /// **'Top 5 most logged foods'**
  String get topFoodsTitle;

  /// Subheader for top 3 calorie contributors of the month
  ///
  /// In en, this message translates to:
  /// **'Top 3 calorie sources'**
  String get topCalorieSourcesTitle;

  /// Subheader for top 3 sodium contributors of the month
  ///
  /// In en, this message translates to:
  /// **'Top 3 sodium sources'**
  String get topSodiumSourcesTitle;

  /// Empty state copy inside Nutrition Analytics card
  ///
  /// In en, this message translates to:
  /// **'Log a few days of meals to unlock your 7 and 30 day analytics.'**
  String get noAnalyticsDataYet;

  /// Compact multiplier showing how many times a food was logged
  ///
  /// In en, this message translates to:
  /// **'{count}×'**
  String timesLoggedLabel(int count);

  /// Title for the daily 0-100 nutrition quality score card on Dashboard
  ///
  /// In en, this message translates to:
  /// **'Nutrition Quality Index'**
  String get nutritionQualityTitle;

  /// Nutrition quality tier label for scores >= 80
  ///
  /// In en, this message translates to:
  /// **'Excellent'**
  String get qualityExcellent;

  /// Nutrition quality tier label for scores 60-79
  ///
  /// In en, this message translates to:
  /// **'Good'**
  String get qualityGood;

  /// Nutrition quality tier label for scores 40-59
  ///
  /// In en, this message translates to:
  /// **'Fair'**
  String get qualityFair;

  /// Nutrition quality tier label for scores < 40
  ///
  /// In en, this message translates to:
  /// **'Needs attention'**
  String get qualityNeedsAttention;

  /// Breakdown label for g protein per 100 kcal
  ///
  /// In en, this message translates to:
  /// **'Protein density'**
  String get proteinDensityLabel;

  /// Breakdown label for combined sodium and sugar moderation score
  ///
  /// In en, this message translates to:
  /// **'Sodium & Sugar'**
  String get sodiumAndSugarLabel;

  /// Card title for predictive goal weight projection in ProgressScreen
  ///
  /// In en, this message translates to:
  /// **'Goal Date Projection'**
  String get goalProjectionTitle;

  /// Label above projected goal completion date
  ///
  /// In en, this message translates to:
  /// **'Estimated target date'**
  String get estimatedGoalDateLabel;

  /// Label for weekly weight change velocity in kg/week
  ///
  /// In en, this message translates to:
  /// **'Projected pace'**
  String get weeklyRateLabel;

  /// Label above interactive ±200 kcal simulation controls
  ///
  /// In en, this message translates to:
  /// **'What-if calorie adjustment'**
  String get whatIfSimulationLabel;

  /// Empty/insufficient state message inside GoalProjectionCard
  ///
  /// In en, this message translates to:
  /// **'Log at least 2 weigh-ins across different days to project your goal date.'**
  String get projectionNeedMoreData;

  /// Status message when smoothed weight has reached targetWeightKg
  ///
  /// In en, this message translates to:
  /// **'Target weight reached!'**
  String get projectionGoalReached;

  /// Status message when current weight slope does not approach targetWeightKg
  ///
  /// In en, this message translates to:
  /// **'Current trend is moving away from your target. Try simulating a calorie adjustment below.'**
  String get projectionMovingAway;

  /// Section title for locally detected 30-day nutrition/weight correlations
  ///
  /// In en, this message translates to:
  /// **'Findings & Patterns (30d)'**
  String get patternInsightsTitle;

  /// Placeholder message when no statistically clear 30-day correlations are detected yet
  ///
  /// In en, this message translates to:
  /// **'Keep logging daily meals and weigh-ins to uncover personalized local correlations.'**
  String get noPatternsDetectedYet;

  /// Insight copy when high-sodium days predict next-day water retention
  ///
  /// In en, this message translates to:
  /// **'Days above your sodium limit correlate with +{delta} kg higher next-day scale weight ({count} days observed).'**
  String patternHighSodiumInsight(String delta, int count);

  /// Insight copy when late dinners predict next-day weight spikes
  ///
  /// In en, this message translates to:
  /// **'Late dinners (after 9 PM) correlate with +{delta} kg next-day weight fluctuation ({count} days observed).'**
  String patternLateDinnerInsight(String delta, int count);

  /// Insight copy when hitting protein target improves calorie adherence
  ///
  /// In en, this message translates to:
  /// **'Hitting your protein target is linked to +{pct}% better daily calorie adherence ({count} days observed).'**
  String patternHighProteinAdherence(int pct, int count);

  /// Optional field in CreateRecipeScreen for batch Meal Prep by final cooked weight
  ///
  /// In en, this message translates to:
  /// **'Final cooked batch weight (g, optional)'**
  String get totalCookedWeightOptional;

  /// Placeholder hint for total cooked recipe batch weight
  ///
  /// In en, this message translates to:
  /// **'e.g. 950 g after cooking'**
  String get totalCookedWeightHint;

  /// Toggle option in recipe logger to log by serving multiplier
  ///
  /// In en, this message translates to:
  /// **'By servings'**
  String get logByServings;

  /// Toggle option in recipe logger to log served grams from final cooked batch
  ///
  /// In en, this message translates to:
  /// **'By cooked grams'**
  String get logByCookedGrams;

  /// Input label for grams served from a cooked Meal Prep batch
  ///
  /// In en, this message translates to:
  /// **'Served cooked weight (g)'**
  String get servedCookedGrams;

  /// Title and CTA for the reverse macro-gap food matcher
  ///
  /// In en, this message translates to:
  /// **'What can I eat?'**
  String get whatCanIEatTitle;

  /// Subtitle for reverse macro-gap food matcher
  ///
  /// In en, this message translates to:
  /// **'Fit remaining macros without exceeding calories'**
  String get whatCanIEatSubtitle;

  /// Summary banner of remaining daily macros inside MacroGapMatcherSheet
  ///
  /// In en, this message translates to:
  /// **'Remaining: {kcal} kcal · P {p}g · C {c}g · F {f}g'**
  String remainingMacrosBanner(int kcal, int p, int c, int f);

  /// Badge showing how well a suggested food fills remaining macros
  ///
  /// In en, this message translates to:
  /// **'{score}% fit'**
  String fitScoreBadge(int score);

  /// Empty state copy inside MacroGapMatcherSheet
  ///
  /// In en, this message translates to:
  /// **'Your daily calories are already filled or no matching foods were found.'**
  String get noMacroGapSuggestions;

  /// Title and tooltip for offline voice meal logging sheet
  ///
  /// In en, this message translates to:
  /// **'Voice Meal Logging'**
  String get voiceLogTitle;

  /// Input hint inside VoiceMealLogSheet
  ///
  /// In en, this message translates to:
  /// **'Say or type e.g. \"2 eggs, 1 arepa and 150 grams of chicken\"'**
  String get voiceLogHint;

  /// Status copy while device microphone is actively listening
  ///
  /// In en, this message translates to:
  /// **'Listening...'**
  String get voiceListening;

  /// Button label to start speech recognition
  ///
  /// In en, this message translates to:
  /// **'Tap mic to speak'**
  String get voiceTapToSpeak;

  /// Button label to stop speech recognition
  ///
  /// In en, this message translates to:
  /// **'Stop'**
  String get voiceStopListening;

  /// Graceful desktop fallback message inside VoiceMealLogSheet
  ///
  /// In en, this message translates to:
  /// **'Microphone speech capture requires Android or iOS. Type a meal phrase below to parse it offline.'**
  String get voiceDesktopFallback;

  /// Button to parse the spoken/typed phrase against local catalog
  ///
  /// In en, this message translates to:
  /// **'Parse foods'**
  String get parsePhrase;

  /// Empty match feedback in VoiceMealLogSheet
  ///
  /// In en, this message translates to:
  /// **'Could not match any catalog foods from that phrase.'**
  String get voiceNoMatchesFound;

  /// Confirm button label in VoiceMealLogSheet to insert all matched foods
  ///
  /// In en, this message translates to:
  /// **'Log {count} items'**
  String logAllMatchedFoods(int count);

  /// Settings section title for Health Connect and biometric lock
  ///
  /// In en, this message translates to:
  /// **'Android Ecosystem & Privacy'**
  String get ecosystemAndPrivacy;

  /// Switch title in Settings for Android Health Connect sync
  ///
  /// In en, this message translates to:
  /// **'Health Connect sync'**
  String get healthConnectSync;

  /// Subtitle explaining Android Health Connect sync
  ///
  /// In en, this message translates to:
  /// **'Read daily steps and active calories, and sync weight, hydration, and macros on Android'**
  String get healthConnectDesc;

  /// Notice shown on non-Android platforms when toggling Health Connect
  ///
  /// In en, this message translates to:
  /// **'Health Connect is available on Android devices.'**
  String get healthConnectDesktopNote;

  /// Compact activity card title on DashboardScreen
  ///
  /// In en, this message translates to:
  /// **'Daily Activity (Health Connect)'**
  String get dailyActivityTitle;

  /// Step count metric label
  ///
  /// In en, this message translates to:
  /// **'Steps'**
  String get stepsLabel;

  /// Active calories burned metric label
  ///
  /// In en, this message translates to:
  /// **'Active kcal'**
  String get activeCaloriesLabel;

  /// Switch title in Settings for biometric app lock
  ///
  /// In en, this message translates to:
  /// **'Fingerprint / Biometric lock'**
  String get biometricLock;

  /// Subtitle explaining biometric app lock
  ///
  /// In en, this message translates to:
  /// **'Require biometric authentication when opening MacroLab'**
  String get biometricLockDesc;

  /// OS biometric prompt reason string
  ///
  /// In en, this message translates to:
  /// **'Authenticate to unlock MacroLab'**
  String get biometricPromptReason;

  /// Title on biometric lock gate screen
  ///
  /// In en, this message translates to:
  /// **'MacroLab is locked'**
  String get biometricLockedTitle;

  /// Button to trigger biometric prompt on lock screen
  ///
  /// In en, this message translates to:
  /// **'Unlock with biometrics'**
  String get biometricUnlockButton;

  /// Notice when local_auth reports no enrolled biometrics or desktop platform
  ///
  /// In en, this message translates to:
  /// **'Biometric authentication is not available on this device.'**
  String get biometricUnavailable;

  /// Button label in ProgressScreen to generate and share/save a 1-page PDF report
  ///
  /// In en, this message translates to:
  /// **'Export PDF Report'**
  String get exportPdfReport;

  /// Confirmation message after generating and saving a PDF progress report
  ///
  /// In en, this message translates to:
  /// **'PDF report saved'**
  String get pdfReportSavedMessage;

  /// Error message if PDF generation fails
  ///
  /// In en, this message translates to:
  /// **'Could not generate the PDF report'**
  String get pdfReportError;

  /// Title for the dedicated target weight projection chart card in ProgressScreen
  ///
  /// In en, this message translates to:
  /// **'Target Weight Projection'**
  String get targetWeightProjectionTitle;

  /// Estimated number of weeks remaining to reach target weight
  ///
  /// In en, this message translates to:
  /// **'{weeks} weeks remaining'**
  String weeksRemainingLabel(String weeks);

  /// Kilograms per week rate unit
  ///
  /// In en, this message translates to:
  /// **'kg/wk'**
  String get kgPerWeekUnit;

  /// Legend label for the dotted projected weight curve
  ///
  /// In en, this message translates to:
  /// **'Projected'**
  String get projectedCurveLegend;

  /// Expandable toggle label showing the full NutritionFactsTable
  ///
  /// In en, this message translates to:
  /// **'View full nutrition facts'**
  String get viewFullNutritionFacts;

  /// Official nutrition label header inside NutritionFactsTable
  ///
  /// In en, this message translates to:
  /// **'Nutrition Facts'**
  String get nutritionFactsTitle;

  /// Subheader indicating the exact scaled gram portion in NutritionFactsTable
  ///
  /// In en, this message translates to:
  /// **'Amount per {grams} g'**
  String amountPerPortion(String grams);

  /// Column header for % Daily Value inside NutritionFactsTable
  ///
  /// In en, this message translates to:
  /// **'% Daily Value*'**
  String get dailyValueHeader;

  /// Footer disclaimer for % Daily Value percentages
  ///
  /// In en, this message translates to:
  /// **'* Based on a 2,000 kcal reference daily diet.'**
  String get dailyValueFootnote;

  /// Total fat row label in NutritionFactsTable
  ///
  /// In en, this message translates to:
  /// **'Total Fat'**
  String get totalFat;

  /// Trans fat sub-row label in NutritionFactsTable
  ///
  /// In en, this message translates to:
  /// **'Trans Fat'**
  String get transFat;

  /// Cholesterol row label in NutritionFactsTable
  ///
  /// In en, this message translates to:
  /// **'Cholesterol'**
  String get cholesterol;

  /// Total carbohydrate row label in NutritionFactsTable
  ///
  /// In en, this message translates to:
  /// **'Total Carbohydrate'**
  String get totalCarbohydrate;

  /// Added sugars sub-row label in NutritionFactsTable
  ///
  /// In en, this message translates to:
  /// **'Added Sugars'**
  String get addedSugars;

  /// Vitamin D row label in NutritionFactsTable
  ///
  /// In en, this message translates to:
  /// **'Vitamin D'**
  String get vitaminD;

  /// Calcium row label in NutritionFactsTable
  ///
  /// In en, this message translates to:
  /// **'Calcium'**
  String get calcium;

  /// Iron row label in NutritionFactsTable
  ///
  /// In en, this message translates to:
  /// **'Iron'**
  String get iron;

  /// Potassium row label in NutritionFactsTable
  ///
  /// In en, this message translates to:
  /// **'Potassium'**
  String get potassium;

  /// Micrograms unit abbreviation
  ///
  /// In en, this message translates to:
  /// **'mcg'**
  String get mcgUnit;

  /// Section title in CreateFoodScreen for optional fats, cholesterol, sugars, and vitamins/minerals
  ///
  /// In en, this message translates to:
  /// **'Detailed Nutrition Facts (optional)'**
  String get nutritionLabelDetailsOptional;

  /// Optional trans fat input label in CreateFoodScreen
  ///
  /// In en, this message translates to:
  /// **'Trans fat (g, optional)'**
  String get transFatOptional;

  /// Optional cholesterol input label in CreateFoodScreen
  ///
  /// In en, this message translates to:
  /// **'Cholesterol (mg, optional)'**
  String get cholesterolMgOptional;

  /// Optional added sugars input label in CreateFoodScreen
  ///
  /// In en, this message translates to:
  /// **'Added sugars (g, optional)'**
  String get addedSugarOptional;

  /// Optional vitamin D input label in CreateFoodScreen
  ///
  /// In en, this message translates to:
  /// **'Vitamin D (mcg, optional)'**
  String get vitaminDMcgOptional;

  /// Optional calcium input label in CreateFoodScreen
  ///
  /// In en, this message translates to:
  /// **'Calcium (mg, optional)'**
  String get calciumMgOptional;

  /// Optional iron input label in CreateFoodScreen
  ///
  /// In en, this message translates to:
  /// **'Iron (mg, optional)'**
  String get ironMgOptional;

  /// Optional potassium input label in CreateFoodScreen
  ///
  /// In en, this message translates to:
  /// **'Potassium (mg, optional)'**
  String get potassiumMgOptional;

  /// AppBar title when CreateFoodScreen is opened via a ChefLab deep link
  ///
  /// In en, this message translates to:
  /// **'Import from ChefLab'**
  String get importFromChefLabTitle;

  /// Banner hint shown when food fields are prefilled from a ChefLab deep link
  ///
  /// In en, this message translates to:
  /// **'Prefilled from ChefLab. Choose a meal and confirm to log.'**
  String get importFromChefLabHint;

  /// Label above the meal selector chips when logging an imported food
  ///
  /// In en, this message translates to:
  /// **'Log to meal'**
  String get selectMealLabel;

  /// Button and tile title to import a JSON workout summary from FormLab
  ///
  /// In en, this message translates to:
  /// **'Import FormLab workout'**
  String get importFormLabWorkout;

  /// Subtitle describing FormLab workout JSON import in Settings and sheet
  ///
  /// In en, this message translates to:
  /// **'Import a JSON training summary from clipboard or paste it manually'**
  String get importFormLabDesc;

  /// Button label to read FormLab JSON directly from the clipboard
  ///
  /// In en, this message translates to:
  /// **'Paste from clipboard'**
  String get pasteFromClipboard;

  /// Multiline text field label for pasting FormLab JSON
  ///
  /// In en, this message translates to:
  /// **'FormLab JSON'**
  String get formLabJsonInputLabel;

  /// Submit button label inside the FormLab import sheet
  ///
  /// In en, this message translates to:
  /// **'Import workout'**
  String get formLabImportButton;

  /// SnackBar confirmation when a FormLab workout summary is imported
  ///
  /// In en, this message translates to:
  /// **'FormLab workout imported ({kcal} kcal)'**
  String formLabImportedSuccess(int kcal);

  /// SnackBar notice when importing a duplicate FormLab workout
  ///
  /// In en, this message translates to:
  /// **'This workout was already imported for that date'**
  String get formLabDuplicateWarning;

  /// Validation error when pasted or clipboard JSON does not match FormLab format
  ///
  /// In en, this message translates to:
  /// **'Invalid FormLab JSON. Check fecha (YYYY-MM-DD) and caloriasEstimadas.'**
  String get formLabInvalidJson;

  /// Notice when clipboard contains no text to import
  ///
  /// In en, this message translates to:
  /// **'The clipboard is empty'**
  String get formLabEmptyClipboard;

  /// Card title displaying imported FormLab workouts for the selected day
  ///
  /// In en, this message translates to:
  /// **'FormLab Training'**
  String get formLabWorkoutSectionTitle;

  /// Short label for estimated workout calories burned
  ///
  /// In en, this message translates to:
  /// **'Training burn'**
  String get workoutBurnLabel;

  /// Label for daily calorie budget adjusted with FormLab training burn
  ///
  /// In en, this message translates to:
  /// **'Adjusted budget'**
  String get adjustedBudgetLabel;

  /// Discrete readiness score badge shown alongside daily workout metrics
  ///
  /// In en, this message translates to:
  /// **'Readiness {score}'**
  String readinessBadgeLabel(int score);

  /// Explains conservative workout calorie eat-back during lose or recomposition goals
  ///
  /// In en, this message translates to:
  /// **'+{bonus} kcal added ({pct}% of {burned} kcal burn) to protect your deficit/recomposition.'**
  String workoutBudgetImpactDeficit(int bonus, int pct, int burned);

  /// Explains workout calorie eat-back during maintenance goal
  ///
  /// In en, this message translates to:
  /// **'+{bonus} kcal added ({pct}% of {burned} kcal burn) to support daily energy balance.'**
  String workoutBudgetImpactMaintain(int bonus, int pct, int burned);

  /// Explains workout calorie eat-back during muscle-gain goal
  ///
  /// In en, this message translates to:
  /// **'+{bonus} kcal added ({pct}% of {burned} kcal burn) to preserve your muscle-gain surplus.'**
  String workoutBudgetImpactGain(int bonus, int pct, int burned);

  /// Abbreviation for minutes
  ///
  /// In en, this message translates to:
  /// **'min'**
  String get minutesShort;

  /// Short label for lifted training volume in kg
  ///
  /// In en, this message translates to:
  /// **'Vol.'**
  String get volumeLabel;

  /// Confirmation message before deleting an imported workout
  ///
  /// In en, this message translates to:
  /// **'Remove this imported FormLab workout?'**
  String get deleteWorkoutConfirm;

  /// Button and tile label to export biometric profile to FormLab
  ///
  /// In en, this message translates to:
  /// **'Send profile to FormLab'**
  String get sendProfileToFormLab;

  /// Subtitle explaining outbound biometric profile sync to FormLab
  ///
  /// In en, this message translates to:
  /// **'Share weight, height, body fat %, and goal so FormLab adapts exercise recommendations'**
  String get sendProfileToFormLabDesc;

  /// Primary action button launching the formlab://profile deep link
  ///
  /// In en, this message translates to:
  /// **'Open in FormLab'**
  String get openInFormLab;

  /// Secondary action button copying the FormLab profile JSON payload to clipboard
  ///
  /// In en, this message translates to:
  /// **'Copy JSON'**
  String get copyProfileJson;

  /// Confirmation SnackBar after opening FormLab via deep link
  ///
  /// In en, this message translates to:
  /// **'Profile sent to FormLab'**
  String get formLabProfileSentSuccess;

  /// Confirmation SnackBar after copying FormLab profile JSON
  ///
  /// In en, this message translates to:
  /// **'FormLab profile JSON copied to clipboard'**
  String get formLabProfileJsonCopied;

  /// Friendly fallback SnackBar when FormLab is not installed or cannot handle formlab://profile
  ///
  /// In en, this message translates to:
  /// **'Could not open FormLab. Copy the JSON to import it manually.'**
  String get formLabNotInstalledFallback;

  /// Discrete label showing the date and time of the most recent FormLab profile export
  ///
  /// In en, this message translates to:
  /// **'Last sync: {dateTime}'**
  String lastFormLabSyncLabel(String dateTime);

  /// Optional selector label for FormLab muscleLevel export
  ///
  /// In en, this message translates to:
  /// **'Training level (optional)'**
  String get muscleLevelOptional;

  /// Option omitting muscleLevel from the exported FormLab profile
  ///
  /// In en, this message translates to:
  /// **'Not set'**
  String get muscleLevelUnset;

  /// Beginner training level label for FormLab export
  ///
  /// In en, this message translates to:
  /// **'Beginner'**
  String get muscleLevelBeginner;

  /// Intermediate training level label for FormLab export
  ///
  /// In en, this message translates to:
  /// **'Intermediate'**
  String get muscleLevelIntermediate;

  /// Advanced training level label for FormLab export
  ///
  /// In en, this message translates to:
  /// **'Advanced'**
  String get muscleLevelAdvanced;

  /// Message shown if user triggers profile export before creating a UserProfile
  ///
  /// In en, this message translates to:
  /// **'Complete your profile first to export biometrics to FormLab'**
  String get profileRequiredForSync;

  /// Section title in ProgressScreen showing top 5 foods per selected nutrient
  ///
  /// In en, this message translates to:
  /// **'Top Contributors by Nutrient'**
  String get topContributorsTitle;

  /// Empty state inside TopContributorsCard when total is zero
  ///
  /// In en, this message translates to:
  /// **'No foods contributed to this nutrient in the selected period.'**
  String get noContributorsForNutrient;

  /// Subtitle showing total nutrient intake across the selected window
  ///
  /// In en, this message translates to:
  /// **'Period total: {amount}'**
  String totalInPeriodLabel(String amount);

  /// Settings list tile and bottom sheet title for configuring individual meal goals
  ///
  /// In en, this message translates to:
  /// **'Per-meal goals'**
  String get perMealGoals;

  /// Subtitle for per-meal goals tile in SettingsScreen
  ///
  /// In en, this message translates to:
  /// **'Optional calorie target and minimum protein per meal'**
  String get perMealGoalsDesc;

  /// Helper text inside MealGoalsSheet
  ///
  /// In en, this message translates to:
  /// **'Leave any field blank to disable the goal for that meal.'**
  String get perMealGoalsHint;

  /// Input label for optional per-meal calorie target
  ///
  /// In en, this message translates to:
  /// **'Calories (kcal)'**
  String get mealGoalCaloriesLabel;

  /// Input label for optional per-meal minimum protein goal
  ///
  /// In en, this message translates to:
  /// **'Min. protein (g)'**
  String get mealGoalMinProteinLabel;

  /// SnackBar confirmation after saving per-meal goals
  ///
  /// In en, this message translates to:
  /// **'Per-meal goals updated'**
  String get mealGoalsSavedMessage;

  /// Compact label for minimum protein goal in meal header progress indicator
  ///
  /// In en, this message translates to:
  /// **'Min. P'**
  String get minProteinShort;

  /// Settings label for choosing between Total Carbs and Net Carbs
  ///
  /// In en, this message translates to:
  /// **'Carbohydrates display'**
  String get carbsDisplayMode;

  /// Segmented option label for total carbohydrates
  ///
  /// In en, this message translates to:
  /// **'Total Carbs'**
  String get totalCarbs;

  /// Label for net carbohydrates (total carbs minus fiber, floored at 0)
  ///
  /// In en, this message translates to:
  /// **'Net Carbs'**
  String get netCarbs;

  /// Helper description for the Net Carbs toggle in SettingsScreen
  ///
  /// In en, this message translates to:
  /// **'Calculate carbs as total carbs minus fiber (floored at 0 g)'**
  String get netCarbsDesc;

  /// Settings section title for optional BYOK Gemini meal photo recognition
  ///
  /// In en, this message translates to:
  /// **'AI / Gemini API Key (Optional)'**
  String get aiGeminiSectionTitle;

  /// Settings description explaining optional BYOK Gemini integration
  ///
  /// In en, this message translates to:
  /// **'Bring Your Own Key (BYOK) to analyze meal photos with Gemini. MacroLab remains 100% offline-first without a key.'**
  String get aiGeminiSectionDesc;

  /// Status chip showing a masked Gemini API key preview
  ///
  /// In en, this message translates to:
  /// **'API key configured ({preview})'**
  String aiApiKeyStatusConfigured(String preview);

  /// Status label when no Gemini API key is stored
  ///
  /// In en, this message translates to:
  /// **'Not configured (offline-only mode)'**
  String get aiApiKeyStatusNotConfigured;

  /// Input field label for Gemini API key
  ///
  /// In en, this message translates to:
  /// **'Gemini API Key'**
  String get aiApiKeyFieldLabel;

  /// Input field hint for Gemini API key
  ///
  /// In en, this message translates to:
  /// **'Paste your Gemini API key (AIza...)'**
  String get aiApiKeyFieldHint;

  /// Dropdown label for selecting the default Gemini model
  ///
  /// In en, this message translates to:
  /// **'Default Gemini model'**
  String get aiModelLabel;

  /// Helper text describing automatic Gemini model fallback
  ///
  /// In en, this message translates to:
  /// **'Automatically falls back to an available Gemini model on 404 or 503 errors.'**
  String get aiModelFallbackHint;

  /// Button label to save the Gemini API key securely
  ///
  /// In en, this message translates to:
  /// **'Save key'**
  String get aiSaveKey;

  /// Button label to validate the configured Gemini API key
  ///
  /// In en, this message translates to:
  /// **'Validate key'**
  String get aiValidateKey;

  /// Button label to remove the stored Gemini API key
  ///
  /// In en, this message translates to:
  /// **'Delete key'**
  String get aiDeleteKey;

  /// SnackBar confirmation after saving Gemini API key
  ///
  /// In en, this message translates to:
  /// **'Gemini API key saved securely on this device'**
  String get aiKeySavedMessage;

  /// SnackBar confirmation after deleting Gemini API key
  ///
  /// In en, this message translates to:
  /// **'Gemini API key removed'**
  String get aiKeyDeletedMessage;

  /// SnackBar confirmation when Gemini API key validation succeeds
  ///
  /// In en, this message translates to:
  /// **'API key is valid and ready'**
  String get aiKeyValidMessage;

  /// Privacy note for local encrypted Gemini API key storage
  ///
  /// In en, this message translates to:
  /// **'Stored locally in encrypted device storage. Never included in JSON backups.'**
  String get aiPrivacyNote;

  /// Screen title and action tooltip for optional AI meal photo analysis
  ///
  /// In en, this message translates to:
  /// **'Analyze meal photo (AI)'**
  String get aiMealPhotoTitle;

  /// Subtitle on the AI meal photo capture screen
  ///
  /// In en, this message translates to:
  /// **'Take a photo or choose from your gallery to estimate foods and macros with your Gemini API key.'**
  String get aiMealPhotoSubtitle;

  /// Button to capture a meal photo with the camera
  ///
  /// In en, this message translates to:
  /// **'Take photo'**
  String get aiTakePhoto;

  /// Button to pick a meal photo from the gallery
  ///
  /// In en, this message translates to:
  /// **'Gallery'**
  String get aiChooseFromGallery;

  /// Fallback message when camera capture is unavailable on desktop/device
  ///
  /// In en, this message translates to:
  /// **'Camera is not available on this device. Choose an image from your gallery instead.'**
  String get aiCameraUnavailable;

  /// Title shown when user opens AI meal photo without configuring a key
  ///
  /// In en, this message translates to:
  /// **'Gemini API key required'**
  String get aiSetupRequiredTitle;

  /// Explanation guiding user to Settings to configure BYOK Gemini key
  ///
  /// In en, this message translates to:
  /// **'MacroLab works 100% offline without AI. To analyze meal photos, add your own Gemini API key in Settings.'**
  String get aiSetupRequiredBody;

  /// Button navigating to Settings to configure Gemini API key
  ///
  /// In en, this message translates to:
  /// **'Open Settings'**
  String get aiGoToSettings;

  /// Loading label while waiting for Gemini meal analysis
  ///
  /// In en, this message translates to:
  /// **'Analyzing meal photo with Gemini...'**
  String get aiAnalyzingPhoto;

  /// Section header showing count of detected foods
  ///
  /// In en, this message translates to:
  /// **'Detected foods ({count})'**
  String aiDetectedFoodsTitle(int count);

  /// Helper text above editable detected foods list
  ///
  /// In en, this message translates to:
  /// **'Review and adjust grams or macros before saving to your diary.'**
  String get aiReviewEditableHint;

  /// Badge showing which Gemini model answered
  ///
  /// In en, this message translates to:
  /// **'Model: {model}'**
  String aiModelUsedBadge(String model);

  /// Badge showing that an automatic fallback Gemini model answered
  ///
  /// In en, this message translates to:
  /// **'Fallback model: {model}'**
  String aiFallbackUsedBadge(String model);

  /// Editable text field label for a detected food name
  ///
  /// In en, this message translates to:
  /// **'Food name'**
  String get aiFoodNameLabel;

  /// Editable numeric field label for estimated portion weight in grams
  ///
  /// In en, this message translates to:
  /// **'Grams (g)'**
  String get aiEstimatedGramsLabel;

  /// Toggle to rescale detected food macros proportionally when editing grams
  ///
  /// In en, this message translates to:
  /// **'Scale macros with grams'**
  String get aiAutoScaleMacros;

  /// Button to add a manual item row in the AI photo review list
  ///
  /// In en, this message translates to:
  /// **'Add item'**
  String get aiAddDetectedItem;

  /// Tooltip to remove a detected item from the AI review list
  ///
  /// In en, this message translates to:
  /// **'Remove item'**
  String get aiRemoveItem;

  /// Primary CTA button to log detected items into the diary
  ///
  /// In en, this message translates to:
  /// **'Save {count} to diary'**
  String aiSaveToDiary(int count);

  /// SnackBar confirmation after saving reviewed AI photo items
  ///
  /// In en, this message translates to:
  /// **'{count} AI-estimated items saved to diary'**
  String aiSavedToDiaryMessage(int count);

  /// Button to retry analyzing the selected meal photo
  ///
  /// In en, this message translates to:
  /// **'Retry analysis'**
  String get aiRetryAnalysis;

  /// Default name for a newly added item in the AI review list
  ///
  /// In en, this message translates to:
  /// **'Custom food'**
  String get aiNewPhotoItemDefault;

  /// Error message when API key is missing
  ///
  /// In en, this message translates to:
  /// **'Configure your Gemini API key in Settings first.'**
  String get aiErrorMissingKey;

  /// Error message for 401/403 invalid Gemini key
  ///
  /// In en, this message translates to:
  /// **'Invalid or unauthorized Gemini API key. Check your key in Settings.'**
  String get aiErrorInvalidKey;

  /// Error message for HTTP 429 quota exceeded
  ///
  /// In en, this message translates to:
  /// **'Gemini API quota exceeded (429). Wait a moment or check your limits.'**
  String get aiErrorQuotaExceeded;

  /// Error message for HTTP 503 service unavailable
  ///
  /// In en, this message translates to:
  /// **'Gemini service is temporarily unavailable (503). Please try again shortly.'**
  String get aiErrorServiceUnavailable;

  /// Error message for HTTP 404 model not found
  ///
  /// In en, this message translates to:
  /// **'Selected Gemini model was not found (404). Try another model in Settings.'**
  String get aiErrorModelNotFound;

  /// Error message for network or timeout failures
  ///
  /// In en, this message translates to:
  /// **'Network error while contacting Gemini. Check your internet connection.'**
  String get aiErrorNetwork;

  /// Error message when Gemini returns no detected food items
  ///
  /// In en, this message translates to:
  /// **'No foods could be detected in this image. Try a clearer photo or add items manually.'**
  String get aiErrorEmptyResponse;

  /// Error message when Gemini response JSON is malformed
  ///
  /// In en, this message translates to:
  /// **'Gemini returned an unreadable response. Please retry the analysis.'**
  String get aiErrorMalformedResponse;

  /// Advanced micronutrient label for Vitamin B12
  ///
  /// In en, this message translates to:
  /// **'Vitamin B12'**
  String get vitaminB12;

  /// Advanced micronutrient label for Magnesium
  ///
  /// In en, this message translates to:
  /// **'Magnesium'**
  String get magnesium;

  /// Advanced micronutrient label for Zinc
  ///
  /// In en, this message translates to:
  /// **'Zinc'**
  String get zinc;

  /// Advanced micronutrient label for Omega-3 fatty acids
  ///
  /// In en, this message translates to:
  /// **'Omega-3'**
  String get omega3;

  /// Optional input label for Vitamin B12 in micrograms
  ///
  /// In en, this message translates to:
  /// **'Vitamin B12 mcg (opt.)'**
  String get vitaminB12McgOptional;

  /// Optional input label for Magnesium in milligrams
  ///
  /// In en, this message translates to:
  /// **'Magnesium mg (opt.)'**
  String get magnesiumMgOptional;

  /// Optional input label for Zinc in milligrams
  ///
  /// In en, this message translates to:
  /// **'Zinc mg (opt.)'**
  String get zincMgOptional;

  /// Optional input label for Omega-3 in grams
  ///
  /// In en, this message translates to:
  /// **'Omega-3 g (opt.)'**
  String get omega3GramsOptional;

  /// Title for the local clinical laboratory biomarkers section and screen
  ///
  /// In en, this message translates to:
  /// **'Clinical Biomarkers'**
  String get clinicalBiomarkersTitle;

  /// Subtitle describing the clinical biomarkers tracking module
  ///
  /// In en, this message translates to:
  /// **'Track local lab results and compare trends against nutrition & weight.'**
  String get clinicalBiomarkersSubtitle;

  /// Action button to open the full clinical biomarkers screen
  ///
  /// In en, this message translates to:
  /// **'Manage & compare'**
  String get manageBiomarkers;

  /// Button label to log a new laboratory biomarker measurement
  ///
  /// In en, this message translates to:
  /// **'Add lab result'**
  String get addBiomarker;

  /// Sheet title when editing an existing laboratory biomarker
  ///
  /// In en, this message translates to:
  /// **'Edit lab result'**
  String get editBiomarker;

  /// Empty state message when no biomarkers have been recorded
  ///
  /// In en, this message translates to:
  /// **'No lab results logged yet. Add fasting glucose, HbA1c, lipids, Vitamin D, or ferritin locally.'**
  String get noBiomarkersYet;

  /// Dropdown label for selecting a standard biomarker preset
  ///
  /// In en, this message translates to:
  /// **'Biomarker preset'**
  String get biomarkerTypeLabel;

  /// Input label for biomarker display name
  ///
  /// In en, this message translates to:
  /// **'Biomarker name'**
  String get biomarkerNameLabel;

  /// Input label for measured biomarker numerical value
  ///
  /// In en, this message translates to:
  /// **'Result value'**
  String get biomarkerValueLabel;

  /// Input label for biomarker measurement unit
  ///
  /// In en, this message translates to:
  /// **'Unit'**
  String get biomarkerUnitLabel;

  /// Optional input label for reference range lower bound
  ///
  /// In en, this message translates to:
  /// **'Ref. min (opt.)'**
  String get biomarkerRefMinLabel;

  /// Optional input label for reference range upper bound
  ///
  /// In en, this message translates to:
  /// **'Ref. max (opt.)'**
  String get biomarkerRefMaxLabel;

  /// Label for selecting the lab measurement date
  ///
  /// In en, this message translates to:
  /// **'Measured date'**
  String get biomarkerDateLabel;

  /// Optional input label for lab name or clinical notes
  ///
  /// In en, this message translates to:
  /// **'Lab / Notes (optional)'**
  String get biomarkerNotesLabel;

  /// SnackBar confirmation after saving a biomarker result
  ///
  /// In en, this message translates to:
  /// **'Lab result saved'**
  String get biomarkerSavedMessage;

  /// SnackBar confirmation after deleting a biomarker result
  ///
  /// In en, this message translates to:
  /// **'Lab result deleted'**
  String get biomarkerDeletedMessage;

  /// Confirmation dialog title when deleting a biomarker reading
  ///
  /// In en, this message translates to:
  /// **'Delete lab result?'**
  String get deleteBiomarkerTitle;

  /// Confirmation dialog body when deleting a biomarker reading
  ///
  /// In en, this message translates to:
  /// **'This will remove this biomarker measurement from your local history.'**
  String get deleteBiomarkerConfirm;

  /// Status badge when a biomarker is below referenceMin
  ///
  /// In en, this message translates to:
  /// **'Low'**
  String get biomarkerStatusLow;

  /// Status badge when a biomarker is within its reference range
  ///
  /// In en, this message translates to:
  /// **'In range'**
  String get biomarkerStatusInRange;

  /// Status badge when a biomarker is above referenceMax
  ///
  /// In en, this message translates to:
  /// **'High'**
  String get biomarkerStatusHigh;

  /// Status badge when no reference bounds are defined
  ///
  /// In en, this message translates to:
  /// **'No ref.'**
  String get biomarkerStatusUnclassified;

  /// Formatted reference range subtitle
  ///
  /// In en, this message translates to:
  /// **'Ref: {range}'**
  String biomarkerReferenceRangeLabel(String range);

  /// Card title for the dual-series biomarker vs nutrition/weight chart
  ///
  /// In en, this message translates to:
  /// **'Biomarker vs. Nutrition / Weight'**
  String get biomarkerCrossChartTitle;

  /// Helper note explaining normalized dual-series trend overlay
  ///
  /// In en, this message translates to:
  /// **'Both series are scaled to compare trends over the same date window.'**
  String get biomarkerCrossChartHint;

  /// Selector label for choosing which biomarker series to plot
  ///
  /// In en, this message translates to:
  /// **'Biomarker'**
  String get biomarkerSelectSeriesLabel;

  /// Selector label for choosing the nutrition or weight metric to overlay
  ///
  /// In en, this message translates to:
  /// **'Compare with'**
  String get biomarkerCompareMetricLabel;

  /// Note shown when no nutrition/weight logs exist in the biomarker date span
  ///
  /// In en, this message translates to:
  /// **'No {metric} logs recorded during this biomarker window yet.'**
  String biomarkerNoMetricLogsInPeriod(String metric);

  /// Legend subtitle showing average nutrition/weight metric in period
  ///
  /// In en, this message translates to:
  /// **'Period avg: {value} {unit}'**
  String biomarkerPeriodAvgLabel(String value, String unit);

  /// Legend subtitle showing the latest biomarker value
  ///
  /// In en, this message translates to:
  /// **'Latest: {value} {unit}'**
  String biomarkerLatestValueLabel(String value, String unit);

  /// Preset name for fasting blood glucose
  ///
  /// In en, this message translates to:
  /// **'Fasting Glucose'**
  String get biomarkerPresetFastingGlucose;

  /// Preset name for glycated hemoglobin HbA1c
  ///
  /// In en, this message translates to:
  /// **'HbA1c'**
  String get biomarkerPresetHba1c;

  /// Preset name for total serum cholesterol
  ///
  /// In en, this message translates to:
  /// **'Total Cholesterol'**
  String get biomarkerPresetTotalCholesterol;

  /// Preset name for LDL cholesterol
  ///
  /// In en, this message translates to:
  /// **'LDL Cholesterol'**
  String get biomarkerPresetLdl;

  /// Preset name for HDL cholesterol
  ///
  /// In en, this message translates to:
  /// **'HDL Cholesterol'**
  String get biomarkerPresetHdl;

  /// Preset name for serum triglycerides
  ///
  /// In en, this message translates to:
  /// **'Triglycerides'**
  String get biomarkerPresetTriglycerides;

  /// Preset name for 25-hydroxy Vitamin D
  ///
  /// In en, this message translates to:
  /// **'Vitamin D (25-OH)'**
  String get biomarkerPresetVitaminD;

  /// Preset name for serum ferritin
  ///
  /// In en, this message translates to:
  /// **'Ferritin'**
  String get biomarkerPresetFerritin;

  /// Preset option for entering any custom lab biomarker
  ///
  /// In en, this message translates to:
  /// **'Custom biomarker'**
  String get biomarkerPresetCustom;

  /// Section title for incremental local file sync across devices (e.g. Syncthing)
  ///
  /// In en, this message translates to:
  /// **'Device File Sync (Desktop ↔ Mobile)'**
  String get deviceFileSyncTitle;

  /// Description of incremental file synchronization
  ///
  /// In en, this message translates to:
  /// **'Incrementally merge JSON snapshots with a shared local folder (e.g. Syncthing or Drive). Newer timestamps win automatically without duplicates.'**
  String get deviceFileSyncDesc;

  /// One-tap bidirectional file sync button label
  ///
  /// In en, this message translates to:
  /// **'Sync now (Merge)'**
  String get syncNowButton;

  /// Button to incrementally merge an existing JSON backup without replacing local data
  ///
  /// In en, this message translates to:
  /// **'Merge JSON file'**
  String get mergeJsonFileButton;

  /// ListTile title to configure custom local sync path
  ///
  /// In en, this message translates to:
  /// **'Sync file / folder'**
  String get configureSyncPath;

  /// Dialog title for configuring local sync folder/file
  ///
  /// In en, this message translates to:
  /// **'Local sync folder or JSON path'**
  String get syncPathDialogTitle;

  /// TextField hint for local sync path
  ///
  /// In en, this message translates to:
  /// **'/path/to/Syncthing/MacroLab or macrolab_sync.json'**
  String get syncPathDialogHint;

  /// Subtitle when no custom sync path is set
  ///
  /// In en, this message translates to:
  /// **'Default folder (macrolab_sync.json)'**
  String get syncPathDefaultHint;

  /// SnackBar confirmation after saving local sync path
  ///
  /// In en, this message translates to:
  /// **'Sync path updated'**
  String get syncPathSavedMessage;

  /// Label showing last local file sync timestamp
  ///
  /// In en, this message translates to:
  /// **'Last sync: {dateTime}'**
  String lastLocalSyncLabel(String dateTime);

  /// SnackBar summary after incremental file sync or JSON merge
  ///
  /// In en, this message translates to:
  /// **'Sync complete: {changes} merged ({conflicts} conflicts resolved by newest)'**
  String syncCompletedSummary(int changes, int conflicts);

  /// SnackBar confirmation when water is logged via widget, shortcut, or Wear OS
  ///
  /// In en, this message translates to:
  /// **'+{ml} ml water added'**
  String quickWaterAddedMessage(int ml);

  /// Discrete informational note in Settings describing quick actions and Wear OS bridge readiness
  ///
  /// In en, this message translates to:
  /// **'Widget & Wear OS quick actions ready (+250 ml, +500 ml, Quick kcal).'**
  String get wearOsCompanionNote;

  /// Dialog title asking user consent before persisting an external deep-link action
  ///
  /// In en, this message translates to:
  /// **'Confirm external action'**
  String get deepLinkConfirmTitle;

  /// Dialog body confirming an external water quick-log deep link
  ///
  /// In en, this message translates to:
  /// **'An external link requested adding +{ml} ml of water to today\'s log. Do you want to save it?'**
  String deepLinkConfirmWaterBody(int ml);

  /// Dialog body confirming a FormLab workout import received via deep link
  ///
  /// In en, this message translates to:
  /// **'Import FormLab workout ({type}, {minutes} min, {kcal} kcal) for {date}?'**
  String deepLinkConfirmFormLabBody(
    String type,
    int minutes,
    int kcal,
    String date,
  );

  /// Confirm button label in external deep-link consent dialog
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get deepLinkConfirmAction;

  /// SnackBar message after saving quick calories from widget/Wear OS with Undo option
  ///
  /// In en, this message translates to:
  /// **'{title} ({kcal} kcal) logged'**
  String deepLinkQuickCaloriesSaved(String title, int kcal);

  /// SnackBar confirmation after undoing a deep-link quick action
  ///
  /// In en, this message translates to:
  /// **'Action undone'**
  String get deepLinkActionReverted;

  /// Button label to share an exported JSON backup via the OS share sheet
  ///
  /// In en, this message translates to:
  /// **'Share backup'**
  String get shareBackupButton;

  /// Button label to export JSON backup using the system file picker outside private storage
  ///
  /// In en, this message translates to:
  /// **'Save to device (SAF)'**
  String get saveBackupToDeviceButton;

  /// Button label to browse for a JSON backup file using the system file picker
  ///
  /// In en, this message translates to:
  /// **'Browse JSON file...'**
  String get pickBackupFileButton;

  /// SnackBar confirmation when sharing a JSON backup file
  ///
  /// In en, this message translates to:
  /// **'Backup ready to share'**
  String get backupSharedSuccess;

  /// SnackBar confirmation when backup is saved via system file picker
  ///
  /// In en, this message translates to:
  /// **'Backup saved safely outside app storage'**
  String get backupSavedSafSuccess;

  /// SnackBar notice when user cancels system file picker
  ///
  /// In en, this message translates to:
  /// **'Backup action cancelled'**
  String get backupCancelledMessage;

  /// Screen-reader label for the daily calorie progress ring when under target
  ///
  /// In en, this message translates to:
  /// **'{consumed} of {goal} kcal consumed, {remaining} kcal remaining'**
  String semanticsCalorieRingRemaining(int consumed, int goal, int remaining);

  /// Screen-reader label for the daily calorie progress ring when over target
  ///
  /// In en, this message translates to:
  /// **'{consumed} of {goal} kcal consumed, {over} kcal over goal'**
  String semanticsCalorieRingOver(int consumed, int goal, int over);

  /// Screen-reader label for a macronutrient progress bar
  ///
  /// In en, this message translates to:
  /// **'{macro}: {consumed} of {goal} grams, {percent} percent'**
  String semanticsMacroProgress(
    String macro,
    int consumed,
    int goal,
    int percent,
  );

  /// Screen-reader label for the daily sodium progress bar
  ///
  /// In en, this message translates to:
  /// **'{label}: {consumed} of {limit} milligrams'**
  String semanticsSodiumProgress(String label, int consumed, int limit);

  /// Screen-reader summary for the weight history line chart
  ///
  /// In en, this message translates to:
  /// **'Weight history chart with {count} records, latest {latestKg} kg, target {targetKg} kg'**
  String semanticsWeightChart(int count, String latestKg, String targetKg);

  /// Screen-reader summary for the target weight projection line chart
  ///
  /// In en, this message translates to:
  /// **'Target weight projection chart from {currentKg} kg toward {targetKg} kg'**
  String semanticsGoalProjectionChart(String currentKg, String targetKg);

  /// Screen-reader tooltip for revealing the Gemini API key field
  ///
  /// In en, this message translates to:
  /// **'Show API key'**
  String get semanticsShowApiKey;

  /// Screen-reader tooltip for hiding the Gemini API key field
  ///
  /// In en, this message translates to:
  /// **'Hide API key'**
  String get semanticsHideApiKey;

  /// Screen-reader label for the add-food icon button in a meal card
  ///
  /// In en, this message translates to:
  /// **'Add food to {meal}'**
  String semanticsMealAddFood(String meal);

  /// Screen-reader label for deleting a specific logged item
  ///
  /// In en, this message translates to:
  /// **'Delete {item}'**
  String semanticsDeleteEntry(String item);

  /// Screen-reader label for a weekly calendar strip day capsule
  ///
  /// In en, this message translates to:
  /// **'Day {day}: {percent} percent of calorie goal'**
  String semanticsDayAdherence(int day, int percent);

  /// Action and title for BYOK Gemini text-based meal nutrition estimation
  ///
  /// In en, this message translates to:
  /// **'Describe meal (AI)'**
  String get aiDescribeMealTitle;

  /// Segmented button label for photo analysis mode in AI meal logger
  ///
  /// In en, this message translates to:
  /// **'Photo'**
  String get aiModePhotoTab;

  /// Segmented button label for text description mode in AI meal logger
  ///
  /// In en, this message translates to:
  /// **'Describe'**
  String get aiModeTextTab;

  /// Helper text for the BYOK AI text meal estimation input
  ///
  /// In en, this message translates to:
  /// **'Type what you ate in plain language. Gemini estimates each item\'s grams and macros for you to review before saving.'**
  String get aiDescribeMealSubtitle;

  /// Placeholder example for describing a meal to Gemini
  ///
  /// In en, this message translates to:
  /// **'e.g. 2 scrambled eggs, 1 cheese arepa, and coffee with milk'**
  String get aiDescribeMealHint;

  /// Primary button label to submit a text meal description to Gemini
  ///
  /// In en, this message translates to:
  /// **'Estimate with AI'**
  String get aiEstimateMealButton;

  /// Loading status while Gemini analyzes a typed meal description
  ///
  /// In en, this message translates to:
  /// **'Estimating nutrition with Gemini...'**
  String get aiAnalyzingText;

  /// Validation message when submitting an empty meal description
  ///
  /// In en, this message translates to:
  /// **'Describe at least one food or meal first.'**
  String get aiDescribeMealEmptyError;

  /// Provenance badge for curated official catalog or OCR nutrition label data
  ///
  /// In en, this message translates to:
  /// **'Official / Label'**
  String get foodSourceOfficial;

  /// Provenance badge for USDA FoodData Central data
  ///
  /// In en, this message translates to:
  /// **'USDA'**
  String get foodSourceUsda;

  /// Provenance badge for Open Food Facts community data
  ///
  /// In en, this message translates to:
  /// **'Open Food Facts'**
  String get foodSourceOpenFoodFacts;

  /// Provenance badge for manually created custom foods
  ///
  /// In en, this message translates to:
  /// **'User'**
  String get foodSourceUser;

  /// Provenance badge for BYOK Gemini photo or text estimates
  ///
  /// In en, this message translates to:
  /// **'AI Estimate'**
  String get foodSourceAiEstimate;

  /// Provenance badge for recipes imported from ChefLab via deep link
  ///
  /// In en, this message translates to:
  /// **'ChefLab'**
  String get foodSourceChefLab;

  /// Accessible label describing the nutritional data origin
  ///
  /// In en, this message translates to:
  /// **'Data source: {source}'**
  String foodSourceLabel(String source);

  /// Button label that hands off remaining macro targets to ChefLab
  ///
  /// In en, this message translates to:
  /// **'Find / suggest recipe in ChefLab'**
  String get chefLabFindRecipeButton;

  /// Brief ecosystem explanation in meal suggestion surfaces
  ///
  /// In en, this message translates to:
  /// **'Recipes & pantry live in ChefLab — send any recipe back via macrolab://add-food.'**
  String get chefLabHandoffSubtitle;

  /// Friendly fallback SnackBar when ChefLab app cannot be launched
  ///
  /// In en, this message translates to:
  /// **'ChefLab is not installed on this device. Install ChefLab to browse recipes and send nutrition back to MacroLab.'**
  String get chefLabNotInstalledMessage;

  /// Title of the longitudinal adaptive TDEE card in ProgressScreen
  ///
  /// In en, this message translates to:
  /// **'Adaptive Energy Expenditure'**
  String get adaptiveEnergyTitle;

  /// Status title when fewer than 14 days of consistent weight and intake logs exist
  ///
  /// In en, this message translates to:
  /// **'Calibrating · Insufficient data'**
  String get adaptiveEnergyCalibratingTitle;

  /// Explanation shown while AdaptiveEnergyEngine is calibrating
  ///
  /// In en, this message translates to:
  /// **'Log at least {requiredDays} consistent days of intake ({loggedDays}/{requiredDays}) and {requiredWeights} weigh-ins ({loggedWeights}/{requiredWeights}) over 14+ days so the EWMA trend can filter water fluctuations.'**
  String adaptiveEnergyCalibratingBody(
    int loggedDays,
    int requiredDays,
    int loggedWeights,
    int requiredWeights,
  );

  /// Label for the observed longitudinal TDEE estimate
  ///
  /// In en, this message translates to:
  /// **'Estimated TDEE'**
  String get adaptiveEnergyEstimatedTdee;

  /// Label for the static Mifflin-St Jeor formula baseline TDEE
  ///
  /// In en, this message translates to:
  /// **'Mifflin-St Jeor'**
  String get adaptiveEnergyFormulaBaseline;

  /// Badge when adaptive TDEE estimate has high data density and low noise
  ///
  /// In en, this message translates to:
  /// **'High confidence'**
  String get adaptiveEnergyConfidenceHigh;

  /// Badge when adaptive TDEE estimate has moderate data density
  ///
  /// In en, this message translates to:
  /// **'Medium confidence'**
  String get adaptiveEnergyConfidenceMedium;

  /// Badge when adaptive TDEE estimate has higher scale noise or sparse weigh-ins
  ///
  /// In en, this message translates to:
  /// **'Low confidence'**
  String get adaptiveEnergyConfidenceLow;

  /// Badge when adaptive TDEE estimate is still gathering baseline data
  ///
  /// In en, this message translates to:
  /// **'Calibrating'**
  String get adaptiveEnergyConfidenceCalibrating;

  /// Compact summary of the inputs behind the observed adaptive TDEE
  ///
  /// In en, this message translates to:
  /// **'Avg intake {avgKcal} kcal/day · EWMA trend {weeklyDelta} kg/wk ({days} days)'**
  String adaptiveEnergyMetricsSummary(
    int avgKcal,
    String weeklyDelta,
    int days,
  );

  /// Explanation when adaptive TDEE is within 75 kcal of Mifflin-St Jeor
  ///
  /// In en, this message translates to:
  /// **'Your observed energy balance closely matches the Mifflin-St Jeor estimate ({delta} kcal/day).'**
  String adaptiveEnergyExplainMatches(String delta);

  /// Explanation when observed TDEE exceeds Mifflin-St Jeor
  ///
  /// In en, this message translates to:
  /// **'Your smoothed weight trend indicates {delta} kcal/day higher expenditure than Mifflin-St Jeor (higher NEAT/activity or metabolic output).'**
  String adaptiveEnergyExplainHigher(String delta);

  /// Explanation when observed TDEE is below Mifflin-St Jeor
  ///
  /// In en, this message translates to:
  /// **'Your smoothed weight trend indicates {delta} kcal/day lower expenditure than Mifflin-St Jeor (metabolic adaptation, lower NEAT, or under-logged portions).'**
  String adaptiveEnergyExplainLower(String delta);

  /// Optional CTA to update daily targets using the safely clamped adaptive recommendation
  ///
  /// In en, this message translates to:
  /// **'Apply suggested adjustment ({delta} kcal)'**
  String adaptiveEnergyApplyButton(String delta);

  /// Note shown when no calorie adjustment is needed
  ///
  /// In en, this message translates to:
  /// **'Your current daily calorie goal ({targetKcal} kcal) is already aligned with your observed expenditure.'**
  String adaptiveEnergyOnTargetNote(int targetKcal);

  /// Confirmation dialog title before updating daily goals from AdaptiveEnergyEngine
  ///
  /// In en, this message translates to:
  /// **'Apply adaptive calorie target?'**
  String get adaptiveEnergyConfirmTitle;

  /// Confirmation dialog message before applying adaptive calorie adjustment
  ///
  /// In en, this message translates to:
  /// **'Update your daily target from {currentKcal} kcal to {newKcal} kcal ({delta} kcal/day, capped for safe gradual adjustments) and recalculate daily macros?'**
  String adaptiveEnergyConfirmBody(int currentKcal, int newKcal, String delta);

  /// SnackBar confirmation after applying adaptive calorie target
  ///
  /// In en, this message translates to:
  /// **'Daily calorie target updated to {newKcal} kcal'**
  String adaptiveEnergyAppliedSuccess(int newKcal);

  /// Non-medical informational disclaimer displayed on the AdaptiveEnergyCard
  ///
  /// In en, this message translates to:
  /// **'Informational estimate based on logged intake and smoothed weight trend (~7,700 kcal/kg). Not medical or clinical advice.'**
  String get adaptiveEnergyDisclaimer;

  /// Screen-reader summary for the AdaptiveEnergyCard comparison indicator
  ///
  /// In en, this message translates to:
  /// **'Adaptive expenditure {estimatedKcal} kcal per day compared to Mifflin-St Jeor {formulaKcal} kcal per day, {confidence}'**
  String semanticsAdaptiveEnergyComparison(
    int estimatedKcal,
    int formulaKcal,
    String confidence,
  );

  /// Screen-reader summary while AdaptiveEnergyEngine is calibrating
  ///
  /// In en, this message translates to:
  /// **'Adaptive energy expenditure calibrating: {loggedDays} of {requiredDays} intake days logged'**
  String semanticsAdaptiveEnergyCalibrating(int loggedDays, int requiredDays);

  /// Error shown when online food search fails due to a true network/DNS error
  ///
  /// In en, this message translates to:
  /// **'No internet connection detected. Check your network and try again.'**
  String get onlineSearchNoConnectionError;

  /// Error shown when online food search times out
  ///
  /// In en, this message translates to:
  /// **'The online catalog took too long to respond. Please try again.'**
  String get onlineSearchTimeoutError;

  /// Error shown when Open Food Facts or USDA returns HTTP 429
  ///
  /// In en, this message translates to:
  /// **'Too many requests to the online catalog (HTTP 429). Wait a moment and try again.'**
  String get onlineSearchRateLimitedError;

  /// Warning shown when USDA FoodData Central returns HTTP 429 while using the default DEMO_KEY
  ///
  /// In en, this message translates to:
  /// **'USDA DEMO_KEY request limit reached (HTTP 429). Wait a moment or set your own free USDA API key in Settings.'**
  String get usdaDemoKeyRateLimitedError;

  /// Error shown when online food search returns an HTTP 4xx/5xx error
  ///
  /// In en, this message translates to:
  /// **'The online catalog service returned an error (HTTP {code}). Try again later.'**
  String onlineSearchServerError(int code);

  /// Error shown when online food search receives malformed JSON
  ///
  /// In en, this message translates to:
  /// **'Unexpected response format received from the online catalog.'**
  String get onlineSearchParseError;

  /// Compact button label opening the unified quick-logging methods bottom sheet
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get moreLoggingMethods;

  /// Header of the unified bottom sheet grouping camera, AI text, voice, barcode, OCR, and quick add
  ///
  /// In en, this message translates to:
  /// **'Logging methods'**
  String get addMethodsSheetTitle;

  /// Title for editing the portion size or weight of a logged food or AI entry
  ///
  /// In en, this message translates to:
  /// **'Edit portion'**
  String get editPortionSize;

  /// Input label when editing the gram weight of an AI-estimated meal entry
  ///
  /// In en, this message translates to:
  /// **'Portion weight (g)'**
  String get portionGramsLabel;

  /// Input label when scaling a quick-add entry without an explicit gram weight
  ///
  /// In en, this message translates to:
  /// **'Portion multiplier'**
  String get portionMultiplierLabel;

  /// Label showing the food preparation state received from ChefLab
  ///
  /// In en, this message translates to:
  /// **'Form / Preparation'**
  String get chefLabFoodFormLabel;

  /// Label showing the serving unit received from ChefLab
  ///
  /// In en, this message translates to:
  /// **'Serving unit'**
  String get chefLabUnitLabel;

  /// Food preparation state: raw
  ///
  /// In en, this message translates to:
  /// **'Raw'**
  String get chefLabFormRaw;

  /// Food preparation state: cooked
  ///
  /// In en, this message translates to:
  /// **'Cooked'**
  String get chefLabFormCooked;

  /// Food preparation state: grilled
  ///
  /// In en, this message translates to:
  /// **'Grilled'**
  String get chefLabFormGrilled;

  /// Food preparation state: baked
  ///
  /// In en, this message translates to:
  /// **'Baked'**
  String get chefLabFormBaked;

  /// Food preparation state: fried
  ///
  /// In en, this message translates to:
  /// **'Fried'**
  String get chefLabFormFried;

  /// Food preparation state: boiled
  ///
  /// In en, this message translates to:
  /// **'Boiled'**
  String get chefLabFormBoiled;

  /// Food preparation state: steamed
  ///
  /// In en, this message translates to:
  /// **'Steamed'**
  String get chefLabFormSteamed;

  /// Provenance badge label for official ICBF TCAC food composition table entries
  ///
  /// In en, this message translates to:
  /// **'ICBF (Official)'**
  String get foodSourceIcbfOfficial;

  /// Provenance badge label for ICBF TCAC entries whose values were estimated/adjusted due to a source erratum
  ///
  /// In en, this message translates to:
  /// **'ICBF (Estimated)'**
  String get foodSourceIcbfEstimated;

  /// Explanatory note shown on foods marked as ICBF (Estimated)
  ///
  /// In en, this message translates to:
  /// **'Estimated values: adjusted from an ICBF TCAC 2018 source erratum (1:3 cooked hydration yield).'**
  String get icbfEstimatedSourceNote;

  /// Settings section heading for app credits and nutritional database attributions
  ///
  /// In en, this message translates to:
  /// **'About & Data Sources'**
  String get aboutAndAttributionsTitle;

  /// Short introductory subtitle in the About & Data Sources card
  ///
  /// In en, this message translates to:
  /// **'MacroLab works offline-first using verified public and open nutritional databases.'**
  String get dataSourcesSubtitle;

  /// Attribution title for Colombian Food Composition Table (ICBF TCAC)
  ///
  /// In en, this message translates to:
  /// **'ICBF TCAC (Colombia)'**
  String get attributionIcbfTitle;

  /// Attribution description for ICBF TCAC
  ///
  /// In en, this message translates to:
  /// **'Tabla de Composición de Alimentos Colombianos (ICBF, 2018). Official public food composition reference for Colombia.'**
  String get attributionIcbfDesc;

  /// Attribution title for USDA FoodData Central
  ///
  /// In en, this message translates to:
  /// **'USDA FoodData Central (CC0)'**
  String get attributionUsdaTitle;

  /// Attribution description for USDA FoodData Central
  ///
  /// In en, this message translates to:
  /// **'U.S. Department of Agriculture, Agricultural Research Service. Public domain nutritional data (CC0 1.0).'**
  String get attributionUsdaDesc;

  /// Attribution title for Open Food Facts
  ///
  /// In en, this message translates to:
  /// **'Open Food Facts (ODbL)'**
  String get attributionOffTitle;

  /// Attribution description for Open Food Facts
  ///
  /// In en, this message translates to:
  /// **'Open collaborative food products database licensed under the Open Database License (ODbL 1.0).'**
  String get attributionOffDesc;

  /// Quick action chip label showing the last logged or edited portion for a food
  ///
  /// In en, this message translates to:
  /// **'Last used: {portion}'**
  String lastUsedPortionChip(String portion);

  /// Section heading for curated approximate household serving chips
  ///
  /// In en, this message translates to:
  /// **'Household portions'**
  String get estimatedHouseholdPortions;

  /// Subtle badge indicating that household serving gram equivalents are approximate estimates
  ///
  /// In en, this message translates to:
  /// **'Estimated'**
  String get estimatedBadge;

  /// Accessibility label for the last-used portion quick chip
  ///
  /// In en, this message translates to:
  /// **'Apply last used portion: {portion}'**
  String semanticsLastUsedPortion(String portion);

  /// Accessibility label for an estimated household serving preset chip
  ///
  /// In en, this message translates to:
  /// **'Estimated household portion: {label}, approximately {grams} grams'**
  String semanticsEstimatedPortion(String label, String grams);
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
