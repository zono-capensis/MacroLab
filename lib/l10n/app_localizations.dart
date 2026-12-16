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
